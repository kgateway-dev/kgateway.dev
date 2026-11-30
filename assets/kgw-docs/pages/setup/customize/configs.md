Review common proxy customizations that you might want to apply in your environment. The examples use built-in API fields whenever they are available and reserve overlays for settings that have no built-in equivalent. For steps on how to apply these configurations, see [Change proxy settings]({{< link-hextra path="/setup/customize/gateway/" >}}).

## Horizontal Pod Autoscaler (HPA) {#hpa}

Use `horizontalPodAutoscaler` to automatically create an HPA that targets the gateway proxy Deployment. The HPA is only created when this field is present. The `scaleTargetRef` is automatically configured to point to the proxy Deployment.

> [!NOTE]
> Do not set `kube.deployment.replicas` when using an HPA. If a fixed replica count is set, the HPA cannot scale the Deployment.

1. Install the Kubernetes `metrics-server` if it is not already running in your cluster.

   ```sh
   kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
   ```

2. Update your {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}} resource to add a `horizontalPodAutoscaler`. The following example scales the gateway proxy between 2 and 10 replicas based on CPU utilization.

   ```yaml
   kubectl apply --server-side -f- <<'EOF'
   apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
   kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
   metadata:
     name: gw-params
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     kube:
       horizontalPodAutoscaler:
         metadata:
           labels:
             app.kubernetes.io/name: gw-params
         spec:
           minReplicas: 2
           maxReplicas: 10
           metrics:
             - type: Resource
               resource:
                 name: cpu
                 target:
                   type: Utilization
                   averageUtilization: 80
   EOF
   ```

3. Create a Gateway that references your {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}.

   ```yaml
   kubectl apply -f- <<EOF
   kind: Gateway
   apiVersion: gateway.networking.k8s.io/v1
   metadata:
     name: custom
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     gatewayClassName: {{< reuse "kgw-docs/snippets/gatewayclass.md" >}}
     infrastructure:
       parametersRef:
         name: gw-params
         group: {{< reuse "kgw-docs/snippets/trafficpolicy-group.md" >}}
         kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
     listeners:
     - protocol: HTTP
       port: 80
       name: http
       allowedRoutes:
         namespaces:
           from: All
   EOF
   ```

4. Verify that the HPA was created and is targeting the gateway proxy Deployment.

   ```sh
   kubectl get hpa -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
   ```

   Example output:

   ```
   NAME     REFERENCE          TARGETS         MINPODS   MAXPODS   REPLICAS   AGE
   custom   Deployment/custom  <unknown>/80%   2         10        2          30s
   ```

## Vertical Pod Autoscaler (VPA) {#vpa}

Use `verticalPodAutoscaler` to automatically create a VPA that targets the gateway proxy Deployment. The VPA is only created when this field is present. The `targetRef` is automatically configured to point to the proxy Deployment.

