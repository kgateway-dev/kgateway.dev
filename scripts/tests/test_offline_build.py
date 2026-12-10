'''Guards the offline build (`make build-offline`, `hugo-offline.yaml`).

The offline build is a docs-only copy of the site for readers on an air-gapped
network. Nothing in the public build reads `hugo-offline.yaml`, so a change
that breaks it (a renamed content folder, a font file left out of a commit, a
menu entry added back) shows up only when somebody builds the offline copy.
These tests catch those at source.

`local-version-config.py --only-listed` is what makes a one-version offline
build list only its own version in the version dropdown. Without the flag the
script must behave as it always has for `make serve VERSION=…`.
'''

import sys
from pathlib import Path

import pytest
import yaml

from conftest import load_script_module

REPO_ROOT = Path(__file__).resolve().parents[2]
OFFLINE = yaml.safe_load((REPO_ROOT / "hugo-offline.yaml").read_text(encoding="utf-8"))
SITE = yaml.safe_load((REPO_ROOT / "hugo.yaml").read_text(encoding="utf-8"))


# --- local-version-config.py -------------------------------------------------

@pytest.fixture
def version_config(tmp_path, monkeypatch):
    """The script, pointed at a throwaway hugo.yaml and content tree."""
    mod = load_script_module("local-version-config.py", "local_version_config")
    config = tmp_path / "hugo.yaml"
    config.write_text(
        yaml.safe_dump({"params": {"versions": [
            {"version": "2.6.x", "sections": ["envoy"], "dropdown": "main", "linkVersion": "main"},
            {"version": "2.5.x", "sections": ["envoy"], "dropdown": "2.5 (latest)", "linkVersion": "latest"},
            {"version": "2.4.x", "sections": ["envoy"], "dropdown": "2.4", "linkVersion": "2.4.x"},
        ]}}),
        encoding="utf-8",
    )
    docs = tmp_path / "content" / "docs" / "envoy"
    for name in ("main", "latest", "2.4.x"):
        (docs / name).mkdir(parents=True)
    out = tmp_path / "hugo-local-version.yaml"
    monkeypatch.setattr(mod, "CONFIG", config)
    monkeypatch.setattr(mod, "DOCS", tmp_path / "content" / "docs")
    monkeypatch.setattr(mod, "OUT", out)

    def run(*args):
        monkeypatch.setattr(sys, "argv", ["local-version-config.py", *args])
        assert mod.main() == 0
        return yaml.safe_load(out.read_text(encoding="utf-8"))

    return run


def test_only_listed_keeps_just_the_built_version(version_config):
    overlay = version_config("--version", "latest", "--only-listed")
    assert [v["linkVersion"] for v in overlay["params"]["versions"]] == ["latest"]
    # The kept entry is copied whole, so the dropdown label and sections survive.
    assert overlay["params"]["versions"][0] == {
        "version": "2.5.x", "sections": ["envoy"], "dropdown": "2.5 (latest)", "linkVersion": "latest",
    }


def test_only_listed_still_skips_the_other_version_trees(version_config):
    overlay = version_config("--version", "latest", "--only-listed")
    ignored = " ".join(overlay["ignoreFiles"])
    assert "envoy/main/" in ignored and r"envoy/2\.4\.x/" in ignored
    assert "envoy/latest/" not in ignored


def test_without_only_listed_the_version_list_is_untouched(version_config):
    # `make serve VERSION=…` passes no flag and must keep every version listed.
    overlay = version_config("--version", "latest")
    assert "params" not in overlay


def test_an_unknown_version_is_refused(version_config):
    with pytest.raises(SystemExit):
        version_config("--version", "9.9.x", "--only-listed")


# --- hugo-offline.yaml --------------------------------------------------------

def test_offline_is_switched_on_and_analytics_and_feedback_off():
    assert OFFLINE["params"]["offline"] is True
    assert OFFLINE["services"]["googleAnalytics"]["ID"] == ""
    assert OFFLINE["params"]["feedback"]["enable"] is False


