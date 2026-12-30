[API keys](https://en.wikipedia.org/wiki/Application_programming_interface_key) are secure, long-lived UUIDs that clients provide when they send a request to your service. You might use API keys in the following scenarios:
* You know the set of users that need access to your service. These users do not change often, or you have automation that easily generates or deletes the API key when the users do change. 
* You want direct control over how the credentials are generated and expire.

> [!WARNING]
> When you use API keys, your services are only as secure as the API keys. Storing and rotating the API key securely is up to the user.

## API key auth in kgateway

The kgateway proxy comes with built-in API key auth support via the {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} resource. To secure your services with API keys, first provide your kgateway proxy with your API keys in the form of Kubernetes secrets. Then in the {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} resource, you refer to the secrets in one of two ways.

* Specify a **label selector** that matches the label of one or more API key secrets. Labels are the more flexible, scalable approach.
* Refer to the **name and namespace** of each secret.

The proxy matches a request to a route that is secured by the API key auth policy. The request must have a valid API key in the `api-key` header to be accepted. You can configure the name of the expected header. If the header is missing, or the API key is invalid, the proxy denies the request and returns a `401` response. 

The following diagram illustrates the flow: 

```mermaid
sequenceDiagram
    participant C as Client / Agent
    participant AGW as Kgateway Proxy
    participant K8s as K8s Secrets<br/>(API Keys)
    participant Backend as Backend

    C->>AGW: POST /api<br/>(no api-key header)

    AGW->>AGW: API key auth check:<br/>No API key found

    AGW-->>C: 401 Unauthorized<br/>"Client authentication failed"

    Note over C,Backend: Retry with API key

    C->>AGW: POST /api<br/>api-key: Bearer N2YwMDIx...

    AGW->>K8s: Lookup referenced secret<br/>(by name or label selector)
    K8s-->>AGW: Secret found

    AGW->>AGW: Compare API key from<br/>request header vs secret

    alt Key valid
        AGW->>Backend: Forward request
        Backend-->>AGW: Response
        AGW-->>C: 200 OK + Response
    else Key invalid or missing
        AGW-->>C: 401 Unauthorized
    end
```

## Before you begin

{{< reuse "kgw-docs/snippets/prereq.md" >}}

## Set up API key auth

Store your API keys in a Kubernetes secret so that you can reference it in an {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} resource. 

1. From your API management tool, generate an API key. The examples in this guide use `N2YwMDIxZTEtNGUzNS1jNzgzLTRkYjAtYjE2YzRkZGVmNjcy`.

2. Create a Kubernetes secret to store your API key. Each entry in the secret's data is one API key, where the entry name identifies the client and the value is the key itself. To store keys for several clients, add one entry per client.

   ```yaml 
   kubectl apply -f - <<EOF
   apiVersion: v1
   kind: Secret
   metadata:
     name: apikey
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
     labels:
       app: httpbin
   type: Opaque
   stringData:
     api-key: N2YwMDIxZTEtNGUzNS1jNzgzLTRkYjAtYjE2YzRkZGVmNjcy
   EOF
   ```

3. Verify that the secret is created. Note that the `data.api-key` value is base64 encoded. 
   
   ```sh
   kubectl get secret apikey -n {{< reuse "kgw-docs/snippets/namespace.md" >}} -o yaml
   ```

4. Create an {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} resource that configures API key authentication for all routes that the Gateway serves and reference the `apikey` secret that you created earlier. The policy requires requests to include a valid API key in the `api-key` header. For other common configuration examples, see [Other configuration examples](#other-configuration-examples).  
   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
   kind: {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}
   metadata:
     name: apikey-auth
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     targetRefs:
       - group: gateway.networking.k8s.io
         kind: Gateway
         name: http
     apiKeyAuth:
       secretRef:
         name: apikey
   EOF
   ```

5. Send a request to the httpbin app without an API key. Verify that the request fails with a 401 HTTP response code. 
   
   {{< tabs >}}
   {{% tab name="Cloud Provider LoadBalancer" %}}
   ```sh
   curl -vi "${INGRESS_GW_ADDRESS}:8080/headers" -H "host: www.example.com"                                  
   ```
   {{% /tab %}}
   {{% tab name="Port-forward for local testing" %}}
   ```sh
   curl -vi "localhost:8080/headers" -H "host: www.example.com" 
   ```
   {{% /tab %}}
   {{< /tabs >}}

   Example output: 
   ```
   ...
   < HTTP/1.1 401 Unauthorized
   HTTP/1.1 401 Unauthorized

   Client authentication failed   
   ...
   ```

6. Repeat the request. This time, you provide a valid API key in the `api-key` header. Verify that the request now succeeds. 
   {{< tabs >}}
   {{% tab name="Cloud Provider LoadBalancer" %}}
   ```sh
   curl -vi "${INGRESS_GW_ADDRESS}:8080/headers" \
   -H "host: www.example.com" \
   -H "api-key: Bearer N2YwMDIxZTEtNGUzNS1jNzgzLTRkYjAtYjE2YzRkZGVmNjcy"                                 
   ```
   {{% /tab %}}
   {{% tab name="Port-forward for local testing" %}}
   ```sh
   curl -vi "localhost:8080/headers" \
   -H "host: www.example.com" \
   -H "api-key: Bearer N2YwMDIxZTEtNGUzNS1jNzgzLTRkYjAtYjE2YzRkZGVmNjcy"  
   ```
   {{% /tab %}}
   {{< /tabs >}}

   Example output: 
   ```console
   ...
   HTTP/1.1 200 OK
   < access-control-allow-credentials: true
   access-control-allow-credentials: true
   < access-control-allow-origin: *
   access-control-allow-origin: *
   < content-type: application/json; encoding=utf-8
   content-type: application/json; encoding=utf-8
   < content-length: 441
   content-length: 441
   < x-envoy-upstream-service-time: 13
   x-envoy-upstream-service-time: 13
   < server: envoy
   server: envoy
   
   {
    "headers": {
      "Accept": [
        "*/*"
      ],
      "Host": [
        "www.example.com"
      ],
      "User-Agent": [
        "curl/8.7.1"
      ],
      "X-Envoy-Expected-Rq-Timeout-Ms": [
        "15000"
      ],
      "X-Envoy-External-Address": [
        "127.0.0.1"
      ],
      "X-Forwarded-For": [
        "10.244.0.18"
      ],
      "X-Forwarded-Proto": [
        "http"
      ],
      "X-Request-Id": [
        "f64f1efa-1288-47d8-921f-4cb8f8deb96c"
      ]
    }
   }
   ...
   ```

## Cleanup 

{{< reuse "kgw-docs/snippets/cleanup.md" >}}

```sh
kubectl delete {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} apikey-auth -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
kubectl delete secret apikey -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
```

## Other configuration examples

Review other common configuration examples.

### Label selectors

Refer to your API key secrets by using label selectors. 

```yaml
kubectl apply -f- <<EOF
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}
metadata:
  name: apikey-auth
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  targetRefs:
    - group: gateway.networking.k8s.io
      kind: Gateway
      name: http
  apiKeyAuth:
    secretSelector:
      matchLabels:
        app: httpbin
EOF
```

{{< version exclude-if="2.1.x,2.2.x,2.3.x" >}}A secret matches `secretSelector.matchLabels` only if it has every listed label with the listed value. This rule also applies to empty values. For example, `keys.example.com/gold: ""` matches secrets that have the `keys.example.com/gold` label with an empty value, but not secrets that do not have the label.{{< /version >}}{{< version include-if="2.4.x" >}} This rule applies in version 2.4.9 and later. In earlier 2.4 versions, a label with an empty value in the selector also matches labeled secrets that do not have the label.{{< /version >}}{{< version include-if="2.5.x" >}} This rule applies in version 2.5.3 and later. In earlier 2.5 versions, a label with an empty value in the selector also matches labeled secrets that do not have the label.{{< /version >}}

A selector can match several secrets, and each secret can hold several API keys, so make sure that each key value is unique across all of them.{{< version exclude-if="2.1.x,2.2.x" >}} If the same key value is stored under two different entry names, {{< reuse "kgw-docs/snippets/kgateway.md" >}} cannot tell which client the key identifies. The {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} reports `Accepted=False` with a `duplicate API key value` message that names both entries and their secrets but not the key value, and the routes that the policy applies to return a 500 HTTP response until you remove the duplicate. If the same key value is stored under the same entry name in more than one secret, for example because you copied a secret to another namespace, the extra copies are ignored and no error is reported.{{< /version >}}

{{% version include-if="2.1.x,2.2.x,2.3.x,2.4.x" %}}
> [!WARNING]
> Versions that do not check for duplicate key values (2.2 and earlier, and the 2.3 and 2.4 patch versions earlier than 2.3.9 and 2.4.5) send the duplicate to the gateway proxy, which rejects it. The proxy then stops applying configuration updates for the entire listener, while the policy and routes still report `Accepted`. Upgrade to a version that includes the check, or make sure that no two secrets contain the same key value.
{{% /version %}}

### Secrets in another namespace

The secrets that you refer to in `secretRef`, or match with `secretSelector`, do not need to be in the same namespace as the {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}. A cross-namespace reference requires a [ReferenceGrant](https://gateway-api.sigs.k8s.io/reference/api-types/referencegrant/) in the namespace that holds the secret. In the ReferenceGrant, the `from` section must use the `{{< reuse "kgw-docs/snippets/referencegrant-from-group.md" >}}` group and the `{{< reuse "kgw-docs/snippets/referencegrant-from-kind.md" >}}` kind.{{< version exclude-if="2.2.x" >}} For an example, see [ReferenceGrant example]({{< link-hextra path="/install/advanced/#referencegrant-example" >}}).{{< /version >}}

The API server accepts a ReferenceGrant with a different group or kind, but that grant never matches the policy, so the reference is denied. If a `secretRef` reference is denied, the policy reports `Accepted=False` with the reason `Invalid` and a message such as `API key secret <name>: cannot reference secret <namespace>/<name> : missing reference grant`.

Note the following behavior when you use `secretSelector`:

* The selector matches labels in every namespace, not only the namespace of the {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}.
* A matching secret in another namespace is skipped when no ReferenceGrant allows the reference.
* {{< version include-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}Skipped secrets are reported only when no secret is left. {{< /version >}}If at least one secret is allowed, such as a secret in the same namespace as the policy, the policy is applied with the remaining secrets and no error is reported. As a result, a missing ReferenceGrant can silently reduce the set of API keys that are accepted.
* {{< version include-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}The `failed to get secrets by selector: missing reference grant` error means that every matching secret was skipped.{{< /version >}}{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}If every matching secret is skipped, the policy reports `Accepted=False` with the reason `Invalid` and the message `no secrets found matching selector <labels> in namespace <namespace>`. This is the same message as when no secret matches, so it does not show that a matching secret exists in a namespace that did not grant access.{{< /version >}}

### Custom header name

By default, kgateway reads the API key from the `api-key` header. Use `keySources` to specify a different header name.

```yaml
kubectl apply -f- <<EOF
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}
metadata:
  name: apikey-auth
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  targetRefs:
    - group: gateway.networking.k8s.io
      kind: Gateway
      name: http
  apiKeyAuth:
    secretRef:
      name: apikey
    keySources:
      - header: X-API-KEY
