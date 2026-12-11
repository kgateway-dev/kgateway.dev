#----------------------------------------------------------------------------------
# Repo setup
#----------------------------------------------------------------------------------

.PHONY: init-git-hooks
init-git-hooks:  ## Use the tracked version of Git hooks from this repo
	git config core.hooksPath .githooks


#----------------------------------------------------------------------------------
# Hugo
#----------------------------------------------------------------------------------

# Production build (GC, minify).
#
# This target no longer renders a PDF. The docs PDF is built and published by
# solo-io/docs (.github/workflows/pdf-export.yml), which checks this repo out,
# builds it with HUGO_PARAMS_BUILDBOOK=true and renders the book with WeasyPrint,
# then uploads it as a release asset on solo-io/docs-pdfs. Nothing in an ordinary
# build of this site produces or ships a PDF, and the `book.html` the renderer
# needs is not built either — it is gated behind that environment variable.
#
# See the `pdf` and `render-pdf` targets in this file's history for the Paged.js
# pipeline this replaced, and docs-theme-extras docs/configuration/pdf-export.md
# for why both engines existed.
.PHONY: build
build: check-node-deps
	hugo160 --gc --minify

# Offline build: a copy of the site that loads nothing from another host, for
# readers on an air-gapped network. hugo-offline.yaml layers on top of
# hugo.yaml and explains what it turns off. Output goes to public-offline/
# (git-ignored by the `public-*/` rule) so it never mixes with a normal build.
#
#   make build-offline                  # site in public-offline/
#   make build-offline VERSION=latest   # one version tree only (any target)
#   make offline-tarball                # + kgateway-docs-offline.tar.gz
#   make offline-image                  # + container image kgateway-docs:offline
#   docker run --rm -p 8080:8080 kgateway-docs:offline
OFFLINE_DIR := public-offline
OFFLINE_IMAGE ?= kgateway-docs:offline
# The Hugo binary for the offline targets. hugo160 locally, as the other build
# targets here use; the docs release workflow that publishes the tarball runs
# on a runner where the binary is plain `hugo`, and passes OFFLINE_HUGO=hugo.
OFFLINE_HUGO ?= hugo160
.PHONY: build-offline
build-offline: check-node-deps
	rm -rf $(OFFLINE_DIR)
	@$(if $(VERSION),python3 scripts/local-version-config.py --version $(VERSION) --only-listed,:)
	$(OFFLINE_HUGO) --gc --minify --config hugo.yaml$(if $(VERSION),$(COMMA)hugo-local-version.yaml),hugo-offline.yaml --destination $(OFFLINE_DIR)

.PHONY: offline-tarball
offline-tarball: build-offline
	cp offline/Dockerfile offline/.dockerignore $(OFFLINE_DIR)/
	tar -czf kgateway-docs-offline.tar.gz -C $(OFFLINE_DIR) .
	@ls -lh kgateway-docs-offline.tar.gz

# The image is built FROM the built site, never from source: the Dockerfile
# copies public-offline/ into nginx and does nothing else. Docker reads
# .dockerignore from the root of the build context, so it is copied there.
.PHONY: offline-image
offline-image: build-offline
	cp offline/.dockerignore $(OFFLINE_DIR)/
	docker build -f offline/Dockerfile -t $(OFFLINE_IMAGE) $(OFFLINE_DIR)

# Production build with the doc-test "Verified" badge, for Cloudflare Pages.
# scripts/doc-test-status.sh writes the latest doc-test results into page front
# matter first; it needs GITHUB_TOKEN, and without it the site builds with no
# badges. HUGO defaults to `hugo`, the binary on the Cloudflare build image. To
# try it locally: make fetch-test-artifacts-build HUGO=hugo160, then discard the
# `test_status` fields it adds to the pages.
HUGO ?= hugo
.PHONY: fetch-test-artifacts-build
fetch-test-artifacts-build: check-node-deps
	bash scripts/doc-test-status.sh
	$(HUGO) --gc --minify

