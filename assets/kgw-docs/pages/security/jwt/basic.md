Use JWT authentication to verify that incoming requests carry a token issued by a trusted provider before allowing them to reach your upstream services. This configuration lets you protect your APIs from unauthenticated access without adding authentication logic to each service. Enforce JWT authentication by creating a GatewayExtension with a JWT provider and referencing it from a {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}.

## Before you begin

{{< reuse "kgw-docs/snippets/prereq.md" >}}

## Set up JWT authentication

1. Create a GatewayExtension resource with a `jwt` configuration. The GatewayExtension holds one or more JWT provider definitions, including the issuer and JWKS source that you want to use to validate incoming tokens. By keeping the provider configuration in a separate resource, the same GatewayExtension can be referenced from more than one {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}.

   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.kgateway.dev/v1alpha1
   kind: GatewayExtension
   metadata:
     name: selfminted-jwt
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     jwt:
       providers:
         - name: selfminted
           issuer: kgateway.dev
           jwks:
             local:
               inline: '{"keys":[{"kty":"RSA","kid":"kgateway-public-key-001","use":"sig","alg":"RS256","n":"rmNzxClHNlcAjnEsHFgQz9iYmZetZOiNAjAnm1ZW3nf8w6uGx5KMqlMQmmf-_RYdcFpYaRkjMPr5iEOHARH6w_W_gbJufZn0P4zIXhjQVV6bFwmPC4WKFeq4TpU6-uxkIzBbLIZ2tCTE6uFUUb_wPlwc7_Mevjzkckait4-qRc-JX32NVvh1vzgeFAtjRO9qUYOVpQPkQ8hnbhBv3tZPwyz04MPsFrHSXIddYW-gRxrS7esbSAbKpwBobZXCKPyjJ9GZb2O5OZDUIS0Zvwt276IzEPz3ObZLsFQsTgfUrXaGmJVlXapZWM4gyVVPCYYt1gxiN5Lsb6s1-kP_egDyiw","e":"AQAB"}]}'
   EOF
   ```

   | Field | Description |
   | ----- | ----- |
   | `spec.jwt.providers` | A list of JWT providers. If multiple providers are listed, a token that validates against any one of them is accepted (OR logic). |
   | `name` | An arbitrary name for this provider entry. |
   | `issuer` | The expected value of the `iss` claim. Tokens with a different issuer are rejected. If omitted, the `iss` field is not checked. |
   | `jwks.local.inline` | An inline JSON Web Key Set (JWKS) used to verify token signatures. To fetch the keys from a remote JWKS server instead, see [Remote JWKS](#remote-jwks). |

2. Create the {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} resource that points to the GatewayExtension that you created in the previous step. The following policy applies JWT authentication to all routes on the Gateway. Create the policy in the same namespace as the targeted resource.

   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
   kind: {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}
   metadata:
     name: jwt-policy
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     targetRefs:
       - group: gateway.networking.k8s.io
         kind: Gateway
         name: http
     jwtAuth:
       extensionRef:
         name: selfminted-jwt
   EOF
   ```

   | Field | Description |
   | ----- | ----- |
   | `targetRefs` | The resource to enforce the policy on. When targeting a Gateway, the policy must be in the same namespace as the Gateway. To restrict JWT enforcement to a single route instead, change the `kind` field to HTTPRoute and provide the name of the HTTPRoute resource that defines the routes you want to protect. Make sure to create the policy in the same namespace as the HTTPRoute that you target. |
   | `jwtAuth.extensionRef` | The name of the GatewayExtension resource that holds the JWT provider configuration. The extension must be in the same namespace as the policy. |

3. Send a request without a JWT and verify that you get a `401 Unauthorized` response.

   {{< tabs >}}
   {{% tab name="Cloud Provider LoadBalancer" %}}
   ```sh
   curl -vik http://$INGRESS_GW_ADDRESS:8080/headers -H "host: www.example.com:8080"
   ```
   {{% /tab %}}
   {{% tab name="Port-forward for local testing" %}}
   ```sh
   curl -vik localhost:8080/headers -H "host: www.example.com:8080"
   ```
   {{% /tab %}}
   {{< /tabs >}}

   Example output:

   ```
   < HTTP/1.1 401 Unauthorized
   Jwt is missing
   ```

   > [!WARNING]
   > **Got a `200 OK` instead?** The controller silently ignores {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} resources that target a resource in a different namespace. Verify that both resources were created in the correct namespace and that the controller accepted them.
   >
   > ```sh
   > kubectl get {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} jwt-policy -n {{< reuse "kgw-docs/snippets/namespace.md" >}} -o yaml | grep -A10 status
   > kubectl get gatewayextension selfminted-jwt -n {{< reuse "kgw-docs/snippets/namespace.md" >}} -o yaml | grep -A10 status
   > ```
   >
   > Both resources must show an `Accepted` condition. If either has no status at all, the resource could be in the wrong namespace.

