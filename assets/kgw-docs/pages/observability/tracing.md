Configure distributed tracing for your gateway to gain visibility into request flows across services.

## About tracing

When tracing is enabled, the gateway proxy generates spans for incoming requests and exports them to a configured OpenTelemetry (OTel) collector. You can use these traces to understand request latency, identify bottlenecks, and debug issues across services.

Tracing is configured at two levels:

* **Listener level** (required): Configure the OTel provider, sampling rates, and span attributes using a `ListenerPolicy` that targets your Gateway.
* **Route level** (optional): Override sampling rates, add route-specific span attributes, or disable tracing for individual routes by using the {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} resource that targets an HTTPRoute or GRPCRoute.

### Auto-populated resource attributes

When tracing is enabled, the following [OTel semantic convention](https://opentelemetry.io/docs/specs/semconv/resource/) resource attributes are automatically added to all spans so that you can identify the origin of each trace without additional configuration.

| Attribute | Value |
|---|---|
| `service.name` | `<gateway-name>.<gateway-namespace>` |
| `service.namespace` | Gateway namespace |
| `service.instance.id` | Gateway UID |
| `service.version` | kgateway version |
| `k8s.namespace.name` | Proxy pod namespace |
| `k8s.container.name` | Envoy container name |
| `k8s.pod.name` | Proxy pod name |
| `k8s.pod.uid` | Proxy pod UID |
| `k8s.node.name` | Node name |
| `k8s.deployment.name` | Proxy deployment name |

User-configured resource attributes always take precedence over these defaults.

### Limitations

* A listener-level `ListenerPolicy` with an OTel provider must be configured for any tracing to occur. Route-level `{{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}` tracing settings have no effect without it.
* Route-level tracing via `{{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}` supports `HTTPRoute` and `GRPCRoute` targets only.
* When multiple `TrafficPolicies` with tracing are attached to the same route, the default merge strategy applies.

## Before you begin

{{< reuse "kgw-docs/snippets/prereq.md" >}}

## Deploy an OTel collector {#otel-collector}

Deploy a minimal OpenTelemetry collector to receive and log trace data. Deploying it in the same namespace as the `ListenerPolicy` (`{{< reuse "kgw-docs/snippets/namespace.md" >}}`) avoids the need for a `ReferenceGrant`. For a production-grade setup with Grafana Tempo and persistent storage, see the [OpenTelemetry stack guide]({{< link-hextra path="/observability/otel-stack/" >}}).

{{< reuse "kgw-docs/snippets/otel-collector.md" >}}

## Enable tracing {#enable-tracing}

1. Create a `ListenerPolicy` resource to configure tracing at the listener level. The following example enables tracing on the `http` gateway and exports spans to the OTel collector over gRPC.
   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.kgateway.dev/v1alpha1
   kind: ListenerPolicy
   metadata:
     name: tracing
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     targetRefs:
     - group: gateway.networking.k8s.io
       kind: Gateway
       name: http
     default:
       httpSettings:
         tracing:
           clientSampling: 100
           randomSampling: 100
           overallSampling: 100
           provider:
             openTelemetry:
               grpcService:
                 backendRef:
                   name: otel-collector
                   namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
                   port: 4317
   EOF
   ```

   | Field | Description |
   |---|---|
   | `clientSampling` | Percentage of requests that are force-traced when the `x-client-trace-id` header is present. Range: 0–100. |
   | `randomSampling` | Percentage of requests that are randomly selected for tracing. Range: 0–100. |
   | `overallSampling` | Upper limit on the total percentage of requests traced after all other sampling checks. Range: 0–100. |
   | `provider.openTelemetry.grpcService.backendRef` | The Kubernetes Service that receives spans over gRPC (OTLP). |

2. Send a few requests to the httpbin app to generate trace data.
   {{< tabs >}}
   {{% tab name="Cloud Provider LoadBalancer" %}}
   ```sh
   curl -si http://$INGRESS_GW_ADDRESS:8080/get \
   -H "host: www.example.com:8080"
   ```
   {{% /tab %}}
   {{% tab name="Port-forward for local testing" %}}
   ```sh
   curl -si localhost:8080/get \
   -H "host: www.example.com"
   ```
   {{% /tab %}}
   {{< /tabs >}}

3. Check the OTel collector logs to verify that spans are being received.
   ```sh
   kubectl logs otel-collector -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
   ```

   Example output:
   ```
   ScopeSpans #0
   InstrumentationScope envoy
   Span #0
       Trace ID  : ...
       Name      : ingress
       Kind      : Server
   ResourceAttributes:
        -> service.name: Str(http.kgateway-system)
        -> service.namespace: Str(kgateway-system)
        -> k8s.pod.name: Str(http-...)
        -> k8s.namespace.name: Str(kgateway-system)
   ```

## Cleanup

{{< reuse "kgw-docs/snippets/cleanup.md" >}}

```sh
kubectl delete listenerpolicy tracing -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
kubectl delete pod otel-collector -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
kubectl delete service otel-collector -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
kubectl delete configmap otel-collector-conf -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
```

## Other configurations

Review other common tracing configurations. These examples assume that the listener-level `ListenerPolicy` from [Enable tracing](#enable-tracing) and the OTel collector from [Deploy an OTel collector](#otel-collector) are already in place.

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" >}}
### Custom span names {#custom-span-names}

You can set the following fields in your ListenerPolicy to customize the name of the span that the listener emits:
* `tracing.operation`: Customizes the name of the downstream span, which is the request that the gateway proxy receives from the client. 
* `tracing.upstreamOperation`: Customizes the name of the upstream span, which is the call that the gateway makes to a backend, such as httpbin. Note that this setting requires the `spawnUpstreamSpan` field to be set to `true`. 

Both fields accept Envoy format strings. For supported command operators, see the [Envoy command operators documentation](https://www.envoyproxy.io/docs/envoy/latest/configuration/observability/access_log/usage#command-operators).

```yaml
kubectl apply -f- <<EOF
apiVersion: gateway.kgateway.dev/v1alpha1
kind: ListenerPolicy
metadata:
  name: tracing
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  targetRefs:
  - group: gateway.networking.k8s.io
    kind: Gateway
    name: http
  default:
    httpSettings:
      tracing:
        clientSampling: 100
        randomSampling: 100
        overallSampling: 100
        provider:
          openTelemetry:
            grpcService:
              backendRef:
                name: otel-collector
                namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
                port: 4317
        spawnUpstreamSpan: true
        operation: "%REQ(:METHOD)% %REQ(:AUTHORITY)%"
        upstreamOperation: "upstream %REQ(:AUTHORITY)%"
EOF
```

| Field | Description |
|---|---|
| `default.httpSettings.tracing.operation` | The name of the downstream span. The value must contain 1-2048 characters. Envoy replaces unknown command operators with an empty string. This value takes precedence over the route decorator and the `x-envoy-decorator-operation` request header. |
| `default.httpSettings.tracing.spawnUpstreamSpan` | Set to `true` to emit upstream spans and to use `upstreamOperation`. |
| `default.httpSettings.tracing.upstreamOperation` | The name of the upstream span. The value must contain 1-2048 characters. The API server rejects a ListenerPolicy that sets this field unless `spawnUpstreamSpan` is `true`. |

{{< /version >}}

{{% version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" %}}
### Export traces over OTLP/HTTP {#otlp-http-tracing}

To export spans to a collector over OTLP/HTTP, replace the `grpcService` field with `httpService` in the tracing provider of your ListenerPolicy. The port in `httpService.backendRef` must be a port that the collector Service exposes. If the Service does not expose that port, the gateway rejects the policy and reports an error such as `port 4318 not defined`. The collector from [Deploy an OTel collector](#otel-collector) exposes port 4318 for OTLP/HTTP, so the following example works without changes to the collector.

1. Update the `tracing` ListenerPolicy to use the `httpService` field. The backend reference can point to a Kubernetes Service or to a static {{< reuse "kgw-docs/snippets/backend.md" >}} with a resolvable hostname.
   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.kgateway.dev/v1alpha1
   kind: ListenerPolicy
   metadata:
     name: tracing
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     targetRefs:
     - group: gateway.networking.k8s.io
       kind: Gateway
       name: http
     default:
       httpSettings:
         tracing:
           clientSampling: 100
           randomSampling: 100
           overallSampling: 100
           provider:
             openTelemetry:
               httpService:
                 backendRef:
                   name: otel-collector
                   namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
                   port: 4318
                 path: /v1/traces
                 timeout: 5s
                 requestHeadersToAdd:
                 - key: x-environment
                   value: docs
   EOF
   ```

   | Field | Description |
   |---|---|
   | `provider.openTelemetry.httpService.backendRef` | The Kubernetes Service or static {{< reuse "kgw-docs/snippets/backend.md" >}} that receives traces over OTLP/HTTP. |
   | `provider.openTelemetry.httpService.path` | Optional path for OTLP/HTTP trace requests. If you omit this field, the gateway uses `/v1/traces`. |
   | `provider.openTelemetry.httpService.timeout` | Optional timeout for each OTLP/HTTP request, such as `5s`. If you omit this field, the timeout is `2s`. |
   | `provider.openTelemetry.httpService.requestHeadersToAdd` | Optional list of headers to add to each OTLP/HTTP request. Each entry has a `key` and a `value`. |


{{% /version %}}

### Custom span attributes {#custom-attributes}

Add custom attributes to all spans that are generated by the gateway listener. Attributes can be set from a literal value or from a request header.

```yaml
kubectl apply -f- <<EOF
apiVersion: gateway.kgateway.dev/v1alpha1
kind: ListenerPolicy
metadata:
  name: tracing
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  targetRefs:
  - group: gateway.networking.k8s.io
    kind: Gateway
    name: http
  default:
    httpSettings:
      tracing:
        clientSampling: 100
        randomSampling: 100
        overallSampling: 100
        provider:
          openTelemetry:
            grpcService:
              backendRef:
                name: otel-collector
                namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
                port: 4317
        attributes:
        - name: environment
          literal:
            value: production
        - name: request-id
          requestHeader:
            name: x-request-id
EOF
```

| Field | Description |
|---|---|
| `default.httpSettings.tracing.attributes[].name` | The name of the span attribute. |
| `default.httpSettings.tracing.attributes[].literal.value` | A static string value for the attribute. |
| `default.httpSettings.tracing.attributes[].requestHeader.name` | The name of the request header that you want to use for the attribute. |

### Per-route sampling and attributes {#per-route-tracing}

Use the {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} resource to override sampling rates or add route-specific span attributes for individual HTTPRoutes or GRPCRoutes. Route-level attributes are merged with listener-level attributes; route-level values take priority on name collision.

```yaml
kubectl apply -f- <<EOF
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}
metadata:
  name: tracing-route
  namespace: httpbin
spec:
  targetRefs:
  - group: gateway.networking.k8s.io
    kind: HTTPRoute
    name: httpbin
  tracing:
    randomSampling: 50
    overallSampling: 50
    attributes:
    - name: route-tag
      literal:
        value: httpbin-route
    - name: x-custom-header
      requestHeader:
        name: x-custom-header
EOF
```

| Field | Description |
|---|---|
| `tracing.clientSampling` | Override the percentage of force-traced requests (via `x-client-trace-id` header) for this route. Range: 0–100. |
| `tracing.randomSampling` | Override the percentage of randomly sampled requests for this route. Range: 0–100. |
| `tracing.overallSampling` | Override the total sampling upper limit for this route. Range: 0–100. |
| `tracing.attributes` | Route-specific span attributes, merged with listener-level attributes. Maximum 16 entries. |

### Disable tracing per route {#disable-tracing}

When listener-level tracing is configured, use `disable: {}` on a route-level {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} to exempt specific routes from tracing. The `disable` field is mutually exclusive with all other `tracing` fields. If you already applied a route-level tracing policy to the same route, such as `tracing-route` from the previous section, delete that policy first. Otherwise, the older policy takes precedence and tracing stays on for the route.

```sh
kubectl delete {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} tracing-route -n httpbin --ignore-not-found
```

```yaml
kubectl apply -f- <<EOF
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}
metadata:
  name: tracing-disable
  namespace: httpbin
spec:
  targetRefs:
  - group: gateway.networking.k8s.io
    kind: HTTPRoute
    name: httpbin
  tracing:
    disable: {}
EOF
```


