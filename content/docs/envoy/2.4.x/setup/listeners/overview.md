---
title: Listener overview
weight: 5
description: Compare inline Gateway listeners and ListenerSet listeners and learn how to configure each.
---
Set up listeners on your API Gateway. A listener configures how your API Gateway accepts and processes incoming requests.

In the Kubernetes Gateway API, you can create listeners in two main ways:

* Inline as part of the Gateway resource.
* As a separate resource called a ListenerSet.

## Inline on the Gateway {#inline}

A common, simple approach is to write the listener inline on the Gateway resource. You have the flexibility to write different protocols, ports, and even TLS certificates. Each listener can specify its own hostname, or inherit the hostname of the Gateway. Gateways support up to 64 listeners.

Most examples in both the {{< reuse "kgw-docs/snippets/kgateway.md" >}} and Kubernetes Gateway API docs use the inline approach.

## ListenerSets {#listenersets}

With ListenerSets, you can group together listeners that have their own unique configuration, such as different protocols, ports, hostnames, or TLS settings. Then, the ListenerSet refers to a Gateway, which can be in a different namespace than the ListenerSet. The same Gateway can also have multiple ListenerSets.

Similar to Gateways, ListenerSets can have a maximum of 64 listeners. However, because you can attach multiple ListenerSets to a single Gateway, now a single Gateway can have more than 64 listeners. Keep in mind that more listeners can impact how long it takes to propagate configuration changes on the Gateway. If you have more than 1,000 listeners, consider attaching ListenerSets to multiple Gateways.

### ListenerSet use cases {#listenerset-use-cases}

As such, you might use ListenerSets for the following advantages:

- **Multitenancy**: You can let different teams create their own ListenerSets, but share the same Gateway and backing load balancing infrastructure.
- **Inheritance**: Because ListenerSets inherit routes and policies from the Gateway, you can standardize the configuration of listeners across a multitenant environment. Teams still have the flexibility to overwrite settings in the ListenerSet.
- **Large scale deployments**: By using ListenerSets, Gateways can have more than 64 listeners attached. Teams can also share the same ListenerSet configuration to avoid duplication.
- **Certificates for more listeners per gateway**: Because you can now have more than 64 listeners per Gateway, a single Gateway can forward secured traffic to more backends that might have their own certificates. This approach aligns with projects that might require service-level certificates, such as Istio Ambient Mesh or Knative.

The following diagram presents a simple illustration of how ListenerSets can help you decentralize route configuration in a multitenant environment at scale.

* Team 1 and Team 2 each manage their own Service and HTTPRoute resources within their respective namespaces.
* Each HTTPRoute refers to a namespace-local ListenerSet. This way, each team controls how their routes are exposed, such as the protocol, port, and TLS certificate settings.
* The ListenerSets from both teams share a common Gateway in a separate namespace. A separate Gateway team can setup and manage centralized infrastructure or enforce policies as appropriate.


```mermaid
flowchart TD

  subgraph team1 namespace
    SVC1[Services]
    HR1[HTTPRoutes]
    LS1[ListenerSet]
  end

  subgraph team2 namespace
    SVC2[Services]
    HR2[HTTPRoutes]
    LS2[ListenerSet]
  end

  subgraph shared namespace
    GW[Gateway]
  end

  HR1 -- "parentRef" --> LS1
  LS1 -- "parentRef" --> GW
  HR1 -- "backendRef" --> SVC1

  HR2 -- "parentRef" --> LS2
  LS2 -- "parentRef" --> GW
  HR2 -- "backendRef" --> SVC2
```

### More information {#more-info}

The listener setup guides in this section include tabs for examples of using both the inline and ListenerSet approaches.

For more information about ListenerSets, see the [Kubernetes Gateway API docs](https://gateway-api.sigs.k8s.io/geps/gep-1713/).

## Listeners that share a port {#shared-port}

Starting in version 2.4.9, HTTPS and TLS listeners that share a port follow one rule for hostnames. Each hostname belongs to the listener with the most specific hostname that matches the hostname. For example, a Gateway has one listener for `*.example.com` and another listener for `a.example.com` on port 443. The `a.example.com` listener owns `a.example.com`. The `*.example.com` listener owns every other subdomain of `example.com`. The rule also applies to listeners from ListenerSets that attach to the Gateway.

The gateway proxy selects a listener by the Server Name Indication (SNI) in the TLS handshake. Then, the gateway proxy selects a route by the `Host` header of each request. When the SNI and the `Host` header belong to different listeners, the gateway proxy responds as shown in the following table.

| Request | Response |
|--|--|
| The SNI selects a broader listener. The `Host` header names the hostname of a more specific listener. For example, the SNI is `www.example.com` and the `Host` header is `a.example.com`. | `421 Misdirected Request`. Clients such as browsers retry the request on a new connection that sends the matching SNI. |
| The client sends no SNI. The request reaches the listener on the port that has no hostname. The `Host` header names the hostname of another listener. | `421 Misdirected Request`. |
| The `Host` header names a hostname outside the hostname of the selected listener. For example, the SNI is `httpbin.example.com` and the `Host` header is `petstore.example.com`. | `404 Not Found`. A `421` response for this case is not implemented yet. |

The gateway proxy also closes connections for the hostname of a listener that cannot serve the hostname. A broader listener no longer serves the connections for that hostname. Connections are closed in the following cases:

* The TLS configuration of an HTTPS listener cannot be loaded, such as when the certificate Secret or the client CA is missing.
* A TLS listener has no TLSRoute that is programmed. For example, you create the listener before you create the TLSRoute.
* The TLSRoutes of a TLS listener cover only part of the listener hostname. Connections for the rest of the hostname are closed.

To keep serving each hostname, follow these practices:

* Check that every HTTPS and TLS listener reports the `Programmed` condition as `True`.
* Attach each route to the listener that owns the route hostname.
* Configure clients and load balancers to send an SNI that matches the `Host` header. A load balancer that connects with a fixed SNI and forwards different `Host` headers gets `421 Misdirected Request` for the hostnames of more specific listeners.
