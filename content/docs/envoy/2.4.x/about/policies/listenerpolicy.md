---
title: ListenerPolicy
weight: 10
description: You can use a ListenerPolicy resource to attach policies to all gateway listeners. 
---

You can use a ListenerPolicy resource to attach policies to all gateway listeners.

## Policy attachment {#policy-attachment-listeneroption}
 <!--

Learn more about how you can attach policies to gateway listeners.  

### Option 1: Attach the policy to all listeners on the gateway (`targetRefs`) -->

### All listeners on a gateway

You can apply a policy to all the listeners that are defined on the gateway by using the `spec.targetRefs` section in the ListenerPolicy resource. 

The following ListenerPolicy resource sets a per-connection buffer limit and applies this policy to a Gateway resource that is named `http`.

```yaml {hl_lines=[8,9,10,11]}
kubectl apply -f- <<EOF
apiVersion: gateway.kgateway.dev/v1alpha1
kind: ListenerPolicy
metadata:
  name: bufferlimits
  namespace: kgateway-system
spec:
  targetRefs:
  - group: gateway.networking.k8s.io
    kind: Gateway
    name: http
  default:
    perConnectionBufferLimitBytes: 1024
EOF
```

### Specific port

Instead of attaching a policy to all the listeners that are defined on the gateway, you can target a particular port by using the `spec.perPort` field in the ListenerPolicy resource. 

The following Gateway resource defines two listeners, an HTTP (`http`) and HTTPS (`https`) listener. 

```yaml {hl_lines=[9,16]}
kind: Gateway
apiVersion: gateway.networking.k8s.io/v1
metadata:
  name: http
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  gatewayClassName: {{< reuse "kgw-docs/snippets/gatewayclass.md" >}}
  listeners:
  - name: http
    protocol: HTTP
    port: 8080
    allowedRoutes:
      namespaces:
        from: All
    hostname: www.example.com
  - name: https
    port: 443
    protocol: HTTPS
    hostname: https.example.com
    tls:
      mode: Terminate
      certificateRefs:
        - name: https
          kind: Secret
    allowedRoutes:
      namespaces:
        from: All
```

To apply the policy to only the `https` listener, you specify the port in the `spec.perPort` field in the ListenerPolicy resource as shown in the following example. 

```yaml {hl_lines=[11,12,13]}
apiVersion: gateway.kgateway.dev/v1alpha1
kind: ListenerPolicy
metadata:
  name: buffer-limits
  namespace: kgateway-system
spec:
  targetRefs:
  - group: gateway.networking.k8s.io
    kind: Gateway
    name: http
  perPort: 
    - port: 443
      listener: 
        perConnectionBufferLimitBytes: 1024
```

Within one ListenerPolicy resource, a `spec.perPort` entry replaces that resource's `spec.default` settings for the matching port. Other ListenerPolicy or HTTPListenerPolicy resources that also apply to the port can still contribute default settings. If those policies set the same field, policy precedence selects only one value.

## Conflicting policies

If you create multiple ListenerPolicy resources that define the same type of top-level policy, and attach them to the same gateway by using the `targetRefs` option, only the ListenerPolicy that was first created is enforced. Any subsequent ListenerPolicy resources are ignored.

<!--

> [!NOTE]
> You cannot attach multiple ListenerPolicy resources to the same listener, *even if* they define different top-level policies. To add multiple policies, define them in the same ListenerPolicy resource.

In the following image, you want to attach two ListenerPolicy resources to the HTTP listener. One adds an access logging policy and the other one defines connection buffer limits. Because only one ListenerPolicy can be attached to a gateway listener via `targetRefs` at any given time, only the policy that is created first is enforced (policy 1). 

{{< reuse-image src="img/policy-ov-multiple-listeneroption.svg" width="800" >}}
-->