4. Save a sample JWT token and send it in the `Authorization` header. The token is signed by the same issuer and key that you configured in the GatewayExtension resource and can be successfully validated by the gateway proxy.

   <!-- Example token generated from https://jwt.io using RS256 with the following payload:
   {
     "iss": "kgateway.dev",
     "org": "kgateway.dev",
     "sub": "alice",
     "team": "dev",
     "exp": 2074274884,
     "llms": {
       "openai": [
         "gpt-3.5-turbo"
       ]
     }
   }
   To generate: Select RS256, use the header {"alg":"RS256","typ":"JWT","kid":"kgateway-public-key-001"}, paste the private key from private-key.pem, and encode.
   -->

   ```sh
   export TOKEN=eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCIsImtpZCI6ImtnYXRld2F5LXB1YmxpYy1rZXktMDAxIn0.eyJpc3MiOiJrZ2F0ZXdheS5kZXYiLCJvcmciOiJrZ2F0ZXdheS5kZXYiLCJzdWIiOiJhbGljZSIsInRlYW0iOiJkZXYiLCJleHAiOjIwNzQyNzQ4ODQsImxsbXMiOnsib3BlbmFpIjpbImdwdC0zLjUtdHVyYm8iXX19.lTQr9PIyDeIQYn0c_qxaNb1sAJ3-rCMzZ0jR33v_P5ZWw9eiIHm9e_LDWaBZp2s6CCeqSubJvk7QT06SeKqiq84uQNUG6o5vKVolIfep6L7LCH9GFuTsJgTLxznJPc4oh5qIum0zBC2fy_IOOGeV_FzeFh1Jidi3onGS1fxV2EhY9btbM3br8oFwkhU4Gv1d-lUK1_j0cuP0Cuyx3EoaJkarmB_chJYqFe-EoUVbKXdsYdBLGCwK8u30FOBleRUWvuekQB7atlfYG0qptG0iOPVVv4tynL44cNQ_5GBt4QfIwBqAQyoJCcqbxNrZi_Ie6UP-IMWuejlXMDgTHJggqA
   ```

   {{< tabs >}}
   {{% tab name="Cloud Provider LoadBalancer" %}}
   ```sh
   curl -vik http://$INGRESS_GW_ADDRESS:8080/headers \
     -H "host: www.example.com:8080" \
     --header "Authorization: Bearer $TOKEN"
   ```
   {{% /tab %}}
   {{% tab name="Port-forward for local testing" %}}
   ```sh
   curl -vik localhost:8080/headers \
     -H "host: www.example.com:8080" \
     --header "Authorization: Bearer $TOKEN"
   ```
   {{% /tab %}}
   {{< /tabs >}}

   Verify that you get a `200 OK` response.

## Forward JWT claims as request headers {#claims-to-headers}

You can extract claims from the verified JWT and forward them as headers to the upstream service by using the `claimsToHeaders` field in the GatewayExtension resource.

1. Update the GatewayExtension resource to define the claims that you want to add as headers to the request before it is forwarded upstream. The following example extracts the `team` and `org` claims from the verified JWT and forwards them to the upstream service as the `x-team` and `x-org` headers.

   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.kgateway.dev/v1alpha1
   kind: GatewayExtension
   metadata:
     name: selfminted-jwt
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     jwt:
       providers:
         - name: selfminted
           issuer: kgateway.dev
           claimsToHeaders:
             - name: team
               header: x-team
             - name: org
               header: x-org
           jwks:
             local:
               inline: '{"keys":[{"kty":"RSA","kid":"kgateway-public-key-001","use":"sig","alg":"RS256","n":"rmNzxClHNlcAjnEsHFgQz9iYmZetZOiNAjAnm1ZW3nf8w6uGx5KMqlMQmmf-_RYdcFpYaRkjMPr5iEOHARH6w_W_gbJufZn0P4zIXhjQVV6bFwmPC4WKFeq4TpU6-uxkIzBbLIZ2tCTE6uFUUb_wPlwc7_Mevjzkckait4-qRc-JX32NVvh1vzgeFAtjRO9qUYOVpQPkQ8hnbhBv3tZPwyz04MPsFrHSXIddYW-gRxrS7esbSAbKpwBobZXCKPyjJ9GZb2O5OZDUIS0Zvwt276IzEPz3ObZLsFQsTgfUrXaGmJVlXapZWM4gyVVPCYYt1gxiN5Lsb6s1-kP_egDyiw","e":"AQAB"}]}'
   EOF
   ```

   | Field | Description |
   | ----- | ----- |
   | `claimsToHeaders` | A list of JWT claims to extract and forward as request headers to the upstream service. |
   | `name` | The name of the JWT claim to extract, for example `team`. |
   | `header` | The HTTP header name to set with the extracted claim value, for example `x-team`. |

2. Send the request again with the JWT. Verify that the response includes the `X-Team` and `X-Org` headers, which the gateway extracted from the token's `team` and `org` claims and forwarded to the upstream service.

   {{< tabs >}}
   {{% tab name="Cloud Provider LoadBalancer" %}}
   ```sh
   curl -vik http://$INGRESS_GW_ADDRESS:8080/headers \
     -H "host: www.example.com:8080" \
     --header "Authorization: Bearer $TOKEN"
   ```
   {{% /tab %}}
   {{% tab name="Port-forward for local testing" %}}
   ```sh
   curl -vik localhost:8080/headers \
     -H "host: www.example.com:8080" \
     --header "Authorization: Bearer $TOKEN"
   ```
   {{% /tab %}}
   {{< /tabs >}}

   Example output:

   ```json
   {
     "headers": {
       ...
       "X-Org": [
         "kgateway.dev"
       ],
       "X-Team": [
         "dev"
       ]
     }
   }
   ```

## Other configurations {#other-configurations}

Review other common JWT configuration examples.

### Remote JWKS {#remote-jwks}

Instead of embedding the JWKS keys inline, you can point the provider at a remote JWKS server, such as the JWKS endpoint of an external identity provider. The gateway fetches the keys from the server and caches them, which means you do not have to update the GatewayExtension when the provider rotates its keys.

The following example uses Keycloak as the identity provider.

1. Set the following environment variables to match your Keycloak installation.

   ```sh
   export HOST_KEYCLOAK=<keycloak-host>    # hostname of your Keycloak server, for example keycloak.example.com
   export PORT_KEYCLOAK=443               # port that Keycloak listens on
   export KEYCLOAK_URL=https://$HOST_KEYCLOAK
   ```

2. Create a Backend resource that points to the Keycloak host.

   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.kgateway.dev/v1alpha1
   kind: Backend
   metadata:
     name: keycloak
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     type: Static
     static:
       hosts:
         - host: $HOST_KEYCLOAK
           port: $PORT_KEYCLOAK
   EOF
   ```