> [!NOTE]
> The VPA feature requires the [Kubernetes VPA controller](https://github.com/kubernetes/autoscaler/tree/master/vertical-pod-autoscaler) to be installed in your cluster.

1. Install the VPA controller if it is not already running in your cluster. See the [VPA installation guide](https://github.com/kubernetes/autoscaler/tree/master/vertical-pod-autoscaler#getting-started) for instructions.

2. Update your {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}} resource to add a `verticalPodAutoscaler`. The following example configures the VPA to automatically adjust resource requests in `Auto` mode within defined bounds.

   ```yaml
   kubectl apply --server-side -f- <<'EOF'
   apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
   kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
   metadata:
     name: gw-params
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     kube:
       verticalPodAutoscaler:
         metadata:
           labels:
             app.kubernetes.io/name: gw-params
         spec:
           updatePolicy:
             updateMode: Auto
           resourcePolicy:
             containerPolicies:
               - containerName: "*"
                 minAllowed:
                   cpu: 50m
                   memory: 64Mi
                 maxAllowed:
                   cpu: 2
                   memory: 2Gi
   EOF
   ```

3. Create a Gateway that references your {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}.

   ```yaml
   kubectl apply -f- <<EOF
   kind: Gateway
   apiVersion: gateway.networking.k8s.io/v1
   metadata:
     name: custom
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     gatewayClassName: {{< reuse "kgw-docs/snippets/gatewayclass.md" >}}
     infrastructure:
       parametersRef:
         name: gw-params
         group: {{< reuse "kgw-docs/snippets/trafficpolicy-group.md" >}}
         kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
     listeners:
     - protocol: HTTP
       port: 80
       name: http
       allowedRoutes:
         namespaces:
           from: All
   EOF
   ```

4. Verify that the VPA was created and is targeting the gateway proxy Deployment.

   ```sh
   kubectl get vpa -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
   ```

   Example output:

   ```
   NAME     MODE   CPU   MEM    PROVIDED   AGE
   custom   Auto   50m   64Mi   True       30s
   ```

## Pod Disruption Budget (PDB) {#pdb}

Use `podDisruptionBudget` to automatically create a PDB that targets the gateway proxy Deployment. The PDB is only created when this field is present. The `selector` is automatically configured to match the proxy pods.

The following example ensures that at least one gateway proxy pod remains available during voluntary disruptions such as cluster upgrades.

```yaml
kubectl apply --server-side -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    podDisruptionBudget:
      metadata:
        labels:
          app.kubernetes.io/name: gw-params
      spec:
        minAvailable: 1
EOF
```

## Deployment and pod configuration

Use the built-in `deployment`, `podTemplate`, and `envoyContainer` fields for common Deployment, pod, and proxy-container settings.

### Change deployment replicas {#deployment-replicas}

Set a specific number of replicas for the gateway proxy Deployment with the built-in `deployment.replicas` field.

```yaml
kubectl apply -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    deployment:
      replicas: 3
EOF
```

> [!NOTE]
> Do not set `deployment.replicas` when you use an HPA, because the fixed value conflicts with autoscaling.

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}
### Limit downstream connections {#limit-downstream-connections}

Use `envoyContainer.bootstrap.maxDownstreamConnections` to cap active downstream connections across all Envoy listeners. If you omit the field, Envoy does not set a global downstream connection limit. The value must be between `1` and `9007199254740991`.

> [!IMPORTANT]
> Envoy reads its bootstrap configuration only when it starts. A change to this value updates the proxy ConfigMap, but the running proxy keeps enforcing the previous limit until its pods restart. Restart the proxy after you update the value, as shown in the following steps.

1. Set the limit.
   ```yaml
   kubectl apply -f- <<'EOF'
   apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
   kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
   metadata:
     name: gw-params
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     kube:
       envoyContainer:
         bootstrap:
           maxDownstreamConnections: 5000
   EOF
   ```

2. If the gateway proxy is already running, restart it so that Envoy picks up the new limit. A proxy that you create after you apply the resource starts with the new limit.
   ```sh
   kubectl rollout restart deployment/http -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
   kubectl rollout status deployment/http -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
   ```
{{< /version >}}

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}
### Change the listener drain behavior {#drain-settings}

When a listener is modified or removed, Envoy drains the connections on the old listener. By default, {{< reuse "kgw-docs/snippets/kgateway-capital.md" >}} starts the gateway proxy with `--drain-time-s 60` and `--drain-strategy immediate`. Envoy asks the connections on the old listener to close right away, and force-closes the connections that are still open after 60 seconds.

To change this behavior, set the flags in the `envoyContainer.extraArgs` field. A flag that you set replaces the default. The following example restores the Envoy defaults of 600 seconds and `gradual`, which phases out connections over 10 minutes. If you already use `extraArgs`, add the flags to your list.

```yaml
kubectl apply -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    envoyContainer:
      extraArgs:
        - --drain-time-s
        - "600"
        - --drain-strategy
        - gradual
EOF
```

| Flag | Description |
| -- | -- |
| `--drain-time-s` | The time in seconds that Envoy drains connections on a modified or removed listener. Connections that are still open at the end of this time are force-closed. |
| `--drain-strategy` | How Envoy asks connections to close during the drain time. `immediate` asks all connections to close as soon as the drain starts. `gradual` increases the share of connections that are asked to close until all of them are asked by the end of the drain time. |

