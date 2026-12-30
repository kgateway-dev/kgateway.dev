| Setting | Description |
| -- | -- |{{< version include-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" >}}
| `targetRefs.sectionName` | The name of the listener on the Gateway that this policy applies to. If you omit this field, the policy applies to all listeners on the Gateway. |
| `clientCertificateValidation.mode` | How client certificate validation is enforced on this listener. Set to `Require` or `Optional`. |
| `clientCertificateValidation.caCertificateRefs` | References to the Secrets or ConfigMaps that contain the CA certificates that validate client certificates on this listener. Each reference must contain a `ca.crt` key with the PEM data. You can add up to 8 references, which are combined into a single trust pool for this listener. These CA certificates are separate from the server certificate that the listener presents to clients, which you set in the `certificateRefs` field of the Gateway listener. |{{< /version >}}{{< version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" >}}
| `targetRefs.sectionName` | The name of the listener on the Gateway that this policy applies to. If you omit this field, the policy applies to all TLS-terminating listeners on the Gateway and attached ListenerSets. |
| `clientCertificateValidation.mode` | How client certificate validation is enforced on the targeted listeners. Set to `Require` or `Optional`. |
| `clientCertificateValidation.caCertificateRefs` | References to the Secrets or ConfigMaps that contain the CA certificates that validate client certificates on the targeted listeners. Each reference must contain a `ca.crt` key with the PEM data. A reference without a namespace resolves in the ListenerPolicy namespace. You can add up to 8 references. The references are combined into a single trust pool for the targeted listeners. These CA certificates are separate from the server certificate that the listener presents to clients, which you set in the `certificateRefs` field of the Gateway listener. |{{< /version >}}

{{% version include-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" %}}
> [!NOTE]
> If the CA certificate is in a different namespace than the Gateway, you must create a ReferenceGrant. In the `from` section of the ReferenceGrant, refer to the Gateway or ListenerSet that owns the listener, not to the ListenerPolicy. For more information, see [Cross-namespace references]({{< link-hextra path="/install/advanced/#referencegrant-modes" >}}).
{{% /version %}}
{{% version exclude-if="2.1.x,2.2.x,2.3.x,2.4.x,2.5.x" %}}
> [!NOTE]
> If the CA certificate is in a different namespace than the ListenerPolicy, you must create a ReferenceGrant. In the `from` section of the ReferenceGrant, set the group to `{{< reuse "kgw-docs/snippets/referencegrant-from-group.md" >}}` and the kind to `ListenerPolicy`. For more information, see [Cross-namespace references]({{< link-hextra path="/install/advanced/#referencegrant-modes" >}}).
{{% /version %}}
