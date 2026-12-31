{{% version include-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" %}}
Use the `clientCertificateValidation` setting in a ListenerPolicy to validate client certificates for a single listener. The setting overrides the FrontendTLS validation configuration of the Gateway for that listener only. Listeners that are not targeted by a ListenerPolicy continue to use the `default` or `perPort` configuration of the Gateway.
{{% /version %}}
{{% version include-if="2.3.x,2.4.x,2.5.x" %}}
> [!CAUTION]
> In this version, `clientCertificateValidation` is enforced only by a ListenerPolicy that sets `targetRefs.sectionName`. A policy that targets the whole Gateway reports `Accepted`, but clients without a certificate are not rejected. Set `sectionName` for each listener that requires client certificates.
{{% /version %}}
{{% version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" %}}
Use the `clientCertificateValidation` setting in a ListenerPolicy to validate client certificates for one listener or for all TLS-terminating listeners on a Gateway.

* To apply the policy to one listener, set `targetRefs.sectionName`.
* To apply the policy to all TLS-terminating listeners on the Gateway, including listeners from attached ListenerSets, omit `sectionName` or select the Gateway with `targetSelectors`.

A ListenerPolicy replaces the FrontendTLS `default` and `perPort` validation of the Gateway on the listeners that the policy applies to. If a listener has its own policy with `clientCertificateValidation`, that policy replaces the Gateway-wide policy for the listener. The two policies are not merged. For example, a Gateway-wide `Require` policy and a listener `Optional` policy result in `Optional` for that listener.

A ListenerPolicy with an error in any setting, such as an access log `backendRef` that does not exist, reports `Accepted=False`. If that policy sets `clientCertificateValidation.mode: Optional`, the policy does not replace any validation. The listener keeps the validation from the lower-precedence source, such as a Gateway-wide ListenerPolicy or the `spec.tls.frontend` setting of the Gateway. As a result, a policy with errors cannot remove a client certificate requirement. A policy with `Accepted=False` that sets `mode: Require` still applies to the listener.
{{% /version %}}

The FrontendTLS `default` and `perPort` configurations apply at the port level. When multiple listeners share the same port, the CA certificates of that port are combined into a single trust pool. As a result, any client certificate that is signed by any of these CAs is valid for every listener on that port. To give each listener its own trust boundary, target a single listener with `sectionName`. The gateway selects the listener, and therefore the CA, by using the [Server Name Indication (SNI)]({{< link-hextra path="/setup/listeners/sni/" >}}) that the client sends in the TLS handshake.

Per-listener trust boundaries are common in multi-tenant environments where each tenant has its own hostname and CA but all tenants share one Gateway and one load balancer.

{{% version include-if="2.1.x,2.2.x,2.3.x" %}}
> [!IMPORTANT]
> Per-listener validation can be bypassed when a wildcard listener, such as `*.example.com`, overlaps a more specific hostname, such as `a.example.com`, on the same port. Because TLS connections to a port can be coalesced, a client that is validated against the CA of the wildcard listener can reuse that connection to reach the more specific listener. Use per-listener validation only if the hostnames of the listeners on a port do not overlap. For more information, see [GEP-91](https://gateway-api.sigs.k8s.io/geps/gep-91/) and [GEP-3567](https://github.com/kubernetes-sigs/gateway-api/issues/3567).
{{% /version %}}
{{% version include-if="2.4.x" %}}
> [!IMPORTANT]
> In versions earlier than 2.4.9, per-listener validation can be bypassed when a wildcard listener, such as `*.example.com`, overlaps a more specific hostname, such as `a.example.com`, on the same port. Because TLS connections to a port can be coalesced, a client that is validated against the CA of the wildcard listener can reuse the same connection to reach the more specific listener. Upgrade to version 2.4.9 or later. Otherwise, use per-listener validation only if the hostnames of the listeners on a port do not overlap. For more information, see [GEP-91](https://gateway-api.sigs.k8s.io/geps/gep-91/) and [GEP-3567](https://github.com/kubernetes-sigs/gateway-api/issues/3567).
{{% /version %}}
{{% version include-if="2.5.x" %}}
> [!IMPORTANT]
> In versions earlier than 2.5.3, per-listener validation can be bypassed when a wildcard listener, such as `*.example.com`, overlaps a more specific hostname, such as `a.example.com`, on the same port. Because TLS connections to a port can be coalesced, a client that is validated against the CA of the wildcard listener can reuse the same connection to reach the more specific listener. Upgrade to version 2.5.3 or later. Otherwise, use per-listener validation only if the hostnames of the listeners on a port do not overlap. For more information, see [GEP-91](https://gateway-api.sigs.k8s.io/geps/gep-91/) and [GEP-3567](https://github.com/kubernetes-sigs/gateway-api/issues/3567).
{{% /version %}}
{{% version exclude-if="2.1.x,2.2.x,2.3.x" %}}
When listener hostnames overlap on the same port, the listener with the most specific hostname owns the route hostname. For example, an `a.example.com` listener owns `a.example.com`, not a `*.example.com` listener. A client can reuse a connection that the `*.example.com` listener accepted to send a request with an `a.example.com` `Host` header. The `*.example.com` listener returns `421 Misdirected Request` for that request instead of serving the request without the client CA of the `a.example.com` listener. Browsers retry the request on a new connection with Server Name Indication (SNI) that matches the `Host` header. The new connection reaches the `a.example.com` listener and its client CA.

A listener whose server certificate or client CA cannot be loaded does not fall back to a broader listener. Connections for the hostname of the failed listener are closed. Before you rely on per-listener validation, check that every HTTPS listener on the port reports `Programmed=True`.
{{% /version %}}