3. Update the GatewayExtension to use the Keycloak JWKS endpoint. Set the `issuer` to the Keycloak realm URL and the `url` to the realm's JWKS endpoint. The `backendRef` points to the Backend that you created in the previous step. The kgateway proxy uses this Backend to fetch the JWKS keys from Keycloak. 

   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.kgateway.dev/v1alpha1
   kind: GatewayExtension
   metadata:
     name: selfminted-jwt
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     jwt:
       providers:
         - name: keycloak
           issuer: $KEYCLOAK_URL/realms/master
           jwks:
             remote:
               url: $KEYCLOAK_URL/realms/master/protocol/openid-connect/certs
               backendRef:
                 name: keycloak
                 kind: Backend
                 group: gateway.kgateway.dev
               cacheDuration: 10m
   EOF
   ```

   | Field | Description |
   | ----- | ----- |
   | `jwks.remote.url` | The full URL of the JWKS endpoint, including protocol, host, and path. |
   | `jwks.remote.backendRef` | A reference to the Backend that fronts the JWKS server. The kgateway proxy uses this Backend to fetch the JWKS keys from Keycloak. Set `kind` to `Backend` and `group` to `gateway.kgateway.dev`. |
   | `jwks.remote.cacheDuration` | How long the gateway caches the fetched keys before it refreshes them. If omitted, the keys are cached for 5 minutes. |

   {{< version exclude-if="2.1.x" >}}For more information, see the [API docs]({{< link-hextra path="/reference/api/#remotejwks" >}}).{{< /version >}}

{{< version exclude-if="2.1.x,2.2.x,2.3.x" >}}

#### Async JWKS fetch {#async-fetch}

By default, the gateway fetches the JWKS synchronously during request handling. If the JWKS server is slow or temporarily unavailable, JWT validation can fail. You can configure the gateway proxy to fetch and cache the JWKS asynchronously in the background instead by using the `asyncFetch` field.

```yaml
jwks:
  remote:
    url: $KEYCLOAK_URL/realms/master/protocol/openid-connect/certs
    backendRef:
      name: keycloak
      kind: Backend
      group: gateway.kgateway.dev
    asyncFetch:
      fastListener: true
      failedRefetchDuration: 10s
```

| Field | Description |
| ----- | ----- |
| `asyncFetch.fastListener` | If `true`, the listener starts serving traffic immediately without waiting for the first JWKS fetch to complete. If `false` or unset, the listener waits for the initial fetch before accepting requests, so tokens are never validated against an empty key set. |
| `asyncFetch.failedRefetchDuration` | How long to wait before retrying after a failed JWKS fetch. Accepts Go duration strings such as `500ms` or `10s`. If unset, Envoy defaults to `1s`. |


#### JWKS retry policy {#jwks-retry-policy}

You can configure exponential backoff retries when the JWKS server is unavailable by using the `retryPolicy` field.

```yaml
jwks:
  remote:
    url: $KEYCLOAK_URL/realms/master/protocol/openid-connect/certs
    backendRef:
      name: keycloak
      kind: Backend
      group: gateway.kgateway.dev
    retryPolicy:
      numRetries: 3
      backOff:
        baseInterval: 1s
        maxInterval: 30s
