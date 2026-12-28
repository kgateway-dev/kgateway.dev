---
title: HTTPS
description: Add an HTTPS listener that terminates TLS at the gateway.
weight: 10
---

Create an HTTPS listener on your API gateway. Then, your API gateway listens for secured HTTPS traffic on the specified port and hostname that you configure. 

Starting in version 2.4.9, when HTTPS or TLS listeners share a port, the listener with the most specific matching hostname owns each hostname. For example, an `a.example.com` listener owns `a.example.com`, not a `*.example.com` listener. If a client connects with Server Name Indication (SNI) for a broader HTTPS listener but sends a `Host` header for a more specific listener, the broader listener returns `421 Misdirected Request`. If the port has a listener without a hostname, clients that send no SNI reach that listener and get the same response for the hostnames of the other listeners. To serve a hostname, attach the route to the listener that owns the hostname. Then configure clients to send SNI that matches the `Host` header. For more information, see [Listeners that share a port]({{< link-hextra path="/setup/listeners/overview/#shared-port" >}}).

## Before you begin

{{< reuse "kgw-docs/snippets/cert-prereqs.md" >}}

## Create a TLS certificate

{{< reuse "kgw-docs/snippets/listeners-https-create-cert.md" >}}

## Set up an HTTPS listener {#setup-https}

Set up an HTTPS listener on your Gateway. 


1. Create a gateway resource with an HTTPS listener. {{< reuse "kgw-docs/snippets/agw-gatewayclass-choice.md" >}}

   {{< tabs >}}
   {{% tab name="Gateway listeners" %}}
   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.networking.k8s.io/v1
   kind: Gateway
   metadata:
     name: https
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
     labels:
       example: httpbin-https
   spec:
     gatewayClassName: {{< reuse "kgw-docs/snippets/gatewayclass.md" >}}
     listeners:
     - protocol: HTTPS
       port: 443
       name: https
       tls:
         mode: Terminate
         certificateRefs:
           - name: https
             kind: Secret
       allowedRoutes:
         namespaces:
           from: All
   EOF
   ```

   {{< reuse "kgw-docs/snippets/review-table.md" >}}

   |Setting|Description|
   |---|---|
   |`spec.gatewayClassName`|The name of the Kubernetes GatewayClass that you want to use to configure the Gateway. When you set up {{< reuse "kgw-docs/snippets/kgateway.md" >}}, a default GatewayClass is set up for you. {{< reuse "kgw-docs/snippets/agw-gatewayclass-choice.md" >}} |
   |`spec.listeners`|Configure the listeners for this Gateway. The Gateway can serve HTTPS routes from any namespace. |
   |`spec.listeners.tls.mode`|The TLS mode that you want to use for incoming requests. In this example, HTTPS requests are terminated at the Gateway and the unencrypted request is forwarded to the service in the cluster. |
   |`spec.listeners.tls.certificateRefs`|The Kubernetes secret that holds the TLS certificate and key for the Gateway. The Gateway uses these credentials to establish the TLS connection with a client, and to decrypt incoming HTTPS requests.|

   {{% /tab %}}
   {{% tab name="ListenerSets" %}}

   1. Create a Gateway that enables the attachment of ListenerSets.

      ```yaml
      kubectl apply -f- <<EOF
      apiVersion: gateway.networking.k8s.io/v1
      kind: Gateway
      metadata:
        name: https
        namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
        labels:
          example: httpbin-https
      spec:
        gatewayClassName: {{< reuse "kgw-docs/snippets/gatewayclass.md" >}}
        allowedListeners:
          namespaces:
            from: All        
        listeners:
        - protocol: HTTP
          port: 80
          name: http
          allowedRoutes:
            namespaces:
              from: All
      EOF
      ```

      {{< reuse "kgw-docs/snippets/review-table.md" >}}

      |Setting|Description|
      |---|---|
      |`spec.gatewayClassName`|The name of the Kubernetes GatewayClass that you want to use to configure the Gateway. When you set up {{< reuse "kgw-docs/snippets/kgateway.md" >}}, a default GatewayClass is set up for you. {{< reuse "kgw-docs/snippets/agw-gatewayclass-choice.md" >}} |
      |`spec.allowedListeners`|Enable the attachment of ListenerSets to this Gateway. The example allows listeners from any namespace, which is helpful in multitenant environments. You can also limit the allowed listeners. To limit to listeners in the same namespace as the Gateway, set this value to `Same`. To limit to listeners with a particular label, set this value to `Selector`. |
      |`spec.listeners`| {{< reuse "kgw-docs/snippets/generic-listener.md" >}} In this example, the generic listener is configured on port 80, which differs from port 443 in the ListenerSet that you create later. |

   2. Create a ListenerSet that configures an HTTPS listener for the Gateway.

      ```yaml
      kubectl apply -f- <<EOF
      apiVersion: gateway.networking.k8s.io/v1
      kind: ListenerSet
      metadata:
        name: my-https-listenerset
        namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
        labels:
          example: httpbin-https
      spec:
        parentRef:
          name: https
          namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
          kind: Gateway
          group: gateway.networking.k8s.io
        listeners:
        - protocol: HTTPS
          port: 443
          hostname: https.example.com
          name: https-listener-set
          tls:
            mode: Terminate
            certificateRefs:
              - name: https
                kind: Secret
          allowedRoutes:
            namespaces:
              from: All
      EOF
      ```

      {{< reuse "kgw-docs/snippets/review-table.md" >}}

      |Setting|Description|
      |--|--|
      |`spec.parentRef`|The name of the Gateway to attach the ListenerSet to. |
      |`spec.listeners`|Configure the listeners for this ListenerSet. In this example, you configure an HTTPS gateway that listens for incoming traffic for the `https.example.com` domain on port 443. The gateway can serve HTTP routes from any namespace. |
      |`spec.listeners.tls.mode`|The TLS mode that you want to use for incoming requests. In this example, HTTPS requests are terminated at the gateway and the unencrypted request is forwarded to the service in the cluster. |
      |`spec.listeners.tls.certificateRefs`|The Kubernetes secret that holds the TLS certificate and key for the gateway. The gateway uses these credentials to establish the TLS connection with a client, and to decrypt incoming HTTPS requests.|

   {{% /tab %}}
   {{< /tabs >}}

2. Check the status of the Gateway to make sure that your configuration is accepted. In the output, the Gateway has an `Accepted` condition of `True`. Each listener also has a `Conflicted` condition of `False`, which means that the listener does not conflict with other listeners on the Gateway. 
   ```sh
   kubectl get gateway https -n {{< reuse "kgw-docs/snippets/namespace.md" >}} -o yaml
   ```

3. Create an HTTPRoute resource for the httpbin app that is served by the gateway or ListenerSet that you created.
   
   {{< tabs >}}
   {{% tab name="Gateway listeners" %}}
   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.networking.k8s.io/v1
   kind: HTTPRoute
   metadata:
     name: httpbin-https
     namespace: httpbin
     labels:
       example: httpbin-https
   spec:
     hostnames:
       - https.example.com
     parentRefs:
       - name: https
         namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
     rules:
       - backendRefs:
           - name: httpbin
             port: 8000
   EOF
   ```
   {{% /tab %}}
   {{% tab name="ListenerSets" %}}
   ```yaml
   kubectl apply -f- <<EOF
   apiVersion: gateway.networking.k8s.io/v1
   kind: HTTPRoute
   metadata:
     name: httpbin-https
     namespace: httpbin
     labels:
       example: httpbin-https
   spec:
     parentRefs:
       - name: my-https-listenerset
         namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
         kind: ListenerSet
         group: gateway.networking.k8s.io
     rules:
       - backendRefs:
           - name: httpbin
             port: 8000
   EOF
   ```
   {{% /tab %}}
   {{< /tabs >}}