For more information, see the [Envoy draining documentation](https://www.envoyproxy.io/docs/envoy/latest/intro/arch_overview/operations/draining) and the [Envoy command line options](https://www.envoyproxy.io/docs/envoy/latest/operations/cli).
{{< /version >}}

### Graceful shutdown of proxy pods {#graceful-shutdown}

When a gateway proxy pod is deleted, such as during a rollout, a scale-down, or a node drain, Envoy exits as soon as it receives the `SIGTERM` signal. Requests that are still in flight at that moment fail. To avoid this, {{< reuse "kgw-docs/snippets/kgateway.md" >}} adds a `preStop` hook to the gateway proxy container by default. The hook gives the proxy time to finish its work before Kubernetes sends `SIGTERM`.

When Kubernetes terminates a gateway proxy pod with the default settings, the following steps happen:

1. Kubernetes marks the pod as terminating and starts to remove it from the endpoints of the gateway proxy Service. Load balancers and kube-proxy can take a few seconds to stop sending new connections to the pod.
2. At the same time, the `preStop` hook sends a `POST` request to the `/healthcheck/fail` endpoint on the Envoy admin port. Envoy keeps serving requests, but its `/ready` endpoint now returns `503` with the body `DRAINING`, so the readiness probe and any external health check on that endpoint fail. Envoy also asks clients to close their keep-alive connections, for example by adding `connection: close` to HTTP/1.1 responses.
3. The hook sleeps for `sleepTimeSeconds` (default `10`). In-flight requests complete during this time.
4. Kubernetes sends `SIGTERM`, and Envoy exits. Connections that are still open, such as long-lived WebSocket or gRPC streams, are closed.

The `terminationGracePeriodSeconds` setting (default `60`) caps the time for the whole sequence, including the `preStop` hook. If the hook is still running when the grace period ends, Kubernetes sends `SIGTERM` anyway, and Envoy exits before the hook finishes. If the container is still running two seconds later, Kubernetes stops it with `SIGKILL`.

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}
The `--drain-time-s` and `--drain-strategy` flags from [Change the listener drain behavior](#drain-settings) apply when a listener is modified or removed. They do not extend the time that a terminating pod keeps serving requests.
{{< /version >}}

Use the `podTemplate.gracefulShutdown` and `podTemplate.terminationGracePeriodSeconds` fields to change these settings.

| Field | Default | Description |
| -- | -- | -- |
| `gracefulShutdown.enabled` | `true` | Add the `preStop` hook to the gateway proxy container. If set to `false`, the hook is removed and Envoy exits as soon as the pod is deleted. |
| `gracefulShutdown.sleepTimeSeconds` | `10` | The time in seconds that the `preStop` hook waits after it fails the health check. A value of `0` is treated as unset, so the hook still waits 10 seconds. To skip the wait, set `enabled` to `false` instead. |
| `terminationGracePeriodSeconds` | `60` | The pod's termination grace period in seconds. Set it higher than `sleepTimeSeconds` so that the hook can finish. A value of `0` is treated as unset, so the Kubernetes default of 30 seconds applies. |

The following example gives in-flight requests 30 seconds to complete and allows up to 90 seconds for the pod to shut down. The steps use the `custom` Gateway from [Change proxy settings]({{< link-hextra path="/setup/customize/gateway/" >}}), which references the `gw-params` resource.

1. Update your {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}} resource to set the graceful shutdown fields.

   ```yaml
   kubectl apply -f- <<'EOF'
   apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
   kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
   metadata:
     name: gw-params
     namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
   spec:
     kube:
       podTemplate:
         terminationGracePeriodSeconds: 90
         gracefulShutdown:
           sleepTimeSeconds: 30
   EOF
   ```

   {{< reuse "kgw-docs/snippets/review-table.md" >}}

   | Setting | Description |
   | -- | -- |
   | `spec.kube.podTemplate.terminationGracePeriodSeconds` | The gateway proxy pod has up to 90 seconds to shut down, including the time of the `preStop` hook. |
   | `spec.kube.podTemplate.gracefulShutdown.sleepTimeSeconds` | The `preStop` hook waits 30 seconds after it fails the health check, so in-flight requests have 30 seconds to complete. |