def test_every_left_out_section_still_exists():
    """A renamed content folder would quietly put its pages back in the build."""
    pattern = OFFLINE["cascade"][0]["target"]["path"]
    roots = {p.split("/")[1] for p in pattern.strip("{}").split(",")}
    for root in sorted(roots):
        assert (REPO_ROOT / "content" / root).exists() or (REPO_ROOT / "content" / f"{root}.md").exists(), (
            f"hugo-offline.yaml leaves out /{root}, but content/{root} no longer exists. "
            "Update the cascade path to the folder's new name."
        )
    assert OFFLINE["cascade"][0]["build"] == {"render": "never", "list": "never"}


def test_the_menu_has_nothing_that_leaves_the_site():
    names = [m["name"] for m in OFFLINE["menu"]["main"]]
    assert names == ["Search"], (
        "the offline navbar should only have search; every other hugo.yaml menu "
        "entry is a page the offline build leaves out or a link to another site"
    )
    for entry in OFFLINE["menu"]["main"]:
        assert not str(entry.get("url", "")).startswith("http")


def test_home_redirect_targets_a_page_every_version_build_has():
    # A one-version build keeps the section landing page whichever version it
    # holds, so the redirect must not name a version.
    target = OFFLINE["params"]["homeRedirect"]
    assert target.strip("/") == "docs/envoy"
    assert (REPO_ROOT / "content" / "docs" / "envoy").is_dir()


def test_every_offline_font_file_is_committed():
    for face in OFFLINE["params"]["offlineFonts"]:
        for f in face["files"]:
            assert (REPO_ROOT / "assets" / f["path"]).is_file(), f"assets/{f['path']} is missing"
    assert (REPO_ROOT / "assets" / "fonts" / "offline" / "LICENSE-figtree.txt").is_file()


def test_offline_does_not_override_the_public_version_list():
    # The version list is cut down per build by local-version-config.py, never
    # in hugo-offline.yaml, so a full offline build keeps every version.
    assert "versions" not in OFFLINE["params"]
    assert len(SITE["params"]["versions"]) > 1


# --- offline/Dockerfile -------------------------------------------------------

def test_nginx_sends_relative_redirects():
    """Without this, /blog -> /blog/ redirects name nginx's own port (8080)
    and break behind `docker run -p 18080:8080` or any proxy."""
    dockerfile = (REPO_ROOT / "offline" / "Dockerfile").read_text(encoding="utf-8")
    assert "absolute_redirect off;" in dockerfile
    assert "error_page   404 /404.html;" in dockerfile


def test_dockerfile_has_no_syntax_directive():
    """A `# syntax=` line makes BuildKit pull docker/dockerfile from Docker
    Hub, which fails on the air-gapped networks this image is for."""
    dockerfile = (REPO_ROOT / "offline" / "Dockerfile").read_text(encoding="utf-8")
    assert not any(
        line.lower().replace(" ", "").startswith("#syntax=")
        for line in dockerfile.splitlines()
    )


def test_dockerignore_keeps_non_site_files_out_of_web_root():
    ignored = {
        line.strip()
        for line in (REPO_ROOT / "offline" / ".dockerignore").read_text(encoding="utf-8").splitlines()
        if line.strip() and not line.startswith("#")
    }
    assert {"Dockerfile", ".dockerignore", "_worker.js", "_redirects"} <= ignored


def test_makefile_ships_dockerignore_with_the_build_context():
    makefile = (REPO_ROOT / "Makefile").read_text(encoding="utf-8")
    assert "cp offline/Dockerfile offline/.dockerignore $(OFFLINE_DIR)/" in makefile
    assert "cp offline/.dockerignore $(OFFLINE_DIR)/" in makefile.split("offline-image: build-offline", 1)[1]