# The site's CSS goes through PostCSS + Tailwind from node_modules. Without them
# Hugo fails deep in a template with a PostCSS error that does not say what to
# do. A fresh clone or git worktree has no node_modules, so check first.
.PHONY: check-node-deps
check-node-deps:
	@test -d node_modules/postcss-cli || { echo "node_modules is missing. Run 'npm install' in $(CURDIR) first."; exit 1; }

# `make serve` builds every version in content/docs/. VERSION=<linkVersion>
# (for example VERSION=main or VERSION=latest) builds only that version, for a
# faster preview. scripts/local-version-config.py derives the skip list from
# hugo.yaml's `params.versions` and writes hugo-local-version.yaml (gitignored).
VERSION_CONFIG = $(if $(VERSION),--config hugo.yaml$(COMMA)hugo-local-version.yaml)
COMMA := ,

# NO_SEARCH=1 builds without the search index (the search box does nothing),
# for a faster preview.
NO_SEARCH_ENV = $(if $(NO_SEARCH),HUGO_PARAMS_SEARCH_ENABLE=false )

# Local dev server.
.PHONY: serve
serve: check-node-deps
	@$(if $(VERSION),python3 scripts/local-version-config.py --version $(VERSION),:)
	$(NO_SEARCH_ENV)hugo160 server $(VERSION_CONFIG)

# Alias
.PHONY: server
server: serve

# Remove Hugo output and cache.
.PHONY: clean
clean:
	rm -rf public public-* resources


#----------------------------------------------------------------------------------
# Playwright HTML harness from github.com/solo-io/docs-theme-extras.
#
# The harness checks structural quality of the built HTML (no leaked
# shortcode syntax, no markdown bleed, image alt text, console errors,
# theme-toggle behavior, etc.). It runs against a pre-built ./public
# tree — these targets build the site first via Hugo, then point
# Playwright at the result through .docs-test.toml.
#
# The harness lives in the extras repo and is NOT vendored here. By
# default we look for a sibling checkout at ../docs-theme-extras (matching
# the local-dev replace directive in go.mod). Override on the command
# line: `make framework-test FRAMEWORK_EXTRAS_DIR=/abs/path`.
#----------------------------------------------------------------------------------

FRAMEWORK_EXTRAS_DIR ?= ../docs-theme-extras

# One-time install: npm packages and Playwright browser binaries
# (chromium, firefox, webkit) inside the docs-theme-extras checkout.
# ~120-180 MB of downloads, ~1-3 minutes.
# Serving the HTML report binds a port and BLOCKS until interrupted, so it must
# never run unattended: in CI it hangs the job, and in any scripted/non-tty run
# it hangs the caller. Gate it on an interactive terminal AND the absence of CI.
# The report is still written to playwright-report/ either way — view it with
# `make framework-test-report`.
SHOW_REPORT = if [ -t 1 ] && [ -z "$$CI" ]; then npx playwright show-report; fi

.PHONY: framework-test-install
framework-test-install:  ## Install Playwright + browsers in the extras checkout (one-time)
	@if [ ! -d "$(FRAMEWORK_EXTRAS_DIR)" ]; then \
		echo "docs-theme-extras checkout not found at $(FRAMEWORK_EXTRAS_DIR)." >&2; \
		echo "Clone it as a sibling, or set FRAMEWORK_EXTRAS_DIR=/path/to/docs-theme-extras." >&2; \
		exit 1; \
	fi
	cd $(FRAMEWORK_EXTRAS_DIR) && npm install
	cd $(FRAMEWORK_EXTRAS_DIR) && npx playwright install --with-deps chromium firefox webkit

# Build the site and run the full framework suite (static + browser +
# cross-browser). Opens the HTML report after the run.
.PHONY: framework-test
framework-test:  ## Build, then run the full Playwright harness (static + browser + cross-browser)
	@$(MAKE) _framework_test_preflight
	rm -rf public
	hugo160 --gc --minify > .build.log 2>&1
	cd $(FRAMEWORK_EXTRAS_DIR) && \
		(DOCS_TEST_CONFIG=$(abspath ./.docs-test.toml) npx playwright test; \
		result=$$?; $(SHOW_REPORT); exit $$result)