2. Verify that the gateway proxy Deployment picked up the new settings.

   ```sh
   kubectl get deployment custom -n {{< reuse "kgw-docs/snippets/namespace.md" >}} -o jsonpath='{.spec.template.spec.terminationGracePeriodSeconds}{"\n"}'
   kubectl get deployment custom -n {{< reuse "kgw-docs/snippets/namespace.md" >}} -o jsonpath='{.spec.template.spec.containers[?(@.name=="kgateway-proxy")].lifecycle.preStop.exec.command[2]}{"\n"}'
   ```

   Example output:

   ```console
   90
   wget --post-data "" -O /dev/null 127.0.0.1:19000/healthcheck/fail; sleep 30
   ```

### Image pull secrets {#image-pull-secrets}

Add image pull secrets to pull container images from private registries with the built-in `podTemplate.imagePullSecrets` field.

```yaml
kubectl apply -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    podTemplate:
      imagePullSecrets:
        - name: my-registry-secret
EOF
```

### Pod and node affinity {#pod-scheduling}

Use the built-in `podTemplate` fields to configure node selectors, affinities, tolerations, and topology spread constraints that control where gateway proxy pods are scheduled. The following example uses placeholder node labels. Replace them with labels that your nodes have, or the gateway proxy pod stays in a `Pending` state.

```yaml
kubectl apply -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    podTemplate:
      nodeSelector:
        node-type: gateway
        zone: us-west-1a
      affinity:
        nodeAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            nodeSelectorTerms:
              - matchExpressions:
                  - key: kubernetes.io/arch
                    operator: In
                    values:
                      - amd64
                      - arm64
      tolerations:
        - key: dedicated
          operator: Equal
          value: gateway
          effect: NoSchedule
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: kubernetes.io/hostname
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app.kubernetes.io/name: custom
EOF
```

### Custom pod security context {#security-context}

Configure custom pod security settings with the built-in `podTemplate.securityContext` field. To customize the proxy container security context instead, use `envoyContainer.securityContext`.

```yaml
kubectl apply -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    podTemplate:
      securityContext:
        runAsUser: 1000
        runAsGroup: 2000
        fsGroup: 3000
EOF
```

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}{{< reuse "kgw-docs/pages/setup/customize/security-context-merge.md" >}}{{< /version >}}

### Remove default security contexts for OpenShift {#openshift-security-context}

OpenShift manages security contexts through Security Context Constraints (SCCs). Set the built-in `omitDefaultSecurityContext` field to prevent the control plane from adding default pod and container security contexts, so that OpenShift can assign appropriate values.

```yaml
kubectl apply -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    omitDefaultSecurityContext: true
EOF
```

### Custom labels and annotations {#labels-annotations}

Use `Gateway.spec.infrastructure.labels` and `Gateway.spec.infrastructure.annotations` to add metadata to all managed resources for a Gateway, including the Deployment and pods. Use resource-specific `extraLabels` and `extraAnnotations` fields in {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}} when the metadata must apply to only the pods, Service, or ServiceAccount.

```yaml
kubectl apply -f- <<'EOF'
kind: Gateway
apiVersion: gateway.networking.k8s.io/v1
metadata:
  name: custom
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  gatewayClassName: {{< reuse "kgw-docs/snippets/gatewayclass.md" >}}
  infrastructure:
    labels:
      environment: production
      team: platform
    annotations:
      description: "Production gateway proxy"
    parametersRef:
      name: gw-params
      group: {{< reuse "kgw-docs/snippets/trafficpolicy-group.md" >}}
      kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
  listeners:
    - protocol: HTTP
      port: 80
      name: http
      allowedRoutes:
        namespaces:
          from: All
EOF
```

### Mount a ConfigMap as a volume {#configmap-volume}

Use `podTemplate.extraVolumes` to add a ConfigMap-backed volume and `envoyContainer.extraVolumeMounts` to mount it in the proxy container. The following example mounts a `my-custom-config` ConfigMap. Create the ConfigMap in the same namespace as the gateway proxy before you apply the example.

