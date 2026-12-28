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
    secretRef:
      name: ca
    parameters:
      ecdhCurves:
      - P-384
      - P-256
      cipherSuites:
      - TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384
      - TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384
      minVersion: "1.2"
      maxVersion: "1.3"
      signatureAlgorithms:
      - ecdsa_secp256r1_sha256
      - rsa_pss_rsae_sha256
    alpnProtocols:
    - http/1.1
    verifySubjectAltNames:
    - example.com
EOF
```

{{< reuse "kgw-docs/snippets/review-table.md" >}}

| Setting | Description |
|---------|-------------|
| `tls.parameters.ecdhCurves` | The key exchange curves for the upstream TLS handshake. If the backend uses a P-384 ECDSA certificate, include `P-384` in this list. |
| `tls.parameters.cipherSuites` | The cipher suites for the upstream TLS handshake. Cipher suites apply to TLS 1.2 and earlier. |
| `tls.parameters.minVersion` | The minimum TLS version for the upstream TLS handshake. |
| `tls.parameters.maxVersion` | The maximum TLS version for the upstream TLS handshake. |
| `tls.parameters.signatureAlgorithms` | The TLS signature algorithms that the gateway proxy advertises during the upstream TLS handshake. |
| `tls.alpnProtocols` | The Application-Layer Protocol Negotiation (ALPN) protocols that the gateway proxy offers to the backend. If you do not set this field, the proxy offers `h2` and `http/1.1`. |
| `tls.verifySubjectAltNames` | A list of Subject Alternative Names. The backend certificate must have one of these names. This setting requires a root CA, such as the `ca.crt` key in the `tls.secretRef` Secret{{< version exclude-if="2.1.x,2.2.x,2.3.x" >}}, `tls.files.rootCA`, or `tls.wellKnownCACertificates: System`{{< /version >}}.{{< version exclude-if="2.1.x,2.2.x,2.3.x" >}} If you omit this field while `tls.wellKnownCACertificates` is `System` and `tls.sni` is set, the backend certificate must be valid for `tls.sni`. If you set this field, this list replaces the `tls.sni` name check.{{< /version >}}{{< version include-if="2.4.x" >}} The `tls.sni` name check applies in version 2.4.9 and later.{{< /version >}}{{< version include-if="2.5.x" >}} The `tls.sni` name check applies in version 2.5.3 and later.{{< /version >}} |{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" >}}
| `tls.autoHostSni` | Uses each backend host's hostname as the SNI instead of `tls.sni`. For static Backend hosts, including hosts gathered by a `priorityGroups` Backend, the proxy sends the configured hostname for requests and health checks. For hosts without a hostname, the proxy falls back to `tls.sni`. If neither field supplies a name, no SNI is sent. |
| `tls.autoSni` | Uses the request's host, or the value of the header named in `tls.autoSni.header`, as the SNI for HTTP traffic. This setting takes precedence over `tls.autoHostSni` and `tls.sni`. For health checks, the proxy uses `tls.autoHostSni` or `tls.sni` because no request is available. |
| `tls.autoSniSanValidation` | Checks the backend certificate against the SNI that the proxy sends. Set this field only to `true`. Use this field only with `tls.sni`, `tls.autoHostSni`, or `tls.autoSni`. Do not combine this field with `tls.verifySubjectAltNames` or `tls.insecureSkipVerify`. With `tls.secretRef` or `tls.files`, you must provide a root CA. |{{< /version >}}