EOF
```

### Multiple key sources

Configure multiple key sources. The gateway proxy checks them in order. If you define different types of key sources, the precedence is determined as follows: 
* Header key sources take precedence over query parameter
* Query parameter key sources take precedence over cookie key sources

```yaml
kubectl apply -f- <<EOF
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}
metadata:
  name: apikey-auth
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  targetRefs:
    - group: gateway.networking.k8s.io
      kind: Gateway
      name: http
  apiKeyAuth:
    secretRef:
      name: apikey
    keySources:
      - header: X-API-KEY
      - query: api_key
      - cookie: auth_token
EOF
```

### Forward client ID header

Use `clientIdHeader` to forward the authenticated client identifier to the upstream service in a request header. This setup is useful for passing caller identity to backend services.

```yaml
kubectl apply -f- <<EOF
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}
metadata:
  name: apikey-auth
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  targetRefs:
    - group: gateway.networking.k8s.io
      kind: Gateway
      name: http
  apiKeyAuth:
    secretRef:
      name: apikey
    clientIdHeader: x-client-id
EOF
```

### Forward credential to upstream

By default, the API key is stripped from the request before it is forwarded to the upstream. Set `forwardCredential: true` to preserve the API key in the upstream request.

```yaml
kubectl apply -f- <<EOF
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}
metadata:
  name: apikey-auth
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  targetRefs:
    - group: gateway.networking.k8s.io
      kind: Gateway
      name: http
  apiKeyAuth:
    secretRef:
      name: apikey
    forwardCredential: true
EOF
```

### Disable API key auth

Use `disable` to override an API key auth policy that is applied at a higher level in the hierarchy, such as a gateway-level policy, for a specific route.

```yaml
kubectl apply -f- <<EOF
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}
metadata:
  name: apikey-auth-disable
  namespace: httpbin
spec:
  targetRefs:
    - group: gateway.networking.k8s.io
      kind: HTTPRoute
      name: httpbin
  apiKeyAuth:
    disable: {}
EOF
```
