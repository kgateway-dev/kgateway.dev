Set up a Google Cloud project and OAuth client ID, register kgateway as an OAuth2 client, and give the gateway a network path to reach Google Identity. Every Google Identity guide in this section starts here.

When you finish, you choose an authentication flow:

* [Authorization code flow]({{< link-hextra path="/security/oauth/google-id/authorization-code/" >}}) for browser traffic.
* [Access token validation]({{< link-hextra path="/security/oauth/google-id/access-token/" >}}) for API clients that already hold a token.

## Before you begin

{{< reuse "kgw-docs/snippets/prereq.md" >}}

1. A Google Cloud project.
2. A test user if your OAuth consent screen is in **Testing** mode. You add this user in [Add a test user](#add-test-user).

> [!IMPORTANT]
> Point the `Backend` resource at `oauth2.googleapis.com`, which is the host for Google's token exchange endpoint. The `accounts.google.com` host serves the browser login page, and Google serves its OIDC discovery document from `https://accounts.google.com/.well-known/openid-configuration`. The kgateway control plane fetches the discovery document directly with its own HTTP client; it does not use the `Backend` for discovery.

## Configure Google Identity

Create an OAuth client ID, configure the consent screen, and add a test user if needed.

### Create an OAuth client ID

Register the gateway as a **Web application** rather than a **Desktop app** or a client type that cannot hold a secret. The gateway is a server-side confidential client that holds the client secret and performs the code exchange itself.

1. Go to the [Google Cloud console](https://console.cloud.google.com/) and select your project.
2. Go to **APIs & Services** > **Credentials**.
3. Click **Create credentials** > **OAuth client ID**. If prompted, configure the OAuth consent screen first.
4. For **Application type**, select **Web application**.
5. Enter a **Name**, such as `kgateway-client`.
6. Under **Authorized redirect URIs**, click **Add URI** and enter `https://www.example.com/oauth2/redirect`.

   {{< reuse-image src="img/google-id/google-create-app.png" >}}

7. Click **Create**. The **OAuth client created** dialog opens.

   {{< reuse-image src="img/google-id/google-create-secret.png" >}}

8. Copy the **Client ID** and **Client secret** from the dialog. The flow guides use these values for `YOUR_CLIENT_ID` and `YOUR_CLIENT_SECRET`.

   > [!NOTE]
   > Google shows the client secret only in this dialog, right after you create the client. Copy it now. If you lose it, add a new secret to the client and update the Kubernetes Secret, then delete the old secret from the client.

To view the client later, the **Clients** list shows the client ID and a copy button. The list does not show the client secret.

{{< reuse-image src="img/google-id/google-clients-list.png" >}}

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
> This address is separate from the public Google URL that you configure on the GatewayExtension. The Backend provides the network path for the token exchange and the JWKS key fetch. The browser does not need to reach it.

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
{{< card link="../access-token" title="ID token validation" subtitle="Validate a Google Identity ID token that an API client already holds, and reject requests without a valid one." >}}
{{< /cards >}}

## Cleanup {#cleanup}

{{< reuse "kgw-docs/snippets/cleanup.md" >}}

1. Remove the resources from this page only after you have cleaned up whichever flow you configured.

   ```sh
   kubectl delete BackendConfigPolicy google-idp-tls -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
   kubectl delete Backend google-idp -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
   ```

2. To remove Google Identity, delete the OAuth client from the Google Cloud console.