```

| Field | Description |
| ----- | ----- |
| `retryPolicy.numRetries` | Number of retry attempts when the JWKS fetch fails. Must be at least `1`. Defaults to `1` if unset. |
| `retryPolicy.backOff.baseInterval` | The initial backoff interval. Required. Accepts Go duration strings, such as `500ms` or `1s`. The value must be at least `1ms`. |
| `retryPolicy.backOff.maxInterval` | The maximum backoff interval. Optional. Must be greater than or equal to `baseInterval`. If unset, Envoy defaults to 10 times the `baseInterval`. In the Envoy version that kgateway uses, this value also limits how long each fetch attempt waits for the JWKS server to respond, so set it above your JWKS server's response time. |

In most cases, you do not need to configure a `retryPolicy` or `asyncFetch` policy. The defaults are intended to work for typical JWKS endpoints. Use the following guidelines to choose appropriate values.

| Scenario | Recommended configuration |
| -------- | ------------------------- |
| JWKS endpoint is external or occasionally slow | Increase `numRetries`, such as to 3-5, and use a larger `backOff.maxInterval`, such as 30s-60s, to handle intermittent failures. Keep `backOff.maxInterval` above the JWKS server's response time, because the `maxInterval` value also limits how long each fetch attempt can take. |
| Gateway startup should not be blocked by JWKS fetch failures | Set `asyncFetch.fastListener: true` to allow traffic to flow while the JWKS fetch happens in the background. |
| Authentication must fail closed until JWKS is available | Keep `fastListener: false` (default) to block traffic until the JWKS is successfully fetched. |
| Seeing frequent network failures | Increase retries, but keep the max backoff bounded so failures surface quickly. Avoid setting very high retry counts or very long backoff intervals because that can make real JWKS endpoint outages harder to detect. |

> [!WARNING]
> **Important:** Setting `fastListener: true` means that requests might be rejected if the JWKS fetch fails before it completes, because the gateway cannot validate tokens without the JWKS. Consider your application's availability requirements when choosing this setting.

{{< /version >}}

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}

#### JWKS fetch timeout {#jwks-timeout}

The `timeout` field sets how long a JWKS fetch can take. When a `retryPolicy` is set, the timeout covers the whole fetch, including all retries and the waits between them, so set the `timeout` value high enough for `numRetries` attempts.

In the Envoy version that kgateway uses, each attempt is also limited by `retryPolicy.backOff.maxInterval`. If `maxInterval` is unset, the limit is 10 times the `baseInterval`, which is `10s` with the default `1s` base interval. Keep the `maxInterval` value above the time that your JWKS server takes to respond.

```yaml
jwks:
  remote:
    url: $KEYCLOAK_URL/realms/master/protocol/openid-connect/certs
    backendRef:
      name: keycloak
      kind: Backend
      group: gateway.kgateway.dev
    timeout: 10s
```

| Field | Description |
| ----- | ----- |
| `jwks.remote.timeout` | How long a JWKS fetch can take, including retries. Accepts Go duration strings of up to 32 characters, and must be at least `1ms`. If unset, the gateway waits `5s`. |

{{< /version >}}

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}

### JWT caching {#jwt-caching}

You can enable Envoy JWT caching for verified tokens in a JWT provider configuration. The cache stores tokens that already passed signature verification, so repeated requests with the same token do not repeat the parse, JWKS lookup, and signature verification work.

Set the `spec.jwt.providers[].cache` block on the GatewayExtension resource to turn on caching for a provider. Caching supports three configurations:

- Omit the `cache` block to keep caching disabled.
- Set `cache: {}` (an empty object) to enable caching with Envoy's default settings, which include `100` tokens per worker thread and a `4096`-byte max token size.
- Set `cache.size` and/or `cache.maxTokenSize` to override the Envoy default value. If you omit a field, the Envoy default setting is applied. 

The following example sets the custom cache size and max token size values:

```yaml
kubectl apply -f- <<EOF
apiVersion: gateway.kgateway.dev/v1alpha1
kind: GatewayExtension
metadata:
  name: selfminted-jwt
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  jwt:
    providers:
      - name: selfminted
        issuer: kgateway.dev
        cache:
          size: 1024
          maxTokenSize: 8192
        jwks:
          local:
            inline: '{"keys":[{"kty":"RSA","kid":"kgateway-public-key-001","use":"sig","alg":"RS256","n":"rmNzxClHNlcAjnEsHFgQz9iYmZetZOiNAjAnm1ZW3nf8w6uGx5KMqlMQmmf-_RYdcFpYaRkjMPr5iEOHARH6w_W_gbJufZn0P4zIXhjQVV6bFwmPC4WKFeq4TpU6-uxkIzBbLIZ2tCTE6uFUUb_wPlwc7_Mevjzkckait4-qRc-JX32NVvh1vzgeFAtjRO9qUYOVpQPkQ8hnbhBv3tZPwyz04MPsFrHSXIddYW-gRxrS7esbSAbKpwBobZXCKPyjJ9GZb2O5OZDUIS0Zvwt276IzEPz3ObZLsFQsTgfUrXaGmJVlXapZWM4gyVVPCYYt1gxiN5Lsb6s1-kP_egDyiw","e":"AQAB"}]}'
EOF
```

To enable caching with Envoy's defaults instead of overriding them, set `cache` to an empty object:

```yaml
kubectl apply -f- <<EOF
apiVersion: gateway.kgateway.dev/v1alpha1
kind: GatewayExtension
metadata:
  name: selfminted-jwt
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  jwt:
    providers:
      - name: selfminted
        issuer: kgateway.dev
        cache: {}
        jwks:
          local:
            inline: '{"keys":[{"kty":"RSA","kid":"kgateway-public-key-001","use":"sig","alg":"RS256","n":"rmNzxClHNlcAjnEsHFgQz9iYmZetZOiNAjAnm1ZW3nf8w6uGx5KMqlMQmmf-_RYdcFpYaRkjMPr5iEOHARH6w_W_gbJufZn0P4zIXhjQVV6bFwmPC4WKFeq4TpU6-uxkIzBbLIZ2tCTE6uFUUb_wPlwc7_Mevjzkckait4-qRc-JX32NVvh1vzgeFAtjRO9qUYOVpQPkQ8hnbhBv3tZPwyz04MPsFrHSXIddYW-gRxrS7esbSAbKpwBobZXCKPyjJ9GZb2O5OZDUIS0Zvwt276IzEPz3ObZLsFQsTgfUrXaGmJVlXapZWM4gyVVPCYYt1gxiN5Lsb6s1-kP_egDyiw","e":"AQAB"}]}'
