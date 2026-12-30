Protect a route by validating a token that the client already holds. Kgateway checks the token signature against Google Identity's signing keys. It rejects requests without a valid token instead of redirecting them to a login page. Use this flow for API clients that cannot follow browser redirects. The browser login in [Verify](#verify) is only a convenient way to get an ID token for testing. In production, the API client gets its own Google ID token.

## Before you begin

Complete the [Google Identity setup]({{< link-hextra path="/security/oauth/google-id/setup/" >}}) page. This flow needs the OAuth client ID, the `Backend`, and the `BackendConfigPolicy` created during setup.

This flow does not need the client secret in a Kubernetes Secret. The gateway does not exchange an authorization code. The flow also works over HTTP because it does not use cookies.

> [!IMPORTANT]
> Google Identity issues an **opaque access token** and a **JWT ID token**. The JWT policy validates JWTs, so send the **ID token** (`IdToken-<suffix>` cookie) in the `Authorization: Bearer` header, not the access token (`AccessToken-<suffix>` cookie). The ID token's `aud` claim is your OAuth client ID, and its `iss` claim is `https://accounts.google.com`. Use the decrypted value from the forwarded request, as shown in the httpbin output, not the encrypted cookie from the browser's developer tools.

## Configure ID token validation

Create a `GatewayExtension` to configure token validation. Then create a `TrafficPolicy` to enforce validation on a route.

1. Create a `GatewayExtension` for JWT validation. The issuer must match the token's `iss` claim from Google Identity. The audiences list must include the token's `aud` claim, which is your OAuth client ID.

   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.kgateway.dev/v1alpha1
   kind: GatewayExtension
   metadata:
     name: google-jwt
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     jwt:
       validationMode: Strict
       providers:
         - name: google-idp
           issuer: https://accounts.google.com
           jwks:
             remote:
               backendRef:
                 group: gateway.kgateway.dev
                 kind: Backend
                 name: google-idp
                 namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
               url: https://www.googleapis.com/oauth2/v3/certs
           audiences:
             - YOUR_CLIENT_ID
   EOF
   ```

   Replace `YOUR_CLIENT_ID` with the value that you copied in [Google Identity setup]({{< link-hextra path="/security/oauth/google-id/setup/" >}}).

   | Field | Description |
   |---|---|
   | `name` | A required, unique name for the provider. |
   | `issuer` | Must exactly match the `iss` claim in your tokens. For Google ID tokens, use `https://accounts.google.com`. |
   | `jwks.remote.backendRef` | The `Backend` that the gateway uses to fetch the signing keys. |
   | `jwks.remote.url` | The JWKS URL. For Google Identity, use `https://www.googleapis.com/oauth2/v3/certs`. |
   | `audiences` | Accepted values for the `aud` claim. Use your OAuth client ID. |

   > [!NOTE]
   > The `validationMode` field is optional and defaults to `Strict`. This mode requires a valid JWT on every request. Set it to `AllowMissing` only if you want requests without a token to pass through. Pair that mode with an authorization policy that restricts those requests.

2. Create a {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} that references the JWT `GatewayExtension`. Make sure that the {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} is in the same namespace as the HTTPRoute that it targets.

   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
   kind: {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}}
   metadata:
     name: google-jwt-policy
     namespace: httpbin
   spec:
     targetRefs:
       - group: gateway.networking.k8s.io
         kind: HTTPRoute
         name: httpbin
     jwtAuth:
       extensionRef:
         name: google-jwt
         namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   EOF
   ```

3. Confirm that the {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} is attached.

   ```sh
   kubectl get {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} google-jwt-policy -n httpbin -o yaml
   ```

   In the `status.ancestors` section, confirm that both the `Accepted` and `Attached` conditions are `True`.

   > [!IMPORTANT]
   > If the [authorization code flow]({{< link-hextra path="/security/oauth/google-id/authorization-code/" >}}) also targets this route, the OAuth2 policy runs first. API requests without a session cookie are redirected to Google Identity before JWT validation runs. To test JWT validation alone, temporarily remove the OAuth2 policy or target a different route with the JWT policy.

## Verify {#verify}

1. Obtain an ID token from Google Identity. The JWT policy validates the signature, issuer, and audience of the token that you present.

   1. Complete the [authorization code flow]({{< link-hextra path="/security/oauth/google-id/authorization-code/" >}}) in a browser.

   2. In the same browser, go to `https://www.example.com/headers`. In the httpbin response, find the `Cookie` header that the gateway forwarded, and copy the value of the `IdToken-<suffix>` cookie from it. Do not copy the cookie from the browser's developer tools: the gateway encrypts the cookies that it stores in the browser and decrypts them only before it forwards the request.

      ```sh
      export TOKEN=<id-token-value>
      ```

   3. Confirm that the token's `iss` and `aud` claims match your `GatewayExtension`.

      ```sh
      echo $TOKEN | jq -rR 'split(".")[1] | gsub("-"; "+") | gsub("_"; "/") | @base64d | fromjson | {iss, aud}'
      ```

      Example output:

      ```json
      {
        "iss": "https://accounts.google.com",
        "aud": "YOUR_CLIENT_ID"
      }
      ```

   4. Remove the OAuth2 policy so that only the JWT policy applies to the route.

      ```sh
      kubectl delete {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} google-oauth2-policy -n httpbin --ignore-not-found
      ```

2. Verify that a request without a token is rejected.

   {{< tabs >}}
   {{% tab name="Cloud Provider LoadBalancer" %}}

   ```sh
   curl -vi "http://$INGRESS_GW_ADDRESS:8080/headers" -H "host: www.example.com"
   ```

   {{% /tab %}}
   {{% tab name="Port-forward for local testing" %}}

   ```sh
   curl -vi "http://localhost:8080/headers" -H "host: www.example.com"
   ```

   {{% /tab %}}
   {{< /tabs >}}

   Example output:

   ```text
   < HTTP/1.1 401 Unauthorized
   ```

   If you get `200 OK`, the JWT policy is not attached to the route. Check the policy attachment step and confirm that the HTTPRoute name matches.

3. Send a request with the token in the `Authorization` header.

   {{< tabs >}}
   {{% tab name="Cloud Provider LoadBalancer" %}}

   ```sh
   curl -vi "http://$INGRESS_GW_ADDRESS:8080/headers" \
     -H "host: www.example.com" \
     -H "Authorization: Bearer $TOKEN"
   ```

   {{% /tab %}}
   {{% tab name="Port-forward for local testing" %}}

   ```sh
   curl -vi "http://localhost:8080/headers" \
     -H "host: www.example.com" \
     -H "Authorization: Bearer $TOKEN"
   ```

   {{% /tab %}}
   {{< /tabs >}}

   A successful response shows the headers from the httpbin app.

   ```text
   < HTTP/1.1 200 OK
   ```

   If the request is rejected, check the response body for the reason:

   | **Message** | **Meaning** |
   | :--- | :--- |
   | `Jwt is missing` | No `Authorization: Bearer` header was sent. |
   | `Jwt verification fails` | The signature does not match a JWKS key, or the issuer or audience does not match the JWT policy. Double-check that you used the ID token, the `https://accounts.google.com` issuer, and your OAuth client ID as the audience. |

## Cleanup {#cleanup}

{{< reuse "kgw-docs/snippets/cleanup.md" >}}

```sh
kubectl delete {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} google-jwt-policy -n httpbin
kubectl delete GatewayExtension google-jwt -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
```

To remove Google Identity and the shared resources, see the Cleanup section of the [Google Identity setup]({{< link-hextra path="/security/oauth/google-id/setup/#cleanup" >}}) page.
