---
title: Release notes
description: What's new, breaking changes, and bug fixes for each kgateway release.
weight: 100
---

Review the release notes for kgateway. For a detailed list of changes between tags, use the [GitHub Compare changes tool](https://github.com/kgateway-dev/kgateway/compare/).

## 2.6.0

### 🔥 Breaking changes {#v26-breaking-changes}

#### Policy errors on a backendRef fail closed {#v26-backendref-policy-errors}

A policy that is attached to a single backendRef through an `ExtensionRef` filter now fails closed. Before, if the policy had errors, did not exist, or could not attach to a backendRef, traffic was forwarded to the backend without the policy. Now, the backendRef's share of traffic receives an `HTTP 500` response. The HTTPRoute reports the `BackendRefReplaced` reason. If no other backend is left in the rule, the rule is replaced with a direct `HTTP 500` response and reports the `RouteRuleReplaced` reason.

The built-in `URLRewrite`, `RequestRedirect`, and `RequestMirror` filters on a backendRef now fail the same way. Before, the three filters were ignored on a backendRef. Before you upgrade, check your HTTPRoutes for the three filters or a DirectResponse on a backendRef.

For more information, see [BackendRef policy errors]({{< link-hextra path="/install/advanced/#backendref-policy-errors" >}}).

#### Gateway-wide client certificate validation is enforced {#v26-listenerpolicy-gateway-mtls}

A ListenerPolicy that sets `clientCertificateValidation` without `targetRefs.sectionName` now applies to all TLS-terminating listeners on the Gateway. Before, the policy reported `Accepted` but was not enforced. Review your policies before you upgrade, because clients without a valid certificate start to be rejected.

* The Gateway-wide policy replaces the FrontendTLS `default` and `perPort` validation on those listeners. A policy with `sectionName` replaces the Gateway-wide policy for its listener.
* A CA certificate reference without a namespace resolves in the namespace of the ListenerPolicy.
* A CA certificate reference to another namespace needs a ReferenceGrant from `ListenerPolicy`. Grants from `Gateway` or `ListenerSet` no longer apply. Update your ReferenceGrants before you upgrade.

For more information, see [ListenerPolicy certificate validation]({{< link-hextra path="/setup/listeners/mtls/#per-listener" >}}).
#### Stricter BackendConfigPolicy TLS verification {#v26-bcp-tls-verification}

Backend certificate verification for BackendConfigPolicy is stricter. Review your policies before you upgrade, because some existing policies stop working.

* `insecureSkipVerify` accepts only `true`. To verify the backend certificate, replace `insecureSkipVerify: false` with a trust source, such as `wellKnownCACertificates: System`. Removing `insecureSkipVerify` without adding another trust source is rejected because every `tls` block must set exactly one of `secretRef`, `files`, `wellKnownCACertificates`, or `insecureSkipVerify: true`. Existing policies with `insecureSkipVerify: false` now verify the backend certificate against the system CA certificates. If the backend certificate is not signed by a publicly trusted CA, the connection fails.
* `wellKnownCACertificates` accepts only `System`. Existing policies with another value report `Accepted=False`. The routes that use them are replaced.
* With `wellKnownCACertificates: System` and `sni` set, the backend certificate must be valid for the `sni` hostname. Before, only the certificate chain was checked. To check against other names, set `verifySubjectAltNames`.

For more information, see [Backend TLS]({{< link-hextra path="/security/backend-tls/" >}}).

#### API key secret selectors require every label {#v26-apikey-selector-labels}

`apiKeyAuth.secretSelector.matchLabels` now matches the way Kubernetes label selectors do. A secret must have every listed label with the listed value. Before, a label with an empty value, such as `keys.example.com/gold: ""`, also matched labeled secrets that did not have that label, so their API keys were accepted. Secrets without any labels were never matched. If you select API key secrets by an empty-valued label, add that label to every secret whose keys must stay valid before you upgrade.

For more information, see [Label selectors]({{< link-hextra path="/security/extauth/apikey/#label-selectors" >}}).

#### Envoy bootstrap values are no longer Go templates {#v26-envoy-bootstrap-values-are-no-longer-go-templates}

The gateway proxy no longer runs the Envoy bootstrap through a Go template step when it starts. GatewayParameters values that kgateway writes into the bootstrap, such as `spec.kube.envoyContainer.bootstrap.logFormat` and `spec.kube.stats.matcher`, now reach Envoy exactly as written. Text in the `{{ .PodName }}` form is no longer replaced with a value.

The proxy Helm chart now also quotes the `spec.kube.stats.matcher` patterns, `spec.kube.stats.routePrefixRewrite`, and `spec.kube.stats.statsRoutePrefixRewrite`. Before you upgrade, remove any quote characters that you added inside these values, because Envoy now receives them as part of the value. For example, change `safeRegex: "'[a-z].*'"` to `safeRegex: "[a-z].*"`.

For more information, see [Filter stats]({{< link-hextra path="/observability/gateway-metrics/#filter-stats" >}}).

#### Shared listener hostnames are isolated by the most specific match {#v26-shared-listener-hostnames-are-isolated-by-the-most-specific-match}

When HTTPS or TLS listeners share a port, each hostname now belongs to the listener with the most specific matching hostname. Traffic that a broader listener served before can now get one of the following results:

* An HTTPS listener returns `421 Misdirected Request` for the hostname of a more specific listener on the port. Clients that send no SNI reach the listener without a hostname, which now returns this response for the hostnames of the other listeners. So does a load balancer that connects with a fixed SNI and forwards other `Host` headers.
* Connections are closed for the hostname of an HTTPS listener whose certificate or client CA cannot be loaded. Before, a wildcard listener or a listener without a hostname served these connections with its own certificate and without client certificate validation.
* Connections are closed for the hostname of a TLS listener that has no working TLSRoute. Create the TLSRoute together with the listener.
* A TLSRoute on a broader listener that lists the hostname of a more specific listener reports the `kgateway.dev/Programmed` condition as `False` with reason `Conflicted`. The route keeps serving its other hostnames.

On a port that several HTTP listeners share, a virtual host now always uses the policies of the listener that owns its hostname. Before, a hostname with a one-character first label, such as `a.example.com`, could get the policies of a `*.example.com` listener that was declared first.

Before you upgrade, check that every HTTPS listener reports `Programmed=True`. Attach routes to the listener that owns each hostname. Then configure clients to send Server Name Indication (SNI) that matches the `Host` header.

For more information, see [HTTPS listeners]({{< link-hextra path="/setup/listeners/https/" >}}).

#### TrafficPolicy external auth body settings no longer accept `packAsBytes` {#v26-extauth-packasbytes-removed}

The `packAsBytes` field is removed from the TrafficPolicy `extAuth.withRequestBody` settings. Envoy never applied the TrafficPolicy setting to a route. To send the request body to the external authorization service as raw bytes, set `packAsBytes` in the GatewayExtension `extAuth.withRequestBody` settings instead. Before you upgrade, remove `packAsBytes` from your TrafficPolicies. Clients that use strict field validation, such as `kubectl` by default, reject a TrafficPolicy that still sets the field. Other clients drop the field with a warning.

### 🌟 New features {#v26-new-features}

#### Opt out of external auth body buffering per route {#v26-extauth-body-buffering-opt-out}

You can now set `extAuth.withRequestBody.disable` in a TrafficPolicy to turn off the request body buffering that an external auth GatewayExtension enables. External authorization still runs on the route. The external authorization service receives the request headers without the body. The GatewayExtension `maxRequestBytes` limit does not apply to the route. Use the setting for routes that carry large or streaming request bodies.

For more information, see [Opt out of external auth body buffering for one route]({{< link-hextra path="/traffic-management/buffering/#extauth-body-buffering-opt-out" >}}).

#### Warn when controller memory tuning lacks a container memory limit {#v26-controller-memory-limit-warning}

Helm install notes now warn when `controller.goMemLimitPercent` is nonzero but the controller container has no memory limit in the chart values. Set `controller.resources.limits.memory`, or provide a LimitRange default, so `GOMEMLIMIT` has a finite container memory limit to use. For more information, see [Tune the controller Go memory limit]({{< link-hextra path="/install/advanced/#controller-memory-limit" >}}).

#### Convert gRPC-Web requests to gRPC {#v26-grpc-web}

You can now set the `grpcWeb` field on a TrafficPolicy to convert gRPC-Web requests from browser clients to gRPC for backends that speak only gRPC. The gateway proxy converts the gRPC response back to gRPC-Web. Conversion is off by default. Set `grpcWeb: {}` to turn it on for a Gateway, a listener, or a route. To turn it off for routes that inherit the setting from a broader policy, set `grpcWeb: {disable: {}}`.

For more information, see [gRPC-Web conversion]({{< link-hextra path="/traffic-management/grpc-web/" >}}).

#### ListenerPolicy tracing span names can be customized {#v26-listenerpolicy-tracing-span-names-can-be-customized}

You can now customize the span names of downstream and upstream traces that the gateway listener emits by using the `operation` and `upstreamOperation` fields in a ListenerPolicy resource. For more information, see [Custom span names]({{< link-hextra path="/observability/tracing/#custom-span-names" >}}).

#### OTLP/HTTP export for access logs and traces {#v26-otlp-http-export-for-listenerpolicy-telemetry}

You can now export OpenTelemetry traces and access logs over OTLP/HTTP by setting the `httpService` field in your ListenerPolicy resource. Use `httpService.backendRef` to point to a Kubernetes Service or static {{< reuse "kgw-docs/snippets/backend.md" >}}, and optionally set `path`, `timeout`, or `requestHeadersToAdd`. Access logs also require `logName`. For more information, see [Tracing]({{< link-hextra path="/observability/tracing/#otlp-http-tracing" >}}) and [Access logging]({{< link-hextra path="/security/access-logging/#otlp-http-access-logs" >}}).

#### Cross-namespace Secrets for BackendConfigPolicy TLS {#v26-cross-namespace-secrets-for-backendconfigpolicy-tls}

You can now set `namespace` in the BackendConfigPolicy `tls.secretRef` field to use a Secret in a different namespace. Create a ReferenceGrant in the Secret namespace to allow BackendConfigPolicy resources from the policy namespace to reference the Secret. For more information, see [Backend TLS]({{< link-hextra path="/security/backend-tls/#create-backend-tls-policy" >}}).

#### BackendConfigPolicy can send SNI from backend or request hosts {#v26-backendconfigpolicy-can-send-sni-from-backend-or-request-hosts}

BackendConfigPolicy `tls` can now set `autoHostSni` to send each static backend host's hostname as the SNI, `autoSni` to send the request host or a named header as the SNI, and `autoSniSanValidation` to validate the backend certificate against the SNI that was sent. With `wellKnownCACertificates: System` and no `verifySubjectAltNames`, the gateway checks the backend certificate against the sent SNI whenever `sni`, `autoHostSni`, or `autoSni` supplies one. For more information, see [Backend TLS]({{< link-hextra path="/security/backend-tls/" >}}).

#### OAuth2 JWT remote JWKS fetch options {#v26-oauth2-jwt-remote-jwks-fetch-options}

You can now set `cacheDuration`, `timeout`, `asyncFetch`, and `retryPolicy` in the `spec.oauth2.jwt` section of a GatewayExtension to control how the gateway fetches and caches the remote JWKS for OAuth2 token validation. If you do not set the fields, the fetch behavior does not change. For more information, see [Tune the JWKS fetch]({{< link-hextra path="/security/oauth/two-backends/#tune-oauth2-jwt-fetching" >}}).



### ⚒️ Installation changes {#v26-installation-changes}

#### Go runtime sets GOMAXPROCS for the controller {#v26-controller-gomaxprocs}

The `GOMAXPROCS` setting controls how many CPUs the controller uses at the same time. Now, the controller's `GOMAXPROCS` value follows the CPU limit of the controller container, even when the limit changes while the pod runs. For example, if a Vertical Pod Autoscaler (VPA) raises the CPU limit, the controller starts to use the extra CPU without a restart.

Before, the Helm chart set `GOMAXPROCS` once when the pod started. If the CPU limit changed later, the controller kept the old value until the pod restarted.

To use a fixed value instead, set `GOMAXPROCS` in `controller.extraEnv`. A fixed value turns off the automatic updates.

```yaml
controller:
  extraEnv:
    GOMAXPROCS: "4"
```

For more information, see [Controller CPU limit and GOMAXPROCS]({{< link-hextra path="/install/advanced/#controller-gomaxprocs" >}}).


### 🗑️ Deprecated or removed features {#v26-removed-features}

#### Controller reconciliation metrics removed {#v26-controller-reconcile-metrics}

The control plane no longer reports how long each Gateway and GatewayClass reconciliation takes. These metrics added a separate set of series for every Gateway in the cluster, including Gateways that other controllers own.

* The `kgateway_controller_reconcile_duration_seconds` metric is removed.
* The `kgateway_controller_reconciliations_total` metric no longer has the `name` and `namespace` labels. It keeps the `controller` and `result` labels.

If your dashboards or alerts use the removed metric or filter `kgateway_controller_reconciliations_total` by `name` or `namespace`, update them before you upgrade. The [kgateway operations dashboard]({{< link-hextra path="/observability/otel-stack/" >}}) no longer has the Reconciliation Latency panel.

For more information, see [kgateway-dev/kgateway#14836](https://github.com/kgateway-dev/kgateway/pull/14836).

<!--

### 🔄 Feature changes {#v2.2-feature-changes}

### 🚧 Known issues {#v2.2-known-issues}
-->