EOF
```

| Field | Description |
| ----- | ----------- |
| `cache` | Enables Envoy JWT caching for this provider. An empty object turns on caching with Envoy defaults. |
| `cache.size` | The number of verified tokens to cache per Envoy worker thread. If you set this field, the value must be between `1` and `4294967295`. If you omit this field, Envoy uses `100`. The effective number of cached tokens for the whole proxy is `cache.size` multiplied by the number of Envoy worker threads. |
| `cache.maxTokenSize` | The maximum size of one cached token in bytes. If you set this field, the value must be between `1` and `4294967295`. If you omit this field, Envoy uses `4096`. Envoy still verifies a token that is larger than this value, but never caches it. Repeated requests with that token never produce a cache hit. Tokens that carry many scopes or audiences can exceed the default size. To check the size of a token in bytes, run `echo -n "$TOKEN" \| wc -c`. The sample token on this page is 587 bytes. |

Envoy caches only tokens that pass signature verification. On every cache hit, Envoy checks the token's `exp` and `nbf` claims again, with the provider's [clock skew tolerance](#clock-skew). Envoy refuses a cached token after it expires, the same as a token that was never cached.

By default, the proxy does not set Envoy's `--concurrency` or `--cpuset-threads` flags, so it uses one worker thread per CPU that Envoy detects on the node, not the CPU request or limit set on the proxy pod. To make the worker thread count follow the pod's CPU limit instead, add `--cpuset-threads` (or a fixed `--concurrency <N>`) to `envoyContainer.extraArgs` on the GatewayParameters resource. For more information, see [Change proxy config]({{< link-hextra path="/setup/customize/gateway/" >}}).

To verify that caching works, send the same token twice on one connection, then check the JWT statistics of the gateway proxy. Each Envoy worker thread has its own cache and handles whole connections. Only a repeated request on the same connection is sure to reach the cache that stored the token.

1. Send two requests with the same token in one `curl` command. The `curl` command reuses one connection for all the URLs that you list. The two `-o /dev/null` options discard both response bodies, one for each URL.

   {{< tabs >}}
   {{% tab name="Cloud Provider LoadBalancer" %}}
   ```sh
   curl -s -o /dev/null -o /dev/null -w "%{http_code} " \
     http://$INGRESS_GW_ADDRESS:8080/headers http://$INGRESS_GW_ADDRESS:8080/headers \
     -H "host: www.example.com:8080" \
     --header "Authorization: Bearer $TOKEN"
   ```
   {{% /tab %}}
   {{% tab name="Port-forward for local testing" %}}
   ```sh
   curl -s -o /dev/null -o /dev/null -w "%{http_code} " \
     localhost:8080/headers localhost:8080/headers \
     -H "host: www.example.com:8080" \
     --header "Authorization: Bearer $TOKEN"
   ```
   {{% /tab %}}
   {{< /tabs >}}

   Example output:

   ```console
   200 200
   ```

2. Port-forward the admin port of the gateway proxy, and then check the JWT cache statistics.

   ```sh
   kubectl port-forward deploy/http -n {{< reuse "kgw-docs/snippets/namespace.md" >}} 19000 &
   curl -s localhost:19000/stats | grep jwt_cache
   ```

   Example output:

   ```console
   http.http.jwt_authn.jwt_cache_hit: 1
   http.http.jwt_authn.jwt_cache_miss: 7
   ```

   The counters are totals since the proxy started. The `jwt_cache_hit` counter goes up by one for each repeated request that the cache serves. The `jwt_cache_miss` counter goes up even when caching is turned off, so use `jwt_cache_hit` to verify that caching works.

{{< /version >}}

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}

### Clock skew tolerance {#clock-skew}

Use `clockSkew` to set how much drift to tolerate between the proxy's clock and the identity provider's clock when the `exp` and `nbf` claims are verified. Use when a token that is still valid at the issuer arrives at the proxy as expired or not-yet-valid, such as when the identity provider runs outside the cluster or on a host with an unsynchronized clock.

```yaml
apiVersion: gateway.kgateway.dev/v1alpha1
kind: GatewayExtension
metadata:
  name: selfminted-jwt
spec:
  jwt:
    providers:
      - name: selfminted
        issuer: kgateway.dev
        clockSkew: 90s
        jwks:
          local:
            inline: '{"keys":[{"kty":"RSA","kid":"kgateway-public-key-001","use":"sig","alg":"RS256","n":"...","e":"AQAB"}]}'
