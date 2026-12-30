By default, the OAuth2 provider uses the same `backendRef` for both the OAuth2 token endpoint and the JWKS endpoint. However, some identity providers such as Amazon Cognito host these endpoints on different domains.

The `jwksBackendRef` field in `OAuth2JWTConfig` lets you specify a separate backend for fetching JWKS, enabling more flexible network routing and certificate management.


## When to use a separate JWKS backend

- When the JWKS endpoint is on a different domain than the token endpoint.
- When you need different network policies or TLS settings for JWKS fetching.
- When the JWKS endpoint requires different authentication or authorization.

## Before you begin

1. {{< reuse "kgw-docs/snippets/prereq.md" >}}
2. Complete the [OAuth2/OIDC guide for Keycloak]({{< link-hextra path="/security/oauth/keycloak/authorization-code/" >}}).

## Configure separate backends

To configure separate backends for the token endpoint and JWKS fetching, update your existing OAuth2 `GatewayExtension` with a `jwksBackendRef` field.

### Step 0: Save your existing GatewayExtension

Before making changes, save the current GatewayExtension YAML to a file:

```sh
kubectl get gatewayextension keycloak-oauth2 -n {{< reuse "kgw-docs/snippets/namespace.md" >}} -o yaml > gatewayextension-oauth2.yaml
```
This ensures you have a backup and can modify the saved file directly.

### Step 1: Verify your primary backend

Your existing `GatewayExtension` already has a `backendRef` that points to your OAuth2 provider's token endpoint. This remains unchanged. The primary backend is used for:

- Token endpoint
- Authorization endpoint
- End session endpoint

### Step 2: Add a JWKS backend

Add the `jwksBackendRef` field to your `GatewayExtension` to specify a dedicated backend for JWKS fetching:

```yaml
jwksBackendRef:
  kind: {{< reuse "kgw-docs/snippets/backend.md" >}}
  group: {{< reuse "kgw-docs/snippets/gatewayparam-group.md" >}}
  name: cognito-jwks
```

> [!NOTE]
> If you don't set jwksBackendRef, the gateway uses the primary backendRef for JWKS requests, maintaining backward compatibility.

### Step 3: Define the JWKS Backend resource

Create a Backend resource that points to your JWKS endpoint:

```yaml
apiVersion: {{< reuse "kgw-docs/snippets/gatewayparam-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/backend.md" >}}
metadata:
  name: cognito-jwks
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  type: Static
  static:
    hosts:
    - host: cognito-idp.us-east-1.amazonaws.com
      port: 443
```

### Step 4: Apply the updated configuration

Apply the GatewayExtension and Backend resources:

```sh
kubectl apply -f gatewayextension-oauth2.yaml
kubectl apply -f cognito-jwks-backend.yaml
```

## Example: Amazon Cognito

