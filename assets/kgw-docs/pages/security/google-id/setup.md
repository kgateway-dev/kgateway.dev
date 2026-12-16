Set up a Google Cloud project and OAuth client ID, register kgateway as an OAuth2 client, and give the gateway a network path to reach Google Identity. Every Google Identity guide in this section starts here.

When you finish, you choose an authentication flow:

* [Authorization code flow]({{< link-hextra path="/security/oauth/google-id/authorization-code/" >}}) for browser traffic.
* [Access token validation]({{< link-hextra path="/security/oauth/google-id/access-token/" >}}) for API clients that already hold a token.

## Before you begin

{{< reuse "kgw-docs/snippets/prereq.md" >}}

1. A Google Cloud project with an OAuth 2.0 client ID. At minimum, set the following on the OAuth client:

   | Setting | Value |
   |---|---|
   | **Application type** | Web application |
   | **Authorized redirect URIs** | `https://www.example.com/oauth2/redirect` |

   The redirect URI path is `/oauth2/redirect`, which is the default callback path that kgateway registers. You can override it with `redirectURI` in the `GatewayExtension` if needed.

2. A test user if your OAuth consent screen is in **Testing** mode. You add this user in [Add a test user](#add-test-user).

> [!IMPORTANT]
> The `Backend` resource must point to `oauth2.googleapis.com`, not `accounts.google.com`. The `accounts.google.com` host serves the browser login page. Token exchange and OIDC discovery use `oauth2.googleapis.com` and `www.googleapis.com`. If the `Backend` points to `accounts.google.com`, the token exchange fails.

## Configure Google Identity

Create an OAuth client ID, configure the consent screen, and add a test user if needed.

### Create an OAuth client ID

Kgateway is a server-side confidential client. It holds the client secret and performs the code exchange itself, so register it as a **Web application** rather than a **Desktop app** or a client type that cannot hold a secret.

1. Go to the [Google Cloud console](https://console.cloud.google.com/) and select your project.
2. Go to **APIs & Services** > **Credentials**.
3. Click **Create credentials** > **OAuth client ID**. If prompted, configure the OAuth consent screen first.
4. For **Application type**, select **Web application**.
5. Enter a **Name**, such as `kgateway-client`.
6. Under **Authorized redirect URIs**, click **Add URI** and enter `https://www.example.com/oauth2/redirect`.
7. Click **Create**.

   
   {{< reuse-image src="img/google-id/google-redirect.png" >}}

### Copy the client ID and client secret

1. In the **Clients** list, find your client. The **Client ID** column shows the ID with a copy button next to it. Copy the full client ID. The flow guides use this value for `YOUR_CLIENT_ID`.
2. Click the client name to open it, or click the edit icon in the **Actions** column.
3. Copy the **Client secret**. The flow guides use this value for `YOUR_CLIENT_SECRET`.

   
   {{< reuse-image src="img/google-id/google-create-app.png" >}}

   > [!NOTE]
   > Google shows the client secret only once, right after you create it. If you lose it, add a new secret to the client and update the Kubernetes Secret. Then delete the old secret from the client.

### Add a test user {#add-test-user}

If your OAuth consent screen is in **Testing** mode, only test users can log in. Add the test user to the consent screen.

1. Go to **APIs & Services** > **OAuth consent screen**. In the newer **Google Auth Platform** UI, go to **Audience**.
2. Under **Test users**, click **Add users**.
3. Enter the Google account email that you use for testing, and click **Save**.

   > [!NOTE]
   > If the consent screen is **Published**, any Google account can log in and you do not need test users. Keep the consent screen in **Testing** mode for local testing so that only listed accounts can log in.

## Connect kgateway to Google Identity

Both authentication flows need a network path from the gateway to Google Identity. Create these two resources before configuring either flow.

### Create a Backend for Google Identity {#create-backend}

Create a `Backend` resource to define how kgateway reaches Google Identity.

```yaml
kubectl apply -f- <<EOF
apiVersion: gateway.kgateway.dev/v1alpha1
kind: Backend
metadata:
  name: google-idp
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  type: Static
  static:
    hosts:
    - host: oauth2.googleapis.com
      port: 443
EOF
```

The port must be 443 because kgateway communicates with Google Identity over HTTPS.

> [!NOTE]
> This address is separate from the public Google URL that you configure on the GatewayExtension. The Backend provides the network path for token exchange and OIDC discovery. The browser does not need to reach it.

### Configure TLS for the Google Identity Backend {#configure-tls}

Google Identity uses a certificate from a public, trusted CA, so you can use the system's trusted CA certificates.

```yaml
kubectl apply -f- <<EOF
apiVersion: gateway.kgateway.dev/v1alpha1
kind: BackendConfigPolicy
metadata:
  name: google-idp-tls
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  targetRefs:
    - group: gateway.kgateway.dev
      kind: Backend
      name: google-idp
  tls:
    sni: oauth2.googleapis.com
    wellKnownCACertificates: System
EOF
```

## Next steps

Google Identity is configured and the gateway can reach it. Now protect a route with the flow that matches how your clients arrive.

{{< cards >}}
{{< card link="../authorization-code" title="Authorization code flow" subtitle="Redirect browser users to Google Identity to log in, and store their tokens in session cookies." >}}
{{< card link="../access-token" title="Access token validation" subtitle="Validate a JWT that an API client already holds, and reject requests without one." >}}
{{< /cards >}}


## Cleanup {#cleanup}

{{< reuse "kgw-docs/snippets/cleanup.md" >}}

1. Remove the resources from this page only after you have cleaned up whichever flow you configured.

   ```sh
   kubectl delete BackendConfigPolicy google-idp-tls -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
   kubectl delete Backend google-idp -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
   ```

2. To remove Google Identity, delete the OAuth client from the Google Cloud console.