```

| Field | Description |
| ----- | ----- |
| `clockSkew` | How much clock drift the gateway tolerates when it verifies the `exp` and `nbf` claims. Accepts a duration with no sub-second component, from `1s` up to `87600h` (10 years), such as `30s`, `90s`, or `1h30m`. Sub-second values such as `500ms`, a value of `0s`, and anything above `87600h` are rejected. If unset, the gateway tolerates `60s`, meaning it still accepts a token up to 60 seconds after its `exp` or up to 60 seconds before its `nbf`. |

Set `clockSkew` only as wide as the clock drift you actually observe, because a wider tolerance also accepts tokens for longer after they expire. Where you control both the proxy and the identity provider, synchronize their clocks with NTP instead of widening the tolerance.

{{< /version >}}

### JWT validation modes {#jwt-validation}

Use the `validationMode` field to control whether requests without a JWT are allowed.

Requests with valid tokens populate JWT dynamic metadata and any headers that you configure in the `claimsToHeaders` field.

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}
In all validation modes, JWT verification failures are written to Envoy dynamic metadata at `envoy.filters.http.jwt_authn:failed_status`. Use the `%DYNAMIC_METADATA(envoy.filters.http.jwt_authn:failed_status)%` expression in access logs to view the requests that failed the JWT validation. Note that failures are still captured, even if you choose a validation mode that allows through invalid-token requests, such as `AllowMissingOrFailed`.
{{< /version >}}

#### Strict (default)

Requests without a valid JWT are rejected with a `401 Unauthorized` response.

```yaml
kubectl apply -f- <<EOF
apiVersion: gateway.kgateway.dev/v1alpha1
kind: GatewayExtension
metadata:
  name: selfminted-jwt
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  jwt:
    validationMode: Strict
    providers:
      - name: selfminted
        issuer: kgateway.dev
        jwks:
          local:
            inline: '{"keys":[{"kty":"RSA","kid":"kgateway-public-key-001","use":"sig","alg":"RS256","n":"rmNzxClHNlcAjnEsHFgQz9iYmZetZOiNAjAnm1ZW3nf8w6uGx5KMqlMQmmf-_RYdcFpYaRkjMPr5iEOHARH6w_W_gbJufZn0P4zIXhjQVV6bFwmPC4WKFeq4TpU6-uxkIzBbLIZ2tCTE6uFUUb_wPlwc7_Mevjzkckait4-qRc-JX32NVvh1vzgeFAtjRO9qUYOVpQPkQ8hnbhBv3tZPwyz04MPsFrHSXIddYW-gRxrS7esbSAbKpwBobZXCKPyjJ9GZb2O5OZDUIS0Zvwt276IzEPz3ObZLsFQsTgfUrXaGmJVlXapZWM4gyVVPCYYt1gxiN5Lsb6s1-kP_egDyiw","e":"AQAB"}]}'
EOF
```

#### AllowMissing

Requests without a token are allowed through. Requests that present an invalid token are still rejected. When you use the `AllowMissing` validation mode, pair it with an RBAC policy to enforce authorization based on JWT claims as unauthenticated requests are allowed through. For an example, see [Restrict access based on claims](../claim-based-rbac/).

```yaml
kubectl apply -f- <<EOF
apiVersion: gateway.kgateway.dev/v1alpha1
kind: GatewayExtension
metadata:
  name: selfminted-jwt
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  jwt:
    validationMode: AllowMissing
    providers:
      - name: selfminted
        issuer: kgateway.dev
        jwks:
          local:
            inline: '{"keys":[{"kty":"RSA","kid":"kgateway-public-key-001","use":"sig","alg":"RS256","n":"rmNzxClHNlcAjnEsHFgQz9iYmZetZOiNAjAnm1ZW3nf8w6uGx5KMqlMQmmf-_RYdcFpYaRkjMPr5iEOHARH6w_W_gbJufZn0P4zIXhjQVV6bFwmPC4WKFeq4TpU6-uxkIzBbLIZ2tCTE6uFUUb_wPlwc7_Mevjzkckait4-qRc-JX32NVvh1vzgeFAtjRO9qUYOVpQPkQ8hnbhBv3tZPwyz04MPsFrHSXIddYW-gRxrS7esbSAbKpwBobZXCKPyjJ9GZb2O5OZDUIS0Zvwt276IzEPz3ObZLsFQsTgfUrXaGmJVlXapZWM4gyVVPCYYt1gxiN5Lsb6s1-kP_egDyiw","e":"AQAB"}]}'
EOF
```

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}

#### AllowMissingOrFailed {#allow-missing-or-failed}

Use the `AllowMissingOrFailed` validation mode to evaluate a JWT policy against live traffic before you enforce it. The JWT filter verifies each token that a request sends, but the filter allows the request through when the token is missing, expired, malformed, or otherwise invalid.

> [!WARNING]
> `AllowMissingOrFailed` provides no authentication. A downstream RBAC policy that matches JWT claims receives empty JWT metadata for invalid-token requests, the same as requests that send no token. If you set `claimsToHeaders`, invalid-token requests also reach the upstream without the configured claim headers.

```yaml
kubectl apply -f- <<EOF
apiVersion: gateway.kgateway.dev/v1alpha1
kind: GatewayExtension
metadata:
  name: selfminted-jwt
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  jwt:
    validationMode: AllowMissingOrFailed
    providers:
      - name: selfminted
        issuer: kgateway.dev
        jwks:
          local:
            inline: '{"keys":[{"kty":"RSA","kid":"kgateway-public-key-001","use":"sig","alg":"RS256","n":"rmNzxClHNlcAjnEsHFgQz9iYmZetZOiNAjAnm1ZW3nf8w6uGx5KMqlMQmmf-_RYdcFpYaRkjMPr5iEOHARH6w_W_gbJufZn0P4zIXhjQVV6bFwmPC4WKFeq4TpU6-uxkIzBbLIZ2tCTE6uFUUb_wPlwc7_Mevjzkckait4-qRc-JX32NVvh1vzgeFAtjRO9qUYOVpQPkQ8hnbhBv3tZPwyz04MPsFrHSXIddYW-gRxrS7esbSAbKpwBobZXCKPyjJ9GZb2O5OZDUIS0Zvwt276IzEPz3ObZLsFQsTgfUrXaGmJVlXapZWM4gyVVPCYYt1gxiN5Lsb6s1-kP_egDyiw","e":"AQAB"}]}'
