```yaml
kubectl apply -f- <<EOF
apiVersion: v1
kind: ConfigMap
metadata:
  name: otel-collector-conf
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
data:
  otel-collector-config: |
    receivers:
      otlp:
        protocols:
          grpc:
            endpoint: 0.0.0.0:4317{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" >}}
          http:
            endpoint: 0.0.0.0:4318{{< /version >}}
    exporters:
      debug:
        verbosity: detailed
    service:
      pipelines:
        traces:
          receivers: [otlp]
          exporters: [debug]{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" >}}
        logs:
          receivers: [otlp]
          exporters: [debug]{{< /version >}}
---
apiVersion: v1
kind: Pod
metadata:
  name: otel-collector
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
  labels:
    app.kubernetes.io/name: otel-collector
spec:
  containers:
  - name: otel-collector
    image: otel/opentelemetry-collector-contrib:{{% version include-if="2.4.x,2.3.x,2.2.x,2.1.x" %}}0.143.0{{% /version %}}{{% version exclude-if="2.4.x,2.3.x,2.2.x,2.1.x" %}}0.166.0{{% /version %}}
    command:
    - /otelcol-contrib
    - --config
    - /conf/otel-collector-config.yaml
    ports:
    - containerPort: 4317{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" >}}
    - containerPort: 4318{{< /version >}}
    volumeMounts:
    - name: otel-collector-config-vol
      mountPath: /conf
  volumes:
  - name: otel-collector-config-vol
    configMap:
      name: otel-collector-conf
      items:
      - key: otel-collector-config
        path: otel-collector-config.yaml
---
apiVersion: v1
kind: Service
metadata:
  name: otel-collector
  namespace: {{< reuse "kgw-docs/snippets/namespace.md" >}}
spec:
  ports:
  - name: otlp-grpc
    port: 4317
    protocol: TCP
    targetPort: 4317
    appProtocol: grpc{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" >}}
  - name: otlp-http
    port: 4318
    protocol: TCP
    targetPort: 4318{{< /version >}}
  selector:
    app.kubernetes.io/name: otel-collector
EOF
```

Verify that the collector pod is running.

```sh
kubectl get pod otel-collector -n {{< reuse "kgw-docs/snippets/namespace.md" >}}
```

Example output:
```
NAME             READY   STATUS    RESTARTS   AGE
otel-collector   1/1     Running   0          30s
```
