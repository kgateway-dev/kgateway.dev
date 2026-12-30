Protect a route with the OAuth2 authorization code flow. When a browser request is unauthenticated, the gateway redirects it to Google Identity. After login, the gateway exchanges the authorization code for tokens and stores them in session cookies. Your upstream service does not need to handle the OAuth2 flow.

## Before you begin

1. Complete the [Google Identity setup]({{< link-hextra path="/security/oauth/google-id/setup/" >}}) page. This flow needs the OAuth client ID, the test user if your consent screen is in Testing mode, the `Backend`, and the `BackendConfigPolicy` that it creates.

2. Make sure your gateway has an **HTTPS listener**. Kgateway marks the OAuth2 nonce and code verifier cookies as `Secure`, so browsers do not send them over HTTP. Without those cookies, callback validation fails. To add an HTTPS listener, see [HTTPS listener]({{< link-hextra path="/setup/listeners/https/" >}}). The ID token validation flow works over HTTP because it does not use cookies.

## Configure the authorization code flow

Create the Kubernetes Secret that holds the Google client secret, a `GatewayExtension` that configures the provider, and a `TrafficPolicy` that enforces the flow on a route.

1. Create a Kubernetes Secret with the Google client secret. Replace `YOUR_CLIENT_SECRET` with the value that you copied from the Google Cloud console during [Google Identity setup]({{< link-hextra path="/security/oauth/google-id/setup/" >}}).

   ```sh
   kubectl create secret generic google-client-secret \
     --from-literal=client-secret=YOUR_CLIENT_SECRET \
     -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
   ```

2. Create a `GatewayExtension` that holds everything the gateway needs to talk to Google Identity.

   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.kgateway.dev/v1alpha1
   kind: GatewayExtension
   metadata:
     name: google-oauth2
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     oauth2:
       backendRef:
         group: gateway.kgateway.dev
         kind: Backend
         name: google-idp
         namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
       issuerURI: https://accounts.google.com
       authorizationEndpoint: https://accounts.google.com/o/oauth2/v2/auth
       tokenEndpoint: https://oauth2.googleapis.com/token
       redirectURI: https://www.example.com/oauth2/redirect
       scopes:
         - openid
         - email
         - profile
       credentials:
         clientID: YOUR_CLIENT_ID
         clientSecretRef:
           name: google-client-secret
   EOF
   ```

   Replace `YOUR_CLIENT_ID` with the value that you copied in [Google Identity setup]({{< link-hextra path="/security/oauth/google-id/setup/" >}}).

   | Field | Description |
   |---|---|
   | `backendRef` | Points to the `Backend` from [Google Identity setup]({{< link-hextra path="/security/oauth/google-id/setup/#create-backend" >}}). Kgateway uses it to reach Google Identity for the token exchange. |
   | `issuerURI` | The control plane fetches the discovery document from `https://accounts.google.com/.well-known/openid-configuration`. Explicit values for `authorizationEndpoint` and `tokenEndpoint` take precedence over the discovered values. |
   | `authorizationEndpoint` | The Google endpoint that the gateway redirects browser users to for login. |
   | `tokenEndpoint` | The Google endpoint that the gateway calls to exchange the authorization code for tokens. |
   | `redirectURI` | The callback URL that kgateway sends to Google as the `redirect_uri` parameter. This value must exactly match the redirect URI in your OAuth client. |
   | `scopes` | Must include `openid` for OIDC. `email` and `profile` add the user's email and name to the ID token. |
   | `clientSecretRef.name` | Must match the Secret name from the previous step. Kgateway reads the `client-secret` key inside that Secret. |

   > [!NOTE]
   > Google Identity does not support OIDC RP-initiated logout. When a user goes to `/logout`, kgateway clears only the session cookies and does not redirect to Google.

3. Create a {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} that references the extension by name.

   > [!WARNING]
   > The OAuth2 filter does not protect against CSRF attacks on routes with cached authentication cookies. Pair it with [CSRF protection]({{< link-hextra path="/security/csrf/" >}}) on the same route.

   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
   kind: {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}
   metadata:
     name: google-oauth2-policy
     namespace: httpbin
   spec:
     targetRefs:
       - group: gateway.networking.k8s.io
         kind: HTTPRoute
         name: httpbin
     oauth2:
       extensionRef:
         name: google-oauth2
         namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   EOF
   ```

   > [!NOTE]
   > If the HTTPRoute uses a `PathPrefix` or `Exact` match, the route must also match the OAuth2 callback path in `redirectURI` (`/oauth2/redirect`). Otherwise, the redirect back from Google returns a 404 error.

4. Verify that the policy is attached to the route.

   ```sh
   kubectl get {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} google-oauth2-policy -n httpbin -o yaml
   ```

   In the `status.ancestors` section, confirm that both the `Accepted` and `Attached` conditions are `True`.

## Verify {#verify}

1. Send a request without a session cookie. The gateway redirects to Google Identity.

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

   Example output. The `redirect_uri` parameter matches the value registered on the Google OAuth client.

   ```text
   < HTTP/2 302
   < location: https://accounts.google.com/o/oauth2/v2/auth?client_id=YOUR_CLIENT_ID&...&redirect_uri=https%3A%2F%2Fwww.example.com%2Foauth2%2Fredirect
   < set-cookie: OauthNonce-...;path=/;Max-Age=600;secure;HttpOnly
   ```

2. Open a browser and go to your protected route, such as `https://www.example.com/headers`. The gateway redirects you to the Google login page.

3. Log in with the test user account that you added in the [Google Identity setup]({{< link-hextra path="/security/oauth/google-id/setup/#add-test-user" >}}).

4. Verify that Google returns you to the route and that the response shows the httpbin output.

   If you get a `401` response with `CSRF token validation failed` in the gateway logs, you sent the request over HTTP. Retry over HTTPS.

   If Google shows `Error 400: redirect_uri_mismatch`, the `redirectURI` on the `GatewayExtension` does not match what is registered in your OAuth client.


## Cleanup {#cleanup}

{{< reuse "kgw-docs/snippets/cleanup.md" >}}

```sh
kubectl delete {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} google-oauth2-policy -n httpbin --ignore-not-found
kubectl delete GatewayExtension google-oauth2 -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
kubectl delete secret google-client-secret -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
```

To remove Google Identity and the shared resources, see the Cleanup section of the [Google Identity setup]({{< link-hextra path="/security/oauth/google-id/setup/#cleanup" >}}) page.