EOF
```

If a request would have failed the JWT verification, the failure is written to Envoy dynamic metadata at `envoy.filters.http.jwt_authn:failed_status`. Use the `%DYNAMIC_METADATA(envoy.filters.http.jwt_authn:failed_status)%` expression in access logs to view these requests. 

The following table compares how each validation mode responds to the same requests.

| Request | `Strict` | `AllowMissing` | `AllowMissingOrFailed` |
| ----- | ----- | ----- | ----- |
| Valid token | `200` | `200` | `200` |
| No token | `401` | `200` | `200` |
| Invalid token | `401` | `401` | `200` |

{{< /version >}}

### Configure audiences {#audiences}

Restrict access to tokens that include a specific audience claim. An incoming token must include an `aud` claim that matches at least one of the listed values. The following example restricts access to tokens that include a `my-api` audience.

> [!WARNING]
> The sample token in this guide has no `aud` claim, so using this configuration requires a different token that carries a matching `aud` claim.

```yaml
kubectl apply -f- <<EOF
apiVersion: gateway.kgateway.dev/v1alpha1
kind: GatewayExtension
metadata:
  name: selfminted-jwt
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  jwt:
    providers:
      - name: selfminted
        issuer: kgateway.dev
        audiences:
          - my-api
        jwks:
          local:
            inline: '{"keys":[{"kty":"RSA","kid":"kgateway-public-key-001","use":"sig","alg":"RS256","n":"rmNzxClHNlcAjnEsHFgQz9iYmZetZOiNAjAnm1ZW3nf8w6uGx5KMqlMQmmf-_RYdcFpYaRkjMPr5iEOHARH6w_W_gbJufZn0P4zIXhjQVV6bFwmPC4WKFeq4TpU6-uxkIzBbLIZ2tCTE6uFUUb_wPlwc7_Mevjzkckait4-qRc-JX32NVvh1vzgeFAtjRO9qUYOVpQPkQ8hnbhBv3tZPwyz04MPsFrHSXIddYW-gRxrS7esbSAbKpwBobZXCKPyjJ9GZb2O5OZDUIS0Zvwt276IzEPz3ObZLsFQsTgfUrXaGmJVlXapZWM4gyVVPCYYt1gxiN5Lsb6s1-kP_egDyiw","e":"AQAB"}]}'
EOF
```
Send a request with the sample token to verify audience enforcement:

{{< tabs >}}
{{% tab name="Cloud Provider LoadBalancer" %}}
```sh
curl -vik http://$INGRESS_GW_ADDRESS:8080/headers \
  -H "host: www.example.com:8080" \
  --header "Authorization: Bearer $TOKEN"
```
{{% /tab %}}
{{% tab name="Port-forward for local testing" %}}
```sh
curl -vik localhost:8080/headers \
  -H "host: www.example.com:8080" \
  --header "Authorization: Bearer $TOKEN"
```
{{% /tab %}}
{{< /tabs >}}

Example output:

```
< HTTP/1.1 403 Forbidden
Audiences in Jwt are not allowed
```

### Customize token source {#token-source}

By default, the gateway reads the JWT from the `Authorization` header as a bearer token. Use `tokenSource` to read the token from a different header or from a URL query parameter. The following example reads the token from a custom `x-jwt` header with a `Bearer ` prefix.

> [!WARNING]
> Changing the `tokenSource` affects how clients must send requests. If you apply this example, send the token in the `x-jwt` header instead of the `Authorization` header.

```yaml
kubectl apply -f- <<EOF
apiVersion: gateway.kgateway.dev/v1alpha1
kind: GatewayExtension
metadata:
  name: selfminted-jwt
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  jwt:
    providers:
      - name: selfminted
        issuer: kgateway.dev
        tokenSource:
          header:
            header: x-jwt
            prefix: "Bearer "
        jwks:
          local:
            inline: '{"keys":[{"kty":"RSA","kid":"kgateway-public-key-001","use":"sig","alg":"RS256","n":"rmNzxClHNlcAjnEsHFgQz9iYmZetZOiNAjAnm1ZW3nf8w6uGx5KMqlMQmmf-_RYdcFpYaRkjMPr5iEOHARH6w_W_gbJufZn0P4zIXhjQVV6bFwmPC4WKFeq4TpU6-uxkIzBbLIZ2tCTE6uFUUb_wPlwc7_Mevjzkckait4-qRc-JX32NVvh1vzgeFAtjRO9qUYOVpQPkQ8hnbhBv3tZPwyz04MPsFrHSXIddYW-gRxrS7esbSAbKpwBobZXCKPyjJ9GZb2O5OZDUIS0Zvwt276IzEPz3ObZLsFQsTgfUrXaGmJVlXapZWM4gyVVPCYYt1gxiN5Lsb6s1-kP_egDyiw","e":"AQAB"}]}'