```yaml
kubectl apply -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    podTemplate:
      extraVolumes:
        - name: custom-config
          configMap:
            name: my-custom-config
    envoyContainer:
      extraVolumeMounts:
        - name: custom-config
          mountPath: /etc/custom-config
          readOnly: true
EOF
```

## Deployment overlays

Use `deploymentOverlay` to apply a strategic merge patch only for Deployment settings that do not have built-in {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}} fields. For details about scalar replacement, map and list merging, deletion directives, and overlay precedence, see [Customization options]({{< link-hextra path="/setup/customize/options/#overlays" >}}).

### Add init containers {#init-containers}

Add init containers that run before the main proxy container starts. Because `initContainers` uses `name` as its strategic merge patch key, this item is appended without replacing any init containers that are already present.

```yaml
kubectl apply --server-side -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    deploymentOverlay:
      spec:
        template:
          spec:
            initContainers:
              - name: initialize-gateway
                image: busybox:{{% version include-if="2.4.x,2.3.x,2.2.x,2.1.x" %}}1.36{{% /version %}}{{% version exclude-if="2.4.x,2.3.x,2.2.x,2.1.x" %}}1.38.0{{% /version %}}
                command: ["sh", "-c", "echo initialization complete"]
EOF
```

### Add sidecar containers {#sidecar-containers}

Add a sidecar container alongside the proxy container. Because `name` is the merge key for the `containers` list, your sidecar is added as a new entry without affecting the generated proxy container.

> [!NOTE]
> For TLS certificate handling, use the built-in `sdsContainer` field instead of adding a custom sidecar.

```yaml
kubectl apply --server-side -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    deploymentOverlay:
      spec:
        template:
          spec:
            containers:
              - name: custom-sidecar
                image: busybox:{{% version include-if="2.4.x,2.3.x,2.2.x,2.1.x" %}}1.36{{% /version %}}{{% version exclude-if="2.4.x,2.3.x,2.2.x,2.1.x" %}}1.38.0{{% /version %}}
                command: ["sh", "-c", "tail -f /dev/null"]
EOF
```

### Change the SDS sidecar's pod-network bind address {#sds-bind-address}

The SDS sidecar binds to `127.0.0.1:8234` by default so the endpoint is reachable only from within its own pod. If you need to reach the SDS sidecar from outside its pod in a trusted environment, override the `SDS_SERVER_ADDRESS` environment variable on the `sds` container to bind to all interfaces instead (`0.0.0.0:8234`). The `sds` container exists only when Istio integration is enabled. Without it, the overlay adds an incomplete container and the Deployment update is rejected. 

```yaml
kubectl apply --server-side -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    deploymentOverlay:
      spec:
        template:
          spec:
            containers:
              - name: sds
                env:
                  - name: SDS_SERVER_ADDRESS
                    value: "0.0.0.0:8234"
EOF
```

> [!CAUTION]
> Changing the pod-network bind address to all interfaces exposes the SDS endpoint to any pod on the cluster network. Enable this feature only in a trusted environment.

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}
### Run the proxy with hostNetwork {#host-network-ports}

The proxy Deployment does not list Gateway and ListenerSet listener ports, such as `listener-8080`, as container ports. Only `http-monitoring` (9091) remains, when stats are enabled.

If you set `hostNetwork` in a deployment overlay, the proxy uses the network of the node, and each container port also acts as a host port. The scheduler does not place two pods that use the same host port on one node. Keep the following considerations in mind.

