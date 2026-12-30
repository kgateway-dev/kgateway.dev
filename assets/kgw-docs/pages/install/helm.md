In this installation guide, you install the {{< reuse "/kgw-docs/snippets/kgateway.md" >}} {{< gloss "Control Plane" >}}control plane{{< /gloss >}} in a Kubernetes cluster by using [Helm](https://helm.sh/). Helm is a popular package manager for Kubernetes configuration files. This approach is flexible for adopting to your own command line, continuous delivery, or other workflows.

As part of the default control plane installation, you enable the Envoy-based {{< reuse "/kgw-docs/snippets/kgateway.md" >}} data plane.

## Before you begin

1. Create or use an existing Kubernetes cluster. 
2. Install the following command-line tools.
   * [`kubectl`](https://kubernetes.io/docs/tasks/tools/#kubectl), the Kubernetes command line tool. Download the `kubectl` version that is within one minor version of the Kubernetes clusters you plan to use.
   * [`helm`](https://helm.sh/docs/intro/install/), the Kubernetes package manager.

## Install

Install the {{< reuse "/kgw-docs/snippets/kgateway.md" >}} control plane by using Helm.

1. Install the custom resources of the {{< reuse "kgw-docs/snippets/k8s-gateway-api-name.md" >}} version {{< reuse "kgw-docs/versions/k8s-gw-version.md" >}}.
   {{< tabs >}}
   {{% tab name="Standard" %}}
   ```sh
   kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v{{< reuse "kgw-docs/versions/k8s-gw-version.md" >}}/standard-install.yaml
   ```
   {{% /tab %}}
   {{% tab name="Experimental" %}}
   CRDs in the experimental channel are required to use some experimental features in the Gateway API. Guides that require experimental CRDs note this requirement in their prerequisites.
   ```sh
   kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v{{< reuse "kgw-docs/versions/k8s-gw-version.md" >}}/experimental-install.yaml
   ```
   {{% /tab %}}
   {{< /tabs >}}
   Example output: 
   ```console
   customresourcedefinition.apiextensions.k8s.io/gatewayclasses.gateway.networking.k8s.io created
   customresourcedefinition.apiextensions.k8s.io/gateways.gateway.networking.k8s.io created
   customresourcedefinition.apiextensions.k8s.io/httproutes.gateway.networking.k8s.io created
   customresourcedefinition.apiextensions.k8s.io/referencegrants.gateway.networking.k8s.io created
   customresourcedefinition.apiextensions.k8s.io/grpcroutes.gateway.networking.k8s.io created
   ```

2. Apply the {{< reuse "/kgw-docs/snippets/kgateway.md" >}} CRDs for the upgrade version.

   {{< tabs >}}
   {{% tab name="Helm" %}}
   1. **Optional**: To check the CRDs locally, download the CRDs to a `helm` directory.

      ```sh
      helm template --version {{< reuse "kgw-docs/versions/helm-version-flag.md" >}} {{< reuse "/kgw-docs/snippets/helm-kgateway-crds.md" >}} oci://{{< reuse "/kgw-docs/snippets/helm-path.md" >}}/charts/{{< reuse "/kgw-docs/snippets/helm-kgateway-crds.md" >}} --output-dir ./helm
      ```

   2. Deploy the {{< reuse "/kgw-docs/snippets/kgateway.md" >}} CRDs by using Helm. This command creates the {{< reuse "kgw-docs/snippets/namespace.md" >}} namespace and creates the {{< reuse "/kgw-docs/snippets/kgateway.md" >}} CRDs in the cluster.
      ```sh
      helm upgrade -i --create-namespace \
        --namespace {{< reuse "kgw-docs/snippets/namespace.md" >}} \
        --version {{< reuse "kgw-docs/versions/helm-version-flag.md" >}} {{< reuse "/kgw-docs/snippets/helm-kgateway-crds.md" >}} oci://{{< reuse "/kgw-docs/snippets/helm-path.md" >}}/charts/{{< reuse "/kgw-docs/snippets/helm-kgateway-crds.md" >}} 
      ```
   {{% /tab %}}
   {{% tab name="kubectl" %}}
   If you prefer not to use Helm, you can apply the CRD manifests directly with `kubectl`. This creates the CRDs in your cluster, but does not create the {{< reuse "kgw-docs/snippets/namespace.md" >}} namespace for you, so be sure to create it first.
   ```sh
   kubectl create namespace {{< reuse "kgw-docs/snippets/namespace.md" >}}
   for crd in backendconfigpolicies backends directresponses gatewayextensions gatewayparameters listenerpolicies trafficpolicies; do
     kubectl apply -f https://raw.githubusercontent.com/kgateway-dev/kgateway/{{< reuse "kgw-docs/versions/github-branch.md" >}}/install/helm/kgateway-crds/templates/gateway.kgateway.dev_$crd.yaml
   done
   ```
   {{% /tab %}}
   {{< /tabs >}}

3. Install the {{< reuse "/kgw-docs/snippets/kgateway.md" >}} Helm chart.

   1. **Optional**: Pull and inspect the {{< reuse "/kgw-docs/snippets/kgateway.md" >}} Helm chart values before installation. You might want to update the Helm chart values files to customize the installation. For example, you might change the namespace, update the resource limits and requests, or enable extensions such as for AI. For more information, see [Advanced settings](../advanced).

      ```sh
      helm pull oci://{{< reuse "/kgw-docs/snippets/helm-path.md" >}}/charts/{{< reuse "/kgw-docs/snippets/helm-kgateway.md" >}} --version {{< reuse "kgw-docs/versions/helm-version-flag.md" >}}

      tar -xvf {{< reuse "/kgw-docs/snippets/helm-kgateway.md" >}}-{{< reuse "kgw-docs/versions/helm-version-flag.md" >}}.tgz

      open {{< reuse "/kgw-docs/snippets/helm-kgateway.md" >}}/values.yaml
      ```
      
   2. Install {{< reuse "/kgw-docs/snippets/kgateway.md" >}} control plane by using Helm. If you modified the `values.yaml` file with custom installation values, add the `-f {{< reuse "/kgw-docs/snippets/helm-kgateway.md" >}}/values.yaml` flag.
      
      {{< tabs >}}
{{% tab name="Basic installation" %}}
{{< version include-if="2.2.x,2.3.x,2.4.x" >}}Note: Experimental Gateway API features such as TCPRoutes are enabled by default in kgateway 2.2 and later. For more information, see [Experimental Gateway API features](../advanced/#experimental-gateway-api-features).{{< /version >}}{{< version include-if="2.5.x,2.6.x" >}}Note: Experimental Gateway API features, such as the legacy `XListenerSet` resource, are enabled by default. For more information, see [Experimental Gateway API features](../advanced/#experimental-gateway-api-features).{{< /version >}}
```sh
{{< reuse "kgw-docs/snippets/helm-install-command.md" >}}
```
{{% /tab %}}
{{% tab name="Custom values file" %}}
```sh
{{< reuse "kgw-docs/snippets/helm-install-command.md" >}} \
-f {{< reuse "/kgw-docs/snippets/helm-kgateway.md" >}}/values.yaml
```
{{% /tab %}}
{{% tab name="Development" %}}
When using the development build v{{< reuse "kgw-docs/versions/patch-dev.md" >}}, add the `--set controller.image.pullPolicy=Always` option to ensure you get the latest image. Alternatively, you can specify the exact image digest.
```sh
helm upgrade -i -n {{< reuse "kgw-docs/snippets/namespace.md" >}} {{< reuse "/kgw-docs/snippets/helm-kgateway.md" >}} oci://{{< reuse "/kgw-docs/snippets/helm-path.md" >}}/charts/{{< reuse "/kgw-docs/snippets/helm-kgateway.md" >}} \
--version v{{< reuse "kgw-docs/versions/patch-dev.md" >}} \
--set controller.image.pullPolicy=Always
```
{{% /tab %}}
      {{< /tabs >}}

      Example output: 
      ```txt
      NAME: {{< reuse "/kgw-docs/snippets/helm-kgateway.md" >}}
      LAST DEPLOYED: Thu Feb 13 14:03:51 2025
      NAMESPACE: {{< reuse "kgw-docs/snippets/namespace.md" >}}
      STATUS: deployed
      REVISION: 1
      TEST SUITE: None
      ```

4. Verify that the control plane is up and running. 
   
   ```sh
   kubectl get pods -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
   ```

   Example output: 
   
   ```txt
   NAME                                  READY   STATUS    RESTARTS   AGE
   {{< reuse "/kgw-docs/snippets/helm-kgateway.md" >}}-78658959cd-cz6jt             1/1     Running   0          12s
   ```

5. Verify that the `{{< reuse "/kgw-docs/snippets/gatewayclass.md" >}}` GatewayClass is created. You can optionally take a look at how the GatewayClass is configured by adding the `-o yaml` option to your command. 

   ```sh
   kubectl get gatewayclass {{< reuse "/kgw-docs/snippets/gatewayclass.md" >}}
   ```

   Example output: 
   
   ```txt
   NAME         CONTROLLER               ACCEPTED   AGE   
   {{< reuse "/kgw-docs/snippets/gatewayclass.md" >}}     kgateway.dev/{{< reuse "/kgw-docs/snippets/gatewayclass.md" >}}    True       6m36s
   ```

## Next steps


Now that you have {{< reuse "/kgw-docs/snippets/kgateway.md" >}} set up and running, check out the following guides to expand your API gateway capabilities.
- Learn more about [{{< reuse "/kgw-docs/snippets/kgateway.md" >}}, its features and benefits](../../about/overview). 
- [Deploy an API gateway and sample app](../sample-app/) to test out routing to the httpbin sample app.
- Add routing capabilities to your httpbin route by using the [Traffic management](../../traffic-management) guides. 
- Explore ways to make your routes more resilient by using the [Resiliency](../../resiliency) guides. 
- Secure your routes with external authentication and rate limiting policies by using the [Security](../../security) guides.
{{< version exclude-if="2.1.x,2.2.x" >}}- Before you use {{< reuse "kgw-docs/snippets/kgateway.md" >}} in production, set the [ReferenceGrant enforcement mode]({{< link-hextra path="/install/advanced/#referencegrant-enforcement-modes" >}}) to `STRICT`. The default `PERMISSIVE` mode lets {{< reuse "kgw-docs/snippets/trafficpolicy.md" >}} resources reference GatewayExtensions in other namespaces without a ReferenceGrant. `STRICT` mode is recommended for new clusters.{{< /version >}}

## Cleanup

{{< reuse "kgw-docs/snippets/cleanup.md" >}}

Follow the [Uninstall guide](../../operations/uninstall).