EOF
```
Send a request with the token in the `x-jwt` header:

{{< tabs >}}
{{% tab name="Cloud Provider LoadBalancer" %}}
```sh
curl -vik http://$INGRESS_GW_ADDRESS:8080/headers \
  -H "host: www.example.com:8080" \
  -H "x-jwt: Bearer $TOKEN"
```
{{% /tab %}}
{{% tab name="Port-forward for local testing" %}}
```sh
curl -vik localhost:8080/headers \
  -H "host: www.example.com:8080" \
  -H "x-jwt: Bearer $TOKEN"
```
{{% /tab %}}
{{< /tabs >}}

Example output:

```
< HTTP/1.1 200 OK
```

### Forward tokens upstream {#forward-token}

By default, the gateway strips the JWT from the request before forwarding it to the upstream service. Set `forwardToken: true` to keep the token so the upstream service can read it.

```yaml
kubectl apply -f- <<EOF
apiVersion: gateway.kgateway.dev/v1alpha1
kind: GatewayExtension
metadata:
  name: selfminted-jwt
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  jwt:
    providers:
      - name: selfminted
        issuer: kgateway.dev
        forwardToken: true
        jwks:
          local:
            inline: '{"keys":[{"kty":"RSA","kid":"kgateway-public-key-001","use":"sig","alg":"RS256","n":"rmNzxClHNlcAjnEsHFgQz9iYmZetZOiNAjAnm1ZW3nf8w6uGx5KMqlMQmmf-_RYdcFpYaRkjMPr5iEOHARH6w_W_gbJufZn0P4zIXhjQVV6bFwmPC4WKFeq4TpU6-uxkIzBbLIZ2tCTE6uFUUb_wPlwc7_Mevjzkckait4-qRc-JX32NVvh1vzgeFAtjRO9qUYOVpQPkQ8hnbhBv3tZPwyz04MPsFrHSXIddYW-gRxrS7esbSAbKpwBobZXCKPyjJ9GZb2O5OZDUIS0Zvwt276IzEPz3ObZLsFQsTgfUrXaGmJVlXapZWM4gyVVPCYYt1gxiN5Lsb6s1-kP_egDyiw","e":"AQAB"}]}'
EOF
```
Send a request with the token to verify it is forwarded to the upstream:

{{< tabs >}}
{{% tab name="Cloud Provider LoadBalancer" %}}
```sh
curl -vik http://$INGRESS_GW_ADDRESS:8080/headers \
  -H "host: www.example.com:8080" \
  --header "Authorization: Bearer $TOKEN"
```
{{% /tab %}}
{{% tab name="Port-forward for local testing" %}}
```sh
curl -vik localhost:8080/headers \
  -H "host: www.example.com:8080" \
  --header "Authorization: Bearer $TOKEN"
```
{{% /tab %}}
{{< /tabs >}}

Example output:

```json
{
  "headers": {
    ...
    "Authorization": [
      "Bearer eyJhbGciOiJSUzI1NiIs..."
    ]
  }
}
```

For claim-based access control with a CEL `rbac` policy, see [Restrict access with claim-based rules](../claim-based-rbac/).

### Disable JWT filter {#disable-jwt}

The `disable` field lets you turn off JWT authentication at a higher policy level. This is useful when you want to override a JWT policy applied at the Gateway level for a specific HTTPRoute.

**1. Send a request without a JWT to verify it's blocked:**

{{< tabs >}}
{{% tab name="Cloud Provider LoadBalancer" %}}

```sh
curl -vik http://$INGRESS_GW_ADDRESS:8080/headers -H "host: www.example.com:8080"
```

{{% /tab %}}
{{% tab name="Port-forward for local testing" %}}

```sh
curl -vik localhost:8080/headers -H "host: www.example.com:8080"
```

{{% /tab %}}
{{< /tabs >}}

Expected output:

```text
< HTTP/1.1 401 Unauthorized
Jwt is missing
```

**2. Disable JWT with the {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}:**

```yaml
kubectl apply -f- <<EOF
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}
metadata:
  name: jwt-disable
  namespace: httpbin
spec:
  targetRefs:
    - group: gateway.networking.k8s.io
      kind: HTTPRoute
      name: httpbin
  jwtAuth:
    disable: {}
EOF
```

In this example, any JWT policy applied at the Gateway level is disabled for the httpbin HTTPRoute. Requests to this route can be made without a JWT.

**3. Repeat the request, now verifying it succeeds because JWT authentication is disabled:**

{{< tabs >}}
{{% tab name="Cloud Provider LoadBalancer" %}}

```sh
curl -vik http://$INGRESS_GW_ADDRESS:8080/headers -H "host: www.example.com:8080"
```

{{% /tab %}}
{{% tab name="Port-forward for local testing" %}}

```sh
curl -vik localhost:8080/headers -H "host: www.example.com:8080"
```

{{% /tab %}}
{{< /tabs >}}

Expected output:

```text
< HTTP/1.1 200 OK
```

## Cleanup {#cleanup}

```sh
kubectl delete {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} jwt-policy -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
kubectl delete {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} jwt-disable -n httpbin --ignore-not-found
kubectl delete gatewayextension selfminted-jwt -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
```

If you completed the [Remote JWKS](#remote-jwks) section, also delete the Backend that you created for the Keycloak server.

```sh
kubectl delete backend keycloak -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
```