4. Verify that the HTTPRoute is applied successfully. 
   ```sh
   kubectl get httproute/httpbin-https -n httpbin -o yaml
   ```

   Example output: Notice in the `status` section that the parentRef is either the Gateway or the ListenerSet, depending on how you attached the HTTPRoute.

   ```yaml
   ...
   status:
     parents:
     - conditions:
       - lastTransitionTime: "2025-04-29T20:48:51Z"
         message: ""
         observedGeneration: 3
         reason: Accepted
         status: "True"
         type: Accepted
       - lastTransitionTime: "2025-04-29T20:48:51Z"
         message: ""
         observedGeneration: 3
         reason: ResolvedRefs
         status: "True"
         type: ResolvedRefs
       controllerName: {{< reuse "kgw-docs/snippets/controller-name.md" >}}
     parentRef:
       group: gateway.networking.k8s.io
       kind: Gateway
       name: https
       namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   ```

5. Verify that the listener now has a route attached.

   {{< tabs >}}
   {{% tab name="Gateway listeners" %}}   

   ```sh
   kubectl get gateway -n {{< reuse "kgw-docs/snippets/namespace.md" >}} https -o yaml
   ```

   Example output:

   ```yaml
   ...
   listeners:
   - attachedRoutes: 1
   ```
   {{% /tab %}}
   {{% tab name="ListenerSets" %}}

   ```sh
   kubectl get listenerset -n {{< reuse "kgw-docs/snippets/namespace.md" >}} my-https-listenerset -o yaml
   ```

   Example output:

   ```yaml
   ...
   listeners:
   - attachedRoutes: 1
   ```

   Note that because the HTTPRoute is attached to the ListenerSet, the Gateway does not show the route in its status.

   ```sh
   kubectl get gateway -n {{< reuse "kgw-docs/snippets/namespace.md" >}} https -o yaml
   ```

   Example output:

   ```yaml
   ...
   listeners:
   - attachedRoutes: 0
   ```

   If you create another HTTPRoute that attaches to the Gateway and uses the same listener as the ListenerSet, then the route is reported in the status of both the Gateway (attachedRoutes: 1) and the ListenerSet (attachedRoutes: 2).

   {{% /tab %}}
   {{< /tabs >}}