* **DNS policy**: The proxy connects to the control plane by the DNS name of the control plane Service, which ends in `.svc.cluster.local`. A pod with `hostNetwork` uses the DNS settings of the node by default, and the node cannot resolve in-cluster names. As a result, the proxy cannot reach the control plane and never becomes ready. Set `dnsPolicy: ClusterFirstWithHostNet` in the overlay so that the pod uses the DNS of the cluster, even though it uses the network of the node.
* **Listener ports below 1024**: If a Gateway listener uses a port below 1024, such as `80`, the generated pod security context includes the `net.ipv4.ip_unprivileged_port_start` sysctl. This sysctl lets the proxy bind the port without root privileges. Kubernetes rejects this sysctl in a pod with `hostNetwork`, so the proxy Deployment is not updated and keeps its previous settings. For a proxy that uses the network of the node, use listener ports of 1024 or higher.
* **Two proxies on one node**: Two proxies on the same node conflict on the ports that they bind, such as the Envoy admin port `19000`. The second proxy fails to start with an error such as `cannot bind '127.0.0.1:19000': Address already in use`.
  * **Stats enabled (default)**: Each proxy has the `http-monitoring` container port 9091, so the scheduler already keeps the proxies on different nodes.
  * **Stats disabled**: Nothing keeps the proxies apart, and the scheduler can place both on one node. To keep proxies that use the same listener ports on different nodes, add your Gateway's listener ports as container ports in the overlay.

The following example sets `hostNetwork` and the DNS policy for the proxy pod, and adds port 8080 as a container port to the proxy container. The existing container ports, such as `http-monitoring`, are kept. If you disable stats, add one container port for each listener port of your Gateway.

```yaml
kubectl apply --server-side -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    deploymentOverlay:
      spec:
        template:
          spec:
            hostNetwork: true
            dnsPolicy: ClusterFirstWithHostNet
            containers:
              - name: kgateway-proxy
                ports:
                  - containerPort: 8080
                    protocol: TCP
EOF
```
{{< /version >}}

### Replace all volumes {#replace-volumes}

Use `$patch: replace` to take full control of the pod volume list instead of merging additional volumes with `podTemplate.extraVolumes`. Place `$patch: replace` as a separate list item before the actual volumes.

```yaml
kubectl apply --server-side -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    deploymentOverlay:
      spec:
        template:
          spec:
            volumes:
              - $patch: replace
              - name: custom-config
                configMap:
                  name: my-custom-config
EOF
```

> [!CAUTION]
> Replacing all volumes removes volumes that are generated by the control plane, such as `envoy-config` and `xds-token`. If the proxy container still mounts a volume that your list leaves out, Kubernetes rejects the Deployment update. A production replacement must re-declare every generated volume that the proxy requires. If you only need to add volumes, use `podTemplate.extraVolumes` instead.

## Service configuration

Use the built-in `service` fields for Service settings. Use `Gateway.spec.addresses` for a static load-balancer address.

### Add service annotations {#service-annotations}

Add annotations to the proxy Service with `service.extraAnnotations`. A common use case is adding cloud provider-specific load-balancer configuration.

```yaml
kubectl apply -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    service:
      extraAnnotations:
        service.beta.kubernetes.io/aws-load-balancer-type: "nlb"
EOF
```

### Static IP for LoadBalancer {#static-ip}

Assign a static IP address to the Service that exposes the gateway proxy with `Gateway.spec.addresses`.

```yaml
kubectl apply -f- <<'EOF'
kind: Gateway
apiVersion: gateway.networking.k8s.io/v1
metadata:
  name: custom
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  gatewayClassName: {{< reuse "kgw-docs/snippets/gatewayclass.md" >}}
  addresses:
    - type: IPAddress
      value: 203.0.113.10
  listeners:
    - protocol: HTTP
      port: 80
      name: http
      allowedRoutes:
        namespaces:
          from: All
EOF
```

