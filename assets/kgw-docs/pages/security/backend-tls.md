Originate a one-way TLS connection from the Gateway to a backend. 

{{< version include-if="2.1.x,2.2.x,2.3.x" >}}
> [!WARNING]
> {{< reuse "kgw-docs/versions/warn-experimental.md" >}}
{{< /version >}}

## About one-way TLS

When you configure a TLS listener on your Gateway, the Gateway typically terminates incoming TLS traffic and forwards the unencrypted traffic to the backend service. However, you might have a service that only accepts TLS connections, or you want to forward traffic to a secured Backend service that is external to the cluster.

You can use the [{{< reuse "kgw-docs/snippets/k8s-gateway-api-name.md" >}} BackendTLSPolicy](https://gateway-api.sigs.k8s.io/reference/api-types/policy/backendtlspolicy/) to configure TLS origination from the Gateway to a service in the cluster. This policy supports simple, one-way TLS use cases. 

However, to additionally set up different hostnames on the Backend that you want to route to via SNI, or to originate TLS connections to an external backend, use the {{< reuse "kgw-docs/snippets/kgateway.md" >}} BackendConfigPolicy instead. 

## About this guide

In this guide, you learn how to use the BackendTLSPolicy and BackendConfigPolicy resources to originate one-way TLS connections for the following services: 
* [**In-cluster service**](#in-cluster-service): An NGINX server that is configured with a self-signed TLS certificate and deployed to the same cluster as the Gateway. You use a BackendTLSPolicy to originate TLS connections to NGINX. 
* [**External service**](#external-service): The `httpbin.org` hostname, which represents an external service that you want to originate a TLS connection to. You use a BackendConfigPolicy resource to originate TLS connections to that hostname. 

## Before you begin

{{< version include-if="2.1.x,2.2.x,2.3.x" >}}
{{< reuse "kgw-docs/snippets/prereq-x-channel.md" >}}
{{< /version >}}
{{< version exclude-if="2.1.x,2.2.x,2.3.x" >}}
{{< reuse "kgw-docs/snippets/prereq.md" >}}
{{< /version >}}

## In-cluster service

Deploy an NGINX server in your cluster that is configured for TLS traffic. Then, instruct the gateway proxy to terminate TLS traffic at the gateway and originate a new TLS connection from the gateway proxy to the NGINX server.

### Deploy the sample app

The following example uses an NGINX server with a self-signed TLS certificate. For the configuration, see the [test directory in the kgateway GitHub repository](https://raw.githubusercontent.com/kgateway-dev/kgateway/refs/heads/main/test/e2e/features/backendtls/testdata/nginx.yaml).


1. Create the namespace.

   ```shell
   kubectl create namespace kgateway-base
   ```

2. Deploy the NGINX server with a self-signed TLS certificate.

   ```shell
   kubectl apply -f https://raw.githubusercontent.com/kgateway-dev/kgateway/refs/heads/main/test/e2e/features/backendtls/testdata/nginx.yaml
   ```

3. Verify that the NGINX server is running.

   ```shell
   kubectl -n kgateway-base get pods -l app.kubernetes.io/name=nginx
   ```

   Example output:

   ```
   NAME    READY   STATUS    RESTARTS   AGE
   nginx   1/1     Running   0          9s
   ```
   
### Create a TLS policy {#create-backend-tls-policy}

Create a TLS policy for the NGINX workload. You can use the Gateway API BackendTLSPolicy for simple, one-way TLS connections. For more advanced TLS connections or simply to reduce the number of resources if you use other backend connections, create a BackendConfigPolicy instead.

{{< tabs >}}
{{% tab name="BackendConfigPolicy" %}}

1. Create a Kubernetes Secret that has the public CA certificate for the NGINX server.

   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: v1
   kind: Secret
   metadata:
     namespace: kgateway-base
     name: ca
     labels:
       app: nginx
   type: Opaque
   stringData:
     ca.crt: |
       -----BEGIN CERTIFICATE-----
       MIIDFzCCAf+gAwIBAgIUIlv+uw9O1gTwKnf4HvCIFusHWh4wDQYJKoZIhvcNAQEL
       BQAwFjEUMBIGA1UEAwwLZXhhbXBsZS5jb20wIBcNMjYxMjA0MDAwMDAwWhgPMjEy
       NjExMTAwMDAwMDBaMBYxFDASBgNVBAMMC2V4YW1wbGUuY29tMIIBIjANBgkqhkiG
       9w0BAQEFAAOCAQ8AMIIBCgKCAQEAkmLD+xpihcOe8naGAsYSs38MQ5Ts0IUTuHm0
       QJry5OYFXabZteeVeODq6YHSs+wpI6dKkXaoK3rguXsj7+Q4PK79WS6FgD+SLlaL
       fZW4VTuxxvUXBu6E0vX/OrqFGGmypqOam3pDud2l+nWZVfH91uWy59Xp3I4OSN6d
       T3sG6SQtdqv4bQoGi7DUw2ovM33LohK6jQG8S98sFSLRv0241ea0gKt98EfNU0F/
       tLHsoRbidI77nkCgsmcCBrpfRm9JCO70ZcT2LKtXhhFjnV/Bb8T6NTgZg6VRCjDt
       sQh84kO6nChS4WxS2GEwI2mclL3nmHE8WOqZ5YkImzStM2hTVQIDAQABo1swWTAd
       BgNVHQ4EFgQUEQe5zfK3xKxkyLYMLPxPBD8z0iIwFgYDVR0RBA8wDYILZXhhbXBs
       ZS5jb20wCwYDVR0PBAQDAgeAMBMGA1UdJQQMMAoGCCsGAQUFBwMBMA0GCSqGSIb3
       DQEBCwUAA4IBAQASHhoHTtGNh3zgZTMOyOrUq/Dw/d3feu0PDR+gYBkdwNuYyt3i
       T1MMbCTM6r9eOtzAjLTlN7eaOfFp3R5jwmVZJ4r8X9eaZph9Q7UyjvxEv+ZOSCnD
       7jU6Keceg5V7BZUAfQng0/ffOoEKR4ZUDY3dM5Sz0qQFlr/X1WWM8oIaITsKhZDV
       RCKqKM4/9EMn67PoLB7aJNS0PW8BABlmyAza2+Te6hbgdXJyiMXnUyEuvl08hh7f
       H2szJvjYHBz5TsrgazG2tm6ZB9vJbAGL6AoJ4GQhEQa/S14GXQY7C6qln+S+K6Kn
       cQ3HD21roAqtHXMKmGne6EYS9vvv7A656Fhq
       -----END CERTIFICATE-----
   EOF
   ```

2. Create the TLS policy.

   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.kgateway.dev/v1alpha1
   kind: BackendConfigPolicy
   metadata:
     namespace: kgateway-base
     name: nginx-tls-policy
     labels:
       app: nginx
   spec:
     targetRefs:
     - group: ""
       kind: Service
       name: nginx
     tls:
       sni: "example.com"
       secretRef:
         name: ca
   EOF
   ```

   {{< reuse "kgw-docs/snippets/review-table.md" >}} For more information, see the [BackendConfigPolicy API docs]({{< link-hextra path="/reference/api/#backendconfigpolicy" >}}).

   | Setting | Description |
   |---------|-------------|
   | `targetRefs` | The service that you want the Gateway to originate a TLS connection to, such as the NGINX server. <br><br>**Agentgateway proxies**: Even if you use a Backend for selector-based destinations, you still need to target the backing Service and the `sectionName` of the port that you want the policy to apply to.  |
   | `tls.sni` | The Server Name Indication (SNI) hostname that matches the NGINX server certificate. The SNI is used during the TLS handshake to specify which certificate the server should present. |
   | `tls.secretRef` | The Kubernetes Secret that has the public CA certificate for the NGINX server in the `ca.crt` key. If the Secret has no `ca.crt` key, the gateway proxy originates TLS but does not verify the backend certificate.{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" >}} Omit `namespace` to use a Secret in the BackendConfigPolicy namespace. To use a Secret in another namespace, set `tls.secretRef.namespace` to the Secret namespace and create a ReferenceGrant in the Secret namespace.{{< /version >}} |

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" >}}
3. Optional: Reference a CA Secret in a shared namespace instead of the policy namespace. For example, you might keep CA bundles in one namespace instead of copying the Secret into every namespace that has a BackendConfigPolicy.
   1. Create the `shared-secrets` namespace and copy the `ca` Secret into `shared-secrets`.
      ```sh
      kubectl create namespace shared-secrets
      kubectl create secret generic ca -n shared-secrets \
        --from-literal=ca.crt="$(kubectl get secret ca -n kgateway-base -o jsonpath='{.data.ca\.crt}' | base64 -d)"
      ```
   2. Update the BackendConfigPolicy to reference the Secret in the `shared-secrets` namespace. Then, create a ReferenceGrant in the `shared-secrets` namespace that lets BackendConfigPolicy resources in the `kgateway-base` namespace reference Secrets. Without the ReferenceGrant, the BackendConfigPolicy is rejected with a `missing reference grant` error in its status.
      ```yaml
      kubectl apply -f- <<EOF
      apiVersion: gateway.kgateway.dev/v1alpha1
      kind: BackendConfigPolicy
      metadata:
        namespace: kgateway-base
        name: nginx-tls-policy
        labels:
          app: nginx
      spec:
        targetRefs:
        - group: ""
          kind: Service
          name: nginx
        tls:
          sni: "example.com"
          secretRef:
            name: ca
            namespace: shared-secrets
      ---
      apiVersion: gateway.networking.k8s.io/v1beta1
      kind: ReferenceGrant
      metadata:
        name: allow-backendconfigpolicy-tls
        namespace: shared-secrets
      spec:
        from:
        - group: gateway.kgateway.dev
          kind: BackendConfigPolicy
          namespace: kgateway-base
        to:
        - group: ""
          kind: Secret
      EOF
      ```
{{< /version >}}

{{% /tab %}}

{{% tab name="BackendTLSPolicy" %}}

1. Create a Kubernetes ConfigMap that has the public CA certificate for the NGINX server.

   ```shell
   kubectl apply -f https://raw.githubusercontent.com/kgateway-dev/kgateway/refs/heads/main/test/e2e/features/backendtls/testdata/configmap.yaml
   ```

2. Create the TLS policy.{{< version include-if="2.1.x,2.2.x,2.3.x" >}} Note that to use the BackendTLSPolicy, you must have the experimental channel of the Kubernetes Gateway API version 1.4 or later.{{< /version >}}
   ```yaml
   kubectl apply -f - <<EOF
   apiVersion: gateway.networking.k8s.io/v1
   kind: BackendTLSPolicy
   metadata:
     namespace: kgateway-base
     name: nginx-tls-policy
     labels:
       app: nginx
   spec:
     targetRefs:
     - group: ""
       kind: Service
       name: nginx
     validation:
       hostname: "example.com"
       caCertificateRefs:
       - group: ""
         kind: ConfigMap
         name: ca
   EOF
   ```

   {{< reuse "kgw-docs/snippets/review-table.md" >}} For more information, see the [{{< reuse "kgw-docs/snippets/k8s-gateway-api-name.md" >}} docs](https://gateway-api.sigs.k8s.io/reference/api-types/policy/backendtlspolicy/).

   | Setting | Description |
   |---------|-------------|
   | `targetRefs` | The service that you want the Gateway to originate a TLS connection to, such as the NGINX server. <br><br>**Agentgateway proxies**: Even if you use a Backend for selector-based destinations, you still need to target the backing Service and the `sectionName` of the port that you want the policy to apply to.  |
   | `validation.hostname` | The hostname that matches the NGINX server certificate. |
   | `validation.caCertificateRefs` | The ConfigMap that has the public CA certificate for the NGINX server. |
{{% /tab %}}

{{< /tabs >}}

### Create an HTTPRoute {#create-http-route}

Create an HTTPRoute that routes traffic to the NGINX server on the `example.com` hostname and HTTPS port 8443. Note that the parent Gateway is the sample `http` Gateway resource that you created [before you began](#before-you-begin).

```yaml
kubectl apply -f - <<EOF
apiVersion: gateway.networking.k8s.io/v1beta1
kind: HTTPRoute
metadata:
  namespace: kgateway-base
  name: nginx-route
  labels:
    app: nginx
spec:
  parentRefs:
  - name: http
    namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
  hostnames:
  - "example.com"
  rules:
  - backendRefs:
    - name: nginx
      port: 8443
EOF
```

### Verify the TLS connection {#verify-tls-connection}

Now that your TLS backend and routing resources are configured, verify the TLS connection.

1. Send a request to the NGINX server and verify that you get back a 200 HTTP response code. 
   
   {{< tabs >}}
   {{% tab name="Cloud Provider LoadBalancer" %}}
   ```sh
   curl -vi http://$INGRESS_GW_ADDRESS:8080/ -H "host: example.com:8080"
   ```
   {{% /tab %}}
   {{% tab name="Port-forward for local testing" %}}
   ```sh
   curl -vi http://localhost:8080/ -H "host: example.com:8080"
   ```
   {{% /tab %}}
   {{< /tabs >}}

   Example output: 
   ```
   * Host localhost:8080 was resolved.
   * IPv6: ::1
   * IPv4: 127.0.0.1
   *   Trying [::1]:8080...
   * Connected to localhost (::1) port 8080
   > GET / HTTP/1.1
   > Host: example.com:8080
   > User-Agent: curl/8.7.1
   > Accept: */*
   > 
   * Request completely sent off
   < HTTP/1.1 200 OK
   HTTP/1.1 200 OK
   ```

2. Enable port-forwarding on the Gateway.

   ```sh
   kubectl port-forward deploy/http -n kgateway-system 19000
   ```

3. In your browser, open the Envoy stats page at [http://127.0.0.1:19000/stats](http://127.0.0.1:19000/stats).

4. Search for the following stats that indicate the TLS connection is working. The count increases each time that the Gateway sends a request to the NGINX server.

   * `cluster.kube_kgateway-base_nginx_8443.ssl.versions.TLSv1.2`: The number of TLSv1.2 connections from the Envoy gateway proxy to the NGINX server.
   * `cluster.kube_kgateway-base_nginx_8443.ssl.handshake`: The number of successful TLS handshakes between the Envoy gateway proxy and the NGINX server.
   
## External service

Set up a Backend resource that represents your external service. Then, use a BackendTLSPolicy or BackendConfigPolicy to instruct the gateway proxy to originate a TLS connection from the gateway proxy to the external service. 

> [!NOTE]
> If your gateway proxy runs inside an Istio service mesh, Istio's automatic mTLS can override the TLS settings from your BackendTLSPolicy or BackendConfigPolicy, causing backend TLS connections to fail. To prevent this failure, add the `kgateway.dev/disable-istio-auto-mtls: "true"` annotation to the Backend resource. For more information, see [Istio ingress]({{< link-hextra path="/integrations/istio/sidecar/ingress/" >}}).

1. Create a Backend resource that represents your external service. In this example, you use a static Backend that routes traffic to the `httpbin.org` site. Make sure to include the HTTPS port 443 so that traffic is routed to this port. 
   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.kgateway.dev/v1alpha1
   kind: Backend
   metadata:
     name: httpbin-org
     namespace: default
   spec:
     type: Static
     static:
       hosts:
       - host: httpbin.org
         port: 443
   EOF
   ```
   
2. Create a TLS policy that originates a TLS connection to the Backend that you created in the previous step. To originate the TLS connection, you use known trusted CA certificates. You can use the Gateway API BackendTLSPolicy for simple, one-way TLS connections. For more advanced TLS connections or simply to reduce the number of resources if you use other backend connections, create a BackendConfigPolicy instead. Note that the BackendConfigPolicy is only supported for Envoy-based kgateway proxies.
   
   {{< tabs >}}
   {{% tab name="BackendConfigPolicy" %}}
   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.kgateway.dev/v1alpha1
   kind: BackendConfigPolicy
   metadata:
     name: httpbin-org
     namespace: default
   spec:
     targetRefs:
       - name: httpbin-org
         kind: Backend
         group: gateway.kgateway.dev
     tls:
       sni: httpbin.org
       wellKnownCACertificates: System
   EOF
   ```
   {{< version exclude-if="2.1.x,2.2.x,2.3.x" >}}
   {{< reuse "kgw-docs/snippets/review-table.md" >}} For more information, see the [BackendConfigPolicy API docs]({{< link-hextra path="/reference/api/#backendconfigpolicy" >}}).

   | Setting | Description |
   |---------|-------------|
   | `tls.wellKnownCACertificates` | The set of well-known CA certificates that the gateway proxy uses to verify the backend certificate. `System`, the only supported value, uses the system CA certificates. |
   | `tls.sni` | The Server Name Indication (SNI) hostname that the gateway proxy sends to the backend. When `tls.wellKnownCACertificates` is `System` and `tls.verifySubjectAltNames` is empty, the backend certificate must be valid for the `tls.sni` hostname.{{< version include-if="2.4.x" >}} The `tls.sni` name check applies in version 2.4.9 and later.{{< /version >}}{{< version include-if="2.5.x" >}} The `tls.sni` name check applies in version 2.5.3 and later.{{< /version >}} Dynamic forward proxy backends send and check the host of each request instead.{{< version include-if="2.4.x,2.5.x" >}} If you set neither `tls.sni` nor `tls.verifySubjectAltNames`, only the certificate chain is checked, so any certificate from a publicly trusted CA is accepted.{{< /version >}}{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" >}} If you also set `tls.autoHostSni` or `tls.autoSni`, the proxy sends `tls.sni` only for connections that have no other name to send. If the proxy sends no SNI and `tls.verifySubjectAltNames` is empty, only the certificate chain is checked, so any certificate from a publicly trusted CA is accepted.{{< /version >}} |{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" >}}
   | `tls.autoHostSni` | Sends the hostname of each backend host as the SNI instead of `tls.sni`. For static Backend hosts, including the hosts that a `priorityGroups` Backend gathers, the proxy sends the configured hostname for requests and health checks. For a host without a hostname, such as a Service endpoint, the proxy sends `tls.sni`. If `tls.sni` is not set either, the proxy sends no SNI and does not check the certificate against a name. For a host that is configured by IP address, the proxy sends the IP address, so a check of the certificate against the SNI fails for that host. |
   | `tls.autoSni` | Sends the host of the request, from the `Host` or `:authority` header, as the SNI on new connections to the backend. To send the value of a different request header, set the header name in `tls.autoSni.header`. If the request does not have that header or the header is empty, the host of the request is sent. This setting applies to HTTP traffic only and takes precedence over `tls.autoHostSni` and `tls.sni`. Health checks have no request, so health checks use `tls.autoHostSni` or `tls.sni` instead. If a BackendTLSPolicy is attached to the same backend, `tls.autoSni` is not applied. |
   | `tls.autoSniSanValidation` | Checks the backend certificate against the SNI that the proxy sends. The only valid value is `true`. This field requires `tls.sni`, `tls.autoHostSni`, or `tls.autoSni`. You cannot combine this field with `tls.verifySubjectAltNames` or `tls.insecureSkipVerify`. With `tls.secretRef` or `tls.files`, you must provide a root CA. With `tls.wellKnownCACertificates: System` and no `tls.verifySubjectAltNames`, the proxy makes this check even if you do not set this field. |{{< /version >}}
   {{< /version >}}
   {{% /tab %}}
   {{% tab name="BackendTLSPolicy" %}}
   {{< version include-if="2.1.x,2.2.x,2.3.x" >}}Note that to use the BackendTLSPolicy, you must have the experimental channel of the Kubernetes Gateway API version 1.4 or later.{{< /version >}}
   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.networking.k8s.io/v1
   kind: BackendTLSPolicy
   metadata:
     name: httpbin-org
     namespace: default
   spec:
     targetRefs:
       - name: httpbin-org
         kind: Backend
         group: gateway.kgateway.dev
     validation:
       hostname: httpbin.org
       wellKnownCACertificates: System
   EOF
   ```
   {{% /tab %}}
   {{< /tabs >}}

3. Create an HTTPRoute that rewrites traffic on the `httpbin-external.example` domain to the `httpbin.org` hostname and routes traffic to your Backend.  
   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.networking.k8s.io/v1
   kind: HTTPRoute
   metadata:
     name: httpbin-org
     namespace: default
   spec:
     parentRefs:
     - name: http
       namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
     hostnames:
     - "httpbin-external.example"
     rules:
       - matches:
         - path:
             type: PathPrefix
             value: /anything
         backendRefs:
         - name: httpbin-org
           kind: Backend
           group: gateway.kgateway.dev
         filters:
         - type: URLRewrite
           urlRewrite:
             hostname: httpbin.org
   EOF
   ```

4. Send a request to the `httpbin-external.example` domain. Verify that the host is rewritten to `https://httpbin.org/anything` and that you get back a 200 HTTP response code.  
   
   {{< tabs >}}
   {{% tab name="Cloud Provider LoadBalancer" %}}
   ```sh
   curl -vi http://$INGRESS_GW_ADDRESS:8080/anything -H "host: httpbin-external.example" 
   ```
   {{% /tab %}}
   {{% tab name="Port-forward for local testing" %}}
   ```sh
   curl -vi http://localhost:8080/anything -H "host: httpbin-external.example" 
   ```
   {{% /tab %}}
   {{< /tabs >}}

   Example output: 
   ```console {hl_lines=[1,2,20]}
   < HTTP/1.1 200 OK
   HTTP/1.1 200 OK
   ...
   {
     "args": {}, 
     "data": "", 
     "files": {}, 
     "form": {}, 
     "headers": {
       "Accept": "*/*", 
       "Host": "httpbin.org", 
       "User-Agent": "curl/8.7.1", 
       "X-Amzn-Trace-Id": "Root=1-6881126a-03bfc90450805b9703e66e78", 
       "X-Envoy-Expected-Rq-Timeout-Ms": "15000", 
       "X-Envoy-External-Address": "10.0.15.215"
     }, 
     "json": null, 
     "method": "GET", 
     "origin": "10.0.X.XXX, 3.XXX.XXX.XXX", 
     "url": "https://httpbin.org/anything"
   }
   ```


{{< version exclude-if="2.1.x,2.2.x,2.3.x" >}}
## Other configurations {#other}

Review other configurations.

### TLS settings {#tls-settings}

Restrict the TLS settings that the gateway proxy uses when it originates the upstream TLS connection, such as the key exchange curves, the TLS version range, and the signature algorithms. These settings are useful when your backend requires specific parameters for compliance or security reasons, such as a P-384 ECDSA server certificate that the Envoy default ECDH curve list rejects. If you do not set a parameter, the Envoy default applies.

Set the parameters in the same policy that you created for the TLS connection in this guide. When a backend has both a BackendTLSPolicy and a BackendConfigPolicy, the BackendTLSPolicy takes precedence for TLS and the BackendConfigPolicy TLS settings are ignored.

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}
The following table compares what each policy supports for TLS settings.

| Capability | BackendTLSPolicy | BackendConfigPolicy |
|------------|------------------|---------------------|
| ECDH curves, cipher suites, TLS version range, signature algorithms, and ALPN protocols | Supported through `spec.options` | Supported through `tls.parameters` and `tls.alpnProtocols` |
| Certificate hash verification | Supported through `kgateway.dev/verify-certificate-hash` | Not supported |
| Additional Subject Alternative Name verification | Not supported. The `kgateway.dev/verify-subject-alt-names` option is rejected because `spec.validation.hostname` already sets the required check. | Supported through `tls.verifySubjectAltNames` |
| SNI, skipping verification, client certificates from files, and renegotiation | Not supported | Supported through `tls.sni`, `tls.insecureSkipVerify`, `tls.files`, and `tls.allowRenegotiation` </br></br> The `tls.files` paths must exist in the gateway proxy container, not in the control plane container. |


{{< /version >}}

The following examples update the `nginx-tls-policy` that you created earlier. The values in the examples are illustrative. Adjust them to match what your backend supports.

{{< version include-if="2.4.x" >}}
{{< reuse "kgw-docs/snippets/backend-tls-bcp-parameters.md" >}}

#### Client certificate files {#client-certificate-files}

You can store the TLS certificate, key, and CA files in the gateway proxy container instead of in a Kubernetes secret. Then, use the `tls.files` setting in the BackendConfigPolicy to point to the file paths. Client certificate files require version 2.4.8 or later.

Keep in mind:

* The files must be in the gateway proxy container, not in the control plane container. To add files to the gateway proxy, see [Mount a ConfigMap as a volume]({{< link-hextra path="/setup/customize/configs/#configmap-volume" >}}).
* The control plane does not check the files. Even with [strict validation]({{< link-hextra path="/install/advanced/#strict-validation" >}}), the policy is accepted. If a path is wrong or a file is not valid, the gateway proxy reports the error when the configuration is loaded.

The following example replaces the `secretRef` setting in the `nginx-tls-policy` with file paths. Replace the paths with the paths of the files in your gateway proxy container.

```yaml
kubectl apply -f- <<EOF
apiVersion: gateway.kgateway.dev/v1alpha1
kind: BackendConfigPolicy
metadata:
  name: nginx-tls-policy
  namespace: kgateway-base
spec:
  targetRefs:
  - group: ""
    kind: Service
    name: nginx
  tls:
    sni: "example.com"
    files:
      tlsCertificate: /etc/proxy-certs/tls.crt
      tlsKey: /etc/proxy-certs/tls.key
      rootCA: /etc/ssl/certs/cacerts-custom.crt
EOF
```

{{< reuse "kgw-docs/snippets/review-table.md" >}}

| Setting | Description |
|---------|-------------|
| `tls.files.tlsCertificate` | The path to the client certificate file in the gateway proxy container. If you set this field, you must also set `tls.files.tlsKey`. |
| `tls.files.tlsKey` | The path to the client private key file in the gateway proxy container. If you set this field, you must also set `tls.files.tlsCertificate`. |
| `tls.files.rootCA` | The path to the root CA file in the gateway proxy container. |

You cannot combine `tls.files` with `tls.secretRef`, `tls.insecureSkipVerify`, or `tls.wellKnownCACertificates` in the same policy.
{{< /version >}}

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}
{{< tabs >}}
{{% tab name="BackendConfigPolicy" %}}

{{< reuse "kgw-docs/snippets/backend-tls-bcp-parameters.md" >}}

{{% /tab %}}
{{% tab name="BackendTLSPolicy" %}}

Use `spec.options` in a BackendTLSPolicy resource to set the TLS settings. The options use the same `kgateway.dev/*` keys as Gateway listener TLS options. Each option takes a single string value, with list values separated by commas.

```yaml
kubectl apply -f- <<EOF
apiVersion: gateway.networking.k8s.io/v1
kind: BackendTLSPolicy
metadata:
  namespace: kgateway-base
  name: nginx-tls-policy
  labels:
    app: nginx
spec:
  targetRefs:
  - group: ""
    kind: Service
    name: nginx
  validation:
    hostname: "example.com"
    caCertificateRefs:
    - group: ""
      kind: ConfigMap
      name: ca
  options:
    kgateway.dev/ecdh-curves: "P-384,P-256"
    kgateway.dev/cipher-suites: "TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384"
    kgateway.dev/min-tls-version: "1.2"
    kgateway.dev/max-tls-version: "1.3"
    kgateway.dev/signature-algorithms: "ecdsa_secp256r1_sha256,rsa_pss_rsae_sha256"
    kgateway.dev/alpn-protocols: "http/1.1"
    kgateway.dev/verify-certificate-hash: "<SHA256_CERTIFICATE_HASH>"
EOF
```

{{< reuse "kgw-docs/snippets/review-table.md" >}} For the full list of TLS options, see [TLS listener settings]({{< link-hextra path="/setup/listeners/tls-settings/" >}}).

| Setting | Description |
|---------|-------------|
| `kgateway.dev/ecdh-curves` | A comma-delimited list of key exchange curves for the upstream TLS handshake. If the backend uses a P-384 ECDSA certificate, include `P-384` in this list. |
| `kgateway.dev/cipher-suites` | A comma-delimited list of cipher suites for the upstream TLS handshake. Cipher suites apply to TLS 1.2 and earlier. |
| `kgateway.dev/min-tls-version` | The minimum TLS version for the upstream TLS handshake. If you set this option to `1.3` and omit `kgateway.dev/max-tls-version`, the generated Envoy configuration also uses TLS 1.3 as the maximum. |
| `kgateway.dev/max-tls-version` | The maximum TLS version for the upstream TLS handshake. |
| `kgateway.dev/signature-algorithms` | A comma-delimited list of TLS signature algorithms that the gateway proxy advertises during the upstream TLS handshake. |
| `kgateway.dev/alpn-protocols` | A comma-delimited list of Application-Layer Protocol Negotiation (ALPN) protocols that the gateway proxy offers to the backend. If you do not set this option and the Service port has no `appProtocol`, the proxy negotiates HTTP/2 or HTTP/1.1 through ALPN. For more information, see [HTTP version](#http-version). |
| `kgateway.dev/verify-certificate-hash` | The SHA-256 hash of the backend certificate, in hex format. The backend certificate must match this hash. Replace `<SHA256_CERTIFICATE_HASH>` with the hash of your backend certificate. |

{{% /tab %}}
{{< /tabs >}}

### HTTP version {#http-version}

If you attach a BackendTLSPolicy to a Service and the Service port has no `appProtocol`, the gateway proxy offers HTTP/2 and HTTP/1.1 during the TLS handshake (ALPN) and uses the version that the backend selects. The proxy uses HTTP/2 if the backend supports it. For example, a backend such as an NGINX server that has HTTP/2 enabled on its TLS port is reached over HTTP/2. Previously, the gateway proxy always used HTTP/1.1 for these backends.

To always use HTTP/1.1, set the `appProtocol` of the Service port to `http`. The following example sets the `appProtocol` for the HTTPS port of the NGINX service from this guide, which is the second port of the Service.

```sh
kubectl patch service nginx -n kgateway-base --type='json' \
  -p='[{"op":"add","path":"/spec/ports/1/appProtocol","value":"http"}]'
```

For more information about the `appProtocol` setting, see [HTTP/2 upstream]({{< link-hextra path="/traffic-management/http2/" >}}).
{{< /version >}}

{{< /version >}}

## Cleanup

{{< reuse "kgw-docs/snippets/cleanup.md" >}}

### In-cluster service

{{< tabs >}}
{{% tab name="BackendConfigPolicy" %}}
1. Delete the NGINX server.

   ```yaml
   kubectl delete -f https://raw.githubusercontent.com/kgateway-dev/kgateway/refs/heads/main/test/e2e/features/backendtls/testdata/nginx.yaml
   ```
   
2. Delete the routing resources that you created for the NGINX server.
   
   ```sh
   kubectl -n kgateway-base delete backendconfigpolicy,secret,httproute -l app=nginx
   ```
{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" >}}
3. If you used a CA Secret in a shared namespace, delete the `shared-secrets` namespace. Deleting the namespace also deletes the copied Secret and the ReferenceGrant.

   ```sh
   kubectl delete namespace shared-secrets --ignore-not-found
   ```
{{< /version >}}
{{% /tab %}}
{{% tab name="BackendTLSPolicy" %}}
1. Delete the NGINX server.

   ```yaml
   kubectl delete -f https://raw.githubusercontent.com/kgateway-dev/kgateway/refs/heads/main/test/e2e/features/backendtls/testdata/nginx.yaml
   ```
   
2. Delete the routing resources that you created for the NGINX server.
   
   ```sh
   kubectl -n kgateway-base delete backendtlspolicy,configmap,httproute -l app=nginx
   kubectl delete configmap ca -n kgateway-base --ignore-not-found
   ```

3. If you want to re-create a BackendTLSPolicy after deleting one, restart the control plane.

   **Note**: Due to a [known issue](https://github.com/kgateway-dev/kgateway/issues/11146), if you don't restart the control plane, you might notice requests that fail with a `HTTP/1.1 400 Bad Request` error after creating the new BackendTLSPolicy.

   ```sh
   kubectl rollout restart -n kgateway-system deployment/{{< reuse "kgw-docs/snippets/pod-name.md" >}}
   ```
{{% /tab %}}
{{< /tabs >}}


### External service

Delete the resources that you created. 

{{< tabs >}}
{{% tab name="BackendConfigPolicy" %}}
```sh
kubectl delete httproute httpbin-org
kubectl delete backendconfigpolicy httpbin-org
kubectl delete backend httpbin-org
```
{{% /tab %}}
{{% tab name="BackendTLSPolicy" %}}
```sh
kubectl delete httproute httpbin-org
kubectl delete backendtlspolicy httpbin-org
kubectl delete backend httpbin-org
```
{{% /tab %}}
{{< /tabs >}}