6. Get the external address of the gateway and save it in an environment variable.
   {{< tabs >}}
   {{% tab name="Cloud Provider LoadBalancer" %}}
   ```sh
   export INGRESS_GW_ADDRESS=$(kubectl get svc -n {{< reuse "kgw-docs/snippets/namespace.md" >}} https -o jsonpath="{.status.loadBalancer.ingress[0]['hostname','ip']}")
   echo $INGRESS_GW_ADDRESS   
   ```
   {{% /tab %}}
   {{% tab name="Port-forward for local testing" %}}
   ```sh
   kubectl port-forward svc/https -n {{< reuse "kgw-docs/snippets/namespace.md" >}} 8443:443
   ```
   {{% /tab %}}
   {{< /tabs >}}

7. Send a request to the httpbin app and verify that you see the TLS handshake and you get back a 200 HTTP response code. 
   {{< tabs >}}
   {{% tab name="Cloud Provider LoadBalancer" %}}
   ```sh
   curl -vi --cacert example_certs/root.crt --resolve "https.example.com:443:${INGRESS_GW_ADDRESS}" https://https.example.com:443/status/200
   ```
   {{% /tab %}}
   {{% tab name="Port-forward for local testing" %}}
   ```sh
   curl -vi --cacert example_certs/root.crt --connect-to https.example.com:443:localhost:8443 https://https.example.com:443/status/200
   ```
   {{% /tab %}}
   {{< /tabs >}}

   Example output: 
   ```
   * ALPN, offering h2
   * ALPN, offering http/1.1
   * successfully set certificate verify locations:
   *  CAfile: /etc/ssl/cert.pem
   *  CApath: none
   * TLSv1.2 (OUT), TLS handshake, Client hello (1):
   * TLSv1.2 (IN), TLS handshake, Server hello (2):
   * TLSv1.2 (IN), TLS handshake, Certificate (11):
   * TLSv1.2 (IN), TLS handshake, Server key exchange (12):
   * TLSv1.2 (IN), TLS handshake, Server finished (14):
   * TLSv1.2 (OUT), TLS handshake, Client key exchange (16):
   * TLSv1.2 (OUT), TLS change cipher, Change cipher spec (1):
   * TLSv1.2 (OUT), TLS handshake, Finished (20):
   * TLSv1.2 (IN), TLS change cipher, Change cipher spec (1):
   * TLSv1.2 (IN), TLS handshake, Finished (20):
   * SSL connection using TLSv1.2 / ECDHE-RSA-CHACHA20-POLY1305
   * ALPN, server accepted to use h2
   * Server certificate:
   *  subject: CN=*.example.com; O=any domain
   *  start date: Nov  5 01:54:04 2023 GMT
   *  expire date: Nov  2 01:54:04 2033 GMT
   *  issuer: O=any domain; CN=*
   *  SSL certificate verify ok.
   * Using HTTP2, server supports multi-use
   * Connection state changed (HTTP/2 confirmed)
   * Copying HTTP/2 data in stream buffer to connection buffer after upgrade: len=0
   * Using Stream ID: 1 (easy handle 0x15200e800)
   * > GET /status/200 HTTP/2
   * > Host: https.example.com
   * > user-agent: curl/7.77.0
   * > accept: */*
   * > 
   * *  Connection state changed (MAX_CONCURRENT_STREAMS == 2147483647)!
   * < HTTP/2 200 
   * HTTP/2 200 
   * ...
   ```

## Cleanup

{{< reuse "kgw-docs/snippets/cleanup.md" >}}

{{< tabs >}}
{{% tab name="Gateway listeners" %}}
```sh
kubectl delete -A gateways,httproutes -l example=httpbin-https
kubectl delete secret -A -l gateway=https
rm -rf example_certs
```
{{% /tab %}}
{{% tab name="ListenerSets" %}}
```sh
kubectl delete -A gateways,httproutes,listenersets -l example=httpbin-https
kubectl delete secret -A -l gateway=https
rm -rf example_certs
```
{{% /tab %}}
{{< /tabs >}}