{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x" >}}
### Proxy Service IP families {#proxy-service-ip-families}

Use `service.ipFamilyPolicy` and `service.ipFamilies` to control whether the Service that exposes the gateway proxy gets IPv4 addresses, IPv6 addresses, or both. If you omit these fields, Kubernetes uses the cluster default. For more information, see the [Kubernetes dual-stack Service documentation](https://kubernetes.io/docs/concepts/services-networking/dual-stack/). These fields are experimental and might change in future releases.

| Field | Description |
| -- | -- |
| `ipFamilyPolicy` | Whether the Service gets one or two address families. `SingleStack` allocates one family. `PreferDualStack` allocates two families when the cluster has dual-stack configured, and falls back to one family when it does not. `RequireDualStack` fails the allocation unless two families are available. |
| `ipFamilies` | Up to two address families, `IPv4` or `IPv6`, in order of preference. The first entry is the primary family. The families that you request must be configured on the cluster. The field is honored only for Services that allocate a cluster IP. |

The following example requires a dual-stack Service and makes IPv6 the primary family. If the cluster does not support dual-stack, Kubernetes fails the allocation and the Service is not created.

```yaml
kubectl apply -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    service:
      type: LoadBalancer
      ipFamilyPolicy: RequireDualStack
      ipFamilies:
        - IPv6
        - IPv4
EOF
```

> [!WARNING]
> Kubernetes does not allow the first `ipFamilies` entry to change on an existing Service. This includes setting `ipFamilies` on a Gateway whose Service already uses a different primary family. When Kubernetes rejects the change, the control plane stops updating the proxy Service and the resources that it applies after the Service, such as the Gateway Deployment. To change the primary family, delete the proxy Service or recreate the Gateway. Kubernetes assigns new cluster and LoadBalancer addresses to the Service. You can add or remove the second family without recreating the Service.
{{< /version >}}

### LoadBalancer source IP ranges {#load-balancer-source-ranges}

Set up an allowlist with `service.loadBalancerSourceRanges` to restrict which source client IPs can connect to the LoadBalancer Service that exposes the gateway proxy.

```yaml
kubectl apply -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    service:
      type: LoadBalancer
      loadBalancerSourceRanges:
        - 10.0.0.0/8
        - 192.168.0.0/16
EOF
```

### AWS EKS load balancer annotations {#aws-eks-annotations}

Configure AWS-specific load-balancer features with `service.extraAnnotations`.

```yaml
kubectl apply -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    service:
      extraAnnotations:
        # Use Network Load Balancer instead of Classic
        service.beta.kubernetes.io/aws-load-balancer-type: "nlb"
        # Make it internal (no public IP)
        service.beta.kubernetes.io/aws-load-balancer-internal: "true"
        # Enable cross-zone load balancing
        service.beta.kubernetes.io/aws-load-balancer-cross-zone-load-balancing-enabled: "true"
        # Specify subnets
        service.beta.kubernetes.io/aws-load-balancer-subnets: "subnet-abc123,subnet-def456"
EOF
```

### GKE service annotations {#gke-annotations}

Configure GKE-specific features such as Regional Backend Services and reserved IP addresses with `service.extraAnnotations`.

```yaml
kubectl apply -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    service:
      extraAnnotations:
        # Enable Regional Backend Services for better load balancing
        cloud.google.com/l4-rbs: "enabled"
        # Use pre-reserved static IPs
        networking.gke.io/load-balancer-ip-addresses: "my-v4-ip,my-v6-ip"
        # Specify the subnet for internal load balancers
        networking.gke.io/load-balancer-subnet: "my-subnet"
EOF
```

### Azure AKS load balancer annotations {#azure-aks-annotations}

Configure Azure-specific load-balancer features with `service.extraAnnotations`.

```yaml
kubectl apply -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    service:
      extraAnnotations:
        # Make it internal
        service.beta.kubernetes.io/azure-load-balancer-internal: "true"
        # Specify resource group for the load balancer
        service.beta.kubernetes.io/azure-load-balancer-resource-group: "my-resource-group"
EOF
```

## ServiceAccount configuration

Use the built-in `serviceAccount` field for ServiceAccount settings.

### ServiceAccount annotations for IAM {#sa-iam-annotations}

Add annotations with `serviceAccount.extraAnnotations` for cloud provider IAM integrations such as AWS IRSA or GKE Workload Identity.

```yaml
kubectl apply -f- <<'EOF'
apiVersion: {{< reuse "kgw-docs/snippets/trafficpolicy-apiversion.md" >}}
kind: {{< reuse "kgw-docs/snippets/gatewayparameters.md" >}}
metadata:
  name: gw-params
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  kube:
    serviceAccount:
      extraAnnotations:
        # AWS IRSA
        eks.amazonaws.com/role-arn: "arn:aws:iam::123456789012:role/gateway-role"
        # Or GKE Workload Identity
        # iam.gke.io/gcp-service-account: "gateway@my-project.iam.gserviceaccount.com"
EOF
```