# Build the site and run only the static specs. Fastest iteration loop —
# no browser launch.
.PHONY: framework-test-static
framework-test-static:  ## Build, then run only the static (no-browser) specs — fastest loop
	@$(MAKE) _framework_test_preflight
	rm -rf public
	hugo160 --gc --minify > .build.log 2>&1
	cd $(FRAMEWORK_EXTRAS_DIR) && \
		(DOCS_TEST_CONFIG=$(abspath ./.docs-test.toml) npx playwright test --project=static; \
		result=$$?; $(SHOW_REPORT); exit $$result)

# Build the site and run only the content specs — author-side lints and
# rendered-HTML integrity against the built content tree (no browser).
.PHONY: framework-test-content
framework-test-content:  ## Build, then run only the content specs
	@$(MAKE) _framework_test_preflight
	rm -rf public
	hugo160 --gc --minify > .build.log 2>&1
	cd $(FRAMEWORK_EXTRAS_DIR) && \
		(DOCS_TEST_CONFIG=$(abspath ./.docs-test.toml) npx playwright test --project=content; \
		result=$$?; $(SHOW_REPORT); exit $$result)

# Build the site and run chromium browser specs (tabs, mermaid, theme
# toggle, copy-md, console errors, viewport, contrast).
.PHONY: framework-test-browser
framework-test-browser:  ## Build, then run the chromium browser specs
	@$(MAKE) _framework_test_preflight
	rm -rf public
	hugo160 --gc --minify > .build.log 2>&1
	cd $(FRAMEWORK_EXTRAS_DIR) && \
		(DOCS_TEST_CONFIG=$(abspath ./.docs-test.toml) npx playwright test --project=browser; \
		result=$$?; $(SHOW_REPORT); exit $$result)

# Build the site and run cross-browser desktop specs across chromium,
# firefox, and webkit.
.PHONY: framework-test-cross-browser
framework-test-cross-browser:  ## Build, then run cross-browser specs (chromium + firefox + webkit)
	@$(MAKE) _framework_test_preflight
	rm -rf public
	hugo160 --gc --minify > .build.log 2>&1
	cd $(FRAMEWORK_EXTRAS_DIR) && \
		(DOCS_TEST_CONFIG=$(abspath ./.docs-test.toml) npx playwright test \
			--project=cross-browser-chromium \
			--project=cross-browser-firefox \
			--project=cross-browser-webkit; \
		result=$$?; $(SHOW_REPORT); exit $$result)

# Open the most recent Playwright HTML report. Handy when an earlier
# framework-test target was interrupted before reaching the report step.
.PHONY: framework-test-report
framework-test-report:  ## Open the most recent Playwright HTML report
	@if [ ! -d "$(FRAMEWORK_EXTRAS_DIR)" ]; then \
		echo "docs-theme-extras checkout not found at $(FRAMEWORK_EXTRAS_DIR)." >&2; \
		exit 1; \
	fi
	cd $(FRAMEWORK_EXTRAS_DIR) && npx playwright show-report

# Shared preflight for the framework-test-* targets.
.PHONY: _framework_test_preflight
_framework_test_preflight:
	@if [ ! -d "$(FRAMEWORK_EXTRAS_DIR)" ]; then \
		echo "docs-theme-extras checkout not found at $(FRAMEWORK_EXTRAS_DIR)." >&2; \
		echo "Clone it as a sibling, or set FRAMEWORK_EXTRAS_DIR=/path/to/docs-theme-extras." >&2; \
		exit 1; \
	fi
	@if [ ! -d "$(FRAMEWORK_EXTRAS_DIR)/node_modules" ]; then \
		echo "Run 'make framework-test-install' first." >&2; exit 1; \
	fi