The following example shows how to configure `jwksBackendRef` for Amazon Cognito. For more information on setting up Cognito as an OIDC provider, see the [Amazon Cognito documentation](https://docs.aws.amazon.com/cognito/).

The fields in the example come from your Cognito user pool configuration:
- **jwksURI**: `https://cognito-idp.<region>.amazonaws.com/<user-pool-id>/.well-known/jwks.json`
- **tokenEndpoint**: `https://cognito-idp.<region>.amazonaws.com/oauth2/token`
- **authorizationEndpoint**: `https://cognito-idp.<region>.amazonaws.com/oauth2/authorize`

```yaml
apiVersion: gateway.kgateway.dev/v1alpha1
kind: GatewayExtension
metadata:
  name: oauth-two-backends
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  oauth2:
    backendRef:
      kind: Backend
      group: gateway.kgateway.dev
      name: cognito-token
    tokenEndpoint: https://cognito-idp.us-east-1.amazonaws.com/token
    authorizationEndpoint: https://cognito-idp.us-east-1.amazonaws.com/authorize
    credentials:
      clientID: your-client-id
      clientSecretRef:
        name: oauth-client-secret
    redirectURI: https://example.com/oauth2/redirect
    scopes: ["openid", "email"]
    jwt:
      jwksURI: https://cognito-idp.us-east-1.amazonaws.com/us-east-1_abc123/.well-known/jwks.json
      jwksBackendRef:
        kind: Backend
        group: gateway.kgateway.dev
        name: cognito-jwks
      accessToken:
        audiences:
          - your-client-id
```

### Backend Definitions

```yaml
apiVersion: gateway.kgateway.dev/v1alpha1
kind: Backend
metadata:
  name: cognito-token
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  type: Static
  static:
    hosts:
    - host: cognito-idp.us-east-1.amazonaws.com
      port: 443
---
apiVersion: gateway.kgateway.dev/v1alpha1
kind: Backend
metadata:
  name: cognito-jwks
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  type: Static
  static:
    hosts:
    - host: cognito-idp.us-east-1.amazonaws.com
      port: 443
```

## Verify the configuration

Log in through the gateway to verify that the gateway fetches the JWKS from the correct backend. After the login, the gateway validates the access token against that JWKS. Send these requests to the HTTPS listener, because the session cookies of the login flow use the `Secure` attribute.

> [!NOTE]
> The OAuth2 policy reads tokens only from the session cookies that the gateway sets after a login. A request that carries only an `Authorization: Bearer` header has no session. The gateway redirects that request to the login page, or returns `401` if the request matches the [`denyRedirect` setting]({{< link-hextra path="/security/oauth/keycloak/authorization-code/#deny-redirect" >}}). So you cannot verify this configuration with a bearer token. To validate bearer tokens from API clients, use [access token validation]({{< link-hextra path="/security/oauth/keycloak/access-token/" >}}).

1. Send a request without a session cookie. The gateway redirects you to Keycloak.

   {{< tabs >}}
   {{% tab name="Cloud Provider LoadBalancer" %}}
   ```sh
   curl -vik "https://${INGRESS_GW_ADDRESS}:8443/headers" -H "host: www.example.com"
   ```
   {{% /tab %}}
   {{% tab name="Port-forward for local testing" %}}
   ```sh
   curl -vik "https://localhost:8443/headers" -H "host: www.example.com"
   ```
   {{% /tab %}}
   {{< /tabs >}}

   Example output:

   ```text
   < HTTP/2 302
   < location: https://keycloak.example.com/realms/myrealm/protocol/openid-connect/auth?client_id=kgateway-client&...
   ```

2. Open a browser and go to your protected route, such as `https://www.example.com/headers`. Log in with the test user credentials, `testuser` and `password`.

3. Verify that the response shows the httpbin output. The gateway validated the access token against the JWKS that it fetched through the `jwksBackendRef` backend. If the gateway cannot fetch the JWKS, the request after the login fails and does not return the httpbin output.

### Backward Compatibility

The `jwksBackendRef` field is **optional**. If not specified, the gateway uses the parent `backendRef` for JWKS fetching, maintaining compatibility with existing configurations.

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" >}}
## Tune the JWKS fetch {#tune-oauth2-jwt-fetching}

To validate the access token or ID token from the session cookies, the gateway fetches the signing keys from the `jwksURI` endpoint. To change how the gateway fetches and caches these keys, set the fetch options in the `spec.oauth2.jwt` section of the GatewayExtension. The options apply to the JWKS that validates both the access token and the ID token. If you do not set any of the options, the fetch behavior does not change. The same fetch options are available for JWT providers in a TrafficPolicy. For more examples, see [Remote JWKS]({{< link-hextra path="/security/jwt/simple/basic/#remote-jwks" >}}).

1. In the `gatewayextension-oauth2.yaml` file that you saved in [Step 0](#step-0-save-your-existing-gatewayextension), add the fetch options to the `spec.oauth2.jwt` section.

   ```yaml
   spec:
     oauth2:
       jwt:
         jwksURI: https://cognito-idp.us-east-1.amazonaws.com/us-east-1_abc123/.well-known/jwks.json
         jwksBackendRef:
           kind: Backend
           group: gateway.kgateway.dev
           name: cognito-jwks
         cacheDuration: 30m
         timeout: 10s
         asyncFetch:
           fastListener: true
           failedRefetchDuration: 5s
         retryPolicy:
           numRetries: 3
           backOff:
             baseInterval: 500ms
             maxInterval: 5s
         accessToken:
           audiences:
             - your-client-id
   ```

   {{< reuse "kgw-docs/snippets/review-table.md" >}}

   | Setting | Description |
   | ------- | ----------- |
   | `jwt.cacheDuration` | How long the gateway caches the fetched JWKS. The value must be at least `1s`. If you omit this field, the cache expires after `10m`. |
   | `jwt.timeout` | How long a JWKS fetch can take, including all retries and the waits between retries. The value must be at least `1ms`. If you omit this field, the timeout is `5s`. If you set `retryPolicy`, set the timeout high enough for all `numRetries` attempts. |
   | `jwt.asyncFetch` | Fetches the JWKS in the background on a timer instead of during request handling. If you omit this field, each Envoy worker thread fetches and caches its own copy of the JWKS on demand. Requests wait for that fetch whenever the cached copy in that worker has expired. |
   | `jwt.asyncFetch.fastListener` | If `true`, the listener starts to serve traffic before the first JWKS fetch completes. Requests that arrive before the fetch completes might be rejected. If you omit this field or set the field to `false`, the listener waits for the first fetch. |
   | `jwt.asyncFetch.failedRefetchDuration` | How long to wait before the next fetch after an asynchronous fetch fails. The value must be at least `1ms`. If you omit this field, the wait is `1s`. |
   | `jwt.retryPolicy` | Retries a failed JWKS fetch with an exponential backoff. If you omit this field, a failed fetch is not retried. |
   | `jwt.retryPolicy.numRetries` | The number of retries. The value must be at least `1`. If you omit this field, the gateway retries once. |
   | `jwt.retryPolicy.backOff.baseInterval` | The base interval for the exponential backoff. This field is required when you set `backOff`. The value must be at least `1ms`. If you omit `backOff`, the base interval is `1s`. |
   | `jwt.retryPolicy.backOff.maxInterval` | The maximum interval for the exponential backoff. The value must be greater than or equal to `baseInterval`. If you omit this field, the maximum interval is 10 times the `baseInterval`. Each fetch attempt is also limited to this interval, so keep the value higher than the time that your JWKS server takes to respond. |

2. Apply the updated GatewayExtension.

   ```sh
   kubectl apply -f gatewayextension-oauth2.yaml
   ```

3. Port-forward the admin port of the gateway proxy. If your gateway has a different name than `http`, replace `http` with the name of your gateway.

   ```sh
   kubectl port-forward deploy/http -n {{< reuse "kgw-docs/snippets/namespace.md" >}} 19000 &
   ```

4. Check that the gateway proxy received the fetch options. The Envoy configuration of the proxy shows the options in the `remote_jwks` settings of the JWT provider for each token that you validate. The configuration in step 1 validates only the access token, so the configuration has one `remote_jwks` section.

   ```sh
   curl -s localhost:19000/config_dump | jq '[.. | .remote_jwks? // empty] | first'
   ```

   Example output for the configuration in step 1:

   ```json
   {
     "http_uri": {
       "uri": "https://cognito-idp.us-east-1.amazonaws.com/us-east-1_abc123/.well-known/jwks.json",
       "cluster": "backend_kgateway-system_cognito-jwks_0",
       "timeout": "10s"
     },
     "cache_duration": "1800s",
     "async_fetch": {
       "fast_listener": true,
       "failed_refetch_duration": "5s"
     },
     "retry_policy": {
       "retry_back_off": {
         "base_interval": "0.500s",
         "max_interval": "5s"
       },
       "num_retries": 3
     }
   }
   ```

   Review the following table to understand the output.

   | Field | Description |
   | ----- | ----------- |
   | `http_uri.timeout` | The `jwt.timeout` value. If you omit `jwt.timeout`, the value is `5s`. |
   | `cache_duration` | The `jwt.cacheDuration` value in seconds. For example, `30m` is shown as `1800s`. If you omit `jwt.cacheDuration`, this field is not shown. |
   | `async_fetch` | The `jwt.asyncFetch` settings. If you omit `jwt.asyncFetch`, this field is not shown. |
   | `retry_policy` | The `jwt.retryPolicy` settings. If you omit `jwt.retryPolicy`, this field is not shown. |
{{< /version >}}

## Cleanup

{{< reuse "kgw-docs/snippets/cleanup.md" >}}

Delete the GatewayExtension and Backend resources that you created in this guide.

```sh
kubectl delete gatewayextension oauth-two-backends -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
kubectl delete backend cognito-token -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
kubectl delete backend cognito-jwks -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
```
