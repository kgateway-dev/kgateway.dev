---
title: API reference
weight: 10
description: Reference documentation for the kgateway API custom resources.
---

{{< reuse "/kgw-docs/snippets/api-ref-docs-intro.md" >}}

## Packages
- [gateway.kgateway.dev/v1alpha1](#gatewaykgatewaydevv1alpha1)

## gateway.kgateway.dev/v1alpha1


### Resource Types
- [Backend](#backend)
- [BackendConfigPolicy](#backendconfigpolicy)
- [DirectResponse](#directresponse)
- [GatewayExtension](#gatewayextension)
- [GatewayParameters](#gatewayparameters)
- [ListenerPolicy](#listenerpolicy)
- [TrafficPolicy](#trafficpolicy)



#### APIKeyAuth







_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `keySources` _[APIKeySource](#apikeysource) array_ | keySources specifies the list of key sources to extract the API key from.<br />Key sources are processed in array order and the first one that successfully<br />extracts a key is used. Within each key source, if multiple types (header, query, cookie) are<br />specified, precedence is: header > query parameter > cookie.<br /><br />If empty, defaults to a single key source with header "api-key".<br /><br />Example:<br />  keySources:<br />  - header: "X-API-KEY"<br />  - query: "api_key"<br />  - header: "Authorization"<br />    query: "token"<br />    cookie: "auth_token"<br /><br />In this example, the system will:<br />1. First try header "X-API-KEY"<br />2. If not found, try query parameter "api_key"<br />3. If not found, try header "Authorization" (then query "token", then cookie "auth_token" within that key source) |  | MaxItems: 16 <br />MinItems: 0 <br /> |
| `forwardCredential` _boolean_ | forwardCredential controls whether the API key is included in the request sent to the upstream.<br />If false (default), the API key is removed from the request before sending to upstream.<br />If true, the API key is included in the request sent to upstream.<br />This applies to all configured key sources (header, query parameter, or cookie). |  |  |
| `clientIdHeader` _string_ | clientIdHeader specifies the header name to forward the authenticated client identifier.<br />If not specified, the client identifier will not be forwarded in any header.<br />Example: "x-client-id" |  |  |
| `secretRef` _[SecretObjectReference](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#secretobjectreference)_ | secretRef references a Kubernetes secret storing a set of API Keys. If there are many keys, 'secretSelector' can be<br />used instead.<br /><br />Each entry in the Secret represents one API Key. The key is an arbitrary identifier.<br />The value is a string, representing the API Key.<br /><br />Example:<br /><br />apiVersion: v1<br />kind: Secret<br />metadata:<br />  name: api-key<br />stringData:<br />  client1: "k-123"<br />  client2: "k-456" |  |  |
| `secretSelector` _[LabelSelector](#labelselector)_ | secretSelector selects multiple secrets containing API Keys.<br /><br />Each API key value must identify one client. Envoy rejects a configuration that contains the same<br />key value twice, so kgateway handles duplicates before it sends the configuration:<br />  - If the same entry name and key value appear in more than one selected secret, for example<br />    because you copied a secret to another namespace, kgateway uses the credential once.<br />  - If two different entry names share a key value, kgateway cannot tell which client the key<br />    identifies. The policy reports Accepted=False with the reason Invalid, and the status<br />    message names both entries and their secrets but not the key value. The routes that the<br />    policy applies to return a 500 response.<br /><br />Each entry in the Secret represents one API Key. The key is an arbitrary identifier.<br />The value is a string, representing the API Key.<br /><br />Example:<br /><br />apiVersion: v1<br />kind: Secret<br />metadata:<br />  name: api-key<br />stringData:<br />  client1: "k-123"<br />  client2: "k-456" |  |  |
| `disable` _[PolicyDisable](#policydisable)_ | Disable the API key authentication filter.<br />Can be used to disable API key authentication policies applied at a higher level in the config hierarchy. |  |  |


#### APIKeySource



APIKeySource defines where to extract the API key from within a single key source.
Within a single key source, if multiple types are specified, precedence is:
header > query parameter > cookie. The header is checked first, and only falls back
to query parameter if the header is not present, then to cookie if both header and query
are not present.



_Appears in:_
- [APIKeyAuth](#apikeyauth)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `header` _string_ | header specifies the name of the header that contains the API key. |  | MaxLength: 256 <br />MinLength: 1 <br /> |
| `query` _string_ | query specifies the name of the query parameter that contains the API key. |  | MaxLength: 256 <br />MinLength: 1 <br /> |
| `cookie` _string_ | cookie specifies the name of the cookie that contains the API key. |  | MaxLength: 256 <br />MinLength: 1 <br /> |


#### AWSLambdaPayloadTransformMode

_Underlying type:_ _string_

AWSLambdaPayloadTransformMode defines the transformation mode for the payload in the request
before it is sent to the AWS Lambda function.

_Validation:_
- Enum: [None Envoy]

_Appears in:_
- [AwsLambda](#awslambda)

| Field | Description |
| --- | --- |
| `None` | AWSLambdaPayloadTransformNone indicates that the payload will not be transformed using Envoy's<br />built-in transformation before it is sent to the Lambda function.<br />Note: Transformation policies configured on the route will still apply.<br /> |
| `Envoy` | AWSLambdaPayloadTransformEnvoy indicates that the payload will be transformed using Envoy's<br />built-in transformation. Refer to<br />https://www.envoyproxy.io/docs/envoy/latest/configuration/http/http_filters/aws_lambda_filter<br />for more details on how Envoy transforms the payload.<br /> |


#### AccessLog



AccessLog represents the top-level access log configuration.



_Appears in:_
- [HTTPSettings](#httpsettings)
- [TCPSettings](#tcpsettings)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `fileSink` _[FileSink](#filesink)_ | Output access logs to local file |  |  |
| `grpcService` _[AccessLogGrpcService](#accessloggrpcservice)_ | Send access logs to gRPC service |  |  |
| `openTelemetry` _[OpenTelemetryAccessLogService](#opentelemetryaccesslogservice)_ | Send access logs to an OTel collector |  |  |
| `filter` _[AccessLogFilter](#accesslogfilter)_ | Filter access logs configuration |  | MaxProperties: 1 <br />MinProperties: 1 <br /> |


#### AccessLogFilter

_Underlying type:_ _struct_

AccessLogFilter represents the top-level filter structure.
Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#config-accesslog-v3-accesslogfilter

_Validation:_
- MaxProperties: 1
- MinProperties: 1

_Appears in:_
- [AccessLog](#accesslog)



#### AccessLogGrpcService

_Underlying type:_ _struct_

AccessLogGrpcService represents the gRPC service configuration for access logs.
Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/access_loggers/grpc/v3/als.proto#envoy-v3-api-msg-extensions-access-loggers-grpc-v3-httpgrpcaccesslogconfig



_Appears in:_
- [AccessLog](#accesslog)



#### AlwaysOnConfig



AlwaysOnConfig specified the AlwaysOn samplerc



_Appears in:_
- [Sampler](#sampler)



#### AnyValue



AnyValue is used to represent any type of attribute value. AnyValue may contain a primitive value such as a string or integer or it may contain an arbitrary nested object containing arrays, key-value lists and primitives.
This is limited to string and nested values as OTel only supports them

_Validation:_
- MaxProperties: 1
- MinProperties: 1

_Appears in:_
- [AnyValue](#anyvalue)
- [KeyAnyValue](#keyanyvalue)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `stringValue` _string_ |  |  |  |
| `arrayValue` _[AnyValue](#anyvalue) array_ | TODO: Add support for ArrayValue && KvListValue |  | MaxProperties: 1 <br />MinProperties: 1 <br /> |


#### AppProtocol

_Underlying type:_ _string_

AppProtocol defines the application protocol to use when communicating with the backend.

_Validation:_
- Enum: [http2 grpc grpc-web kubernetes.io/h2c kubernetes.io/ws]

_Appears in:_
- [StaticBackend](#staticbackend)

| Field | Description |
| --- | --- |
| `http2` | AppProtocolHttp2 is the http2 app protocol.<br /> |
| `grpc` | AppProtocolGrpc is the grpc app protocol.<br /> |
| `grpc-web` | AppProtocolGrpcWeb is the grpc-web app protocol.<br /> |
| `kubernetes.io/h2c` | AppProtocolKubernetesH2C is the kubernetes.io/h2c app protocol.<br /> |
| `kubernetes.io/ws` | AppProtocolKubernetesWs is the kubernetes.io/ws app protocol.<br /> |


#### AuthorizationRequest



AuthorizationRequest configures the authorization request to the external service.



_Appears in:_
- [ExtHttpService](#exthttpservice)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `headersToAdd` _object (keys:string, values:string)_ | HeadersToAdd specifies additional headers to add to the authorization request.<br />These headers are sent to the authorization service in addition to the original request headers.<br />Client request headers with the same key will be overridden.<br />The keys are header names and values are envoy format specifiers, see https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/http/ext_authz/v3/ext_authz.proto#envoy-v3-api-field-extensions-filters-http-ext-authz-v3-authorizationrequest-headers-to-add. |  |  |


#### AuthorizationResponse



AuthorizationResponse configures the authorization response from the external service.



_Appears in:_
- [ExtHttpService](#exthttpservice)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `headersToBackend` _string array_ | HeadersToBackend specifies which headers from the authorization response<br />should be forwarded to the upstream service when the request is authorized.<br />Common examples: ["x-current-user", "x-user-id", "x-auth-request-email"] |  |  |
| `headersToClient` _string array_ | HeadersToClient specifies which headers from the authorization response<br />should be forwarded back to the downstream client when the request is denied.<br />Maps to Envoy's allowed_client_headers. Required for redirect-based flows<br />(e.g. oauth2-proxy returning 302 + Location) so that the redirect Location<br />header reaches the browser on denial.<br />Common examples: ["location", "set-cookie", "www-authenticate"] |  |  |
| `headersToClientOnSuccess` _string array_ | HeadersToClientOnSuccess specifies which headers from the authorization response<br />should be forwarded back to the downstream client when the request is allowed.<br />Maps to Envoy's allowed_client_headers_on_success.<br />Common examples: ["set-cookie", "x-auth-token"] |  |  |


#### AutoSni



AutoSni sets the SNI of new connections to the backend from the request.



_Appears in:_
- [TLS](#tls)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `header` _[HeaderName](#headername)_ | Header names the request header whose value is sent as the SNI.<br />If unset, or if the request has no such header or it is empty, the<br />request's host (the Host or :authority header) is sent. |  |  |


#### AwsAddressType

_Underlying type:_ _string_

AwsAddressType defines which EC2 IP address to route to.

_Validation:_
- Enum: [PrivateIP PublicIP]

_Appears in:_
- [AwsEc2](#awsec2)

| Field | Description |
| --- | --- |
| `PrivateIP` | AwsAddressTypePrivateIP routes to the instance private IP.<br /> |
| `PublicIP` | AwsAddressTypePublicIP routes to the instance public IP.<br /> |


#### AwsAssumeRole



AwsAssumeRole configures assuming an IAM role via STS to obtain the credentials
used to interact with the backend (signing Lambda requests, or listing EC2 instances).



_Appears in:_
- [AwsAuth](#awsauth)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `roleArn` _string_ | RoleArn is the ARN of the IAM role to assume, e.g.<br />"arn:aws:iam::123456789012:role/my-invoke-role". |  | MaxLength: 2048 <br />MinLength: 1 <br />Pattern: `^arn:aws[a-z-]*:iam::[0-9]\{12\}:role/.+$` <br /> |


#### AwsAuth



AwsAuth specifies the authentication method to use for the backend.



_Appears in:_
- [AwsBackend](#awsbackend)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `type` _[AwsAuthType](#awsauthtype)_ | Type specifies the authentication method to use for the backend. |  | Enum: [Secret AssumeRole] <br /> |
| `secretRef` _[LocalObjectReference](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#localobjectreference-v1-core)_ | SecretRef references a Kubernetes Secret containing the AWS credentials.<br />The Secret must have keys "accessKey", "secretKey", and optionally "sessionToken".<br />Required when type is 'Secret'. |  |  |
| `assumeRole` _[AwsAssumeRole](#awsassumerole)_ | AssumeRole configures STS role chaining. The backend's ambient credentials<br />(the gateway ServiceAccount's IRSA identity for Lambda request signing, or the<br />controller's identity for EC2 discovery; more generally any credential resolved<br />by the default provider chain) are used to assume the target role. The resulting<br />temporary credentials are then used to sign requests to the backend (Lambda) or<br />to list instances (EC2). This enables per-backend, least-privilege roles without<br />granting the gateway/controller role direct access to every target.<br />Required when type is 'AssumeRole'. |  |  |


#### AwsAuthType

_Underlying type:_ _string_

AwsAuthType specifies the authentication method to use for the backend.



_Appears in:_
- [AwsAuth](#awsauth)

| Field | Description |
| --- | --- |
| `Secret` | AwsAuthTypeSecret uses credentials stored in a Kubernetes Secret.<br /> |
| `AssumeRole` | AwsAuthTypeAssumeRole assumes an IAM role via STS, chaining off the<br />backend's ambient credentials (the gateway ServiceAccount's IRSA identity<br />for Lambda request signing, or the controller's identity for EC2<br />discovery). The temporary credentials returned by STS are used to<br />interact with the backend.<br /> |


#### AwsBackend



AwsBackend is the AWS backend configuration.



_Appears in:_
- [BackendSpec](#backendspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `lambda` _[AwsLambda](#awslambda)_ | Lambda configures the AWS Lambda service. |  |  |
| `ec2` _[AwsEc2](#awsec2)_ | Ec2 configures dynamic discovery of AWS EC2 instances. |  |  |
| `accountId` _string_ | AccountId is the AWS account ID to use for the backend.<br />Deprecated: Set accountId on spec.aws.lambda instead. This field is kept for backward compatibility.<br />When both fields are set, spec.aws.lambda.accountId takes precedence. |  | MaxLength: 12 <br />MinLength: 1 <br />Pattern: `^[0-9]\{12\}$` <br /> |
| `auth` _[AwsAuth](#awsauth)_ | Auth specifies an explicit AWS authentication method for the backend.<br />When omitted, the following credential providers are tried in order, stopping when one<br />of them returns an access key ID and a secret access key (the session token is optional):<br />1. Environment variables: when the environment variables AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY, and AWS_SESSION_TOKEN are set.<br />2. AssumeRoleWithWebIdentity API call: when the environment variables AWS_WEB_IDENTITY_TOKEN_FILE and AWS_ROLE_ARN are set.<br />3. EKS Pod Identity: when the environment variable AWS_CONTAINER_AUTHORIZATION_TOKEN_FILE is set.<br /><br />See the Envoy docs for more info:<br />https://www.envoyproxy.io/docs/envoy/latest/configuration/http/http_filters/aws_request_signing_filter#credentials |  |  |
| `region` _string_ | Region is the AWS region to use for the backend.<br />Defaults to us-east-1 if not specified. | us-east-1 | MaxLength: 63 <br />MinLength: 1 <br />Pattern: `^[a-z0-9-]+$` <br /> |


#### AwsEc2



AwsEc2 configures dynamic discovery of EC2 instances.



_Appears in:_
- [AwsBackend](#awsbackend)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `port` _integer_ | Port is the port to use for discovered instances.<br />Defaults to 80. A value of 0 also uses 80. | 80 |  |
| `addressType` _[AwsAddressType](#awsaddresstype)_ | AddressType selects whether to route to the instance private or public IP.<br />Defaults to PrivateIP. | PrivateIP | Enum: [PrivateIP PublicIP] <br /> |
| `filters` _[AwsTagFilter](#awstagfilter) array_ | Filters select which instances should be associated with this backend.<br />When multiple filters are provided, an instance must match all of them.<br />If this list is omitted or empty, all running instances in the configured<br />region are selected. Be careful: an accidentally empty filter list broadens<br />the backend to the whole regional fleet rather than matching nothing. |  | MaxItems: 16 <br /> |


#### AwsLambda



AwsLambda configures the AWS Lambda service.



_Appears in:_
- [AwsBackend](#awsbackend)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `accountId` _string_ | AccountId is the AWS account ID to use for the backend.<br />This is the preferred location for Lambda backends. |  | MaxLength: 12 <br />MinLength: 1 <br />Pattern: `^[0-9]\{12\}$` <br /> |
| `endpointURL` _string_ | EndpointURL is the URL or domain for the Lambda service. This is primarily<br />useful for testing and development purposes. When omitted, the default<br />lambda hostname will be used. |  | MaxLength: 2048 <br />Pattern: `^https?://[-a-zA-Z0-9@:%.+~#?&/=]+$` <br /> |
| `functionName` _string_ | FunctionName is the name of the Lambda function to invoke. |  | Pattern: `^[A-Za-z0-9-_]\{1,140\}$` <br /> |
| `invocationMode` _string_ | InvocationMode defines how to invoke the Lambda function.<br />Defaults to Sync. | Sync | Enum: [Sync Async] <br /> |
| `qualifier` _string_ | Qualifier is the alias or version for the Lambda function.<br />Valid values include a numeric version (e.g. "1"), an alias name<br />(alphanumeric plus "-" or "_"), or the special literal "$LATEST". | $LATEST | Pattern: `^(\$LATEST\|[0-9]+\|[A-Za-z0-9-_]\{1,128\})$` <br /> |
| `payloadTransformMode` _[AWSLambdaPayloadTransformMode](#awslambdapayloadtransformmode)_ | PayloadTransformation specifies payload transformation mode before it is sent to the Lambda function.<br />Defaults to Envoy. | Envoy | Enum: [None Envoy] <br /> |


#### AwsTagFilter



AwsTagFilter matches EC2 instances by tag.



_Appears in:_
- [AwsEc2](#awsec2)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `key` _string_ | Key matches instances that contain the given tag key, regardless of value. |  | MaxLength: 128 <br />MinLength: 1 <br /> |
| `keyValue` _[AwsTagKeyValueFilter](#awstagkeyvaluefilter)_ | KeyValue matches instances that contain the given tag key/value pair. |  |  |


#### AwsTagKeyValueFilter



AwsTagKeyValueFilter matches EC2 instances by a tag key/value pair.



_Appears in:_
- [AwsTagFilter](#awstagfilter)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `key` _string_ | Key is the tag key to match. |  | MaxLength: 128 <br />MinLength: 1 <br /> |
| `value` _string_ | Value is the tag value to match. |  | MaxLength: 256 <br />MinLength: 1 <br /> |


#### Backend









| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `apiVersion` _string_ | `gateway.kgateway.dev/v1alpha1` | | |
| `kind` _string_ | `Backend` | | |
| `kind` _string_ | Kind is a string value representing the REST resource this object represents.<br />Servers may infer this from the endpoint the client submits requests to.<br />Cannot be updated.<br />In CamelCase.<br />More info: https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#types-kinds |  |  |
| `apiVersion` _string_ | APIVersion defines the versioned schema of this representation of an object.<br />Servers should convert recognized schemas to the latest internal value, and<br />may reject unrecognized values.<br />More info: https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#resources |  |  |
| `metadata` _[ObjectMeta](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#objectmeta-v1-meta)_ | Refer to Kubernetes API documentation for fields of `metadata`. |  |  |
| `spec` _[BackendSpec](#backendspec)_ |  |  |  |
| `status` _[BackendStatus](#backendstatus)_ |  |  |  |






#### BackendConfigPolicy









| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `apiVersion` _string_ | `gateway.kgateway.dev/v1alpha1` | | |
| `kind` _string_ | `BackendConfigPolicy` | | |
| `kind` _string_ | Kind is a string value representing the REST resource this object represents.<br />Servers may infer this from the endpoint the client submits requests to.<br />Cannot be updated.<br />In CamelCase.<br />More info: https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#types-kinds |  |  |
| `apiVersion` _string_ | APIVersion defines the versioned schema of this representation of an object.<br />Servers should convert recognized schemas to the latest internal value, and<br />may reject unrecognized values.<br />More info: https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#resources |  |  |
| `metadata` _[ObjectMeta](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#objectmeta-v1-meta)_ | Refer to Kubernetes API documentation for fields of `metadata`. |  |  |
| `spec` _[BackendConfigPolicySpec](#backendconfigpolicyspec)_ |  |  |  |
| `status` _[PolicyStatus](#policystatus)_ |  |  |  |


#### BackendConfigPolicySpec



BackendConfigPolicySpec defines the desired state of BackendConfigPolicy.



_Appears in:_
- [BackendConfigPolicy](#backendconfigpolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `targetRefs` _[LocalPolicyTargetReference](#localpolicytargetreference) array_ | TargetRefs specifies the target references to attach the policy to. |  | MaxItems: 16 <br />MinItems: 1 <br /> |
| `targetSelectors` _[LocalPolicyTargetSelector](#localpolicytargetselector) array_ | TargetSelectors specifies the target selectors to select resources to attach the policy to. |  |  |
| `connectTimeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | The timeout for new network connections to hosts in the cluster. Must be at least 1ms. |  | MaxLength: 32 <br />Type: string <br /> |
| `dns` _[DNS](#dns)_ | DNS contains DNS configuration. Note that this only applies to backends that resolve to Envoy DNS clusters, i.e.,<br />Backends of type Static, AWS, or GCP. |  |  |
| `perConnectionBufferLimitBytes` _integer_ | Soft limit on the size of the cluster's connections read and write buffers.<br />If unspecified, an implementation-defined default is applied (1MiB). |  | Minimum: 0 <br /> |
| `tcpKeepalive` _[TCPKeepalive](#tcpkeepalive)_ | Configure OS-level TCP keepalive checks. |  |  |
| `commonHttpProtocolOptions` _[CommonHttpProtocolOptions](#commonhttpprotocoloptions)_ | Additional options when handling HTTP requests upstream, applicable to<br />both HTTP1 and HTTP2 requests. |  |  |
| `http1ProtocolOptions` _[Http1ProtocolOptions](#http1protocoloptions)_ | Additional options when handling HTTP1 requests upstream. |  |  |
| `http2ProtocolOptions` _[Http2ProtocolOptions](#http2protocoloptions)_ | Http2ProtocolOptions contains the options necessary to configure HTTP/2 backends.<br />Note: Http2ProtocolOptions can only be applied to HTTP/2 backends.<br />See [Envoy documentation](https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/protocol.proto#envoy-v3-api-msg-config-core-v3-http2protocoloptions) for more details. |  |  |
| `tls` _[TLS](#tls)_ | TLS contains the options necessary to configure a backend to use TLS origination.<br />See [Envoy documentation](https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/transport_sockets/tls/v3/tls.proto#envoy-v3-api-msg-extensions-transport-sockets-tls-v3-upstreamtlscontext) for more details. |  |  |
| `loadBalancer` _[LoadBalancer](#loadbalancer)_ | LoadBalancer contains the options necessary to configure the load balancer. |  |  |
| `healthCheck` _[HealthCheck](#healthcheck)_ | HealthCheck contains the options necessary to configure the health check. |  |  |
| `outlierDetection` _[OutlierDetection](#outlierdetection)_ | OutlierDetection contains the options necessary to configure passive health checking. |  |  |
| `circuitBreakers` _[CircuitBreakers](#circuitbreakers)_ | CircuitBreakers contains the options necessary to configure circuit breaking.<br />See [Envoy documentation](https://www.envoyproxy.io/docs/envoy/latest/intro/arch_overview/upstream/circuit_breaking) for more details. |  |  |
| `upstreamProxyProtocol` _[UpstreamProxyProtocol](#upstreamproxyprotocol)_ | UpstreamProxyProtocol configures the PROXY protocol for upstream connections to the backend.<br />When enabled, the proxy protocol header is prepended to upstream connections,<br />allowing backend services to see the original client connection information.<br />See [Envoy documentation](https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/transport_sockets/proxy_protocol/v3/upstream_proxy_protocol.proto) for more details. |  |  |
| `tunnel` _[Tunnel](#tunnel)_ | Tunnel sends Backend connections through an HTTP CONNECT proxy.<br />Destination TLS uses tls; proxy TLS uses the proxy backend's policy.<br />Requires Backend targetRefs; targetSelectors are not supported. |  |  |
| `sessionPersistence` _[SessionPersistence](#sessionpersistence)_ | SessionPersistence pins a client to one endpoint of the backend using a<br />cookie or header. It applies to HTTPRoutes and GRPCRoutes that reference<br />the backend, and has no effect on TCPRoutes or TLSRoutes. When a route<br />splits traffic, it only pins a client to an endpoint within the backend<br />chosen by the split. When set, it takes precedence over the<br />sessionPersistence field of an HTTPRoute or GRPCRoute rule.<br /><br />This field is experimental and subject to breaking changes. It mirrors the<br />experimental Gateway API SessionPersistence type (v1.7). |  |  |


#### BackendSpec



BackendSpec defines the desired state of Backend.



_Appears in:_
- [Backend](#backend)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `type` _[BackendType](#backendtype)_ | Type indicates the type of the backend to be used.<br />Deprecated: The Type field is deprecated and will be removed in a future release.<br />The backend type is inferred from the configuration. |  | Enum: [AWS Static DynamicForwardProxy GCP PriorityGroups] <br /> |
| `aws` _[AwsBackend](#awsbackend)_ | Aws is the AWS backend configuration. |  |  |
| `static` _[StaticBackend](#staticbackend)_ | Static is the static backend configuration. |  |  |
| `dynamicForwardProxy` _[DynamicForwardProxyBackend](#dynamicforwardproxybackend)_ | DynamicForwardProxy is the dynamic forward proxy backend configuration. |  |  |
| `gcp` _[GcpBackend](#gcpbackend)_ | Gcp is the GCP backend configuration. |  |  |
| `priorityGroups` _[PriorityGroup](#prioritygroup) array_ | PriorityGroups is an ordered list of backend groups used for failover.<br />Traffic is sent to the backends of the first group; each subsequent<br />group is only used when the backends of all preceding groups are<br />unhealthy. The health check can be configured via the BackendConfigPolicy<br />that targets this Backend<br /><br />Note: This field is part of an experimental API and subject to breaking changes in future releases. |  | MaxItems: 16 <br />MinItems: 1 <br /> |


#### BackendStatus



BackendStatus defines the observed state of Backend.



_Appears in:_
- [Backend](#backend)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `conditions` _[Condition](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#condition-v1-meta) array_ | Conditions is the list of conditions for the backend. |  | MaxItems: 8 <br /> |


#### BackendType

_Underlying type:_ _string_

BackendType indicates the type of the backend.



_Appears in:_
- [BackendSpec](#backendspec)

| Field | Description |
| --- | --- |
| `AWS` | BackendTypeAWS is the type for AWS backends.<br /> |
| `Static` | BackendTypeStatic is the type for static backends.<br /> |
| `DynamicForwardProxy` | BackendTypeDynamicForwardProxy is the type for dynamic forward proxy backends.<br /> |
| `GCP` | BackendTypeGCP is the type for GCP backends.<br /> |
| `PriorityGroups` | BackendTypePriorityGroups is the type for priority groups backends.<br /> |


#### BackoffStrategy



Configuration defining a jittered exponential back off strategy.
Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/backoff.proto#envoy-v3-api-msg-config-core-v3-backoffstrategy



_Appears in:_
- [RetryPolicy](#retrypolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `baseInterval` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | The base interval to be used for the next back off computation. Must be at least 1ms and less than or equal to max_interval. |  | MaxLength: 32 <br />Type: string <br /> |
| `maxInterval` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | Specifies the maximum interval between retries. This parameter is optional, but must be greater than or equal to the base_interval if set. The default is 10 times the base_interval. |  | MaxLength: 32 <br />Type: string <br /> |


#### BasicAuthPolicy



BasicAuthPolicy configures HTTP basic authentication using the Authorization header.
Basic authentication validates requests against username/password pairs provided either inline or via a Kubernetes secret.
The credentials must be in htpasswd SHA-1 format.



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `users` _string array_ | Users provides an inline list of username/password pairs in htpasswd format.<br />Each entry should be formatted as "username:hashed_password".<br />The only supported hash format is SHA-1<br /><br />Example entries:<br />  - "user1:\{SHA\}d95o2uzYI7q7tY7bHI4U1xBug7s=" |  | MaxItems: 256 <br />MinItems: 1 <br /> |
| `secretRef` _[SecretReference](#secretreference)_ | SecretRef references a Kubernetes secret containing htpasswd data.<br />The secret must contain username/password pairs in htpasswd format. |  |  |
| `disable` _[PolicyDisable](#policydisable)_ | Disable basic auth.<br />Can be used to disable basic auth policies applied at a higher level in the config hierarchy. |  |  |


#### BodyParseBehavior

_Underlying type:_ _string_

BodyparseBehavior defines how the body should be parsed
If set to json and the body is not json then the filter will not perform the transformation.

_Validation:_
- Enum: [AsString AsJson None]

_Appears in:_
- [BodyTransformation](#bodytransformation)

| Field | Description |
| --- | --- |
| `AsString` | BodyParseBehaviorAsString will parse the body as a string.<br /> |
| `AsJson` | BodyParseBehaviorAsJSON will parse the body as a json object.<br /> |
| `None` | BodyParseBehaviorNone will skip any body buffering and processing.<br /> |


#### BodyTransformation



BodyTransformation controls how the body should be parsed and transformed.



_Appears in:_
- [Transform](#transform)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `parseAs` _[BodyParseBehavior](#bodyparsebehavior)_ | ParseAs defines what auto formatting should be applied to the body.<br />This can make interacting with keys within a json body much easier if AsJson is selected.<br />When set to None, it will not buffer the body and will skip all body processing. In<br />addition, attempt to extract json variables from the body using inja template in the header<br />will result in 400 response. | AsString | Enum: [AsString AsJson None] <br /> |
| `value` _[InjaTemplate](#injatemplate)_ | Value is the template to apply to generate the output value for the body.<br />Only Inja templates are supported. If ParseAs field is set to None,<br />this Value field is ignored and no body transformation will be done. |  |  |


#### Buffer







_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `maxRequestSize` _[Quantity](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#quantity-resource-api)_ | MaxRequestSize sets the maximum size in bytes of a message body to buffer.<br />Requests exceeding this size will receive HTTP 413.<br />Example format: "1Mi", "512Ki", "1Gi" |  |  |
| `disable` _[PolicyDisable](#policydisable)_ | Disable the buffer filter.<br />Can be used to disable buffer policies applied at a higher level in the config hierarchy. |  |  |
| `filterStage` _[FilterStageSpec](#filterstagespec)_ | FilterStage sets the buffer filter's position in the HTTP filter chain.<br />By default, it runs after authentication, authorization, and rate limiting.<br />Place it before filters that read or hold the body, such as ext_proc or body<br />transformations, to enforce maxRequestSize before those filters consume it.<br />Earlier buffering uses memory even for requests that later filters reject.<br /><br />Placement affects every route on the listener. If policies request different<br />stages, the earliest wins. Policies that only set disable do not affect<br />placement. Per-route maxRequestSize and disable overrides still apply.<br />Keep stages consistent or use separate listeners to avoid moving buffering<br />earlier for other routes.<br /><br />Request decompressors stay ahead of the buffer so maxRequestSize applies to<br />the decompressed body. Placing the buffer at Fault also moves decompression<br />ahead of fault injection, CORS, and ext_proc filters staged at Fault for all<br />routes on the listener.<br /><br />filterStage.weight must be 0. |  |  |


#### CELFilter



CELFilter filters requests based on Common Expression Language (CEL).



_Appears in:_
- [FilterType](#filtertype)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `match` _string_ | The CEL expressions to evaluate. AccessLogs are only emitted when the CEL expressions evaluates to true.<br />see: https://www.envoyproxy.io/docs/envoy/latest/xds/type/v3/cel.proto#common-expression-language-cel-proto |  |  |


#### CSRFPolicy



CSRFPolicy can be used to set percent of requests for which the CSRF filter is enabled,
enable shadow-only mode where policies will be evaluated and tracked, but not enforced and
add additional source origins that will be allowed in addition to the destination origin.



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `percentageEnabled` _integer_ | Specifies the percentage of requests for which the CSRF filter is enabled. |  | Maximum: 100 <br />Minimum: 0 <br /> |
| `percentageShadowed` _integer_ | Specifies that CSRF policies will be evaluated and tracked, but not enforced. |  | Maximum: 100 <br />Minimum: 0 <br /> |
| `additionalOrigins` _StringMatcher array_ | Specifies additional source origins that will be allowed in addition to the destination origin. |  | MaxItems: 16 <br /> |


#### CircuitBreakers



CircuitBreakers contains the options to configure circuit breaker thresholds for the default priority.
See [Envoy documentation](https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/cluster/v3/circuit_breaker.proto) for more details.



_Appears in:_
- [BackendConfigPolicySpec](#backendconfigpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `maxConnections` _integer_ | MaxConnections is the maximum number of connections that will be made to<br />the upstream cluster. If not specified, defaults to 1024. |  | Minimum: 1 <br /> |
| `maxPendingRequests` _integer_ | MaxPendingRequests is the maximum number of pending requests that are<br />allowed to the upstream cluster. If not specified, defaults to 1024. |  | Minimum: 1 <br /> |
| `maxRequests` _integer_ | MaxRequests is the maximum number of parallel requests that are allowed<br />to the upstream cluster. If not specified, defaults to 1024. |  | Minimum: 1 <br /> |
| `maxRetries` _integer_ | MaxRetries is the maximum number of parallel retries that are allowed<br />to the upstream cluster. If not specified, defaults to 3. |  | Minimum: 0 <br /> |
| `trackRemaining` _boolean_ | TrackRemaining controls whether Envoy tracks the remaining resource<br />gauges for this circuit breaker threshold group. When enabled, the<br />remaining_cx, remaining_pending, remaining_rq, and remaining_retries<br />statistics are populated. Enabling this has a performance cost.<br />If not specified, defaults to false. |  |  |


#### ClientCertificateValidationConfig



ClientCertificateValidationConfig configures mutual TLS (mTLS) client certificate validation.



_Appears in:_
- [ListenerDefaultConfig](#listenerdefaultconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `mode` _[ClientCertificateValidationMode](#clientcertificatevalidationmode)_ | Mode specifies how the listener should enforce client certificate validation. |  | Enum: [Require Optional] <br /> |
| `caCertificateRefs` _ObjectReference array_ | CACertificateRefs contains references to Kubernetes Secrets or ConfigMaps containing<br />CA certificates. Multiple references will be combined into a single trusted CA pool for the listener.<br />The referenced Secrets/ConfigMaps must have a ca.crt key containing the PEM data.<br />A reference without a namespace is resolved in the ListenerPolicy's namespace. A reference to another<br />namespace requires a ReferenceGrant in that namespace that allows references from ListenerPolicy. |  | MaxItems: 8 <br />MinItems: 1 <br /> |


#### ClientCertificateValidationMode

_Underlying type:_ _string_

ClientCertificateValidationMode specifies how client certificate validation is enforced.



_Appears in:_
- [ClientCertificateValidationConfig](#clientcertificatevalidationconfig)

| Field | Description |
| --- | --- |
| `Require` | ClientCertificateValidationModeRequire requires the client to present a valid certificate.<br />The connection will be rejected if no valid client certificate is presented.<br /> |
| `Optional` | ClientCertificateValidationModeOptional allows connections without client certificates<br />but validates the certificate if one is presented. If validation fails, the connection is rejected.<br /> |






#### CommonGrpcService



Common gRPC service configuration created by setting `envoy_grpc“ as the gRPC client
Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/grpc_service.proto#envoy-v3-api-msg-config-core-v3-grpcservice
Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/grpc_service.proto#envoy-v3-api-msg-config-core-v3-grpcservice-envoygrpc



_Appears in:_
- [CommonAccessLogGrpcService](#commonaccessloggrpcservice)
- [OpenTelemetryTracingConfig](#opentelemetrytracingconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `backendRef` _[BackendRef](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#backendref)_ | The backend gRPC service. Can be any type of supported backend (Kubernetes Service, kgateway Backend, etc..) |  |  |
| `authority` _string_ | The :authority header in the grpc request. If this field is not set, the authority header value will be cluster_name.<br />Note that this authority does not override the SNI. The SNI is provided by the transport socket of the cluster. |  |  |
| `maxReceiveMessageLength` _integer_ | Maximum gRPC message size that is allowed to be received. If a message over this limit is received, the gRPC stream is terminated with the RESOURCE_EXHAUSTED error.<br />Defaults to 0, which means unlimited. |  | Minimum: 1 <br /> |
| `skipEnvoyHeaders` _boolean_ | This provides gRPC client level control over envoy generated headers. If false, the header will be sent but it can be overridden by per stream option. If true, the header will be removed and can not be overridden by per stream option. Default to false. |  |  |
| `timeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | The timeout for the gRPC request. This is the timeout for a specific request |  | MaxLength: 32 <br />Type: string <br /> |
| `initialMetadata` _[HeaderValue](#headervalue) array_ | Additional metadata to include in streams initiated to the GrpcService.<br />This can be used for scenarios in which additional ad hoc authorization headers (e.g. x-foo-bar: baz-key) are to be injected |  |  |
| `retryPolicy` _[RetryPolicy](#retrypolicy)_ | Indicates the retry policy for re-establishing the gRPC stream.<br />If max interval is not provided, it will be set to ten times the provided base interval |  |  |


#### CommonHttpProtocolOptions



CommonHttpProtocolOptions are options that are applicable to both HTTP1 and HTTP2 requests.
See [Envoy documentation](https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/protocol.proto#envoy-v3-api-msg-config-core-v3-httpprotocoloptions) for more details.



_Appears in:_
- [BackendConfigPolicySpec](#backendconfigpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `idleTimeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | The idle timeout for connections. The idle timeout is defined as the<br />period in which there are no active requests. When the<br />idle timeout is reached the connection will be closed. If the connection is an HTTP/2<br />downstream connection a drain sequence will occur prior to closing the connection.<br />Note that request based timeouts mean that HTTP/2 PINGs will not keep the connection alive.<br />If not specified, this defaults to 1 hour. To disable idle timeouts explicitly set this to 0.<br />	Disabling this timeout has a highly likelihood of yielding connection leaks due to lost TCP<br />	FIN packets, etc. |  | MaxLength: 32 <br />Type: string <br /> |
| `maxConnectionDuration` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | MaxConnectionDuration is the maximum duration of a connection, measured from<br />when the connection was established. When this duration is reached, Envoy starts<br />the drain sequence. If unset, there is no maximum connection duration.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/protocol.proto#envoy-v3-api-field-config-core-v3-httpprotocoloptions-max-connection-duration |  | MaxLength: 32 <br />Type: string <br /> |
| `maxHeadersCount` _integer_ | Specifies the maximum number of response headers that the upstream connection will accept<br />from the backend. Must be at least 1. If not specified, the default of 100 is used.<br />To configure the maximum number of headers accepted in downstream requests, use<br />ListenerPolicy.spec.default.httpSettings.maxHeadersCount. |  | Minimum: 1 <br /> |
| `maxStreamDuration` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | Total duration to keep alive an HTTP request/response stream. If the time limit is reached the stream will be<br />reset independent of any other timeouts. If not specified, this value is not set. |  | MaxLength: 32 <br />Type: string <br /> |
| `maxRequestsPerConnection` _integer_ | Maximum requests for a single upstream connection.<br />If set to 0 or unspecified, defaults to unlimited. |  | Minimum: 0 <br /> |


#### CommonHttpService



Common HTTP service configuration created by setting `http_service` as the OTLP exporter transport.
Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/http_service.proto



_Appears in:_
- [CommonAccessLogHttpService](#commonaccessloghttpservice)
- [OpenTelemetryTracingConfig](#opentelemetrytracingconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `backendRef` _[BackendRef](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#backendref)_ | The backend HTTP service. Must have a resolvable hostname: a Kubernetes Service, or, for<br />an external endpoint not fronted by a Kubernetes Service (e.g. a SaaS OTLP collector), a<br />kgateway Backend of type Static.<br />To send the request over TLS with custom CA/SAN/mTLS settings, attach a BackendTLSPolicy<br />or BackendConfigPolicy. |  |  |
| `path` _string_ | The path to use for the OTLP/HTTP request.<br />Defaults to the standard OTLP path (`/v1/logs` for access logs, `/v1/traces` for tracing).<br />Override this if the collector endpoint is exposed at a different path. |  | MaxLength: 2048 <br />Pattern: `^/[-a-zA-Z0-9@:%.+~#?&/=_]+$` <br /> |
| `timeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | The timeout for the HTTP request. Defaults to 2s if not set. |  | MaxLength: 32 <br />Type: string <br /> |
| `requestHeadersToAdd` _[HeaderValue](#headervalue) array_ | Additional request headers to add to each request sent to the HTTP service. |  |  |


#### ComparisonFilter



ComparisonFilter represents a filter based on a comparison.
Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#config-accesslog-v3-comparisonfilter



_Appears in:_
- [DurationFilter](#durationfilter)
- [StatusCodeFilter](#statuscodefilter)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `op` _[Op](#op)_ |  |  | Enum: [EQ GE LE] <br /> |
| `value` _integer_ | Value to compare against. |  | Format: uint32 <br />Maximum: 4.294967295e+09 <br />Minimum: 0 <br /> |


#### Compression



Compression configures HTTP response compression and request decompression behavior.



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `responseCompression` _[ResponseCompression](#responsecompression)_ | ResponseCompression controls response compression to the downstream.<br />If set, responses with a matching `Accept-Encoding` header and certain textual content types will be compressed.<br />The compression codecs default to gzip and can be selected via `responseCompression.libraries`,<br />which Envoy negotiates against the request's `Accept-Encoding` header.<br />The content-types that will be compressed are:<br />- `application/javascript`<br />- `application/json`<br />- `application/xhtml+xml`<br />- `image/svg+xml`<br />- `text/css`<br />- `text/html`<br />- `text/plain`<br />- `text/xml` |  |  |
| `requestDecompression` _[RequestDecompression](#requestdecompression)_ | RequestDecompression controls request decompression.<br />If set, request bodies in the configured codecs are decompressed before forwarding. |  |  |


#### CompressionLibrary

_Underlying type:_ _string_

CompressionLibrary identifies a compression codec used to compress responses or decompress requests.

_Validation:_
- Enum: [Gzip Brotli Zstd]

_Appears in:_
- [RequestDecompression](#requestdecompression)
- [ResponseCompression](#responsecompression)

| Field | Description |
| --- | --- |
| `Gzip` | CompressionGzip selects the gzip compressor.<br /> |
| `Brotli` | CompressionBrotli selects the brotli compressor.<br /> |
| `Zstd` | CompressionZstd selects the zstd compressor.<br /> |


#### ConnectConfig



ConnectConfig specifies how CONNECT requests are forwarded upstream.



_Appears in:_
- [ProtocolUpgradeConfig](#protocolupgradeconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `terminate` _boolean_ | Terminate causes the gateway to terminate the CONNECT request and forward<br />the request payload upstream as raw TCP data. When false or omitted, the<br />CONNECT request is proxied upstream without termination.<br /><br />Because the payload is forwarded as raw bytes, configuring TLS for the<br />selected backend wraps those bytes in a separate upstream TLS session. Leave<br />backend TLS disabled when the payload must reach the upstream unchanged. |  |  |


#### ConnectionKeepalive



ConnectionKeepalive configures HTTP/2 keepalive PINGs for upstream connections.
See [Envoy documentation](https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/protocol.proto#envoy-v3-api-msg-config-core-v3-keepalivesettings) for more details.



_Appears in:_
- [Http2ProtocolOptions](#http2protocoloptions)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `timeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | Timeout after which the connection is closed if no response to a keepalive<br />PING is received. A PING response is considered received if any frame<br />arrives on the connection while the PING is outstanding. |  | MaxLength: 32 <br />Type: string <br /> |
| `interval` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | Interval between keepalive PINGs. If unset, PINGs are only sent when<br />triggered by ConnectionIdleInterval. |  | MaxLength: 32 <br />Type: string <br /> |
| `connectionIdleInterval` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | If set, a PING is sent before dispatching new streams on a connection that<br />has been idle for at least this duration, verifying the connection is<br />still alive before reusing it. |  | MaxLength: 32 <br />Type: string <br /> |


#### Cookie







_Appears in:_
- [HashPolicy](#hashpolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `name` _string_ | Name of the cookie. |  | MinLength: 1 <br /> |
| `path` _string_ | Path is the name of the path for the cookie. |  |  |
| `ttl` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | TTL specifies the time to live of the cookie.<br />If specified, a cookie with the TTL will be generated if the cookie is not present.<br />If the TTL is present and zero, the generated cookie will be a session cookie. |  | MaxLength: 32 <br />Type: string <br /> |
| `secure` _boolean_ | Secure specifies whether the cookie is secure.<br />If true, the cookie will only be sent over HTTPS. |  |  |
| `httpOnly` _boolean_ | HttpOnly specifies whether the cookie is HTTP only, i.e. not accessible to JavaScript. |  |  |
| `sameSite` _string_ | SameSite controls cross-site sending of cookies.<br />Supported values are Strict, Lax, and None. |  | Enum: [Strict Lax None] <br /> |


#### CookieLifetimeType

_Underlying type:_ _string_



_Validation:_
- Enum: [Permanent Session]

_Appears in:_
- [SessionPersistenceCookieConfig](#sessionpersistencecookieconfig)

| Field | Description |
| --- | --- |
| `Session` | SessionCookieLifetimeType specifies the type for a session<br />cookie.<br /> |
| `Permanent` | PermanentCookieLifetimeType specifies the type for a permanent<br />cookie.<br /> |


#### CookieName

_Underlying type:_ _string_

CookieName is the name of a cookie. Cookie names and header names share the
same RFC token character set (RFC 6265 defines cookie-name = token).

_Validation:_
- MaxLength: 256
- MinLength: 1
- Pattern: `^[A-Za-z0-9!#$%&'*+\-.^_\x60|~]+$`

_Appears in:_
- [SessionPersistenceCookieConfig](#sessionpersistencecookieconfig)



#### CorsPolicy







_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `disable` _[PolicyDisable](#policydisable)_ | Disable the CORS filter.<br />Can be used to disable CORS policies applied at a higher level in the config hierarchy. |  |  |


#### CustomAttribute

_Underlying type:_ _struct_

Describes attributes for the active span.
Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/type/tracing/v3/custom_tag.proto#envoy-v3-api-msg-type-tracing-v3-customtag

_Validation:_
- MaxProperties: 2
- MinProperties: 1

_Appears in:_
- [RouteTracing](#routetracing)
- [Tracing](#tracing)











#### DNS







_Appears in:_
- [BackendConfigPolicySpec](#backendconfigpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `refreshRate` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | RefreshRate controls how frequently Envoy polls DNS for this backend's hostnames.<br /><br />Must be greater than 1ms. If unset, Envoy's default of 5s is used.<br />When Envoy respects DNS TTLs, lower TTL values effectively override this setting,<br />so RefreshRate acts as the maximum polling interval.<br />Recommended value for large-scale deployments is 60s or higher. |  | MaxLength: 32 <br />Type: string <br /> |
| `jitter` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | Jitter adds a random delay of up to this duration before each DNS refresh,<br />spreading query load over time and helping prevent thundering-herd spikes.<br />Must be less than or equal to refreshRate when both are set. |  | MaxLength: 32 <br />Type: string <br /> |
| `respectTTL` _boolean_ | RespectTTL instructs Envoy to honor TTL values returned by DNS responses.<br />When enabled, TTLs lower than RefreshRate effectively become the refresh interval. |  |  |
| `lookupFamily` _[DnsLookupFamily](#dnslookupfamily)_ | LookupFamily selects the address families used to resolve this backend's<br />hostnames. It applies only to backends resolved through DNS, such as a<br />Backend with a hostname, and has no effect on Kubernetes Services. When<br />omitted, KGW_DNS_LOOKUP_FAMILY applies; its default, V4_PREFERRED, is<br />equivalent to IPv4Preferred.<br /><br />For backends reached through DNS64/NAT64 without IPv4 egress, use IPv6Only<br />or IPv6Preferred so Envoy can use synthesized AAAA records. IPv4Preferred<br />selects IPv4 addresses when available, even if those addresses are<br />unreachable, so a cluster that reaches all IPv4 destinations this way should<br />change KGW_DNS_LOOKUP_FAMILY rather than override each backend.<br /><br />Amazon EKS IPv6 clusters using the Amazon VPC CNI provide IPv4 egress<br />through a host-local IPv4 address and node SNAT, so the default reaches<br />IPv4-only backends without an override.<br /><br />IPv6Preferred and IPv4Preferred fall back only when DNS returns no addresses<br />for the preferred family, not when a connection fails. All returns both<br />families, and for most backends each address becomes a separate endpoint,<br />so requests sent to an unreachable family fail rather than fall back.<br /><br />Note: This feature is experimental and subject to breaking changes in future releases. |  | Enum: [IPv4Preferred IPv4Only IPv6Only IPv6Preferred All] <br /> |


#### DenominatorType

_Underlying type:_ _string_

DenominatorType defines the fraction percentages support several fixed denominator values.



_Appears in:_
- [FractionalPercent](#fractionalpercent)

| Field | Description |
| --- | --- |
| `HUNDRED` | 100.<br />**Example**: 1/100 = 1%.<br /> |
| `TEN_THOUSAND` | 10,000.<br />**Example**: 1/10000 = 0.01%.<br /> |
| `MILLION` | 1,000,000.<br />**Example**: 1/1000000 = 0.0001%.<br /> |


#### DirectResponse



DirectResponse contains configuration for defining direct response routes.





| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `apiVersion` _string_ | `gateway.kgateway.dev/v1alpha1` | | |
| `kind` _string_ | `DirectResponse` | | |
| `kind` _string_ | Kind is a string value representing the REST resource this object represents.<br />Servers may infer this from the endpoint the client submits requests to.<br />Cannot be updated.<br />In CamelCase.<br />More info: https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#types-kinds |  |  |
| `apiVersion` _string_ | APIVersion defines the versioned schema of this representation of an object.<br />Servers should convert recognized schemas to the latest internal value, and<br />may reject unrecognized values.<br />More info: https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#resources |  |  |
| `metadata` _[ObjectMeta](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#objectmeta-v1-meta)_ | Refer to Kubernetes API documentation for fields of `metadata`. |  |  |
| `spec` _[DirectResponseSpec](#directresponsespec)_ |  |  |  |
| `status` _[PolicyStatus](#policystatus)_ |  |  |  |


#### DirectResponseSpec



DirectResponseSpec describes the desired state of a DirectResponse.



_Appears in:_
- [DirectResponse](#directresponse)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `status` _integer_ | StatusCode defines the HTTP status code to return for this route. |  | Maximum: 599 <br />Minimum: 200 <br /> |
| `body` _string_ | Body defines the content to be returned in the HTTP response body.<br />The maximum length of the body is restricted to prevent excessively large responses.<br />If this field and BodyFormat are both omitted, no body is included in the response.<br />Mutually exclusive with BodyFormat. |  | MaxLength: 4096 <br />MinLength: 1 <br /> |
| `bodyFormat` _[BodyFormat](#bodyformat)_ | BodyFormat defines the content to be returned in the HTTP response body as an Envoy format string.<br />If this field and Body are both omitted, no body is included in the response.<br />Mutually exclusive with Body.<br />See https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/route/v3/route_components.proto#envoy-v3-api-field-config-route-v3-directresponseaction-body-format for details. |  |  |


#### DnsLookupFamily

_Underlying type:_ _string_

DnsLookupFamily selects the address families Envoy resolves for a DNS backend.
See [Envoy documentation](https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/cluster/v3/cluster.proto#enum-config-cluster-v3-cluster-dnslookupfamily) for more details.

_Validation:_
- Enum: [IPv4Preferred IPv4Only IPv6Only IPv6Preferred All]

_Appears in:_
- [DNS](#dns)

| Field | Description |
| --- | --- |
| `IPv4Preferred` | DnsLookupFamilyIPv4Preferred resolves both families and prefers IPv4, falling<br />back to IPv6 when no IPv4 address is returned. This is kgateway's default.<br />Equivalent to the V4_PREFERRED value of the KGW_DNS_LOOKUP_FAMILY setting.<br /> |
| `IPv4Only` | DnsLookupFamilyIPv4Only resolves only IPv4 addresses.<br /> |
| `IPv6Only` | DnsLookupFamilyIPv6Only resolves only IPv6 addresses.<br /> |
| `IPv6Preferred` | DnsLookupFamilyIPv6Preferred resolves both families and prefers IPv6, falling<br />back to IPv4 when no IPv6 address is returned. Equivalent to the AUTO value<br />of the KGW_DNS_LOOKUP_FAMILY setting, which is also Envoy's own default.<br /> |
| `All` | DnsLookupFamilyAll resolves both families and returns every address. Only<br />backends that keep all addresses in a single endpoint use happy eyeballs;<br />for others, each address is load-balanced as a separate endpoint.<br /> |


#### DnsResolver



DnsResolver configures the CARES DNS resolver for Envoy.



_Appears in:_
- [EnvoyBootstrap](#envoybootstrap)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `udpMaxQueries` _integer_ | Maximum number of UDP queries to be issued on a single UDP channel.<br />This helps prevent DNS query pinning to a single resolver, addressing<br />the issue described in https://github.com/istio/istio/issues/53577.<br />Defaults to 100 if not specified. Set to 0 to disable this limit.<br />See https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/network/dns_resolver/cares/v3/cares_dns_resolver.proto#extensions-network-dns-resolver-cares-v3-caresdnsresolverconfig |  | Minimum: 0 <br /> |


#### DurationFilter

_Underlying type:_ _[ComparisonFilter](#comparisonfilter)_

DurationFilter filters based on request duration.
Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#config-accesslog-v3-durationfilter



_Appears in:_
- [FilterType](#filtertype)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `op` _[Op](#op)_ |  |  | Enum: [EQ GE LE] <br /> |
| `value` _integer_ | Value to compare against. |  | Format: uint32 <br />Maximum: 4.294967295e+09 <br />Minimum: 0 <br /> |


#### DynamicForwardProxyBackend



DynamicForwardProxyBackend is the dynamic forward proxy backend configuration.



_Appears in:_
- [BackendSpec](#backendspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `enableTls` _boolean_ | EnableTls enables TLS. When true, the backend will be configured to use TLS. System CA will be used for validation.<br />The hostname will be used for SNI and auto SAN validation. |  |  |


#### DynamicMetadataTransformation



DynamicMetadataTransformation defines a single dynamic metadata entry to set.



_Appears in:_
- [Transform](#transform)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `namespace` _string_ | Namespace is the dynamic metadata namespace. |  | MaxLength: 256 <br />MinLength: 1 <br /> |
| `key` _string_ | Key is the metadata key within the namespace. |  | MaxLength: 256 <br />MinLength: 1 <br /> |
| `value` _[DynamicMetadataValue](#dynamicmetadatavalue)_ | Value is the value to set in dynamic metadata. |  |  |


#### DynamicMetadataValue



DynamicMetadataValue defines the value to set in dynamic metadata.
Exactly one field must be set.



_Appears in:_
- [DynamicMetadataTransformation](#dynamicmetadatatransformation)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `stringValue` _[InjaTemplate](#injatemplate)_ | StringValue is an Inja template whose rendered output is stored as the metadata string value. |  | MinLength: 1 <br /> |


#### EnvironmentResourceDetectorConfig



EnvironmentResourceDetectorConfig specifies the EnvironmentResourceDetector configuration.



_Appears in:_
- [ResourceDetector](#resourcedetector)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `enable` _boolean_ | Enable controls whether the EnvironmentResourceDetector is used. | true |  |


#### EnvoyBootstrap



EnvoyBootstrap configures the Envoy proxy instance that is provisioned from a
Kubernetes Gateway.



_Appears in:_
- [EnvoyContainer](#envoycontainer)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `logFormat` _[LogFormat](#logformat)_ | Envoy application log format. Does *not* affect access logs. Can be JSON or custom text format.<br />Defaults to text with default format string as defined in Envoy documentation.<br />See https://www.envoyproxy.io/docs/envoy/latest/operations/cli#cmdoption-log-format for format flag options. |  |  |
| `logLevel` _string_ | Envoy log level. Options include "trace", "debug", "info", "warn", "error",<br />"critical" and "off". Defaults to "info". See<br />https://www.envoyproxy.io/docs/envoy/latest/start/quick-start/run-envoy#debugging-envoy<br />for more information. |  |  |
| `componentLogLevels` _object (keys:string, values:string)_ | Envoy log levels for specific components. The keys are component names and<br />the values are one of "trace", "debug", "info", "warn", "error",<br />"critical", or "off", e.g.<br /><br />	<br />	componentLogLevels:<br />	  upstream: debug<br />	  connection: trace<br />	<br /><br />These will be converted to the `--component-log-level` Envoy argument<br />value. See<br />https://www.envoyproxy.io/docs/envoy/latest/start/quick-start/run-envoy#debugging-envoy<br />for more information.<br /><br />Note: the keys and values cannot be empty, but they are not otherwise validated. |  |  |
| `dnsResolver` _[DnsResolver](#dnsresolver)_ | DNS resolver configuration for Envoy's CARES DNS resolver.<br />This configuration applies to all clusters and affects DNS query behavior.<br />See https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/network/dns_resolver/cares/v3/cares_dns_resolver.proto<br />for more information. |  |  |
| `enableReadinessProbeProxyProtocol` _boolean_ | EnableReadinessProbeProxyProtocol enables the PROXY protocol listener filter<br />on the kgateway readiness listener (port 8082).<br />Set this to true if and only if the load balancer in front of the gateway<br />prepends PROXY protocol headers to incoming TCP connections targeting the<br />readiness port. For example, when using an AWS NLB with proxy protocol v2<br />enabled at the target group level<br />(`service.beta.kubernetes.io/aws-load-balancer-proxy-protocol: "*"`).<br />Defaults to false. |  |  |
| `maxDownstreamConnections` _integer_ | MaxDownstreamConnections caps active downstream connections across all listeners. Unset by default (no limit).<br />This is bootstrap configuration, so changing it restarts the proxy.<br /><br />Must be at most 9007199254740991 (2^53-1). |  | Maximum: 9.007199254740991e+15 <br />Minimum: 1 <br /> |


#### EnvoyContainer



EnvoyContainer configures the container running Envoy.



_Appears in:_
- [KubernetesProxyConfig](#kubernetesproxyconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `bootstrap` _[EnvoyBootstrap](#envoybootstrap)_ | Initial envoy configuration. |  |  |
| `image` _[Image](#image)_ | The envoy container image. See<br />https://kubernetes.io/docs/concepts/containers/images<br />for details.<br /><br />Default values, which may be overridden individually:<br /><br />	registry: quay.io/solo-io<br />	repository: envoy-wrapper<br />	tag: <kgateway version><br />	pullPolicy: IfNotPresent |  |  |
| `securityContext` _[SecurityContext](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#securitycontext-v1-core)_ | The security context for this container. See<br />https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#securitycontext-v1-core<br />for details. |  |  |
| `resources` _[ResourceRequirements](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#resourcerequirements-v1-core)_ | The compute resources required by this container. See<br />https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/<br />for details. |  |  |
| `extraArgs` _string array_ | Additional arguments to pass to the Envoy binary.<br /><br />Similar to Kubernetes container args, variable references $(VAR_NAME) are<br />expanded using the container's environment. If a variable cannot be<br />resolved, the reference is left unchanged. Double $$ are reduced to a<br />single $, which allows escaping the $(VAR_NAME) syntax.<br /><br />The following Envoy flags are already managed by kgateway and must not be<br />set here: `--disable-hot-restart`, `--service-node`, `--log-level`, and<br />`--component-log-level`. Consider using a DeploymentOverlay to override these values if desired.<br /><br />By default, kgateway starts Envoy with `--drain-time-s 60` and<br />`--drain-strategy immediate`. A flag that you set here replaces its default.<br />For example, set `--drain-time-s 600` and `--drain-strategy gradual` to<br />restore the Envoy defaults. |  | MaxItems: 32 <br />MinItems: 1 <br /> |
| `env` _[EnvVar](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#envvar-v1-core) array_ | The container environment variables. |  |  |
| `extraVolumeMounts` _[VolumeMount](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#volumemount-v1-core) array_ | Additional volume mounts to add to the container. See<br />https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#volumemount-v1-core<br />for details. |  |  |


#### EnvoyHealthCheck



EnvoyHealthCheck represents configuration for Envoy's health check filter.
The filter will be configured in No pass through mode, and will only match requests with the specified path.



_Appears in:_
- [HTTPSettings](#httpsettings)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `path` _string_ | Path defines the exact path that will be matched for health check requests. |  | MaxLength: 2048 <br />Pattern: `^/[-a-zA-Z0-9@:%.+~#?&/=_]+$` <br /> |


#### ExtAuthBufferSettings



ExtAuthBufferSettings configures how the request body should be buffered.



_Appears in:_
- [ExtAuthProvider](#extauthprovider)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `maxRequestBytes` _integer_ | MaxRequestBytes sets the maximum size of a message body to buffer.<br />Requests exceeding this size will receive HTTP 413 and not be sent to the auth service. |  | Minimum: 1 <br /> |
| `allowPartialMessage` _boolean_ | AllowPartialMessage determines if partial messages should be allowed.<br />When true, requests will be sent to the auth service even if they exceed maxRequestBytes.<br />The default behavior is false. | false |  |
| `packAsBytes` _boolean_ | PackAsBytes determines if the body should be sent as raw bytes.<br />When true, the body is sent as raw bytes in the raw_body field.<br />When false, the body is sent as UTF-8 string in the body field.<br />The default behavior is false. | false |  |


#### ExtAuthPolicy



ExtAuthPolicy configures external authentication/authorization for a route.
This policy will determine the ext auth server to use and how to talk to it.
Note that most of these fields are passed along as is to Envoy.
For more details on particular fields please see the Envoy ExtAuth documentation.
https://raw.githubusercontent.com/envoyproxy/envoy/f910f4abea24904aff04ec33a00147184ea7cffa/api/envoy/extensions/filters/http/ext_authz/v3/ext_authz.proto



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `extensionRef` _[NamespacedObjectReference](#namespacedobjectreference)_ | ExtensionRef references the GatewayExtension that should be used for auth. |  |  |
| `withRequestBody` _[ExtAuthRouteBufferSettings](#extauthroutebuffersettings)_ | WithRequestBody overrides how the request body is buffered and sent to the<br />auth service referenced by extensionRef, on the routes this policy applies to.<br />Set maxRequestBytes to buffer the body, or disable to turn off buffering that<br />the GatewayExtension enables.<br />Warning buffering has implications for streaming and therefore performance. |  |  |
| `contextExtensions` _object (keys:string, values:string)_ | Additional context for the auth service. |  |  |
| `disable` _[PolicyDisable](#policydisable)_ | Disable all external auth filters.<br />Can be used to disable external auth policies applied at a higher level in the config hierarchy. |  |  |


#### ExtAuthProvider



ExtAuthProvider defines the configuration for an ExtAuth provider.



_Appears in:_
- [GatewayExtensionSpec](#gatewayextensionspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `grpcService` _[ExtGrpcService](#extgrpcservice)_ | GrpcService is the GRPC service that will handle the auth.<br />Mutually exclusive with HttpService. |  |  |
| `httpService` _[ExtHttpService](#exthttpservice)_ | HttpService is the HTTP service that will handle the auth.<br />Mutually exclusive with GrpcService. |  |  |
| `headersToForward` _string array_ | HeadersToForward specifies which headers from the client request should be<br />forwarded to the external authorization service.<br /><br />HTTP services by default have the following headers forwarded: Host, Method, Path, Content-Length, Authorization.<br /><br />If this field is omitted, gRPC services will have all client request headers forwarded,<br />while HTTP services will only receive the default headers described above.<br /><br />Common examples: ["cookie", "authorization", "x-forwarded-for"]<br />More info is available on the [Envoy docs](https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/http/ext_authz/v3/ext_authz.proto#envoy-v3-api-field-extensions-filters-http-ext-authz-v3-extauthz-allowed-headers) |  |  |
| `failOpen` _boolean_ | FailOpen determines if requests are allowed when the ext auth service is unavailable.<br />Defaults to false, meaning requests will be denied if the ext auth service is unavailable. | false |  |
| `clearRouteCache` _boolean_ | ClearRouteCache determines if the route cache should be cleared to allow the<br />external authentication service to correctly affect routing decisions. | false |  |
| `withRequestBody` _[ExtAuthBufferSettings](#extauthbuffersettings)_ | WithRequestBody allows the request body to be buffered and sent to the auth service.<br />Warning: buffering has implications for streaming and therefore performance. |  |  |
| `statusOnError` _integer_ | StatusOnError sets the HTTP status response code that is returned to the client when the<br />auth server returns an error or cannot be reached. Must be one of the status codes<br />that Envoy defines (envoy.type.v3.StatusCode): 100, 200-208, 226, 300-305, 307, 308,<br />400-417, 421-424, 426, 428, 429, 431, 500-508, 510 or 511.<br />The default matches the deny response code of 403 Forbidden. | 403 | Enum: [100 200 201 202 203 204 205 206 207 208 226 300 301 302 303 304 305 307 308 400 401 402 403 404 405 406 407 408 409 410 411 412 413 414 415 416 417 421 422 423 424 426 428 429 431 500 501 502 503 504 505 506 507 508 510 511] <br /> |
| `statPrefix` _string_ | StatPrefix is an optional prefix to include when emitting stats from the extauthz filter,<br />enabling different instances of the filter to have unique stats. |  | MinLength: 1 <br /> |


#### ExtAuthRouteBufferSettings



ExtAuthRouteBufferSettings configures request body buffering for one ext auth
provider on the routes a TrafficPolicy applies to. Exactly one of maxRequestBytes
or disable must be set.


It has no packAsBytes: Envoy reads that setting only from the GatewayExtension.



_Appears in:_
- [ExtAuthPolicy](#extauthpolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `maxRequestBytes` _integer_ | MaxRequestBytes sets the maximum size of a message body to buffer.<br />Requests exceeding this size will receive HTTP 413 and not be sent to the auth service. |  | Minimum: 1 <br /> |
| `allowPartialMessage` _boolean_ | AllowPartialMessage determines if partial messages should be allowed.<br />When true, requests will be sent to the auth service even if they exceed maxRequestBytes.<br />The default behavior is false. |  |  |
| `disable` _[PolicyDisable](#policydisable)_ | Disable turns off request body buffering that the GatewayExtension enables.<br />The auth check then runs on headers alone: the request body is not sent to<br />the auth service, and the GatewayExtension's maxRequestBytes limit does not<br />apply. Use it for routes that carry large or streaming bodies.<br /><br />Unlike extAuth.disable, this follows normal policy priority: a policy that<br />wins the merge for this provider replaces it, together with its<br />contextExtensions. |  |  |


#### ExtGrpcService



ExtGrpcService defines the GRPC service that will handle the processing.



_Appears in:_
- [ExtAuthProvider](#extauthprovider)
- [ExtProcProvider](#extprocprovider)
- [RateLimitProvider](#ratelimitprovider)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `backendRef` _[BackendRef](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#backendref)_ | BackendRef references the backend GRPC service. |  |  |
| `authority` _string_ | Authority is the authority header to use for the GRPC service. |  |  |
| `requestTimeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | RequestTimeout is the timeout for the gRPC request. This is the timeout for a specific request. |  | MaxLength: 32 <br />Type: string <br /> |
| `retry` _[ExtSvcRetryPolicy](#extsvcretrypolicy)_ | Retry specifies the retry policy for gRPC streams associated with the service. |  |  |


#### ExtHttpService



ExtHttpService defines the HTTP service that will handle external authorization.



_Appears in:_
- [ExtAuthProvider](#extauthprovider)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `backendRef` _[BackendRef](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#backendref)_ | BackendRef references the backend HTTP service. |  |  |
| `pathPrefix` _string_ | PathPrefix is prepended to the authorization request path.<br />If omitted, the original request path is used. |  |  |
| `requestTimeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | RequestTimeout is the timeout for the HTTP request. Default timeout is 2 seconds. |  | MaxLength: 32 <br />Type: string <br /> |
| `authorizationRequest` _[AuthorizationRequest](#authorizationrequest)_ | AuthorizationRequest configures the authorization request to the external service. |  |  |
| `authorizationResponse` _[AuthorizationResponse](#authorizationresponse)_ | AuthorizationResponse configures the authorization response from the external service. |  |  |
| `retry` _[ExtSvcRetryPolicy](#extsvcretrypolicy)_ | Retry specifies the retry policy for HTTP requests to the authorization service. |  |  |


#### ExtProcPolicy



ExtProcPolicy defines the configuration for the Envoy External Processing filter.



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `extensionRef` _[NamespacedObjectReference](#namespacedobjectreference)_ | ExtensionRef references the GatewayExtension that should be used for external processing. |  |  |
| `processingMode` _[ProcessingMode](#processingmode)_ | ProcessingMode defines how the filter should interact with the request/response streams |  |  |
| `disable` _[PolicyDisable](#policydisable)_ | Disable all external processing filters.<br />Can be used to disable external processing policies applied at a higher level in the config hierarchy. |  |  |


#### ExtProcProvider



ExtProcProvider defines the configuration for an ExtProc provider.



_Appears in:_
- [GatewayExtensionSpec](#gatewayextensionspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `grpcService` _[ExtGrpcService](#extgrpcservice)_ | GrpcService is the GRPC service that will handle the processing. |  |  |
| `failOpen` _boolean_ | FailOpen determines if requests are allowed when the ext proc service is unavailable.<br />Defaults to true, meaning requests are allowed upstream even if the ext proc service is unavailable. | true |  |
| `processingMode` _[ProcessingMode](#processingmode)_ | ProcessingMode defines how the filter should interact with the request/response streams. |  |  |
| `allowProcessingModeOverride` _boolean_ | AllowProcessingModeOverride determines if the processing mode can be overridden.<br />Defaults to false, meaning the processing mode cannot be overridden. | false |  |
| `allowedProcessingModeOverrides` _[ProcessingMode](#processingmode) array_ | AllowedProcessingModeOverrides specifies which processing modes are allowed to override the default.<br />Empty or unspecified means all overrides are allowed (if AllowProcessingModeOverride is true).<br />This is an allowlist; any processing mode in this list will allow the override to the specified mode.<br />If AllowProcessingModeOverride is false, this field is ignored.<br />See: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/http/ext_proc/v3/ext_proc.proto#envoy-v3-api-field-extensions-filters-http-ext-proc-v3-externalprocessor-allowed-override-modes |  |  |
| `messageTimeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | MessageTimeout is the timeout for each message sent to the external processing server.<br />Must be between 1ms and 1h. |  | MaxLength: 32 <br />Type: string <br /> |
| `maxMessageTimeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | MaxMessageTimeout specifies the upper bound of override_message_timeout that may be sent from the external processing server.<br />Must be between 1ms and 1h. If unset, the override_message_timeout API is disabled. |  | MaxLength: 32 <br />Type: string <br /> |
| `statPrefix` _string_ | StatPrefix is an optional prefix to include when emitting stats from the extproc filter,<br />enabling different instances of the filter to have unique stats. |  | MinLength: 1 <br /> |
| `routeCacheAction` _[ExtProcRouteCacheAction](#extprocroutecacheaction)_ | RouteCacheAction describes the route cache action to be taken when an<br />external processor response is received in response to request headers.<br />The default behavior is "FromResponse" which will only clear the route cache when<br />an external processing response has the clear_route_cache field set. | FromResponse | Enum: [FromResponse Clear Retain] <br /> |
| `metadataOptions` _[MetadataOptions](#metadataoptions)_ | MetadataOptions allows configuring metadata namespaces to forwarded or received from the external<br />processing server. |  |  |
| `requestAttributes` _string array_ | RequestAttributes specifies a list of Envoy attribute expressions whose values will be<br />included in the ProcessingRequest.attributes map sent to the external processing server<br />on every HTTP request.<br />See: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/http/ext_proc/v3/ext_proc.proto |  |  |
| `filterStage` _[FilterStageSpec](#filterstagespec)_ | FilterStage specifies where in the HTTP filter chain the ExtProc filter<br />should be placed. If not specified, the ExtProc filter defaults to running<br />after the AuthZ stage. |  |  |


#### ExtProcRouteCacheAction

_Underlying type:_ _string_





_Appears in:_
- [ExtProcProvider](#extprocprovider)

| Field | Description |
| --- | --- |
| `FromResponse` | RouteCacheActionFromResponse is the default behavior, which clears the route cache only<br />when the clear_route_cache field is set in an external processor response.<br /> |
| `Clear` | RouteCacheActionClear always clears the route cache irrespective of the<br />clear_route_cache field in the external processor response.<br /> |
| `Retain` | RouteCacheActionRetain never clears the route cache irrespective of the<br />clear_route_cache field in the external processor response.<br /> |


#### ExtSvcRetryPolicy







_Appears in:_
- [ExtGrpcService](#extgrpcservice)
- [ExtHttpService](#exthttpservice)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `attempts` _integer_ | Attempts specifies the number of retry attempts for a request.<br />Defaults to 1 attempt if not set.<br />A value of 0 effectively disables retries. | 1 | Minimum: 0 <br /> |
| `backoff` _[RetryBackoff](#retrybackoff)_ | Backoff specifies the retry backoff strategy.<br />If not set, a default backoff with a base interval of 1000ms is used. The default max interval is 10 times the base interval. |  |  |


#### FaultAbort



FaultAbort configures request abort injection.



_Appears in:_
- [FaultInjectionPolicy](#faultinjectionpolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `httpStatus` _integer_ | HttpStatus is the HTTP status code to return when aborting a request. |  | Maximum: 599 <br />Minimum: 200 <br /> |
| `grpcStatus` _integer_ | GrpcStatus is the gRPC status code to return when aborting a request. |  | Maximum: 16 <br />Minimum: 0 <br /> |
| `percentage` _integer_ | Percentage of requests to abort. Defaults to 100. | 100 | Maximum: 100 <br />Minimum: 0 <br /> |


#### FaultDelay



FaultDelay configures latency injection.



_Appears in:_
- [FaultInjectionPolicy](#faultinjectionpolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `fixedDelay` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | FixedDelay is the duration to delay before forwarding the request. |  | MaxLength: 32 <br />Type: string <br /> |
| `percentage` _integer_ | Percentage of requests to inject the delay on. Defaults to 100. | 100 | Maximum: 100 <br />Minimum: 0 <br /> |


#### FaultInjectionPolicy



FaultInjectionPolicy configures fault injection for testing service resiliency.
At least one of delay, abort, responseRateLimit, or disable must be specified.



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `delay` _[FaultDelay](#faultdelay)_ | Delay injects latency into requests before forwarding upstream. |  |  |
| `abort` _[FaultAbort](#faultabort)_ | Abort injects HTTP or gRPC errors to terminate requests early. |  |  |
| `responseRateLimit` _[FaultResponseRateLimit](#faultresponseratelimit)_ | ResponseRateLimit limits the response body data rate to simulate<br />slow or degraded upstream connections. |  |  |
| `maxActiveFaults` _integer_ | MaxActiveFaults limits the number of concurrent active faults.<br />When this limit is reached, new requests will not have faults injected.<br />If not specified, defaults to unlimited. |  | Format: uint32 <br />Maximum: 4.294967295e+09 <br />Minimum: 0 <br /> |
| `disable` _[PolicyDisable](#policydisable)_ | Disable the fault injection filter.<br />Can be used to disable fault injection policies applied at a higher level<br />in the config hierarchy. |  |  |


#### FaultResponseRateLimit



FaultResponseRateLimit configures response body rate limiting to simulate
slow upstream connections.



_Appears in:_
- [FaultInjectionPolicy](#faultinjectionpolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `kbitsPerSecond` _integer_ | KbitsPerSecond limits the response rate to the specified kilobits per second. |  | Minimum: 1 <br /> |
| `percentage` _integer_ | Percentage of requests to apply the rate limit on. Defaults to 100. | 100 | Maximum: 100 <br />Minimum: 0 <br /> |


#### FileSink

_Underlying type:_ _struct_

FileSink represents the file sink configuration for access logs.



_Appears in:_
- [AccessLog](#accesslog)



#### FilterStage

_Underlying type:_ _string_

FilterStage represents well-known positions in the HTTP filter chain.

_Validation:_
- Enum: [Fault AuthN AuthZ RateLimit Route]

_Appears in:_
- [FilterStageSpec](#filterstagespec)

| Field | Description |
| --- | --- |
| `Fault` | FilterStageFault is the earliest stage in the filter chain.<br /> |
| `AuthN` | FilterStageAuthN is the authentication stage.<br /> |
| `AuthZ` | FilterStageAuthZ is the authorization stage.<br /> |
| `RateLimit` | FilterStageRateLimit is the rate limiting stage.<br /> |
| `Route` | FilterStageRoute is the final processing stage before routing to upstream.<br />The terminal Router filter always runs after this stage.<br /> |


#### FilterStagePredicate

_Underlying type:_ _string_

FilterStagePredicate specifies placement relative to a stage.

_Validation:_
- Enum: [Before During After]

_Appears in:_
- [FilterStageSpec](#filterstagespec)

| Field | Description |
| --- | --- |
| `Before` | FilterStagePredicateBefore places the filter before the specified stage.<br /> |
| `During` | FilterStagePredicateDuring places the filter during the specified stage.<br /> |
| `After` | FilterStagePredicateAfter places the filter after the specified stage.<br /> |


#### FilterStageSpec



FilterStageSpec specifies where in the HTTP filter chain a filter should
be placed.



_Appears in:_
- [Buffer](#buffer)
- [ExtProcProvider](#extprocprovider)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `stage` _[FilterStage](#filterstage)_ | Stage selects the well-known position in the filter chain. |  | Enum: [Fault AuthN AuthZ RateLimit Route] <br /> |
| `predicate` _[FilterStagePredicate](#filterstagepredicate)_ | Predicate specifies placement relative to the stage: Before, During,<br />or After. | During | Enum: [Before During After] <br /> |
| `weight` _integer_ | Weight controls ordering among multiple filters at the same<br />stage and predicate. Higher weight places the filter earlier in the<br />chain. Defaults to 0. Filters with the same stage, predicate, and<br />weight are sorted alphabetically by filter name for consistency. | 0 |  |




#### ForwardClientCertDetails



ForwardClientCertDetails configures how Envoy handles the x-forwarded-client-cert (XFCC)
header forwarded to upstream backends.



_Appears in:_
- [HTTPSettings](#httpsettings)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `mode` _[ForwardClientCertMode](#forwardclientcertmode)_ | Mode controls how Envoy handles the XFCC header on the request forwarded upstream.<br />If unset and Details is provided, Mode defaults to SanitizeSet.<br />If both Mode and Details are unset, this field has no effect.<br /><br />- Sanitize: do not send the XFCC header upstream.<br />- ForwardOnly: forward the XFCC header in the request unchanged.<br />- AppendForward: append the current client's details to the XFCC header.<br />- SanitizeSet: reset the XFCC header with the current client's details, ignoring any client-supplied value.<br />- AlwaysForwardOnly: always forward the XFCC header, even for non-mTLS connections. |  | Enum: [Sanitize ForwardOnly AppendForward SanitizeSet AlwaysForwardOnly] <br /> |
| `details` _[SetCurrentClientCertDetails](#setcurrentclientcertdetails)_ | Details selects which fields from the downstream client certificate are written into<br />the XFCC header that is sent upstream. These fields are only honored by Envoy when<br />Mode is AppendForward or SanitizeSet. |  |  |


#### ForwardClientCertMode

_Underlying type:_ _string_

ForwardClientCertMode is the XFCC header forwarding mode for HTTP Connection Manager.



_Appears in:_
- [ForwardClientCertDetails](#forwardclientcertdetails)

| Field | Description |
| --- | --- |
| `Sanitize` | ForwardClientCertModeSanitize strips the XFCC header from requests forwarded upstream.<br /> |
| `ForwardOnly` | ForwardClientCertModeForwardOnly forwards the XFCC header from the request unchanged.<br /> |
| `AppendForward` | ForwardClientCertModeAppendForward appends the current client's details to the XFCC header.<br /> |
| `SanitizeSet` | ForwardClientCertModeSanitizeSet resets the XFCC header with the current client's details,<br />ignoring any client-supplied value.<br /> |
| `AlwaysForwardOnly` | ForwardClientCertModeAlwaysForwardOnly always forwards the XFCC header, even for non-mTLS connections.<br /> |


#### FractionalPercent



FractionalPercent represents a fraction as a numerator and denominator.
Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/type/v3/percent.proto#envoy-v3-api-msg-type-v3-fractionalpercent



_Appears in:_
- [RuntimeFilter](#runtimefilter)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `numerator` _integer_ | Specifies the numerator. Defaults to 0. |  | Minimum: 0 <br /> |
| `denominator` _[DenominatorType](#denominatortype)_ | Specifies the denominator. If the denominator specified is less than the numerator,<br />the final fractional percentage is capped at 1 (100%).<br />Defaults to HUNDRED. |  | Enum: [HUNDRED TEN_THOUSAND MILLION] <br /> |


#### GRPCWebPolicy



GRPCWebPolicy configures gRPC-Web to gRPC conversion.



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `disable` _[PolicyDisable](#policydisable)_ | Disable gRPC-Web.<br />Can be used to disable gRPC-Web enabled by a policy applied at a higher level in the<br />config hierarchy. |  |  |


#### GatewayExtension









| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `apiVersion` _string_ | `gateway.kgateway.dev/v1alpha1` | | |
| `kind` _string_ | `GatewayExtension` | | |
| `kind` _string_ | Kind is a string value representing the REST resource this object represents.<br />Servers may infer this from the endpoint the client submits requests to.<br />Cannot be updated.<br />In CamelCase.<br />More info: https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#types-kinds |  |  |
| `apiVersion` _string_ | APIVersion defines the versioned schema of this representation of an object.<br />Servers should convert recognized schemas to the latest internal value, and<br />may reject unrecognized values.<br />More info: https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#resources |  |  |
| `metadata` _[ObjectMeta](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#objectmeta-v1-meta)_ | Refer to Kubernetes API documentation for fields of `metadata`. |  |  |
| `spec` _[GatewayExtensionSpec](#gatewayextensionspec)_ |  |  |  |
| `status` _[GatewayExtensionStatus](#gatewayextensionstatus)_ |  |  |  |


#### GatewayExtensionSpec



GatewayExtensionSpec defines the desired state of GatewayExtension.



_Appears in:_
- [GatewayExtension](#gatewayextension)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `type` _[GatewayExtensionType](#gatewayextensiontype)_ | Deprecated: Setting this field has no effect.<br />Type indicates the type of the GatewayExtension to be used. |  | Enum: [ExtAuth ExtProc RateLimit JWT OAuth2] <br /> |
| `extAuth` _[ExtAuthProvider](#extauthprovider)_ | ExtAuth configuration for ExtAuth extension type. |  |  |
| `extProc` _[ExtProcProvider](#extprocprovider)_ | ExtProc configuration for ExtProc extension type. |  |  |
| `rateLimit` _[RateLimitProvider](#ratelimitprovider)_ | RateLimit configuration for RateLimit extension type. |  |  |
| `jwt` _[JWT](#jwt)_ | JWT configuration for JWT extension type. |  |  |
| `oauth2` _[OAuth2Provider](#oauth2provider)_ | OAuth2 configuration for OAuth2 extension type. |  |  |


#### GatewayExtensionStatus



GatewayExtensionStatus defines the observed state of GatewayExtension.



_Appears in:_
- [GatewayExtension](#gatewayextension)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `conditions` _[Condition](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#condition-v1-meta) array_ | Conditions is the list of conditions for the GatewayExtension. |  | MaxItems: 8 <br /> |


#### GatewayExtensionType

_Underlying type:_ _string_

GatewayExtensionType indicates the type of the GatewayExtension.



_Appears in:_
- [GatewayExtensionSpec](#gatewayextensionspec)

| Field | Description |
| --- | --- |
| `ExtAuth` | GatewayExtensionTypeExtAuth is the type for Extauth extensions.<br /> |
| `ExtProc` | GatewayExtensionTypeExtProc is the type for ExtProc extensions.<br /> |
| `RateLimit` | GatewayExtensionTypeRateLimit is the type for RateLimit extensions.<br /> |
| `JWT` | GatewayExtensionTypeJWT is the type for the JWT extensions<br /> |
| `OAuth2` | GatewayExtensionTypeOAuth2 is the type for OAuth2 extensions.<br /> |


#### GatewayParameters



A GatewayParameters contains configuration that is used to dynamically
provision kgateway's data plane (Envoy proxy instance), based on a
Kubernetes Gateway.





| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `apiVersion` _string_ | `gateway.kgateway.dev/v1alpha1` | | |
| `kind` _string_ | `GatewayParameters` | | |
| `kind` _string_ | Kind is a string value representing the REST resource this object represents.<br />Servers may infer this from the endpoint the client submits requests to.<br />Cannot be updated.<br />In CamelCase.<br />More info: https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#types-kinds |  |  |
| `apiVersion` _string_ | APIVersion defines the versioned schema of this representation of an object.<br />Servers should convert recognized schemas to the latest internal value, and<br />may reject unrecognized values.<br />More info: https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#resources |  |  |
| `metadata` _[ObjectMeta](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#objectmeta-v1-meta)_ | Refer to Kubernetes API documentation for fields of `metadata`. |  |  |
| `spec` _[GatewayParametersSpec](#gatewayparametersspec)_ |  |  |  |
| `status` _[GatewayParametersStatus](#gatewayparametersstatus)_ |  |  |  |


#### GatewayParametersOverlays







_Appears in:_
- [KubernetesProxyConfig](#kubernetesproxyconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `deploymentOverlay` _[KubernetesResourceOverlay](#kubernetesresourceoverlay)_ | deploymentOverlay allows specifying overrides for the generated Deployment resource. |  |  |
| `serviceOverlay` _[KubernetesResourceOverlay](#kubernetesresourceoverlay)_ | serviceOverlay allows specifying overrides for the generated Service resource. |  |  |
| `serviceAccountOverlay` _[KubernetesResourceOverlay](#kubernetesresourceoverlay)_ | serviceAccountOverlay allows specifying overrides for the generated ServiceAccount resource. |  |  |
| `podDisruptionBudget` _[KubernetesResourceOverlay](#kubernetesresourceoverlay)_ | podDisruptionBudget allows creating a PodDisruptionBudget for the proxy.<br />If absent, no PDB is created. If present, a PDB is created with its selector<br />automatically configured to target the proxy Deployment.<br />The metadata and spec fields from this overlay are applied to the generated PDB. |  |  |
| `horizontalPodAutoscaler` _[KubernetesResourceOverlay](#kubernetesresourceoverlay)_ | horizontalPodAutoscaler allows creating a HorizontalPodAutoscaler for the proxy.<br />If absent, no HPA is created. If present, an HPA is created with its scaleTargetRef<br />automatically configured to target the proxy Deployment.<br />The metadata and spec fields from this overlay are applied to the generated HPA. |  |  |
| `verticalPodAutoscaler` _[KubernetesResourceOverlay](#kubernetesresourceoverlay)_ | verticalPodAutoscaler allows creating a VerticalPodAutoscaler for the proxy.<br />If absent, no VPA is created. If present, a VPA is created with its targetRef<br />automatically configured to target the proxy Deployment.<br />The metadata and spec fields from this overlay are applied to the generated VPA. |  |  |


#### GatewayParametersSpec



A GatewayParametersSpec describes the type of environment/platform in which
the proxy will be provisioned.



_Appears in:_
- [GatewayParameters](#gatewayparameters)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `kube` _[KubernetesProxyConfig](#kubernetesproxyconfig)_ | The proxy will be deployed on Kubernetes. Overlays (fields named with<br />the suffix 'Overlay') are applied after non-overlay configurations<br />("configs"). Configs on a GatewayClass (inside of GatewayParameters) are<br />applied before configs on a Gateway (inside of GatewayParameters), which<br />merge together. Overlays on a GatewayClass are then applied, and<br />finally, overlays on a Gateway. It is recommended to use an overlay only<br />if necessary (no config exists that can achieve the same goal) for<br />smoother upgrades, readability, and earlier and improved validation. |  |  |
| `selfManaged` _[SelfManagedGateway](#selfmanagedgateway)_ | The proxy will be self-managed and not auto-provisioned. |  |  |


#### GatewayParametersStatus



The current conditions of the GatewayParameters. This is not currently implemented.



_Appears in:_
- [GatewayParameters](#gatewayparameters)



#### GcpBackend



GcpBackend is the GCP backend configuration.



_Appears in:_
- [BackendSpec](#backendspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `host` _string_ | Host is the hostname of the GCP service to connect to.<br />This will be used for SNI and as the target address. |  | MinLength: 1 <br /> |
| `audience` _string_ | Audience is the GCP service account audience URL.<br />When omitted, defaults to "https://\{host\}".<br />This is used by the GCP authn filter to request the appropriate token. |  | MinLength: 1 <br /> |


#### GracefulShutdownSpec







_Appears in:_
- [Pod](#pod)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `enabled` _boolean_ | Enable grace period before shutdown to finish current requests.  When<br />enabled, a preStop hook calls /healthcheck/fail on Envoy's admin port,<br />which causes the /ready endpoint to return 503 (DRAINING). This makes<br />the Kubernetes readiness probe fail, removing the pod from Service<br />endpoints so new traffic stops arriving (unless all endpoints are<br />draining -- see KEP-1669: Proxy Terminating Endpoints). The hook then<br />sleeps for SleepTimeSeconds to allow in-flight requests to complete. |  |  |
| `sleepTimeSeconds` _integer_ | Time (in seconds) for the preStop hook to wait before allowing Envoy to terminate |  | Maximum: 3.1536e+07 <br />Minimum: 0 <br /> |


#### GrpcStats



GrpcStats configures Envoy's gRPC statistics HTTP filter
(envoy.filters.http.grpc_stats), emitting per-service/method gRPC metrics
that upstream_rq_xx cannot express (gRPC is HTTP 200 regardless of grpc-status).


Exactly one of statsForAllMethods or methodAllowlist must be set.



_Appears in:_
- [HTTPSettings](#httpsettings)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `statsForAllMethods` _boolean_ | StatsForAllMethods enables emitting stats for every gRPC method seen on the<br />listener. Mutually exclusive with methodAllowlist.<br /><br />Every distinct method name that a client sends creates a new set of stats,<br />and Envoy never frees them, so clients can grow proxy memory and the<br />/metrics output without bound by sending made-up method names. Envoy<br />documents this option as safe only when all clients are trusted. For a<br />listener that untrusted clients can reach, use methodAllowlist instead.<br />Only requests that a route sends to a backend are counted, so a listener<br />whose GRPCRoutes match only exact service and method pairs creates stats<br />for those names alone. |  |  |
| `methodAllowlist` _string array_ | MethodAllowlist entries are fully-qualified gRPC methods, e.g. "/pkg.Service/Method".<br />Only methods in this list get per-method stats. Mutually exclusive with statsForAllMethods. |  | MaxItems: 128 <br />MinItems: 1 <br /> |
| `enableUpstreamStats` _boolean_ | EnableUpstreamStats emits a histogram for the upstream (wire) latency of each request. |  |  |


#### GrpcStatus

_Underlying type:_ _string_

GrpcStatus represents possible gRPC statuses.

_Validation:_
- Enum: [OK CANCELED UNKNOWN INVALID_ARGUMENT DEADLINE_EXCEEDED NOT_FOUND ALREADY_EXISTS PERMISSION_DENIED RESOURCE_EXHAUSTED FAILED_PRECONDITION ABORTED OUT_OF_RANGE UNIMPLEMENTED INTERNAL UNAVAILABLE DATA_LOSS UNAUTHENTICATED]

_Appears in:_
- [GrpcStatusFilter](#grpcstatusfilter)

| Field | Description |
| --- | --- |
| `OK` |  |
| `CANCELED` |  |
| `UNKNOWN` |  |
| `INVALID_ARGUMENT` |  |
| `DEADLINE_EXCEEDED` |  |
| `NOT_FOUND` |  |
| `ALREADY_EXISTS` |  |
| `PERMISSION_DENIED` |  |
| `RESOURCE_EXHAUSTED` |  |
| `FAILED_PRECONDITION` |  |
| `ABORTED` |  |
| `OUT_OF_RANGE` |  |
| `UNIMPLEMENTED` |  |
| `INTERNAL` |  |
| `UNAVAILABLE` |  |
| `DATA_LOSS` |  |
| `UNAUTHENTICATED` |  |


#### GrpcStatusFilter



GrpcStatusFilter filters gRPC requests based on their response status.
Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#enum-config-accesslog-v3-grpcstatusfilter-status



_Appears in:_
- [FilterType](#filtertype)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `statuses` _[GrpcStatus](#grpcstatus) array_ |  |  | Enum: [OK CANCELED UNKNOWN INVALID_ARGUMENT DEADLINE_EXCEEDED NOT_FOUND ALREADY_EXISTS PERMISSION_DENIED RESOURCE_EXHAUSTED FAILED_PRECONDITION ABORTED OUT_OF_RANGE UNIMPLEMENTED INTERNAL UNAVAILABLE DATA_LOSS UNAUTHENTICATED] <br />MinItems: 1 <br /> |
| `exclude` _boolean_ |  |  |  |


#### HTTPSettings







_Appears in:_
- [ListenerConfig](#listenerconfig)
- [ListenerDefaultConfig](#listenerdefaultconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `accessLog` _[AccessLog](#accesslog) array_ | AccessLoggingConfig contains various settings for Envoy's access logging service.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto |  | MaxItems: 16 <br /> |
| `tracing` _[Tracing](#tracing)_ | Tracing contains various settings for Envoy's OpenTelemetry tracer.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/trace/v3/opentelemetry.proto.html |  |  |
| `localReplies` _[LocalReplyConfig](#localreplyconfig)_ | LocalReplies configures how Envoy's local replies are formatted etc. |  |  |
| `upgradeConfig` _[UpgradeConfig](#upgradeconfig)_ | UpgradeConfig contains configuration for HTTP upgrades like WebSocket.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/intro/arch_overview/http/upgrades |  |  |
| `useRemoteAddress` _boolean_ | UseRemoteAddress determines whether to use the remote address for the original client.<br />Note: If this field is omitted, it will fallback to the default value of 'true', which we set for all Envoy HCMs.<br />Thus, setting this explicitly to true is unnecessary (but will not cause any harm).<br />When true, Envoy will use the remote address of the connection as the client address.<br />When false, Envoy will use the X-Forwarded-For header to determine the client address. Furthermore, SkipXffAppend will implicitly be set to true unless explicitly configured.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-use-remote-address |  |  |
| `preserveExternalRequestId` _boolean_ | PreserveExternalRequestId determines whether the connection manager will keep the x-request-id header if passed for<br />a request that is edge (Edge request is the request from external clients to front Envoy) and not reset it, which is the current Envoy behaviour. This defaults to false.<br />See here for more information https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-preserve-external-request-id |  |  |
| `generateRequestId` _boolean_ | GenerateRequestId:  Whether the connection manager will generate the x-request-id header if it does not exist.<br />This defaults to true. Generating a random UUID4 is expensive so in high throughput scenarios where this feature is not desired it can be disabled.<br />See here for more information https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-generate-request-id |  |  |
| `normalizePath` _boolean_ | NormalizePath determines whether the connection manager normalizes the path per RFC 3986 before<br />routing, e.g. collapsing `.` and `..` segments and decoding percent-encoded characters. This<br />defaults to true. Disable this if a backend (e.g. an S3-compatible object store) needs to see<br />the original, unnormalized request path.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-normalize-path |  |  |
| `mergeSlashes` _boolean_ | MergeSlashes determines whether the connection manager merges adjacent slashes in the request<br />path before routing. This defaults to true. Disable this if a backend (e.g. an S3-compatible<br />object store) relies on repeated slashes in the path having meaning, such as object keys that<br />contain "//".<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-merge-slashes |  |  |
| `pathWithEscapedSlashesAction` _[PathWithEscapedSlashesAction](#pathwithescapedslashesaction)_ | PathWithEscapedSlashesAction determines how the connection manager handles requests whose<br />path contains escaped slash sequences (%2F, %2f, %5C, %5c). This runs before path<br />normalization and slash merging. If unset, Envoy's implementation specific default applies,<br />which is currently KeepUnchanged: the escaped sequences are passed through to routing as-is,<br />so a request for /foo%2Fbar does not match a /foo/ prefix.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-path-with-escaped-slashes-action |  | Enum: [KeepUnchanged RejectRequest UnescapeAndRedirect UnescapeAndForward] <br /> |
| `proxy100Continue` _boolean_ | Proxy100Continue determines whether Envoy forwards requests with an<br />Expect: 100-continue header upstream and proxies upstream 100 Continue<br />responses downstream. When unset or false, Envoy handles the response locally. |  |  |
| `xffNumTrustedHops` _integer_ | XffNumTrustedHops is the number of additional ingress proxy hops from the right side of the X-Forwarded-For HTTP header to trust when determining the origin client's IP address.<br />This is mutually exclusive with XffTrustedCIDRs.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-xff-num-trusted-hops |  | Minimum: 0 <br /> |
| `xffTrustedCIDRs` _CIDR array_ | XffTrustedCIDRs are ranges of IPs that may appear in the X-Forwarded-For HTTP header and are trusted when determining the origin client's IP address.<br />This is mutually exclusive with XffNumTrustedHops and requires UseRemoteAddress to be set to false.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/http/original_ip_detection/xff/v3/xff.proto#envoy-v3-api-field-extensions-http-original-ip-detection-xff-v3-xffconfig-xff-trusted-cidrs |  | MinItems: 1 <br /> |
| `skipXFFAppend` _boolean_ | SkipXffAppend specifies whether to skip adding the downstream's remote IP address to the X-Forwarded-For HTTP header.<br />Note: If omitted, this effectively will default to true when UseRemoteAddress is false, such that Envoy acts as a "transparent proxy".<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-skip-xff-append |  |  |
| `serverHeaderTransformation` _[ServerHeaderTransformation](#serverheadertransformation)_ | ServerHeaderTransformation determines how the server header is transformed.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-server-header-transformation |  | Enum: [Overwrite AppendIfAbsent PassThrough] <br /> |
| `serverName` _string_ | ServerName determines the value of the server header.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-server-name |  | MinLength: 1 <br /> |
| `streamIdleTimeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | StreamIdleTimeout is the idle timeout for HTTP streams.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-stream-idle-timeout |  | MaxLength: 32 <br />Type: string <br /> |
| `idleTimeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | IdleTimeout is the idle timeout for connections.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/protocol.proto#envoy-v3-api-msg-config-core-v3-httpprotocoloptions |  | MaxLength: 32 <br />Type: string <br /> |
| `maxConnectionDuration` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | MaxConnectionDuration is the maximum duration of a connection, measured from<br />when the connection was established. When this duration is reached, Envoy starts<br />the drain sequence. If unset, there is no maximum connection duration.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/protocol.proto#envoy-v3-api-field-config-core-v3-httpprotocoloptions-max-connection-duration |  | MaxLength: 32 <br />Type: string <br /> |
| `maxRequestsPerConnection` _integer_ | MaxRequestsPerConnection sets the maximum number of requests served over a single downstream<br />keepalive connection. When the limit is reached, Envoy closes the connection, which forces<br />clients to reconnect. This allows L4 load balancers like AWS NLB to rebalance long-lived<br />HTTP/2 and gRPC connections across gateway pods.<br />If set to 0 or unspecified, defaults to unlimited.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/protocol.proto#envoy-v3-api-field-config-core-v3-httpprotocoloptions-max-requests-per-connection |  | Minimum: 0 <br /> |
| `maxHeadersCount` _integer_ | MaxHeadersCount sets the maximum number of headers allowed in a request.<br />Downstream requests that exceed this limit will receive a 431 response for HTTP/1.x and a<br />stream reset for HTTP/2. If unset, defaults to Envoy's built-in default of 100.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/protocol.proto#envoy-v3-api-field-config-core-v3-httpprotocoloptions-max-headers-count |  | Minimum: 1 <br /> |
| `http2ProtocolOptions` _[ListenerHTTP2ProtocolOptions](#listenerhttp2protocoloptions)_ | Http2ProtocolOptions configures downstream HTTP/2 behavior on the listener's<br />HttpConnectionManager.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/protocol.proto#config-core-v3-http2protocoloptions |  |  |
| `healthCheck` _[EnvoyHealthCheck](#envoyhealthcheck)_ | HealthCheck configures [Envoy health checks](https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/http/health_check/v3/health_check.proto) |  |  |
| `grpcStats` _[GrpcStats](#grpcstats)_ | GrpcStats configures Envoy's gRPC statistics filter for per-service/method<br />gRPC metrics (including grpc-status) on this listener. |  |  |
| `preserveHttp1HeaderCase` _boolean_ | PreserveHttp1HeaderCase determines whether to preserve the case of HTTP1 request headers.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/configuration/http/http_conn_man/header_casing |  |  |
| `acceptHttp10` _boolean_ | AcceptHTTP10 determines whether to accept incoming HTTP/1.0 and HTTP 0.9 requests.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/protocol.proto#config-core-v3-http1protocoloptions |  |  |
| `defaultHostForHttp10` _string_ | DefaultHostForHttp10 specifies a default host for HTTP/1.0 requests. This is highly suggested if acceptHttp10 is true and a no-op if acceptHttp10 is false.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/protocol.proto#config-core-v3-http1protocoloptions |  | MinLength: 1 <br /> |
| `earlyRequestHeaderModifier` _[HTTPHeaderFilter](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#httpheaderfilter)_ | EarlyRequestHeaderModifier defines header modifications to be applied early in the request processing,<br />before route selection.<br />For example, if you use ExternalAuthz to add a header, you may want to remove it here, to make<br />sure it did not come from the client. |  |  |
| `forwardClientCertDetails` _[ForwardClientCertDetails](#forwardclientcertdetails)_ | ForwardClientCertDetails configures how Envoy handles the x-forwarded-client-cert (XFCC)<br />header and which parts of the downstream client certificate are forwarded to upstream<br />backends. Most modes only have effect on listeners where mTLS is configured. The exceptions<br />are Sanitize, which strips XFCC unconditionally, and AlwaysForwardOnly, which forwards XFCC<br />unconditionally; on a non-mTLS listener under any other mode the setting is a no-op.<br />See: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-forward-client-cert-details |  |  |
| `maxRequestHeadersKb` _integer_ | MaxRequestHeadersKb sets the maximum size of request headers that Envoy will accept.<br />If unset, the Envoy default is 60 KiB.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-max-request-headers-kb |  | Maximum: 8192 <br />Minimum: 1 <br /> |
| `uuidRequestIdConfig` _[UuidRequestIdConfig](#uuidrequestidconfig)_ | UuidRequestIdConfig configures the behavior of the UUID request ID extension.<br />This extension sets the x-request-id header to a UUID value. |  |  |
| `stripHostPortMode` _[StripHostPortMode](#striphostportmode)_ | StripHostPortMode determines whether, and under what conditions, Envoy will strip the port<br />from the Host/authority header. StripMatchingHostPort strips the port only if it matches<br />the listener's own port. StripAnyHostPort strips the port unconditionally.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-strip-matching-host-port<br />See also: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-strip-any-host-port |  | Enum: [MatchingPort AnyPort] <br /> |
| `stripTrailingHostDot` _boolean_ | StripTrailingHostDot determines whether Envoy strips the trailing dot from the<br />Host/authority header before any filter processing or route matching. Without this,<br />a request whose host is a fully qualified domain name with a trailing dot (for example<br />"example.com.") does not match routes configured for the hostname "example.com".<br />The stripped value is also what gets forwarded upstream.<br />If unset, the trailing dot is kept (Envoy's default).<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-field-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-strip-trailing-host-dot |  |  |


#### HashPolicy







_Appears in:_
- [LoadBalancerMaglevConfig](#loadbalancermaglevconfig)
- [LoadBalancerRingHashConfig](#loadbalancerringhashconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `header` _[Header](#header)_ | Header specifies a header's value as a component of the hash key. |  |  |
| `cookie` _[Cookie](#cookie)_ | Cookie specifies a given cookie as a component of the hash key. |  |  |
| `sourceIP` _[SourceIP](#sourceip)_ | SourceIP specifies whether to use the request's source IP address as a component of the hash key. |  |  |
| `terminal` _boolean_ | Terminal, if set, and a hash key is available after evaluating this policy, will cause Envoy to skip the subsequent policies and<br />use the key as it is.<br />This is useful for defining "fallback" policies and limiting the time Envoy spends generating hash keys. |  |  |


#### Header







_Appears in:_
- [HashPolicy](#hashpolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `name` _string_ | Name is the name of the header to use as a component of the hash key. |  | MinLength: 1 <br /> |


#### HeaderFilter



HeaderFilter filters requests based on headers.
Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#config-accesslog-v3-headerfilter



_Appears in:_
- [FilterType](#filtertype)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `header` _[HTTPHeaderMatch](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#httpheadermatch)_ |  |  |  |


#### HeaderName

_Underlying type:_ _string_





_Appears in:_
- [HeaderTransformation](#headertransformation)



#### HeaderSource

_Underlying type:_ _struct_

HeaderSource configures how to retrieve a JWT from a header



_Appears in:_
- [JWTTokenSource](#jwttokensource)



#### HeaderTransformation







_Appears in:_
- [Transform](#transform)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `name` _[HeaderName](#headername)_ | Name is the name of the header to interact with. |  |  |
| `value` _[InjaTemplate](#injatemplate)_ | Value is the Inja template to apply to generate the output value for the header. |  |  |


#### HeaderValue



Header name/value pair.
Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/base.proto#envoy-v3-api-msg-config-core-v3-headervalue



_Appears in:_
- [CommonAccessLogGrpcService](#commonaccessloggrpcservice)
- [CommonAccessLogHttpService](#commonaccessloghttpservice)
- [CommonGrpcService](#commongrpcservice)
- [CommonHttpService](#commonhttpservice)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `key` _string_ | Header name. |  | MinLength: 1 <br /> |
| `value` _string_ | Header value. |  |  |


#### HealthCheck







_Appears in:_
- [BackendConfigPolicySpec](#backendconfigpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `timeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | Timeout is time to wait for a health check response. If the timeout is reached the<br />health check attempt will be considered a failure. Must be at least 1ms. |  | MaxLength: 32 <br />Type: string <br /> |
| `interval` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | Interval is the time between health checks after the backend receives its first request.<br />Must be at least 1ms. |  | MaxLength: 32 <br />Type: string <br /> |
| `noTrafficInterval` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | NoTrafficInterval is the time between health checks before the backend receives<br />its first request. If unset, uses Envoy's default of 60 seconds.<br />Must be at least 1ms. |  | MaxLength: 32 <br />Type: string <br /> |
| `unhealthyThreshold` _integer_ | UnhealthyThreshold is the number of consecutive failed health checks that will be considered<br />unhealthy.<br />Note that for HTTP health checks, if a host responds with a code not in ExpectedStatuses or RetriableStatuses,<br />this threshold is ignored and the host is considered immediately unhealthy. |  | Minimum: 0 <br /> |
| `healthyThreshold` _integer_ | HealthyThreshold is the number of healthy health checks required before a host is marked<br />healthy. Note that during startup, only a single successful health check is<br />required to mark a host healthy. |  | Minimum: 0 <br /> |
| `http` _[HealthCheckHttp](#healthcheckhttp)_ | Http contains the options to configure the HTTP health check. |  |  |
| `grpc` _[HealthCheckGrpc](#healthcheckgrpc)_ | Grpc contains the options to configure the gRPC health check. |  |  |


#### HealthCheckGrpc







_Appears in:_
- [HealthCheck](#healthcheck)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `serviceName` _string_ | ServiceName is the optional name of the service to check. |  |  |
| `authority` _string_ | Authority is the authority header used to make the gRPC health check request.<br />If unset, the name of the cluster this health check is associated<br />with will be used. |  |  |


#### HealthCheckHttp







_Appears in:_
- [HealthCheck](#healthcheck)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `host` _string_ | Host is the value of the host header in the HTTP health check request. If<br />unset, the name of the cluster this health check is associated<br />with will be used. |  |  |
| `path` _string_ | Path is the HTTP path requested. |  |  |
| `method` _string_ | Method is the HTTP method to use.<br />If unset, GET is used. |  | Enum: [GET HEAD POST PUT DELETE OPTIONS TRACE PATCH] <br /> |


#### Host



Host defines a static backend host.



_Appears in:_
- [StaticBackend](#staticbackend)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `host` _string_ | Host is the host name to use for the backend. |  | MinLength: 1 <br /> |
| `port` _integer_ | Port is the port to use for the backend. Must be between 1 and 65535. |  |  |


#### Http1ProtocolOptions



See [Envoy documentation](https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/protocol.proto#envoy-v3-api-msg-config-core-v3-http1protocoloptions) for more details.



_Appears in:_
- [BackendConfigPolicySpec](#backendconfigpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `enableTrailers` _boolean_ | Enables trailers for HTTP/1. By default the HTTP/1 codec drops proxied trailers.<br />Note: Trailers must also be enabled at the gateway level in order for this option to take effect |  |  |
| `preserveHttp1HeaderCase` _boolean_ | PreserveHttp1HeaderCase determines whether to preserve the case of HTTP1 response headers.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/configuration/http/http_conn_man/header_casing |  |  |
| `overrideStreamErrorOnInvalidHttpMessage` _boolean_ | Allows invalid HTTP messaging. When this option is false, then Envoy will terminate<br />HTTP/1.1 connections upon receiving an invalid HTTP message. However,<br />when this option is true, then Envoy will leave the HTTP/1.1 connection<br />open where possible. |  |  |


#### Http2ProtocolOptions







_Appears in:_
- [BackendConfigPolicySpec](#backendconfigpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `initialStreamWindowSize` _[Quantity](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#quantity-resource-api)_ | InitialStreamWindowSize is the initial window size for the stream.<br />Valid values range from 65535 (2^16 - 1, HTTP/2 default) to 2147483647 (2^31 - 1, HTTP/2 maximum).<br />Defaults to 16777216 (16 * 1024 * 1024).<br />Values can be specified with units like "64Ki". |  |  |
| `initialConnectionWindowSize` _[Quantity](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#quantity-resource-api)_ | InitialConnectionWindowSize is similar to InitialStreamWindowSize, but for the connection level.<br />Same range as InitialStreamWindowSize. Defaults to 25165824 (24 * 1024 * 1024).<br />Values can be specified with units like "64Ki". |  |  |
| `maxConcurrentStreams` _integer_ | The maximum number of concurrent streams that the connection can have.<br />Envoy defaults to 1024. |  | Maximum: 2.147483647e+09 <br />Minimum: 1 <br /> |
| `overrideStreamErrorOnInvalidHttpMessage` _boolean_ | Allows invalid HTTP messaging and headers. When disabled (default), then<br />the whole HTTP/2 connection is terminated upon receiving invalid HEADERS frame.<br />When enabled, only the offending stream is terminated. |  |  |
| `connectionKeepalive` _[ConnectionKeepalive](#connectionkeepalive)_ | ConnectionKeepalive enables HTTP/2 keepalive PINGs on upstream connections,<br />actively detecting half-dead connections: if a PING is not acknowledged<br />within the timeout, the connection is closed.<br />See [Envoy documentation](https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/protocol.proto#envoy-v3-api-msg-config-core-v3-keepalivesettings) for more details. |  |  |


#### HttpsUri

_Underlying type:_ _string_

HttpsUri specifies an HTTPS URI

_Validation:_
- Pattern: `^https://([a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?\.)*[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?(:[0-9]{1,5})?(/[a-zA-Z0-9\-._~!$&'()*+,;=:@%]*)*/?(\?[a-zA-Z0-9\-._~!$&'()*+,;=:@%/?]*)?$`

_Appears in:_
- [OAuth2JWTConfig](#oauth2jwtconfig)
- [OAuth2Provider](#oauth2provider)



#### Image



A container image. See https://kubernetes.io/docs/concepts/containers/images
for details.



_Appears in:_
- [EnvoyContainer](#envoycontainer)
- [IstioContainer](#istiocontainer)
- [SdsContainer](#sdscontainer)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `registry` _string_ | The image registry. |  |  |
| `repository` _string_ | The image repository (name). |  |  |
| `tag` _string_ | The image tag.<br /><br />Tag and Digest are coupled at merge time: specifying a non-empty Tag<br />without also specifying a Digest clears any inherited Digest, so the<br />rendered image reference is `repo:tag`. To keep both an inherited (or<br />overridden) tag and digest, specify non-empty values for both fields.<br />To clear an inherited Tag while keeping an inherited Digest, set Tag to<br />the empty string. |  |  |
| `digest` _string_ | The hash digest of the image, e.g. `sha256:12345...`<br /><br />Tag and Digest are coupled at merge time: specifying a non-empty Digest<br />without also specifying a Tag clears any inherited Tag, so the rendered<br />image reference is `repo@digest`. To keep both an inherited (or<br />overridden) tag and digest, specify non-empty values for both fields.<br />To clear an inherited Digest while keeping an inherited Tag, set Digest<br />to the empty string. |  |  |
| `pullPolicy` _[PullPolicy](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#pullpolicy-v1-core)_ | The image pull policy for the container. See<br />https://kubernetes.io/docs/concepts/containers/images/#image-pull-policy<br />for details. |  |  |


#### InjaTemplate

_Underlying type:_ _string_





_Appears in:_
- [BodyTransformation](#bodytransformation)
- [DynamicMetadataValue](#dynamicmetadatavalue)
- [HeaderTransformation](#headertransformation)



#### InternalRedirect



InternalRedirect configures the gateway to handle upstream 3xx redirects inside the
gateway. The gateway follows a valid, fully qualified Location header and returns only
the final response to the client.
Applies only to routes that forward traffic to a backend.



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `redirectResponseCodes` _[InternalRedirectResponseCode](#internalredirectresponsecode) array_ | RedirectResponseCodes are upstream status codes that trigger internal redirects.<br />If unset, only 302 redirects are followed. |  | Enum: [301 302 303 307 308] <br />MaxItems: 5 <br />MinItems: 1 <br /> |
| `allowCrossSchemeRedirect` _boolean_ | AllowCrossSchemeRedirect permits redirects across http/https schemes.<br />Defaults to false. |  |  |
| `responseHeadersToCopy` _[HTTPHeaderName](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#httpheadername) array_ | ResponseHeadersToCopy are copied from the redirect response to the<br />internally redirected request. |  | MaxItems: 16 <br />MinItems: 1 <br /> |
| `maxRedirects` _integer_ | MaxRedirects caps followed redirects for a single downstream request.<br />Defaults to 1. |  | Format: uint32 <br />Maximum: 4.294967295e+09 <br />Minimum: 1 <br /> |


#### InternalRedirectResponseCode

_Underlying type:_ _integer_

InternalRedirectResponseCode is a 3xx response code supported for internal redirects.

_Validation:_
- Enum: [301 302 303 307 308]

_Appears in:_
- [InternalRedirect](#internalredirect)



#### IstioContainer



IstioContainer configures the container running the istio-proxy.



_Appears in:_
- [IstioIntegration](#istiointegration)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `image` _[Image](#image)_ | The container image. See<br />https://kubernetes.io/docs/concepts/containers/images<br />for details. |  |  |
| `securityContext` _[SecurityContext](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#securitycontext-v1-core)_ | The security context for this container. See<br />https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#securitycontext-v1-core<br />for details. |  |  |
| `resources` _[ResourceRequirements](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#resourcerequirements-v1-core)_ | The compute resources required by this container. See<br />https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/<br />for details. |  |  |
| `logLevel` _string_ | Log level for istio-proxy. Options include "info", "debug", "warning", and "error".<br />Default level is info Default is "warning". |  |  |
| `istioDiscoveryAddress` _string_ | The address of the istio discovery service. Defaults to "istiod.istio-system.svc:15012". |  |  |
| `istioMetaMeshId` _string_ | The mesh id of the istio mesh. Defaults to "cluster.local". |  |  |
| `istioMetaClusterId` _string_ | The cluster id of the istio cluster. Defaults to "Kubernetes". |  |  |


#### IstioIntegration



IstioIntegration configures the Istio integration settings used by kgateway's data plane



_Appears in:_
- [KubernetesProxyConfig](#kubernetesproxyconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `istioProxyContainer` _[IstioContainer](#istiocontainer)_ | Configuration for the container running istio-proxy.<br />Note that if Istio integration is not enabled, the istio container will not be injected<br />into the gateway proxy deployment. |  |  |
| `customSidecars` _[Container](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#container-v1-core) array_ | Deprecated: This field was never implemented in v2 and will be deleted.<br />If you need custom TLS certificate handling, use the built-in SDS (Secret Discovery<br />Service) container via the sdsContainer field instead. For other sidecar needs,<br />use a deployment overlay. Example overlay that adds a sidecar:<br /><br />	spec:<br />	  kube:<br />	    deploymentOverlay:<br />	      spec:<br />	        template:<br />	          spec:<br />	            containers:<br />	              - name: my-sidecar<br />	                image: my-sidecar:latest |  |  |


#### JWKS



JWKS (JSON Web Key Set) configures the source for the JWKS
Exactly one of LocalJWKS or RemoteJWKS must be specified.



_Appears in:_
- [JWTProvider](#jwtprovider)
- [NamedJWTProvider](#namedjwtprovider)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `local` _[LocalJWKS](#localjwks)_ | LocalJWKS configures getting the public keys to validate the JWT from a Kubernetes configmap,<br />or inline (raw string) JWKS. |  |  |
| `remote` _[RemoteJWKS](#remotejwks)_ | RemoteJWKS configures getting the public keys to validate the JWT from a remote JWKS server. |  |  |




#### JWKSRetryBackOff



JWKSRetryBackOff configures an exponential backoff strategy.
Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/backoff.proto#envoy-v3-api-msg-config-core-v3-backoffstrategy



_Appears in:_
- [JWKSRetryPolicy](#jwksretrypolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `baseInterval` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | BaseInterval is the base interval for the exponential backoff computation.<br />It must be greater than zero and less than or equal to MaxInterval. |  | MaxLength: 32 <br />Type: string <br /> |
| `maxInterval` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | MaxInterval is the maximum interval between retries. If set, it must be greater than<br />or equal to BaseInterval. Defaults to 10 times the BaseInterval. |  | MaxLength: 32 <br />Type: string <br /> |




#### JWT







_Appears in:_
- [GatewayExtensionSpec](#gatewayextensionspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `validationMode` _[ValidationMode](#validationmode)_ | ValidationMode configures how JWT validation behaves.<br />If unset or empty, Strict mode is used (JWT is required).<br />If set to AllowMissing, unauthenticated requests without a JWT are allowed through.<br />If set to AllowMissingOrFailed, no request is ever rejected by the JWT filter.<br />If using either of those modes, make sure to consider the security implications and<br />consider using an `RBAC` policy to enforce authorization. |  | Enum: [Strict AllowMissing AllowMissingOrFailed] <br /> |
| `providers` _[NamedJWTProvider](#namedjwtprovider) array_ | Providers configures named JWT providers.<br />If multiple providers are specified for a given JWT policy,<br />the providers will be `OR`-ed together and will allow validation to any of the providers. |  | MaxItems: 32 <br /> |


#### JWTAuth



JWTAuth defines the providers used to configure JWT authentication



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `extensionRef` _[NamespacedObjectReference](#namespacedobjectreference)_ | ExtensionRef references a GatewayExtension that provides the jwt providers |  |  |
| `disable` _[PolicyDisable](#policydisable)_ | Disable all JWT filters.<br />Can be used to disable JWT policies applied at a higher level in the config hierarchy. |  |  |


#### JWTCache



JWTCache configures the cache of successfully verified JWTs.
Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/http/jwt_authn/v3/config.proto#envoy-v3-api-msg-extensions-filters-http-jwt-authn-v3-jwtcacheconfig



_Appears in:_
- [JWTProvider](#jwtprovider)
- [NamedJWTProvider](#namedjwtprovider)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `size` _integer_ | Size is the number of verified tokens to cache, per Envoy worker thread.<br />If unspecified, the Envoy default of 100 is used. |  | Format: uint32 <br />Maximum: 4.294967295e+09 <br />Minimum: 1 <br /> |
| `maxTokenSize` _integer_ | MaxTokenSize is the maximum size of a single cached token in bytes.<br />If this field is not set the default value 4096<br />bytes is used. The maximum value for a token is inclusive. |  | Format: uint32 <br />Maximum: 4.294967295e+09 <br />Minimum: 1 <br /> |


#### JWTClaimToHeader



JWTClaimToHeader allows copying verified claims to headers sent upstream



_Appears in:_
- [JWTProvider](#jwtprovider)
- [NamedJWTProvider](#namedjwtprovider)
- [OAuth2JWTProcessingConfig](#oauth2jwtprocessingconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `name` _string_ | Name is the JWT claim name, for example, "sub". |  | MaxLength: 2048 <br />MinLength: 1 <br /> |
| `header` _string_ | Header is the header the claim will be copied to, for example, "x-sub". |  | MaxLength: 2048 <br />MinLength: 1 <br /> |


#### JWTProvider



JWTProvider configures the JWT Provider
If multiple providers are specified for a given JWT policy, the providers will be `OR`-ed together and will allow validation to any of the providers.



_Appears in:_
- [NamedJWTProvider](#namedjwtprovider)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `issuer` _string_ | Issuer of the JWT. the 'iss' claim of the JWT must match this. |  | MaxLength: 2048 <br /> |
| `audiences` _string array_ | Audiences is the list of audiences to be used for the JWT provider.<br />If specified an incoming JWT must have an 'aud' claim, and it must be in this list.<br />If not specified, the audiences will not be checked in the token. |  | MaxItems: 32 <br />MinItems: 1 <br /> |
| `tokenSource` _[JWTTokenSource](#jwttokensource)_ | TokenSource configures where to find the JWT of the current provider. |  |  |
| `claimsToHeaders` _[JWTClaimToHeader](#jwtclaimtoheader) array_ | ClaimsToHeaders copies JWT claims into upstream request headers.<br />Setting this clears Envoy's route cache so routing uses the updated headers. |  | MaxItems: 32 <br />MinItems: 1 <br /> |
| `jwks` _[JWKS](#jwks)_ | JWKS is the source for the JSON Web Keys to be used to validate the JWT. |  |  |
| `forwardToken` _boolean_ | ForwardToken configures if the JWT token is forwarded to the upstream backend.<br />If true, the header containing the token will be forwarded upstream.<br />If false or not set, the header containing the token will be removed. |  |  |
| `clockSkew` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | ClockSkew is the tolerance applied when verifying the time constraints of the JWT,<br />i.e. the 'exp' and 'nbf' claims.<br />Only whole seconds are supported, so the duration must not have a millisecond component.<br />If unspecified, the Envoy default of 60s is used. A zero value is not accepted because<br />Envoy interprets it as unset and falls back to that default. |  | MaxLength: 32 <br />Type: string <br /> |
| `cache` _[JWTCache](#jwtcache)_ | Cache enables an in-memory cache of successfully verified tokens, so that a token<br />presented more than once does not pay for a repeated parse, JWKS lookup, and<br />signature verification.<br />Setting this field, even to an empty object, turns the cache on; leaving it unset<br />leaves it off.<br />Caching does not extend a token's validity: only verified tokens are cached, and<br />every cache hit is re-checked against the token's time constraints and evicted if<br />it has expired.<br />The cache is per Envoy worker thread, so the effective number of cached tokens for<br />the whole proxy is Size multiplied by the worker thread count. |  |  |


#### JWTTokenSource



JWTTokenSource configures the source for the JWTToken
Exactly one of HeaderSource or QueryParameter must be specified.



_Appears in:_
- [JWTProvider](#jwtprovider)
- [NamedJWTProvider](#namedjwtprovider)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `header` _[HeaderSource](#headersource)_ | HeaderSource configures retrieving token from a header |  |  |
| `queryParameter` _string_ | QueryParameter configures retrieving token from the query parameter |  |  |




#### KubernetesProxyConfig



KubernetesProxyConfig configures the set of Kubernetes resources that will
be provisioned for a given Gateway. Overlays (fields named with the suffix
'Overlay') are applied after non-overlay configurations ("configs"). Configs
on a GatewayClass (inside of GatewayParameters) are applied before configs
on a Gateway (inside of GatewayParameters), which merge together. Overlays
on a GatewayClass are then applied, and finally, overlays on a Gateway. It
is recommended to use an overlay only if necessary (no config exists that
can achieve the same goal) for smoother upgrades, readability, and earlier
and improved validation.



_Appears in:_
- [GatewayParametersSpec](#gatewayparametersspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `deployment` _[ProxyDeployment](#proxydeployment)_ | Use a Kubernetes deployment as the proxy workload type. Currently, this is the only<br />supported workload type. |  |  |
| `envoyContainer` _[EnvoyContainer](#envoycontainer)_ | Configuration for the container running Envoy. |  |  |
| `sdsContainer` _[SdsContainer](#sdscontainer)_ | Configuration for the container running the Secret Discovery Service (SDS). |  |  |
| `podTemplate` _[Pod](#pod)_ | Configuration for the pods that will be created. |  |  |
| `service` _[Service](#service)_ | Configuration for the Kubernetes Service that exposes the proxy over<br />the network. |  |  |
| `serviceAccount` _[ServiceAccount](#serviceaccount)_ | Configuration for the Kubernetes ServiceAccount used by the proxy pods. |  |  |
| `istio` _[IstioIntegration](#istiointegration)_ | Configuration for the Istio integration. |  |  |
| `stats` _[StatsConfig](#statsconfig)_ | Configuration for the stats server. |  |  |
| `omitDefaultSecurityContext` _boolean_ | OmitDefaultSecurityContext is used to control whether or not<br />`securityContext` fields should be rendered for the various generated<br />Deployments/Containers that are dynamically provisioned by the deployer.<br /><br />When set to true, no `securityContexts` will be provided and will left<br />to the user/platform to be provided.<br /><br />This should be enabled on platforms such as Red Hat OpenShift where the<br />`securityContext` will be dynamically added to enforce the appropriate<br />level of security. |  |  |
| `deploymentOverlay` _[KubernetesResourceOverlay](#kubernetesresourceoverlay)_ | deploymentOverlay allows specifying overrides for the generated Deployment resource. |  |  |
| `serviceOverlay` _[KubernetesResourceOverlay](#kubernetesresourceoverlay)_ | serviceOverlay allows specifying overrides for the generated Service resource. |  |  |
| `serviceAccountOverlay` _[KubernetesResourceOverlay](#kubernetesresourceoverlay)_ | serviceAccountOverlay allows specifying overrides for the generated ServiceAccount resource. |  |  |
| `podDisruptionBudget` _[KubernetesResourceOverlay](#kubernetesresourceoverlay)_ | podDisruptionBudget allows creating a PodDisruptionBudget for the proxy.<br />If absent, no PDB is created. If present, a PDB is created with its selector<br />automatically configured to target the proxy Deployment.<br />The metadata and spec fields from this overlay are applied to the generated PDB. |  |  |
| `horizontalPodAutoscaler` _[KubernetesResourceOverlay](#kubernetesresourceoverlay)_ | horizontalPodAutoscaler allows creating a HorizontalPodAutoscaler for the proxy.<br />If absent, no HPA is created. If present, an HPA is created with its scaleTargetRef<br />automatically configured to target the proxy Deployment.<br />The metadata and spec fields from this overlay are applied to the generated HPA. |  |  |
| `verticalPodAutoscaler` _[KubernetesResourceOverlay](#kubernetesresourceoverlay)_ | verticalPodAutoscaler allows creating a VerticalPodAutoscaler for the proxy.<br />If absent, no VPA is created. If present, a VPA is created with its targetRef<br />automatically configured to target the proxy Deployment.<br />The metadata and spec fields from this overlay are applied to the generated VPA. |  |  |


#### LabelSelector



LabelSelector selects resources using label selectors.



_Appears in:_
- [APIKeyAuth](#apikeyauth)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `matchLabels` _object (keys:string, values:string)_ | Label selector to select the target resource. |  |  |


#### ListenerConfig







_Appears in:_
- [ListenerDefaultConfig](#listenerdefaultconfig)
- [ListenerPortConfig](#listenerportconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `proxyProtocol` _[ProxyProtocolConfig](#proxyprotocolconfig)_ | ProxyProtocol configures the PROXY protocol listener filter.<br />By default, when set, Envoy will require connections to include the PROXY<br />protocol header. This behavior can be relaxed by setting<br />allowRequestsWithoutProxyProtocol to true, which allows the listener to<br />also accept connections without the PROXY protocol header.<br />This is commonly used when kgateway is behind a load balancer that preserves client IP information.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/listener/proxy_protocol/v3/proxy_protocol.proto |  |  |
| `tcpKeepalive` _[TCPKeepalive](#tcpkeepalive)_ | TCPKeepalive configures OS-level TCP keepalive checks for downstream client connections accepted by this listener. |  |  |
| `perConnectionBufferLimitBytes` _integer_ | PerConnectionBufferLimitBytes sets the per-connection buffer limit for all listeners on the gateway.<br />This controls the maximum size of read and write buffers for new connections.<br />When using Envoy as an edge proxy, configuring the listener buffer limit is important to guard against<br />potential attacks or misconfigured downstreams that could hog the proxy's resources.<br />If unspecified, an implementation-defined default is applied (1MiB).<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/listener/v3/listener.proto#envoy-v3-api-field-config-listener-v3-listener-per-connection-buffer-limit-bytes |  | Minimum: 0 <br /> |
| `httpSettings` _[HTTPSettings](#httpsettings)_ | HTTPSettings is intended to be used for configuring the Envoy `HttpConnectionManager` and any other config or policy<br />that should map 1-to-1 with a given HTTP listener, such as the Envoy health check HTTP filter. |  |  |
| `tcpSettings` _[TCPSettings](#tcpsettings)_ | TCPSettings is intended to be used for configuring the Envoy `TcpProxy` network filter that serves<br />TCP listeners and TLS listeners (both Terminate and Passthrough), such as those backing TCPRoutes and TLSRoutes. |  |  |
| `transportSocketConnectTimeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | TransportSocketConnectTimeout is the timeout for the transport socket to complete after a new connection is accepted.<br />If the timeout fires, the connection is closed. Setting this protects Envoy from clients that open connections and<br />then never complete the TLS handshake. Applied to every filter chain on the listener.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/listener/v3/listener_components.proto#envoy-v3-api-field-config-listener-v3-filterchain-transport-socket-connect-timeout |  | MaxLength: 32 <br />Type: string <br /> |


#### ListenerDefaultConfig







_Appears in:_
- [ListenerPolicySpec](#listenerpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `clientCertificateValidation` _[ClientCertificateValidationConfig](#clientcertificatevalidationconfig)_ | ClientCertificateValidation configures mutual TLS (mTLS) client certificate validation for the listener.<br />This enables per-listener configuration of CA certificates for client certificate validation,<br />allowing different listeners on the same port to enforce different mTLS trust boundaries.<br />When configured on a ListenerPolicy targeting a specific listener (via sectionName),<br />it overrides any Gateway-level mTLS configuration for that listener.<br />When configured on a ListenerPolicy targeting the whole Gateway (no sectionName), it applies to<br />every TLS-terminating listener of the Gateway, including those of attached ListenerSets, and it<br />overrides the Gateway's spec.tls.frontend validation (default and perPort) for those listeners.<br />A ListenerPolicy targeting a specific listener takes precedence over it, even when that policy's CA<br />certificates cannot be fetched: if it requires client certificates the listener fails, otherwise the<br />Gateway's spec.tls.frontend validation applies to the listener.<br />An invalid ListenerPolicy (its Accepted condition is False) with mode Optional overrides nothing: the<br />validation it would have replaced, from a ListenerPolicy targeting the whole Gateway or from the<br />Gateway's spec.tls.frontend, still applies. With mode Require it is still enforced.<br />CA certificate references without a namespace are resolved in the ListenerPolicy's namespace.<br /><br />Security Note: Per-listener CA certificate validation can be bypassed in scenarios where<br />wildcard listeners (e.g., *.example.com) overlap with more specific hostnames on the same port,<br />due to TLS connection coalescing. For deployments with non-overlapping hostnames per listener,<br />this security concern does not apply. See GEP-91 and GEP-3567 for more details.<br />Reference: https://gateway-api.sigs.k8s.io/geps/gep-91/<br />Reference: https://github.com/kubernetes-sigs/gateway-api/issues/3567 |  |  |
| `proxyProtocol` _[ProxyProtocolConfig](#proxyprotocolconfig)_ | ProxyProtocol configures the PROXY protocol listener filter.<br />By default, when set, Envoy will require connections to include the PROXY<br />protocol header. This behavior can be relaxed by setting<br />allowRequestsWithoutProxyProtocol to true, which allows the listener to<br />also accept connections without the PROXY protocol header.<br />This is commonly used when kgateway is behind a load balancer that preserves client IP information.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/listener/proxy_protocol/v3/proxy_protocol.proto |  |  |
| `tcpKeepalive` _[TCPKeepalive](#tcpkeepalive)_ | TCPKeepalive configures OS-level TCP keepalive checks for downstream client connections accepted by this listener. |  |  |
| `perConnectionBufferLimitBytes` _integer_ | PerConnectionBufferLimitBytes sets the per-connection buffer limit for all listeners on the gateway.<br />This controls the maximum size of read and write buffers for new connections.<br />When using Envoy as an edge proxy, configuring the listener buffer limit is important to guard against<br />potential attacks or misconfigured downstreams that could hog the proxy's resources.<br />If unspecified, an implementation-defined default is applied (1MiB).<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/listener/v3/listener.proto#envoy-v3-api-field-config-listener-v3-listener-per-connection-buffer-limit-bytes |  | Minimum: 0 <br /> |
| `httpSettings` _[HTTPSettings](#httpsettings)_ | HTTPSettings is intended to be used for configuring the Envoy `HttpConnectionManager` and any other config or policy<br />that should map 1-to-1 with a given HTTP listener, such as the Envoy health check HTTP filter. |  |  |
| `tcpSettings` _[TCPSettings](#tcpsettings)_ | TCPSettings is intended to be used for configuring the Envoy `TcpProxy` network filter that serves<br />TCP listeners and TLS listeners (both Terminate and Passthrough), such as those backing TCPRoutes and TLSRoutes. |  |  |
| `transportSocketConnectTimeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | TransportSocketConnectTimeout is the timeout for the transport socket to complete after a new connection is accepted.<br />If the timeout fires, the connection is closed. Setting this protects Envoy from clients that open connections and<br />then never complete the TLS handshake. Applied to every filter chain on the listener.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/listener/v3/listener_components.proto#envoy-v3-api-field-config-listener-v3-filterchain-transport-socket-connect-timeout |  | MaxLength: 32 <br />Type: string <br /> |


#### ListenerHTTP2ProtocolOptions



ListenerHTTP2ProtocolOptions mirrors Http2ProtocolOptions for listener-facing
policies, but avoids the expensive CEL validations that push the listener CRDs
over Kubernetes' schema cost budget.



_Appears in:_
- [HTTPSettings](#httpsettings)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `initialStreamWindowSize` _[Quantity](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#quantity-resource-api)_ | InitialStreamWindowSize is the initial window size for the stream.<br />Valid values range from 65535 (2^16 - 1, HTTP/2 default) to 2147483647 (2^31 - 1, HTTP/2 maximum).<br />Defaults to 16777216 (16 * 1024 * 1024).<br />Values can be specified with units like "64Ki". |  |  |
| `initialConnectionWindowSize` _[Quantity](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#quantity-resource-api)_ | InitialConnectionWindowSize is similar to InitialStreamWindowSize, but for the connection level.<br />Same range as InitialStreamWindowSize. Defaults to 25165824 (24 * 1024 * 1024).<br />Values can be specified with units like "64Ki". |  |  |
| `maxConcurrentStreams` _integer_ | The maximum number of concurrent streams that the connection can have.<br />Envoy defaults to 1024. |  | Maximum: 2.147483647e+09 <br />Minimum: 1 <br /> |
| `allowConnect` _boolean_ | AllowConnect allows proxying of WebSocket and other upgrades over HTTP/2 by<br />enabling Envoy to handle Extended CONNECT requests (RFC 8441) on the downstream<br />connection. This is required for WebSocket-over-HTTP/2 when the listener advertises<br />h2 in its ALPN; otherwise user agents that use Extended CONNECT (e.g. Firefox) fail<br />to establish WebSocket connections.<br />Defaults to false. |  |  |


#### ListenerPolicy



ListenerPolicy is used for configuring Envoy listener-level settings that apply to all protocol types (HTTP, HTTPS, TCP, TLS).
These policies can only target `Gateway` objects.





| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `apiVersion` _string_ | `gateway.kgateway.dev/v1alpha1` | | |
| `kind` _string_ | `ListenerPolicy` | | |
| `kind` _string_ | Kind is a string value representing the REST resource this object represents.<br />Servers may infer this from the endpoint the client submits requests to.<br />Cannot be updated.<br />In CamelCase.<br />More info: https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#types-kinds |  |  |
| `apiVersion` _string_ | APIVersion defines the versioned schema of this representation of an object.<br />Servers should convert recognized schemas to the latest internal value, and<br />may reject unrecognized values.<br />More info: https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#resources |  |  |
| `metadata` _[ObjectMeta](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#objectmeta-v1-meta)_ | Refer to Kubernetes API documentation for fields of `metadata`. |  |  |
| `spec` _[ListenerPolicySpec](#listenerpolicyspec)_ |  |  |  |
| `status` _[PolicyStatus](#policystatus)_ |  |  |  |


#### ListenerPolicySpec



ListenerPolicySpec defines the desired state of a listener policy.



_Appears in:_
- [ListenerPolicy](#listenerpolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `targetRefs` _LocalPolicyTargetReferenceWithSectionName array_ | TargetRefs specifies the target resources by reference to attach the policy to.<br />Only supports `Gateway` resources |  | MaxItems: 16 <br />MinItems: 1 <br /> |
| `targetSelectors` _LocalPolicyTargetSelectorWithSectionName array_ | TargetSelectors specifies the target selectors to select `Gateway` resources to attach the policy to. |  |  |
| `default` _[ListenerDefaultConfig](#listenerdefaultconfig)_ | Default specifies default listener configuration for all Listeners, unless a per-port<br />configuration is defined. |  |  |
| `perPort` _[ListenerPortConfig](#listenerportconfig) array_ | Per port configuration allows overriding the listener config per port. Once set, this<br />configuration completely replaces the default configuration for all listeners handling traffic<br />that match this port. Unspecified fields in per-port configuration will not inherit values from default. |  | MaxItems: 64 <br /> |


#### ListenerPortConfig







_Appears in:_
- [ListenerPolicySpec](#listenerpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `port` _integer_ | The Port indicates the Port Number to which the Listener configuration will be<br />applied. This configuration will be applied to all Listeners handling<br />traffic that match this port. |  | Maximum: 65535 <br />Minimum: 1 <br /> |
| `listener` _[ListenerConfig](#listenerconfig)_ | Listener stores the configuration that will be applied to all Listeners handling<br />matching the given port. |  |  |


#### LoadBalancer







_Appears in:_
- [BackendConfigPolicySpec](#backendconfigpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `healthyPanicThreshold` _integer_ | HealthyPanicThreshold configures envoy's panic threshold percentage between 0-100. Once the number of non-healthy hosts<br />reaches this percentage, envoy disregards health information.<br />See [Envoy documentation](https://www.envoyproxy.io/docs/envoy/latest/intro/arch_overview/upstream/load_balancing/panic_threshold.html). |  | Maximum: 100 <br />Minimum: 0 <br /> |
| `updateMergeWindow` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | This allows batch updates of endpoints health/weight/metadata that happen during a time window.<br />this help lower cpu usage when endpoint change rate is high. defaults to 1 second.<br />Set to 0 to disable and have changes applied immediately. |  | MaxLength: 32 <br />Type: string <br /> |
| `leastRequest` _[LoadBalancerLeastRequestConfig](#loadbalancerleastrequestconfig)_ | LeastRequest configures the least request load balancer type. |  |  |
| `roundRobin` _[LoadBalancerRoundRobinConfig](#loadbalancerroundrobinconfig)_ | RoundRobin configures the round robin load balancer type. |  |  |
| `ringHash` _[LoadBalancerRingHashConfig](#loadbalancerringhashconfig)_ | RingHash configures the ring hash load balancer type. |  |  |
| `maglev` _[LoadBalancerMaglevConfig](#loadbalancermaglevconfig)_ | Maglev configures the maglev load balancer type. |  |  |
| `random` _[LoadBalancerRandomConfig](#loadbalancerrandomconfig)_ | Random configures the random load balancer type. |  |  |
| `localityType` _[LocalityType](#localitytype)_ | LocalityType specifies the locality config type to use.<br />See https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/load_balancing_policies/common/v3/common.proto#envoy-v3-api-msg-extensions-load-balancing-policies-common-v3-localitylbconfig |  | Enum: [WeightedLb] <br /> |
| `zoneAware` _[ZoneAwareLoadBalancer](#zoneawareloadbalancer)_ | ZoneAware configures zone-aware routing behavior for the load balancer.<br />When enabled, traffic is preferentially routed to endpoints in the same<br />availability zone as the Envoy proxy.<br />This is mutually exclusive with localityType.<br /><br />Note: This feature is experimental and subject to breaking changes in future releases. |  |  |
| `closeConnectionsOnHostSetChange` _boolean_ | If set to true, the load balancer will drain connections when the host set changes.<br /><br />Ring Hash or Maglev can be used to ensure that clients with the same key<br />are routed to the same upstream host.<br />Distruptions can cause new connections with the same key as existing connections<br />to be routed to different hosts.<br />Enabling this feature will cause the load balancer to drain existing connections<br />when the host set changes, ensuring that new connections with the same key are<br />consistently routed to the same host.<br />Connections are not immediately closed, but are allowed to drain<br />before being closed. |  |  |


#### LoadBalancerLeastRequestConfig



LoadBalancerLeastRequestConfig configures the least request load balancer type.



_Appears in:_
- [LoadBalancer](#loadbalancer)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `choiceCount` _integer_ | How many choices to take into account.<br />Defaults to 2. Must be at least 2. | 2 | Minimum: 2 <br /> |
| `slowStart` _[SlowStart](#slowstart)_ | SlowStart configures the slow start configuration for the load balancer. |  |  |


#### LoadBalancerMaglevConfig







_Appears in:_
- [LoadBalancer](#loadbalancer)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `useHostnameForHashing` _boolean_ | UseHostnameForHashing specifies whether to use the hostname instead of the resolved IP address for hashing.<br />Defaults to false. |  |  |
| `hashPolicies` _[HashPolicy](#hashpolicy) array_ | HashPolicies specifies the hash policies for hashing load balancers (RingHash, Maglev). |  | MaxItems: 16 <br />MinItems: 1 <br /> |


#### LoadBalancerRandomConfig







_Appears in:_
- [LoadBalancer](#loadbalancer)



#### LoadBalancerRingHashConfig



LoadBalancerRingHashConfig configures the ring hash load balancer type.



_Appears in:_
- [LoadBalancer](#loadbalancer)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `minimumRingSize` _integer_ | MinimumRingSize is the minimum size of the ring. Must be between 1 and 8388608. |  | Maximum: 8.388608e+06 <br />Minimum: 1 <br /> |
| `maximumRingSize` _integer_ | MaximumRingSize is the maximum size of the ring. Must be at most 8388608, and at least<br />minimumRingSize (default 1024). |  | Maximum: 8.388608e+06 <br />Minimum: 0 <br /> |
| `useHostnameForHashing` _boolean_ | UseHostnameForHashing specifies whether to use the hostname instead of the resolved IP address for hashing.<br />Defaults to false. |  |  |
| `hashPolicies` _[HashPolicy](#hashpolicy) array_ | HashPolicies specifies the hash policies for hashing load balancers (RingHash, Maglev). |  | MaxItems: 16 <br />MinItems: 1 <br /> |


#### LoadBalancerRoundRobinConfig



LoadBalancerRoundRobinConfig configures the round robin load balancer type.



_Appears in:_
- [LoadBalancer](#loadbalancer)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `slowStart` _[SlowStart](#slowstart)_ | SlowStart configures the slow start configuration for the load balancer. |  |  |


#### LocalJWKS



LocalJWKS configures getting the public keys to validate the JWT from a Kubernetes ConfigMap,
or inline (raw string) JWKS.



_Appears in:_
- [JWKS](#jwks)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `inline` _string_ | Inline is the JWKS as the raw, inline JWKS string<br />This can be an individual key, a key set or a pem block public key |  | MaxLength: 16384 <br />MinLength: 1 <br /> |
| `configMapRef` _[LocalObjectReference](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#localobjectreference-v1-core)_ | ConfigMapRef configures storing the JWK in a Kubernetes ConfigMap in the same namespace as the GatewayExtension.<br />The ConfigMap must have a data key named 'jwks' that contains the JWKS. |  |  |


#### LocalRateLimitPolicy



LocalRateLimitPolicy configures local rate limiting using a token bucket.



_Appears in:_
- [RateLimit](#ratelimit)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `tokenBucket` _[TokenBucket](#tokenbucket)_ | TokenBucket configures the local rate limiter's token bucket.<br /><br />Each Envoy pod keeps its own token buckets. The number of buckets depends on<br />the resource that the policy targets:<br />  - HTTPRoute: one bucket for each path match of the route. The maxTokens<br />    value applies to each path match separately, and not to the route as a<br />    whole. Path matches in the same rule also get separate buckets, so adding<br />    a path match to the route increases the total that the route admits. If<br />    the route matches more than one hostname, each hostname also gets its own<br />    bucket for each path match.<br />  - Gateway: one bucket for each generated Envoy route configuration, which<br />    covers one HTTP port or one HTTPS filter chain. All routes and hostnames<br />    on that port or filter chain share the bucket. Listeners on different<br />    ports, and separate HTTPS filter chains, get separate buckets, so the<br />    policy does not enforce a single limit across the whole Gateway.<br />  - HTTP listener (sectionName): one bucket for each hostname on the<br />    listener. Routes that share a hostname share a bucket.<br />  - HTTPS listener (sectionName): one bucket for the listener, which all of<br />    its hostnames share.<br /><br />To enforce one limit across many routes on the same port, target the<br />Gateway. If the Gateway has more than one port or HTTPS filter chain, each<br />one enforces the limit separately. To share the bucket across the replicas<br />of a Gateway, set shareAcrossGateway.<br /><br />Buckets are kept in memory by each Envoy pod and are not persisted. A<br />bucket starts full, with maxTokens tokens, and starts full again whenever<br />the pod restarts or Envoy reloads the configuration that holds the bucket.<br />That configuration is the Envoy route configuration of the HTTP port or<br />HTTPS filter chain, so any change to any route served there reloads it,<br />including a change that another route owner makes to their own HTTPRoute<br />on a shared Gateway. Changes to the listener reload it too.<br />shareAcrossGateway divides the rate between replicas but does not change<br />this. A local rate limit is therefore not a guarantee against other users<br />of the Gateway or across replicas. For limits that must hold, use global,<br />which counts requests in an external rate limit service. |  |  |
| `percentEnabled` _integer_ | PercentEnabled specifies the percentage of requests for which the rate limiter is enabled. |  | Maximum: 100 <br />Minimum: 0 <br /> |
| `percentEnforced` _integer_ | PercentEnforced specifies the percentage of requests for which the rate limiter is enforced. |  | Maximum: 100 <br />Minimum: 0 <br /> |
| `shareAcrossGateway` _boolean_ | ShareAcrossGateway applies the token bucket to the Gateway as a whole rather than to each<br />proxy replica individually. Each replica is given an even share of the bucket based on the<br />current number of replicas of the Gateway, so the configured rate is the total rate admitted<br />by all replicas combined. For example, with tokensPerFill=100 and fillInterval=1s, a Gateway<br />with 4 replicas admits 25 requests per second per gateway. Because the allocation is divided,<br />maxTokens must be greater than or equal to the number of replicas, otherwise no requests are<br />admitted.<br /><br />Defaults to false. |  |  |


#### LocalReplyConfig



LocalReplyConfig represents the listener-wide options for local replies returned by Envoy (e.g. errors, direct responses)



_Appears in:_
- [HTTPSettings](#httpsettings)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `defaultBodyFormat` _[BodyFormat](#bodyformat)_ | DefaultBodyFormat is the format to use for local reply bodies if it's not overridden by any mapper.<br />You can use the `%LOCAL_REPLY_BODY%` substitution to insert the original reply such as an error message. |  |  |
| `mappers` _[LocalReplyMapper](#localreplymapper) array_ | A list of custom options to apply based on filters. This may override the DefaultBodyFormat. |  | MaxItems: 16 <br />MinItems: 1 <br /> |


#### LocalReplyMapper

_Underlying type:_ _struct_

LocalReplyMapper may customize the local reply based on stream, request, and response properties such as status code.



_Appears in:_
- [LocalReplyConfig](#localreplyconfig)



#### LocalityType

_Underlying type:_ _string_





_Appears in:_
- [LoadBalancer](#loadbalancer)

| Field | Description |
| --- | --- |
| `WeightedLb` | https://www.envoyproxy.io/docs/envoy/latest/intro/arch_overview/upstream/load_balancing/locality_weight#locality-weighted-load-balancing<br />Locality weighted load balancing enables weighting assignments across different zones and geographical locations by using explicit weights.<br />This field is required to enable locality weighted load balancing.<br /> |


#### LogFormat



LogFormat configures Envoy's application log format. Either JSON or Text must be specified.



_Appears in:_
- [EnvoyBootstrap](#envoybootstrap)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `json` _[RawExtension](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#rawextension-runtime-pkg)_ | The format object by which Envoy will emit logs in a structured way.<br />Mutually exclusive with Text.<br />See https://www.envoyproxy.io/docs/envoy/latest/configuration/observability/application_logging#printing-logs-in-json-format. |  |  |
| `text` _string_ | The format string by which Envoy will format log lines.<br />Mutually exclusive with JSON.<br />See https://www.envoyproxy.io/docs/envoy/latest/operations/cli#cmdoption-log-format. |  |  |


#### MetadataKey



MetadataKey provides a way to retrieve values from Metadata using a key and a path.



_Appears in:_
- [CustomAttributeMetadata](#customattributemetadata)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `key` _string_ | The key name of the Metadata from which to retrieve the Struct |  |  |
| `path` _[MetadataPathSegment](#metadatapathsegment) array_ | The path used to retrieve a specific Value from the Struct. This can be either a prefix or a full path,<br />depending on the use case |  |  |


#### MetadataKind

_Underlying type:_ _string_

Describes different types of metadata sources.
Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/type/metadata/v3/metadata.proto#envoy-v3-api-msg-type-metadata-v3-metadatakind-request

_Validation:_
- Enum: [Request Route Cluster Host]

_Appears in:_
- [CustomAttributeMetadata](#customattributemetadata)

| Field | Description |
| --- | --- |
| `Request` | Request kind of metadata.<br /> |
| `Route` | Route kind of metadata.<br /> |
| `Cluster` | Cluster kind of metadata.<br /> |
| `Host` | Host kind of metadata.<br /> |


#### MetadataNamespaces



MetadataNamespaces configures which metadata namespaces to use.
See [envoy docs](https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/http/ext_proc/v3/ext_proc.proto#envoy-v3-api-msg-extensions-filters-http-ext-proc-v3-metadataoptions-metadatanamespaces)
for specifics.



_Appears in:_
- [MetadataOptions](#metadataoptions)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `typed` _string array_ |  |  | MinItems: 1 <br /> |
| `untyped` _string array_ |  |  | MinItems: 1 <br /> |


#### MetadataOptions



MetadataOptions allows configuring metadata namespaces to forward or receive from the external
processing server.



_Appears in:_
- [ExtProcProvider](#extprocprovider)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `forwarding` _[MetadataNamespaces](#metadatanamespaces)_ | Forwarding defines the typed or untyped dynamic metadata namespaces to forward to the external processing server. |  |  |


#### MetadataPathSegment



Specifies a segment in a path for retrieving values from Metadata.



_Appears in:_
- [MetadataKey](#metadatakey)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `key` _string_ | The key used to retrieve the value in the struct |  |  |


#### NamedJWTProvider



NamedJWTProvider is a named JWT provider entry.



_Appears in:_
- [JWT](#jwt)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `name` _string_ | Name is the unique name of the JWT provider. |  | MaxLength: 253 <br />MinLength: 1 <br /> |
| `issuer` _string_ | Issuer of the JWT. the 'iss' claim of the JWT must match this. |  | MaxLength: 2048 <br /> |
| `audiences` _string array_ | Audiences is the list of audiences to be used for the JWT provider.<br />If specified an incoming JWT must have an 'aud' claim, and it must be in this list.<br />If not specified, the audiences will not be checked in the token. |  | MaxItems: 32 <br />MinItems: 1 <br /> |
| `tokenSource` _[JWTTokenSource](#jwttokensource)_ | TokenSource configures where to find the JWT of the current provider. |  |  |
| `claimsToHeaders` _[JWTClaimToHeader](#jwtclaimtoheader) array_ | ClaimsToHeaders copies JWT claims into upstream request headers.<br />Setting this clears Envoy's route cache so routing uses the updated headers. |  | MaxItems: 32 <br />MinItems: 1 <br /> |
| `jwks` _[JWKS](#jwks)_ | JWKS is the source for the JSON Web Keys to be used to validate the JWT. |  |  |
| `forwardToken` _boolean_ | ForwardToken configures if the JWT token is forwarded to the upstream backend.<br />If true, the header containing the token will be forwarded upstream.<br />If false or not set, the header containing the token will be removed. |  |  |
| `clockSkew` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | ClockSkew is the tolerance applied when verifying the time constraints of the JWT,<br />i.e. the 'exp' and 'nbf' claims.<br />Only whole seconds are supported, so the duration must not have a millisecond component.<br />If unspecified, the Envoy default of 60s is used. A zero value is not accepted because<br />Envoy interprets it as unset and falls back to that default. |  | MaxLength: 32 <br />Type: string <br /> |
| `cache` _[JWTCache](#jwtcache)_ | Cache enables an in-memory cache of successfully verified tokens, so that a token<br />presented more than once does not pay for a repeated parse, JWKS lookup, and<br />signature verification.<br />Setting this field, even to an empty object, turns the cache on; leaving it unset<br />leaves it off.<br />Caching does not extend a token's validity: only verified tokens are cached, and<br />every cache hit is re-checked against the token's time constraints and evicted if<br />it has expired.<br />The cache is per Envoy worker thread, so the effective number of cached tokens for<br />the whole proxy is Size multiplied by the worker thread count. |  |  |


#### OAuth2CookieConfig







_Appears in:_
- [OAuth2Provider](#oauth2provider)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `domain` _string_ | CookieDomain specifies the domain to set on the access and ID token cookies.<br />If set, the cookies will be set for the specified domain and all its subdomains. This is useful when requests<br />to subdomains are not required to be re-authenticated after the user has logged into the parent domain.<br />If not set, the cookies will default to the host of the request, not including the subdomains. |  | MaxLength: 253 <br />MinLength: 1 <br />Pattern: `^[a-z0-9]([-a-z0-9]*[a-z0-9])?(\.[a-z0-9]([-a-z0-9]*[a-z0-9]))*$` <br /> |
| `names` _[OAuth2CookieNames](#oauth2cookienames)_ | Names specifies the names of the cookies used to store the tokens.<br />If not set, the default names will be used. |  |  |
| `sameSite` _[OAuth2CookieSameSite](#oauth2cookiesamesite)_ | SameSite specifies the SameSite attribute for the OAuth2 cookies.<br />If not set, the default is Lax. |  | Enum: [Lax Strict None] <br /> |
| `disableAccessTokenSetCookie` _boolean_ | DisableAccessTokenSetCookie specifies whether to disable setting the access token cookie.<br />This can be used when the access token is too large to fit in a cookie. When true, the<br />set-cookie response header for the access token will be omitted. |  |  |
| `disableIDTokenSetCookie` _boolean_ | DisableIDTokenSetCookie specifies whether to disable setting the ID token cookie.<br />This can be used when the ID token is too large to fit in a cookie. When true, the<br />set-cookie response header for the ID token will be omitted. |  |  |
| `disableRefreshTokenSetCookie` _boolean_ | DisableRefreshTokenSetCookie specifies whether to disable setting the refresh token cookie.<br />This can be used when the refresh token is too large to fit in a cookie. When true, the<br />set-cookie response header for the refresh token will be omitted. |  |  |


#### OAuth2CookieNames



OAuth2CookieNames specifies the names of the cookies used to store the tokens.



_Appears in:_
- [OAuth2CookieConfig](#oauth2cookieconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `accessToken` _string_ | AccessToken specifies the name of the cookie used to store the access token. |  | MinLength: 1 <br /> |
| `idToken` _string_ | IDToken specifies the name of the cookie used to store the ID token. |  | MinLength: 1 <br /> |


#### OAuth2CookieSameSite

_Underlying type:_ _string_

OAuth2CookieSameSite specifies the SameSite attribute for OAuth2 cookies

_Validation:_
- Enum: [Lax Strict None]

_Appears in:_
- [OAuth2CookieConfig](#oauth2cookieconfig)

| Field | Description |
| --- | --- |
| `Lax` | OAuth2CookieSameSiteLax specifies the Lax SameSite attribute for OAuth2 cookies<br /> |
| `Strict` | OAuth2CookieSameSiteStrict specifies the Strict SameSite attribute for OAuth2 cookies<br /> |
| `None` | OAuth2CookieSameSiteNone specifies the None SameSite attribute for OAuth2 cookies<br /> |


#### OAuth2Credentials



OAuth2Credentials specifies the Oauth2 client credentials.



_Appears in:_
- [OAuth2Provider](#oauth2provider)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `clientID` _string_ | ClientID specifies the client ID issued to the client during the registration process.<br />Refer to https://datatracker.ietf.org/doc/html/rfc6749#section-2.3.1 for more details. |  | MinLength: 1 <br /> |
| `clientSecretRef` _[LocalObjectReference](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#localobjectreference-v1-core)_ | ClientSecretRef specifies a Secret that contains the client secret stored in the key 'client-secret'<br />to use in the authentication request to obtain the access token.<br />Refer to https://datatracker.ietf.org/doc/html/rfc6749#section-2.3.1 for more details. |  |  |


#### OAuth2DenyRedirectMatcher



OAuth2DenyRedirectMatcher specifies the matcher to match requests that should be denied redirects to the authorization endpoint.



_Appears in:_
- [OAuth2Provider](#oauth2provider)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `headers` _[HTTPHeaderMatch](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#httpheadermatch) array_ | Headers specifies the list of HTTP headers to match on requests that should be denied redirects. |  | MaxItems: 16 <br />MinItems: 1 <br /> |


#### OAuth2JWTConfig



OAuth2JWTConfig specifies how retrieved tokens are to be parsed and verified as JWT if at all.



_Appears in:_
- [OAuth2Provider](#oauth2provider)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `jwksURI` _[HttpsUri](#httpsuri)_ | JWKSURI specifies the URL that public keys for validating JWTs should be retrieved from.<br />This must be set if the retrieved access or ID token need to be parsed and IssuerURI is not set for discovery.<br />If both IssuerURI and this value are specified, the value discovered from the issuer will *not* be used and this takes precedence.<br />The URL must point to a valid JWKS definition.<br />Refer to https://datatracker.ietf.org/doc/html/rfc7517#section-5 for more details. |  | Pattern: `^https://([a-zA-Z0-9]([a-zA-Z0-9\-]\{0,61\}[a-zA-Z0-9])?\.)*[a-zA-Z0-9]([a-zA-Z0-9\-]\{0,61\}[a-zA-Z0-9])?(:[0-9]\{1,5\})?(/[a-zA-Z0-9\-._~!$&'()*+,;=:@%]*)*/?(\?[a-zA-Z0-9\-._~!$&'()*+,;=:@%/?]*)?$` <br /> |
| `jwksBackendRef` _[BackendObjectReference](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#backendobjectreference)_ | JWKSBackendRef specifies the backend to use for fetching the JWKS.<br />If not set, the parent OAuth2Provider's BackendRef is used. |  |  |
| `cacheDuration` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | CacheDuration specifies the duration after which the cached JWKS expires.<br />It applies to the JWKS shared by the access and ID token.<br />If unspecified, Envoy's default cache duration of 10 minutes is used.<br />Envoy truncates the value to whole seconds, so it must be at least 1s. |  | MaxLength: 32 <br />Type: string <br /> |
| `asyncFetch` _[JWKSAsyncFetch](#jwksasyncfetch)_ | AsyncFetch configures fetching the JWKS asynchronously and caching it on a timer,<br />instead of fetching it on demand during request handling.<br />When unset, each Envoy worker thread fetches and caches its own copy of the JWKS on demand,<br />and requests wait for that fetch whenever the worker's cached copy has expired. |  |  |
| `retryPolicy` _[JWKSRetryPolicy](#jwksretrypolicy)_ | RetryPolicy configures how the JWKS fetch is retried (with exponential backoff)<br />when the remote JWKS server is unavailable.<br />If unset, a failed fetch is not retried. |  |  |
| `timeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | Timeout for fetching the remote JWKS. If not specified, defaults to 5s. |  | MaxLength: 32 <br />Type: string <br /> |
| `accessToken` _[OAuth2JWTProcessingConfig](#oauth2jwtprocessingconfig)_ | AccessToken specifies how to process the retrieved access token.<br />This requires the access token cookie to be enabled. Requests missing the token will be rejected.<br />The token will be verified against the provided JWKS.<br />Successfully processed tokens have their payload made available as the 'accessToken' dynamic metadata in the 'envoy.filters.http.jwt_authn' namespace.<br />If omitted, the token will not be attempted to be parsed and verified at all. |  |  |
| `idToken` _[OAuth2JWTProcessingConfig](#oauth2jwtprocessingconfig)_ | IDToken specifies how to process the retrieved ID token.<br />This requires the ID token cookie to be enabled. Requests missing the token will be rejected.<br />The token will be verified against the provided JWKS.<br />Successfully processed tokens have their payload made available as the 'idToken' dynamic metadata in the 'envoy.filters.http.jwt_authn' namespace.<br />If omitted, the token will not be attempted to be parsed and verified at all. |  |  |


#### OAuth2JWTProcessingConfig



OAuth2JWTProcessingConfig specifies how individual JWTs are to be processed further.



_Appears in:_
- [OAuth2JWTConfig](#oauth2jwtconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `audiences` _string array_ | Audiences is the list of audiences to be used for the processed token.<br />If specified the token must have an 'aud' claim, and it must be in this list.<br />If not specified, the audiences will not be checked in the token. |  | MaxItems: 32 <br />MinItems: 1 <br /> |
| `claimsToHeaders` _[JWTClaimToHeader](#jwtclaimtoheader) array_ | ClaimsToHeaders copies JWT claims into upstream request headers.<br />Setting this clears Envoy's route cache so routing uses the updated headers. |  | MaxItems: 32 <br />MinItems: 1 <br /> |


#### OAuth2Policy



OAuth2Policy specifies the OAuth2 policy to apply to requests.



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `extensionRef` _[NamespacedObjectReference](#namespacedobjectreference)_ | ExtensionRef specifies the GatewayExtension that should be used for OAuth2. |  |  |


#### OAuth2Provider



OAuth2Provider specifies the configuration for OAuth2 extension provider.



_Appears in:_
- [GatewayExtensionSpec](#gatewayextensionspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `backendRef` _[BackendRef](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#backendref)_ | BackendRef specifies the Backend to use for the OAuth2 provider. |  |  |
| `authorizationEndpoint` _[HttpsUri](#httpsuri)_ | AuthorizationEndpoint specifies the endpoint to redirect to for authorization in response to unauthorized requests.<br />If both IssuerURI and this value are specified, the value discovered from the issuer will *not* be used and this takes precedence.<br />Refer to https://datatracker.ietf.org/doc/html/rfc6749#section-3.1 for more details. |  | Pattern: `^https://([a-zA-Z0-9]([a-zA-Z0-9\-]\{0,61\}[a-zA-Z0-9])?\.)*[a-zA-Z0-9]([a-zA-Z0-9\-]\{0,61\}[a-zA-Z0-9])?(:[0-9]\{1,5\})?(/[a-zA-Z0-9\-._~!$&'()*+,;=:@%]*)*/?(\?[a-zA-Z0-9\-._~!$&'()*+,;=:@%/?]*)?$` <br /> |
| `tokenEndpoint` _[HttpsUri](#httpsuri)_ | TokenEndpoint specifies the endpoint on the authorization server to retrieve the access token from.<br />If both IssuerURI and this value are specified, the value discovered from the issuer will *not* be used and this takes precedence.<br />Refer to https://datatracker.ietf.org/doc/html/rfc6749#section-3.2 for more details. |  | Pattern: `^https://([a-zA-Z0-9]([a-zA-Z0-9\-]\{0,61\}[a-zA-Z0-9])?\.)*[a-zA-Z0-9]([a-zA-Z0-9\-]\{0,61\}[a-zA-Z0-9])?(:[0-9]\{1,5\})?(/[a-zA-Z0-9\-._~!$&'()*+,;=:@%]*)*/?(\?[a-zA-Z0-9\-._~!$&'()*+,;=:@%/?]*)?$` <br /> |
| `redirectURI` _string_ | RedirectURI specifies the URL passed to the authorization endpoint.<br />Defaults to <request-scheme>://<host>/oauth2/redirect, where the URL scheme and host are derived from the original request.<br />Refer to https://datatracker.ietf.org/doc/html/rfc6749#section-3.1.2 for more details. |  |  |
| `logoutPath` _string_ | LogoutPath specifies the path to log out a user, clearing their credential cookies.<br />Defaults to /logout. | /logout | MinLength: 1 <br /> |
| `forwardAccessToken` _boolean_ | ForwardAccessToken specifies whether to forward the access token to the backend service.<br />If set to true, the token is forwarded over a cookie named BearerToken and is also set in the Authorization header.<br />Defaults to false. |  |  |
| `scopes` _string array_ | List of OAuth scopes to be claimed in the authentication request.<br />Defaults to "user" scope if not specified.<br />When using OpenID, the "openid" scope must be included.<br />Refer to https://datatracker.ietf.org/doc/html/rfc6749#section-3.3 for more details. |  |  |
| `credentials` _[OAuth2Credentials](#oauth2credentials)_ | Credentials specifies the Oauth2 client credentials to use for authentication. |  |  |
| `issuerURI` _string_ | IssuerURI specifies the OpenID provider's issuer URL to discover the OpenID provider's configuration.<br />The Issuer must be a URI RFC 3986 [RFC3986] with a scheme component that must be https, a host component,<br />and optionally, port and path components and no query or fragment components.<br />It discovers the authorizationEndpoint, tokenEndpoint, endSessionEndpoint, and jwksURI if specified in the discovery response.<br />Explicit configuration of these options will take precedence over the discovered values.<br />Refer to https://openid.net/specs/openid-connect-discovery-1_0.html#ProviderConfig for more details.<br />Note that the OpenID provider configuration is cached. It is refreshed periodically in the background, and a failed<br />discovery is retried, so a provider that is unreachable when the configuration is first discovered is picked up once<br />it becomes reachable. Discovery stops once authorizationEndpoint, tokenEndpoint, endSessionEndpoint, and jwksURI<br />(when JWT parsing is configured) are all set explicitly, since none of the discovered values are then used.<br />Discovery is performed by the control plane and trusts the CA certificates of the BackendTLSPolicy attached to<br />backendRef in addition to the system trust store, so an issuer served under a private or self-signed CA works.<br />The certificate must be valid for the issuer URI's own host. |  | Pattern: `^https://([a-zA-Z0-9]([a-zA-Z0-9\-]\{0,61\}[a-zA-Z0-9])?\.)*[a-zA-Z0-9]([a-zA-Z0-9\-]\{0,61\}[a-zA-Z0-9])?(:[0-9]\{1,5\})?(/[a-zA-Z0-9\-._~!$&'()*+,;=:@%]*)*/?$` <br /> |
| `endSessionEndpoint` _[HttpsUri](#httpsuri)_ | EndSessionEndpoint specifies the URL that redirects a user's browser to in order to initiate a single logout<br />across all applications and the OpenID provider. Users are directed to this endpoint when they access the logout path.<br />This should only be set when the OpenID provider supports RP-Initiated Logout and "openid" is included in the list of scopes.<br />If both IssuerURI and this value are specified, the value discovered from the issuer will *not* be used and this takes precedence.<br />Refer to https://openid.net/specs/openid-connect-rpinitiated-1_0.html#RPLogout for more details. |  | Pattern: `^https://([a-zA-Z0-9]([a-zA-Z0-9\-]\{0,61\}[a-zA-Z0-9])?\.)*[a-zA-Z0-9]([a-zA-Z0-9\-]\{0,61\}[a-zA-Z0-9])?(:[0-9]\{1,5\})?(/[a-zA-Z0-9\-._~!$&'()*+,;=:@%]*)*/?(\?[a-zA-Z0-9\-._~!$&'()*+,;=:@%/?]*)?$` <br /> |
| `cookies` _[OAuth2CookieConfig](#oauth2cookieconfig)_ | Cookies specifies the configuration for the OAuth2 cookies. |  |  |
| `jwt` _[OAuth2JWTConfig](#oauth2jwtconfig)_ | JWT specifies the configuration for whether and how to process the retrieved access and ID tokens as JSON Web Token. |  |  |
| `denyRedirect` _[OAuth2DenyRedirectMatcher](#oauth2denyredirectmatcher)_ | DenyRedirectMatcher specifies the matcher to match requests that should be denied redirects to the authorization endpoint.<br />Matching requests will receive a 401 Unauthorized response instead of being redirected.<br />This is useful for AJAX requests where redirects should be avoided. |  |  |


#### Op

_Underlying type:_ _string_

Op represents comparison operators.

_Validation:_
- Enum: [EQ GE LE]

_Appears in:_
- [ComparisonFilter](#comparisonfilter)

| Field | Description |
| --- | --- |
| `EQ` |  |
| `GE` |  |
| `LE` |  |


#### OpenTelemetryAccessLogService

_Underlying type:_ _struct_

OpenTelemetryAccessLogService represents the OTel configuration for access logs.
Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/access_loggers/open_telemetry/v3/logs_service.proto



_Appears in:_
- [AccessLog](#accesslog)





#### OutlierDetection







_Appears in:_
- [BackendConfigPolicySpec](#backendconfigpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `consecutive5xx` _integer_ | The number of consecutive server-side error responses (for HTTP traffic,<br />5xx responses; for TCP traffic, connection failures; etc.) before an<br />ejection occurs. Defaults to 5. If this is zero, consecutive 5xx passive<br />health checks will be disabled. In the future, other types of passive<br />health checking might be added, but none will be enabled by default. | 5 | Minimum: 0 <br /> |
| `enforcingConsecutive5xx` _integer_ | The percentage chance that a host is ejected when an outlier status is<br />detected through consecutive 5xx responses. This setting can be used to<br />disable ejection or to ramp it up slowly. Defaults to 100. |  | Maximum: 100 <br />Minimum: 0 <br /> |
| `consecutiveGatewayFailure` _integer_ | The number of consecutive gateway failures (502, 503 and 504 status<br />codes) before a host is ejected. When set, ejection is always enforced.<br />When unset, consecutive gateway failure ejection is disabled. |  | Minimum: 1 <br /> |
| `splitExternalLocalOriginErrors` _boolean_ | Determines whether to distinguish locally originated failures from<br />externally generated errors. When true, consecutiveLocalOriginFailure and<br />enforcingConsecutiveLocalOriginFailure are used for locally originated<br />failures. Defaults to false. |  |  |
| `consecutiveLocalOriginFailure` _integer_ | The number of consecutive locally originated failures before an ejection<br />occurs. Defaults to 5. This setting takes effect only when<br />splitExternalLocalOriginErrors is true. If this is zero, consecutive local<br />origin failure ejection is disabled. |  | Minimum: 0 <br /> |
| `enforcingConsecutiveLocalOriginFailure` _integer_ | The percentage chance that a host is ejected when an outlier status is<br />detected through consecutive locally originated failures. This setting can<br />be used to disable ejection or to ramp it up slowly. Defaults to 100 and<br />takes effect only when splitExternalLocalOriginErrors is true. |  | Maximum: 100 <br />Minimum: 0 <br /> |
| `interval` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | The time interval between ejection analysis sweeps. This can result in<br />both new ejections as well as hosts being returned to service. Defaults<br />to 10s. | 10s | MaxLength: 32 <br />Type: string <br /> |
| `baseEjectionTime` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | The base time that a host is ejected for. The real time is equal to the<br />base time multiplied by the number of times the host has been ejected.<br />Defaults to 30s. | 30s | MaxLength: 32 <br />Type: string <br /> |
| `maxEjectionPercent` _integer_ | The maximum % of an upstream cluster that can be ejected due to outlier<br />detection. Defaults to 10%. | 10 | Maximum: 100 <br />Minimum: 0 <br /> |


#### PathRegexRewrite



PathRegexRewrite specifies how to rewrite the URL path.



_Appears in:_
- [URLRewrite](#urlrewrite)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `pattern` _string_ | Pattern is the regex pattern that matches the URL path.<br />The pattern must be a valid RE2 regular expression.<br />If the HTTPRoute uses a RegularExpression path match, this field can use capture groups<br />from that match. |  | MaxLength: 1024 <br />MinLength: 1 <br /> |
| `substitution` _string_ | Substitution is the replacement string for the matched pattern.<br />It can include backreferences to captured groups from the pattern (e.g., \1, \2)<br />or named groups (e.g., \g<name>). |  | MaxLength: 1024 <br />MinLength: 1 <br /> |


#### PathWithEscapedSlashesAction

_Underlying type:_ _string_

PathWithEscapedSlashesAction determines how Envoy handles escaped slash sequences
(%2F, %2f, %5C, %5c) in the request path.



_Appears in:_
- [HTTPSettings](#httpsettings)

| Field | Description |
| --- | --- |
| `KeepUnchanged` | PathWithEscapedSlashesActionKeepUnchanged keeps the escaped sequences as-is.<br /> |
| `RejectRequest` | PathWithEscapedSlashesActionRejectRequest rejects the request with a 400 status.<br /> |
| `UnescapeAndRedirect` | PathWithEscapedSlashesActionUnescapeAndRedirect unescapes the sequences and redirects the<br />client to the resulting path.<br /> |
| `UnescapeAndForward` | PathWithEscapedSlashesActionUnescapeAndForward unescapes the sequences and forwards the<br />request with the resulting path.<br /> |


#### Pod



Configuration for a Kubernetes Pod template.



_Appears in:_
- [KubernetesProxyConfig](#kubernetesproxyconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `extraLabels` _object (keys:string, values:string)_ | Additional labels to add to the Pod object metadata.<br />If the same label is present on `Gateway.spec.infrastructure.labels`, the `Gateway` takes precedence. |  |  |
| `extraAnnotations` _object (keys:string, values:string)_ | Additional annotations to add to the Pod object metadata.<br />If the same annotation is present on `Gateway.spec.infrastructure.annotations`, the `Gateway` takes precedence. |  |  |
| `securityContext` _[PodSecurityContext](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#podsecuritycontext-v1-core)_ | The pod security context. See<br />https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#podsecuritycontext-v1-core<br />for details. |  |  |
| `imagePullSecrets` _[LocalObjectReference](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#localobjectreference-v1-core) array_ | An optional list of references to secrets in the same namespace to use for<br />pulling any of the images used by this Pod spec. See<br />https://kubernetes.io/docs/concepts/containers/images/#specifying-imagepullsecrets-on-a-pod<br />for details. |  |  |
| `nodeSelector` _object (keys:string, values:string)_ | A selector which must be true for the pod to fit on a node. See<br />https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/ for<br />details. |  |  |
| `affinity` _[Affinity](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#affinity-v1-core)_ | If specified, the pod's scheduling constraints. See<br />https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#affinity-v1-core<br />for details. |  |  |
| `tolerations` _[Toleration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#toleration-v1-core) array_ | If specified, the pod's tolerations. See<br />https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#toleration-v1-core<br />for details. |  |  |
| `gracefulShutdown` _[GracefulShutdownSpec](#gracefulshutdownspec)_ | If specified, the pod's graceful shutdown spec. |  |  |
| `terminationGracePeriodSeconds` _integer_ | If specified, the pod's termination grace period in seconds. See<br />https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#pod-v1-core<br />for details |  | Maximum: 3.1536e+07 <br />Minimum: 0 <br /> |
| `startupProbe` _[Probe](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#probe-v1-core)_ | If specified, the pod's startup probe. A probe of container startup readiness.<br />Container will be only be added to service endpoints if the probe succeeds. See<br />https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#probe-v1-core<br />for details. |  |  |
| `readinessProbe` _[Probe](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#probe-v1-core)_ | If specified, the pod's readiness probe. Periodic probe of container service readiness.<br />Container will be removed from service endpoints if the probe fails. See<br />https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#probe-v1-core<br />for details. |  |  |
| `livenessProbe` _[Probe](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#probe-v1-core)_ | If specified, the pod's liveness probe. Periodic probe of container service readiness.<br />Container will be restarted if the probe fails. See<br />https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#probe-v1-core<br />for details. |  |  |
| `topologySpreadConstraints` _[TopologySpreadConstraint](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#topologyspreadconstraint-v1-core) array_ | If specified, the pod's topology spread constraints. See<br />https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#topologyspreadconstraint-v1-core<br />for details. |  |  |
| `extraVolumes` _[Volume](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#volume-v1-core) array_ | Additional volumes to add to the pod. See<br />https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#volume-v1-core<br />for details. |  |  |
| `priorityClassName` _string_ | If specified, the pod's PriorityClass. See<br />https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#podspec-v1-core<br />for details |  |  |


#### Port







_Appears in:_
- [Service](#service)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `port` _integer_ | The port number to match on the Gateway |  | Maximum: 65535 <br />Minimum: 1 <br /> |
| `nodePort` _integer_ | The NodePort to be used for the service. If not specified, a random port<br />will be assigned by the Kubernetes API server. |  | Maximum: 65535 <br />Minimum: 1 <br /> |


#### PriorityGroup



PriorityGroup defines one failover priority level of a priority groups backend.


Note: This struct is part of an experimental API and subject to breaking changes in future releases.



_Appears in:_
- [BackendSpec](#backendspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `backendRefs` _[LocalObjectReference](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#localobjectreference-v1-core) array_ | BackendRefs references the Backends that make up this priority group.<br />Referenced Backends must be in the same namespace and must not be<br />priority groups backends themselves. |  | MaxItems: 16 <br />MinItems: 1 <br /> |


#### ProcessingMode



ProcessingMode defines how the filter should interact with the request/response streams



_Appears in:_
- [ExtProcPolicy](#extprocpolicy)
- [ExtProcProvider](#extprocprovider)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `requestHeaderMode` _string_ | RequestHeaderMode determines how to handle the request headers | SEND | Enum: [DEFAULT SEND SKIP] <br /> |
| `responseHeaderMode` _string_ | ResponseHeaderMode determines how to handle the response headers | SEND | Enum: [DEFAULT SEND SKIP] <br /> |
| `requestBodyMode` _string_ | RequestBodyMode determines how to handle the request body | NONE | Enum: [NONE STREAMED BUFFERED BUFFERED_PARTIAL FULL_DUPLEX_STREAMED] <br /> |
| `responseBodyMode` _string_ | ResponseBodyMode determines how to handle the response body | NONE | Enum: [NONE STREAMED BUFFERED BUFFERED_PARTIAL FULL_DUPLEX_STREAMED] <br /> |
| `requestTrailerMode` _string_ | RequestTrailerMode determines how to handle the request trailers | SKIP | Enum: [DEFAULT SEND SKIP] <br /> |
| `responseTrailerMode` _string_ | ResponseTrailerMode determines how to handle the response trailers | SKIP | Enum: [DEFAULT SEND SKIP] <br /> |


#### ProtocolUpgradeConfig



ProtocolUpgradeConfig specifies configuration for an HTTP protocol upgrade.



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `type` _string_ | Type is the case-insensitive protocol upgrade token, such as "websocket",<br />"CONNECT", or "spdy/3.1". Do not configure the same token more than once,<br />including variants that differ only by letter case. |  | MaxLength: 256 <br />MinLength: 1 <br /> |
| `connect` _[ConnectConfig](#connectconfig)_ | Connect configures CONNECT-specific behavior. It is valid only when type<br />is "CONNECT". |  |  |


#### ProxyDeployment



ProxyDeployment configures the Proxy deployment in Kubernetes.



_Appears in:_
- [KubernetesProxyConfig](#kubernetesproxyconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `replicas` _integer_ | The number of desired pods.<br />If omitted, behavior will be managed by the K8s control plane, and will default to 1.<br />If you are using an HPA, make sure to not explicitly define this.<br />K8s reference: https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#replicas |  | Minimum: 0 <br /> |
| `strategy` _[DeploymentStrategy](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#deploymentstrategy-v1-apps)_ | The deployment strategy to use to replace existing pods with new<br />ones. The Kubernetes default is a RollingUpdate with 25% maxUnavailable,<br />25% maxSurge.<br /><br />E.g., to recreate pods, minimizing resources for the rollout but causing downtime:<br />strategy:<br />  type: Recreate<br />E.g., to roll out as a RollingUpdate but with non-default parameters:<br />strategy:<br />  type: RollingUpdate<br />  rollingUpdate:<br />    maxSurge: 100% |  |  |


#### ProxyProtocolConfig



ProxyProtocolConfig configures the PROXY protocol listener filter.
The presence of this configuration enables PROXY protocol support.



_Appears in:_
- [ListenerConfig](#listenerconfig)
- [ListenerDefaultConfig](#listenerdefaultconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `allowRequestsWithoutProxyProtocol` _boolean_ | AllowRequestsWithoutProxyProtocol, when true, configures the PROXY protocol<br />listener filter to accept connections that do not include a PROXY protocol<br />header in addition to those that do. This allows a single listener to serve<br />mixed traffic, e.g. PROXY-preserving load balancer traffic plus direct<br />in-cluster traffic on the same port.<br /><br />Security: accepting connections without a PROXY header is non-conformant<br />with the PROXY protocol spec and allows clients to spoof the perceived<br />source address. Only enable this when every source that can reach the<br />listener is trusted. See<br />https://www.haproxy.org/download/2.1/doc/proxy-protocol.txt.<br /><br />Defaults to false. |  |  |


#### ProxyProtocolVersion

_Underlying type:_ _string_

ProxyProtocolVersion defines the PROXY protocol version.

_Validation:_
- Enum: [V1 V2]

_Appears in:_
- [UpstreamProxyProtocol](#upstreamproxyprotocol)

| Field | Description |
| --- | --- |
| `V1` | ProxyProtocolVersionV1 is the human-readable PROXY protocol version 1.<br /> |
| `V2` | ProxyProtocolVersionV2 is the binary PROXY protocol version 2.<br /> |


#### RateLimit



RateLimit defines a rate limiting policy.



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `local` _[LocalRateLimitPolicy](#localratelimitpolicy)_ | Local defines a local rate limiting policy. |  |  |
| `global` _[RateLimitPolicy](#ratelimitpolicy)_ | Global defines a global rate limiting policy using an external service. |  |  |


#### RateLimitDescriptor



RateLimitDescriptor defines a descriptor for rate limiting.
A descriptor is a group of entries that form a single rate limit rule.



_Appears in:_
- [RateLimitPolicy](#ratelimitpolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `entries` _[RateLimitDescriptorEntry](#ratelimitdescriptorentry) array_ | Entries are the individual components that make up this descriptor.<br />When translated to Envoy, these entries combine to form a single descriptor. |  | MinItems: 1 <br /> |


#### RateLimitDescriptorEntry



RateLimitDescriptorEntry defines a single entry in a rate limit descriptor.
Only one entry type may be specified.



_Appears in:_
- [RateLimitDescriptor](#ratelimitdescriptor)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `type` _[RateLimitDescriptorEntryType](#ratelimitdescriptorentrytype)_ | Type specifies what kind of rate limit descriptor entry this is. |  | Enum: [Generic Header RemoteAddress Path] <br /> |
| `generic` _[RateLimitDescriptorEntryGeneric](#ratelimitdescriptorentrygeneric)_ | Generic contains the configuration for a generic key-value descriptor entry.<br />This field must be specified when Type is Generic. |  |  |
| `header` _string_ | Header specifies a request header to extract the descriptor value from.<br />This field must be specified when Type is Header. |  | MinLength: 1 <br /> |




#### RateLimitDescriptorEntryType

_Underlying type:_ _string_

RateLimitDescriptorEntryType defines the type of a rate limit descriptor entry.

_Validation:_
- Enum: [Generic Header RemoteAddress Path]

_Appears in:_
- [RateLimitDescriptorEntry](#ratelimitdescriptorentry)

| Field | Description |
| --- | --- |
| `Generic` | RateLimitDescriptorEntryTypeGeneric represents a generic key-value descriptor entry.<br /> |
| `Header` | RateLimitDescriptorEntryTypeHeader represents a descriptor entry that extracts its value from a request header.<br /> |
| `RemoteAddress` | RateLimitDescriptorEntryTypeRemoteAddress represents a descriptor entry that uses the client's IP address as its value.<br /> |
| `Path` | RateLimitDescriptorEntryTypePath represents a descriptor entry that uses the request path as its value.<br /> |


#### RateLimitPolicy



RateLimitPolicy defines a global rate limiting policy using an external service.



_Appears in:_
- [RateLimit](#ratelimit)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `descriptors` _[RateLimitDescriptor](#ratelimitdescriptor) array_ | Descriptors define the dimensions for rate limiting.<br />These values are passed to the rate limit service which applies configured limits based on them.<br />Each descriptor represents a single rate limit rule with one or more entries. |  | MinItems: 1 <br /> |
| `extensionRef` _[NamespacedObjectReference](#namespacedobjectreference)_ | ExtensionRef references a GatewayExtension that provides the global rate limit service. |  |  |


#### RateLimitProvider



RateLimitProvider defines the configuration for a RateLimit service provider.



_Appears in:_
- [GatewayExtensionSpec](#gatewayextensionspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `grpcService` _[ExtGrpcService](#extgrpcservice)_ | GrpcService is the GRPC service that will handle the rate limiting. |  |  |
| `domain` _string_ | Domain identifies a rate limiting configuration for the rate limit service.<br />All rate limit requests must specify a domain, which enables the configuration<br />to be per application without fear of overlap (e.g., "api", "web", "admin"). |  |  |
| `failOpen` _boolean_ | FailOpen determines if requests are limited when the rate limit service is unavailable.<br />Defaults to true, meaning requests are allowed upstream and not limited if the rate limit service is unavailable. | true |  |
| `timeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | Timeout provides an optional timeout value for requests to the rate limit service.<br />For rate limiting, prefer using this timeout rather than setting the generic `timeout` on the `GrpcService`.<br />See [envoy issue](https://github.com/envoyproxy/envoy/issues/20070) for more info. | 100ms | MaxLength: 32 <br />Type: string <br /> |
| `xRateLimitHeaders` _[XRateLimitHeadersStandard](#xratelimitheadersstandard)_ | XRateLimitHeaders configures the standard version to use for X-RateLimit headers emitted.<br />See [envoy docs](https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/http/ratelimit/v3/rate_limit.proto#envoy-v3-api-field-extensions-filters-http-ratelimit-v3-ratelimit-enable-x-ratelimit-headers) for more info.<br />Disabled by default. | Off | Enum: [Off DraftVersion03] <br /> |
| `percentEnabled` _integer_ | PercentEnabled specifies the percentage of requests for which the global rate limit filter<br />calls the rate limit service. Requests outside this percentage skip the filter entirely.<br />Defaults to 100 (the filter is always called) if not set.<br />See [envoy docs](https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/http/ratelimit/v3/rate_limit.proto#envoy-v3-api-field-extensions-filters-http-ratelimit-v3-ratelimit-filter-enabled) for more info. |  | Maximum: 100 <br />Minimum: 0 <br /> |
| `percentEnforced` _integer_ | PercentEnforced specifies the percentage of requests, out of those for which the filter is<br />enabled, that are actually enforced (i.e. can be denied by the rate limit service response).<br />Setting this below 100 while PercentEnabled is 100 puts the filter in shadow mode: the rate<br />limit service is called and its decision is recorded in stats, but requests are not denied.<br />Defaults to 100 (enforcement matches enablement) if not set.<br />See [envoy docs](https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/http/ratelimit/v3/rate_limit.proto#envoy-v3-api-field-extensions-filters-http-ratelimit-v3-ratelimit-filter-enforced) for more info. |  | Maximum: 100 <br />Minimum: 0 <br /> |


#### RemoteJWKS







_Appears in:_
- [JWKS](#jwks)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `url` _string_ | URL is the URL of the remote JWKS server, it must be a full FQDN with protocol, host and path.<br />For example, https://example.com/keys |  | MaxLength: 2048 <br />MinLength: 1 <br /> |
| `backendRef` _[BackendObjectReference](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#backendobjectreference)_ | BackendRef is reference to the backend of the JWKS server. |  |  |
| `cacheDuration` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | Duration after which the cached JWKS expires.<br />If unspecified, the default cache duration is 5 minutes. |  | MaxLength: 32 <br />Type: string <br /> |
| `asyncFetch` _[JWKSAsyncFetch](#jwksasyncfetch)_ | AsyncFetch configures fetching the JWKS asynchronously and caching it on a timer,<br />instead of fetching it on demand during request handling. |  |  |
| `retryPolicy` _[JWKSRetryPolicy](#jwksretrypolicy)_ | RetryPolicy configures how the JWKS fetch is retried (with exponential backoff)<br />when the remote JWKS server is unavailable. |  |  |
| `timeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | Timeout for fetching the remote JWKS. If not specified, defaults to 5s. |  | MaxLength: 32 <br />Type: string <br /> |


#### RequestDecompression



RequestDecompression enables request decompression.



_Appears in:_
- [Compression](#compression)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `libraries` _[CompressionLibrary](#compressionlibrary) array_ | Libraries lists the codecs to decompress on request bodies. Envoy selects the decompressor<br />by the request's `Content-Encoding` header, so the list order is not significant. Request<br />bodies encoded with a codec not in this list are passed through to the backend unchanged.<br />Defaults to [Gzip]. | [Gzip] | Enum: [Gzip Brotli Zstd] <br />MaxItems: 3 <br />MinItems: 1 <br /> |
| `disable` _[PolicyDisable](#policydisable)_ | Disables decompression. |  |  |


#### RequestMirrorPolicy



RequestMirrorPolicy configures implementation-specific behavior for request mirrors.

_Validation:_
- MinProperties: 1

_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `disableShadowHostSuffixAppend` _boolean_ | DisableShadowHostSuffixAppend controls whether Envoy appends the "-shadow" suffix to the<br />Host/:authority header of mirrored requests. When true, the original Host/:authority is<br />preserved; when false, Envoy appends the suffix. Cross-policy precedence applies to the whole<br />RequestMirror block (see above), not to this field alone. If hostRewriteLiteral is set, Envoy<br />suppresses the suffix regardless of this field. |  |  |
| `hostRewriteLiteral` _string_ | HostRewriteLiteral replaces the entire Host/:authority header of mirrored requests with this<br />value. The original port is not preserved, so include a port here if the mirror destination<br />needs one. This implicitly disables appending the "-shadow" suffix, regardless of<br />disableShadowHostSuffixAppend. |  | MinLength: 1 <br /> |


#### ResourceDetector



ResourceDetector defines the list of supported ResourceDetectors

_Validation:_
- MaxProperties: 1
- MinProperties: 1

_Appears in:_
- [OpenTelemetryTracingConfig](#opentelemetrytracingconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `environmentResourceDetector` _[EnvironmentResourceDetectorConfig](#environmentresourcedetectorconfig)_ | EnvironmentResourceDetector sets OpenTelemetry resource attributes from the OTEL_RESOURCE_ATTRIBUTES<br />environment variable in the Envoy container.<br />Default enabled if not set. If multiple are set, the last will take precedence. |  |  |


#### ResponseCompression



ResponseCompression configures response compression.



_Appears in:_
- [Compression](#compression)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `libraries` _[CompressionLibrary](#compressionlibrary) array_ | Libraries lists the compression codecs to offer for responses.<br />Envoy negotiates the codec based on the downstream request's `Accept-Encoding` header,<br />picking the highest-quality codec the client accepts. On equal quality the client's<br />ordering decides. If the client accepts none of the offered codecs, the response is<br />sent uncompressed.<br />Defaults to [Gzip]. | [Gzip] | Enum: [Gzip Brotli Zstd] <br />MaxItems: 3 <br />MinItems: 1 <br /> |
| `disable` _[PolicyDisable](#policydisable)_ | Disables compression. |  |  |


#### ResponseFlagFilter



ResponseFlagFilter filters based on response flags.
Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#config-accesslog-v3-responseflagfilter



_Appears in:_
- [FilterType](#filtertype)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `flags` _string array_ |  |  | MinItems: 1 <br /> |


#### Retry



Retry defines the retry policy



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `retryOn` _[RetryOnCondition](#retryoncondition) array_ | RetryOn specifies the conditions under which a retry should be attempted. |  | Enum: [5xx gateway-error reset reset-before-request connect-failure envoy-ratelimited retriable-4xx refused-stream retriable-status-codes http3-post-connect-failure cancelled deadline-exceeded internal resource-exhausted unavailable] <br />MinItems: 1 <br /> |
| `attempts` _integer_ | Attempts specifies the number of retry attempts for a request.<br />Defaults to 1 attempt if not set.<br />A value of 0 effectively disables retries. | 1 | Minimum: 0 <br /> |
| `perTryTimeout` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | PerTryTimeout specifies the timeout per retry attempt (including the initial attempt).<br />It cannot be longer than the route's request timeout, unless that timeout is 0s (disabled).<br />It is specified as a sequence of decimal numbers, each with optional fraction and a unit suffix, such as "1s" or "500ms". |  | MaxLength: 32 <br />Type: string <br /> |
| `statusCodes` _[HTTPRouteRetryStatusCode](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#httprouteretrystatuscode) array_ | StatusCodes specifies the HTTP status codes in the range 400-599 that should be retried in addition<br />to the conditions specified in RetryOn. |  | MinItems: 1 <br /> |
| `backoffBaseInterval` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | BackoffBaseInterval specifies the base interval used with a fully jittered exponential back-off between retries.<br />Defaults to 25ms if not set.<br />Given a backoff base interval B and retry number N, the back-off for the retry is in the range [0, (2^N-1)*B].<br />The backoff interval is capped at a max of 10 times the base interval.<br />E.g., given a value of 25ms, the first retry will be delayed randomly by 0-24ms, the 2nd by 0-74ms,<br />the 3rd by 0-174ms, and so on, and capped to a max of 10 times the base interval (250ms). | 25ms | MaxLength: 32 <br />Type: string <br /> |


#### RetryBackoff







_Appears in:_
- [ExtSvcRetryPolicy](#extsvcretrypolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `baseInterval` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | BaseInterval specifies the base interval used with a fully jittered exponential back-off between retries. |  | MaxLength: 32 <br />Type: string <br /> |
| `maxInterval` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | MaxInterval specifies the maximum interval between retry attempts.<br />Defaults to 10 times the BaseInterval if not set. |  | MaxLength: 32 <br />Type: string <br /> |


#### RetryOnCondition

_Underlying type:_ _string_

RetryOnCondition specifies the condition under which retry takes place.

_Validation:_
- Enum: [5xx gateway-error reset reset-before-request connect-failure envoy-ratelimited retriable-4xx refused-stream retriable-status-codes http3-post-connect-failure cancelled deadline-exceeded internal resource-exhausted unavailable]

_Appears in:_
- [Retry](#retry)



#### RetryPolicy



Specifies the retry policy of remote data source when fetching fails.
Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/base.proto#envoy-v3-api-msg-config-core-v3-retrypolicy



_Appears in:_
- [CommonAccessLogGrpcService](#commonaccessloggrpcservice)
- [CommonGrpcService](#commongrpcservice)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `retryBackOff` _[BackoffStrategy](#backoffstrategy)_ | Specifies parameters that control retry backoff strategy.<br />the default base interval is 1000 milliseconds and the default maximum interval is 10 times the base interval. |  |  |
| `numRetries` _integer_ | Specifies the allowed number of retries. Defaults to 1. |  | Minimum: 1 <br /> |


#### RouteTracing



RouteTracing configures per-route tracing overrides.
These settings override the listener-level tracing configuration for matched routes.
The tracing provider (e.g., OpenTelemetry collector endpoint) must still be
configured at the listener level via ListenerPolicy. Without a listener-level tracing
provider, route-level settings have no effect.
Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/route/v3/route_components.proto#config-route-v3-tracing



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `clientSampling` _integer_ | Target percentage of requests that will be force traced if the<br />x-client-trace-id header is set. Overrides the listener-level setting. |  | Maximum: 100 <br />Minimum: 0 <br /> |
| `randomSampling` _integer_ | Target percentage of requests that will be randomly selected for<br />trace generation. Overrides the listener-level setting. |  | Maximum: 100 <br />Minimum: 0 <br /> |
| `overallSampling` _integer_ | Target percentage of requests that will be traced after all other<br />sampling checks have been applied. This acts as an upper limit on<br />the total configured sampling rate. Overrides the listener-level setting. |  | Maximum: 100 <br />Minimum: 0 <br /> |
| `attributes` _[CustomAttribute](#customattribute) array_ | Additional attributes to add to active spans for this route.<br />These are merged with listener-level attributes configured via ListenerPolicy.<br />On name collision, route-level attributes take priority. |  | MaxItems: 16 <br />MaxProperties: 2 <br />MinProperties: 1 <br /> |
| `disable` _[PolicyDisable](#policydisable)_ | Disable tracing for this route.<br />Can be used to disable tracing for specific routes when listener-level<br />tracing is configured via ListenerPolicy. |  |  |


#### RuntimeFilter



RuntimeFilter filters for random sampling of access logs.
A request will be logged if the runtime key is set and the request's random value is less than the percent_sampled value.
Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#config-accesslog-v3-runtimefilter



_Appears in:_
- [FilterType](#filtertype)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `runtimeKey` _string_ | RuntimeKey identifies the runtime setting used to decide whether to log each request. |  | MinLength: 1 <br /> |
| `percentSampled` _[FractionalPercent](#fractionalpercent)_ | By default, the runtime filter will log on every request when the runtime key is set.<br />If this field is set, it additionally applies a fractional percent check so that only a<br />fraction of requests are logged. |  |  |
| `useIndependentRandomness` _boolean_ | If set to true, the filter uses Envoy's independent randomness source.<br />When false (the default), the filter uses the runtime key lookup. |  |  |


#### Sampler



Sampler defines the list of supported Samplers

_Validation:_
- MaxProperties: 1
- MinProperties: 1

_Appears in:_
- [OpenTelemetryTracingConfig](#opentelemetrytracingconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `alwaysOnConfig` _[AlwaysOnConfig](#alwaysonconfig)_ |  |  |  |


#### SdsBootstrap



SdsBootstrap configures the SDS instance that is provisioned from a Kubernetes Gateway.



_Appears in:_
- [SdsContainer](#sdscontainer)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `logLevel` _string_ | Log level for SDS. Options include "info", "debug", "warn", "error", "panic" and "fatal".<br />Default level is "info". |  |  |


#### SdsContainer



SdsContainer configures the container running SDS sidecar.



_Appears in:_
- [KubernetesProxyConfig](#kubernetesproxyconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `image` _[Image](#image)_ | The SDS container image. See<br />https://kubernetes.io/docs/concepts/containers/images<br />for details. |  |  |
| `securityContext` _[SecurityContext](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#securitycontext-v1-core)_ | The security context for this container. See<br />https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.26/#securitycontext-v1-core<br />for details. |  |  |
| `resources` _[ResourceRequirements](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#resourcerequirements-v1-core)_ | The compute resources required by this container. See<br />https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/<br />for details. |  |  |
| `bootstrap` _[SdsBootstrap](#sdsbootstrap)_ | Initial SDS container configuration. |  |  |


#### SecretReference



SecretReference identifies a Kubernetes secret containing authentication data.



_Appears in:_
- [BasicAuthPolicy](#basicauthpolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `name` _[ObjectName](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#objectname)_ | Name of the secret containing htpasswd data. |  |  |
| `namespace` _[Namespace](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#namespace)_ | Namespace of the secret. If not specified, defaults to the namespace of the TrafficPolicy.<br />Note that a secret in a different namespace requires a ReferenceGrant to be accessible. |  | MaxLength: 63 <br />MinLength: 1 <br />Pattern: `^[a-z0-9]([-a-z0-9]*[a-z0-9])?$` <br /> |
| `key` _string_ | Key in the secret that contains the htpasswd data.<br />Defaults to ".htpasswd" if not specified. | .htpasswd | MinLength: 1 <br /> |


#### SelfManagedGateway







_Appears in:_
- [GatewayParametersSpec](#gatewayparametersspec)



#### ServerHeaderTransformation

_Underlying type:_ _string_

ServerHeaderTransformation determines how the server header is transformed.



_Appears in:_
- [HTTPSettings](#httpsettings)

| Field | Description |
| --- | --- |
| `Overwrite` | OverwriteServerHeaderTransformation overwrites the server header.<br /> |
| `AppendIfAbsent` | AppendIfAbsentServerHeaderTransformation appends to the server header if it's not present.<br /> |
| `PassThrough` | PassThroughServerHeaderTransformation passes through the server header unchanged.<br /> |


#### Service



Configuration for a Kubernetes Service.



_Appears in:_
- [KubernetesProxyConfig](#kubernetesproxyconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `type` _[ServiceType](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#servicetype-v1-core)_ | The Kubernetes Service type. |  | Enum: [ClusterIP NodePort LoadBalancer ExternalName] <br /> |
| `clusterIP` _string_ | The manually specified IP address of the service, if a randomly assigned<br />IP is not desired. See<br />https://kubernetes.io/docs/concepts/services-networking/service/#choosing-your-own-ip-address<br />and<br />https://kubernetes.io/docs/concepts/services-networking/service/#headless-services<br />on the implications of setting `clusterIP`. |  |  |
| `extraLabels` _object (keys:string, values:string)_ | Additional labels to add to the Service object metadata.<br />If the same label is present on `Gateway.spec.infrastructure.labels`, the `Gateway` takes precedence. |  |  |
| `extraAnnotations` _object (keys:string, values:string)_ | Additional annotations to add to the Service object metadata.<br />If the same annotation is present on `Gateway.spec.infrastructure.annotations`, the `Gateway` takes precedence. |  |  |
| `ports` _[Port](#port) array_ | Additional configuration for the service ports.<br />The actual port numbers are specified in the Gateway resource. |  |  |
| `externalTrafficPolicy` _string_ | ExternalTrafficPolicy defines the external traffic policy for the service.<br />Valid values are Cluster and Local. Default value is Cluster. |  |  |
| `loadBalancerClass` _string_ | LoadBalancerClass is the class of the load balancer implementation this Service belongs to.<br />If specified, the value of this field must be a label-style identifier, with an optional prefix.<br />This field can only be set when the Service type is 'LoadBalancer'. If not set, the default<br />load balancer implementation is used. See<br />https://kubernetes.io/docs/concepts/services-networking/service/#load-balancer-class |  |  |
| `loadBalancerSourceRanges` _string array_ | LoadBalancerSourceRanges restricts traffic through the cloud-provider load-balancer<br />to the specified client IPs. This field will be ignored if the cloud-provider does<br />not support the feature.<br />More info: https://kubernetes.io/docs/tasks/access-application-cluster/create-external-load-balancer/ |  |  |
| `ipFamilies` _[IPFamily](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#ipfamily-v1-core) array_ | IPFamilies is the list of IP families (IPv4 and/or IPv6) assigned to the Service,<br />in order of preference. If unset, the cluster's default is used. See<br />https://kubernetes.io/docs/concepts/services-networking/dual-stack/<br />This field is only honored for Services that allocate a cluster IP, and the<br />families requested here must be configured on the cluster.<br /><br />Kubernetes does not allow the first family to change on an existing Service:<br />the second family can be added or dropped, but a change to the first one,<br />including setting it on a Gateway whose Service took a different cluster<br />default, is rejected. The proxy Service then stops being updated, and so do<br />the resources applied after it, such as the Deployment. To change the first<br />family, delete the proxy Service or recreate the Gateway; either gives the<br />Service new cluster and LoadBalancer addresses.<br /><br />Note: This feature is experimental and subject to breaking changes in future releases. |  | MaxItems: 2 <br /> |
| `ipFamilyPolicy` _[IPFamilyPolicy](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#ipfamilypolicy-v1-core)_ | IPFamilyPolicy represents the dual-stack preference of the Service.<br />`SingleStack` allocates one family, `PreferDualStack` allocates two when the<br />cluster has dual-stack configured and falls back to one when it does not, and<br />`RequireDualStack` fails allocation unless two families are available.<br />If unset, the cluster's default is used.<br /><br />Note: This feature is experimental and subject to breaking changes in future releases. |  | Enum: [SingleStack PreferDualStack RequireDualStack] <br /> |


#### ServiceAccount







_Appears in:_
- [KubernetesProxyConfig](#kubernetesproxyconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `extraLabels` _object (keys:string, values:string)_ | Additional labels to add to the ServiceAccount object metadata. |  |  |
| `extraAnnotations` _object (keys:string, values:string)_ | Additional annotations to add to the ServiceAccount object metadata.<br />If the same annotation is present on `Gateway.spec.infrastructure.annotations`, the `Gateway` takes precedence. |  |  |


#### SessionPersistence



SessionPersistence defines the desired state of SessionPersistence.
It mirrors the Gateway API v1.7 SessionPersistence type.


This type is experimental and subject to breaking changes.



_Appears in:_
- [BackendConfigPolicySpec](#backendconfigpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `absoluteTimeout` _[Duration](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#duration)_ | AbsoluteTimeout defines the absolute timeout of the persistent<br />session. Once the AbsoluteTimeout duration has elapsed, the<br />session becomes invalid.<br /><br />Only cookie sessions with lifetimeType Permanent support this field, where it<br />sets the cookie lifetime. It has no effect for header sessions and for Session<br />cookies (the default lifetimeType), as the gateway does not track the session<br />lifetime separately from the cookie. |  |  |
| `type` _[SessionPersistenceType](#sessionpersistencetype)_ | Type defines the type of session persistence such as through<br />the use of a header or cookie. Defaults to cookie based session<br />persistence. | Cookie | Enum: [Cookie Header] <br /> |
| `cookie` _[SessionPersistenceCookieConfig](#sessionpersistencecookieconfig)_ | Cookie provides configuration settings that are specific<br />to cookie-based session persistence. |  |  |
| `header` _[SessionPersistenceHeaderConfig](#sessionpersistenceheaderconfig)_ | Header provides configuration settings that are specific<br />to header-based session persistence. |  |  |


#### SessionPersistenceCookieConfig



SessionPersistenceCookieConfig defines the configuration for cookie-based session persistence.



_Appears in:_
- [SessionPersistence](#sessionpersistence)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `name` _[CookieName](#cookiename)_ | Name defines the name of the cookie used for session persistence.<br />If not specified, a unique cookie name is generated for each backend.<br />Users should avoid reusing cookie names to prevent unintended<br />consequences, such as rejection or unpredictable behavior. Avoid using the<br />same cookie name for backends in the same traffic split, as clients lose<br />their session whenever the split switches backends. |  | MaxLength: 256 <br />MinLength: 1 <br />Pattern: `^[A-Za-z0-9!#$%&'*+\-.^_\x60\|~]+$` <br /> |
| `path` _string_ | Path defines the cookie Path attribute. Defaults to "/". | / | MaxLength: 1024 <br /> |
| `lifetimeType` _[CookieLifetimeType](#cookielifetimetype)_ | LifetimeType specifies whether the cookie has a permanent or<br />session-based lifetime. A permanent cookie persists until its<br />specified expiry time, defined by the Expires or Max-Age cookie<br />attributes, while a session cookie is deleted when the current<br />session ends.<br /><br />When set to "Permanent", AbsoluteTimeout indicates the<br />cookie's lifetime via the Expires or Max-Age cookie attributes<br />and is required.<br /><br />When set to "Session", AbsoluteTimeout has no effect, as the<br />gateway does not track the session lifetime separately from<br />the cookie.<br /><br />Defaults to "Session". | Session | Enum: [Permanent Session] <br /> |


#### SessionPersistenceHeaderConfig



SessionPersistenceHeaderConfig defines the configuration for header-based session persistence.



_Appears in:_
- [SessionPersistence](#sessionpersistence)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `name` _[HeaderName](#headername)_ | Name defines the name of the header used for session persistence.<br />The client must include this header in subsequent requests to<br />maintain the session. Avoid using the same header name for backends in<br />the same traffic split, as clients lose their session whenever the split<br />switches backends. |  |  |


#### SessionPersistenceType

_Underlying type:_ _string_



_Validation:_
- Enum: [Cookie Header]

_Appears in:_
- [SessionPersistence](#sessionpersistence)

| Field | Description |
| --- | --- |
| `Cookie` | CookieBasedSessionPersistence specifies cookie-based session<br />persistence.<br /> |
| `Header` | HeaderBasedSessionPersistence specifies header-based session<br />persistence.<br /> |


#### SetCurrentClientCertDetails

_Underlying type:_ _struct_

SetCurrentClientCertDetails selects fields from the downstream client certificate to include
in the XFCC header when Envoy sets or appends it. Fields default to false when unset.
See: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#envoy-v3-api-msg-extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-setcurrentclientcertdetails



_Appears in:_
- [ForwardClientCertDetails](#forwardclientcertdetails)



#### SlowStart







_Appears in:_
- [LoadBalancerLeastRequestConfig](#loadbalancerleastrequestconfig)
- [LoadBalancerRoundRobinConfig](#loadbalancerroundrobinconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `window` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | Represents the size of slow start window.<br />If set, the newly created host remains in slow start mode starting from its creation time<br />for the duration of slow start window. |  | MaxLength: 32 <br />Type: string <br /> |
| `aggression` _string_ | This parameter controls the speed of traffic increase over the slow start window. Defaults to 1.0,<br />so that endpoint would get linearly increasing amount of traffic.<br />When increasing the value for this parameter, the speed of traffic ramp-up increases non-linearly.<br />The value of aggression parameter should be greater than 0.0.<br />By tuning the parameter, is possible to achieve polynomial or exponential shape of ramp-up curve.<br /><br />During slow start window, effective weight of an endpoint would be scaled with time factor and aggression:<br />`new_weight = weight * max(min_weight_percent, time_factor ^ (1 / aggression))`,<br />where `time_factor=(time_since_start_seconds / slow_start_time_seconds)`.<br /><br />As time progresses, more and more traffic would be sent to endpoint, which is in slow start window.<br />Once host exits slow start, time_factor and aggression no longer affect its weight. |  |  |
| `minWeightPercent` _integer_ | Minimum weight percentage of an endpoint during slow start. |  | Maximum: 100 <br />Minimum: 0 <br /> |


#### SourceIP







_Appears in:_
- [HashPolicy](#hashpolicy)



#### StaticBackend



StaticBackend references a static list of hosts.



_Appears in:_
- [BackendSpec](#backendspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `hosts` _[Host](#host) array_ | Hosts is a list of hosts to use for the backend. |  | MinItems: 1 <br /> |
| `appProtocol` _[AppProtocol](#appprotocol)_ | AppProtocol is the application protocol to use when communicating with the backend. |  | Enum: [http2 grpc grpc-web kubernetes.io/h2c kubernetes.io/ws] <br /> |


#### StatsConfig



Configuration for the stats server.



_Appears in:_
- [KubernetesProxyConfig](#kubernetesproxyconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `enabled` _boolean_ | Whether to expose metrics annotations and ports for scraping metrics.<br />When enabled, the proxy has the http-monitoring container port (9091), and<br />the pod has the annotations for scraping. If you disable stats, the proxy<br />has neither. The container port also matters when you set hostNetwork in a<br />deployment overlay, because the scheduler does not place two pods that use<br />the same host port on one node. |  |  |
| `routePrefixRewrite` _string_ | The Envoy stats endpoint to which the metrics are written |  |  |
| `enableStatsRoute` _boolean_ | Enables an additional route to the stats cluster defaulting to /stats |  |  |
| `statsRoutePrefixRewrite` _string_ | The Envoy stats endpoint with general metrics for the additional stats route |  |  |
| `matcher` _[StatsMatcher](#statsmatcher)_ | Matcher configures inclusion or exclusion lists for Envoy stats.<br />Only one of inclusionList or exclusionList may be set.<br />If unset, Envoy's default stats emission behavior applies. |  | MaxProperties: 1 <br />MinProperties: 1 <br /> |


#### StatsMatcher



StatsMatcher specifies either an inclusion or exclusion list for Envoy stats.
See Envoy's envoy.config.metrics.v3.StatsMatcher for details.

_Validation:_
- MaxProperties: 1
- MinProperties: 1

_Appears in:_
- [StatsConfig](#statsconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `inclusionList` _StringMatcher array_ | inclusionList specifies which stats to include, using string matchers. |  | MaxItems: 16 <br /> |
| `exclusionList` _StringMatcher array_ | exclusionList specifies which stats to exclude, using string matchers. |  | MaxItems: 16 <br /> |


#### StatusCodeFilter

_Underlying type:_ _[ComparisonFilter](#comparisonfilter)_

StatusCodeFilter filters based on HTTP status code.
Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#envoy-v3-api-msg-config-accesslog-v3-statuscodefilter



_Appears in:_
- [FilterType](#filtertype)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `op` _[Op](#op)_ |  |  | Enum: [EQ GE LE] <br /> |
| `value` _integer_ | Value to compare against. |  | Format: uint32 <br />Maximum: 4.294967295e+09 <br />Minimum: 0 <br /> |


#### StripHostPortMode

_Underlying type:_ _string_

StripHostPortMode determines whether or not Envoy strips the port component from the
Host/authority header.



_Appears in:_
- [HTTPSettings](#httpsettings)

| Field | Description |
| --- | --- |
| `MatchingPort` | StripMatchingHostPortMode strips the port from the header if and only if it matches<br />the listener's own port.<br /> |
| `AnyPort` | StripAnyHostPortMode strips any port from the header, regardless of its value.<br /> |


#### TCPKeepalive



See [Envoy documentation](https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/address.proto#envoy-v3-api-msg-config-core-v3-tcpkeepalive) for more details.



_Appears in:_
- [BackendConfigPolicySpec](#backendconfigpolicyspec)
- [ListenerConfig](#listenerconfig)
- [ListenerDefaultConfig](#listenerdefaultconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `keepAliveProbes` _integer_ | Maximum number of keep-alive probes to send before dropping the connection. |  | Minimum: 0 <br /> |
| `keepAliveTime` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | The number of seconds a connection needs to be idle before keep-alive probes start being sent. |  | MaxLength: 32 <br />Type: string <br /> |
| `keepAliveInterval` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | The number of seconds between keep-alive probes. |  | MaxLength: 32 <br />Type: string <br /> |


#### TCPSettings



TCPSettings configures the Envoy `TcpProxy` network filter.



_Appears in:_
- [ListenerConfig](#listenerconfig)
- [ListenerDefaultConfig](#listenerdefaultconfig)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `accessLog` _[AccessLog](#accesslog) array_ | AccessLog configures per-connection access logging for the `TcpProxy` filter.<br />It accepts the same configuration as httpSettings.accessLog, except for fields that<br />only apply to HTTP traffic: the statusCodeFilter, headerFilter, grpcStatusFilter and<br />traceableFilter filters, and the additional*ToLog fields of grpcService.<br />See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/tcp_proxy/v3/tcp_proxy.proto#envoy-v3-api-field-extensions-filters-network-tcp-proxy-v3-tcpproxy-access-log |  | MaxItems: 16 <br /> |


#### TLS



TLS configures TLS origination to the backend.


Exactly one trust source must be set: secretRef, files, wellKnownCACertificates,
or insecureSkipVerify. To validate the backend against the system CA certificates,
set wellKnownCACertificates to System.



_Appears in:_
- [BackendConfigPolicySpec](#backendconfigpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `secretRef` _[SecretObjectReference](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#secretobjectreference)_ | Reference to a Secret. If namespace is omitted, the Secret is looked up in the<br />namespace of the policy. A Secret in another namespace requires a ReferenceGrant in<br />that namespace that allows references from this BackendConfigPolicy's namespace.<br />The following data keys are read:<br />  - tls.crt: the client certificate chain, used for mTLS.<br />  - tls.key: the client private key, used for mTLS.<br />  - ca.crt: the root CA used to validate the backend's certificate. If omitted, the<br />    backend's certificate is not verified, and verifySubjectAltNames cannot be used.<br />tls.crt and tls.key must be set together or both omitted. Other keys are ignored. |  |  |
| `files` _[TLSFiles](#tlsfiles)_ | File paths to certificates local to the proxy. |  |  |
| `wellKnownCACertificates` _[WellKnownCACertificatesType](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#wellknowncacertificatestype)_ | WellKnownCACertificates specifies whether to use a well-known set of CA<br />certificates for validating the backend's certificate chain. Currently,<br />only the system certificate pool is supported via SDS.<br />When verifySubjectAltNames is empty, the certificate must also be valid for<br />the SNI sent: sni, the host's hostname with autoHostSni, or the request's host<br />with autoSni.<br />WARNING: If no SNI is sent and verifySubjectAltNames is not set, only the<br />certificate chain is checked, so any certificate issued by a publicly trusted<br />CA is accepted, whatever name it was issued for. Dynamic forward proxy backends<br />are the exception: they always check the certificate against the request's host. |  |  |
| `insecureSkipVerify` _boolean_ | InsecureSkipVerify originates TLS but skips verification of the backend's certificate.<br />It can only be set to true; leave it unset to verify the backend's certificate.<br />WARNING: This is an insecure option that should only be used if the risks are understood. |  |  |
| `sni` _string_ | Sni is the server name sent in the TLS handshake (Server Name Indication).<br />When wellKnownCACertificates is System and verifySubjectAltNames is empty,<br />the backend's certificate must also be valid for this name.<br />For dynamic forward proxy backends, the request's host is sent and checked instead.<br />When autoHostSni or autoSni is set, sni is the fallback for connections<br />that have no other name to send. |  | MinLength: 1 <br /> |
| `autoHostSni` _boolean_ | AutoHostSni sends each backend host's hostname as the SNI, instead of sni.<br />The hosts of a Static Backend, including the hosts that a priorityGroups<br />Backend gathers from the Static Backends it references, have the hostname<br />they are configured with, so each host, and each health check of that host,<br />is sent its own name. A host with no hostname, such as a Service endpoint,<br />is sent sni; if sni is not set either, no SNI is sent and the certificate is<br />not checked against a name, so set sni as the fallback for such hosts.<br />A host configured by IP address is sent that address; when the certificate is<br />checked against the SNI sent, the check is for a DNS name, so it fails for<br />such a host.<br />autoSni takes precedence for requests.<br />When wellKnownCACertificates is System and verifySubjectAltNames is empty,<br />the backend's certificate must be valid for the name sent. |  |  |
| `autoSni` _[AutoSni](#autosni)_ | AutoSni sends the request's host (the Host or :authority header), or the<br />value of the header it names, as the SNI on new connections to the backend.<br />It applies to HTTP traffic only, and takes precedence over autoHostSni and sni.<br />Health checks have no request, so they are sent the host's hostname with<br />autoHostSni, or sni.<br />It is part of this policy's TLS config, so it is not applied when a<br />BackendTLSPolicy is attached to the same backend.<br />When wellKnownCACertificates is System and verifySubjectAltNames is empty,<br />the backend's certificate must be valid for the name sent. |  |  |
| `autoSniSanValidation` _boolean_ | AutoSniSanValidation checks that the backend's certificate is valid for the<br />SNI sent: the host's hostname with autoHostSni, the request's host with<br />autoSni, or sni. It can only be set to true, requires one of sni, autoHostSni<br />or autoSni, and cannot be combined with verifySubjectAltNames.<br />A connection that is sent no SNI (a host with no hostname under autoHostSni<br />when sni is not set) is not checked against a name.<br />When using secretRef or files, a root CA (ca.crt or rootCA) must be provided.<br />When wellKnownCACertificates is System and verifySubjectAltNames is empty,<br />this check is always made. |  |  |
| `verifySubjectAltNames` _string array_ | Verify that the Subject Alternative Name in the peer certificate is one of the specified values.<br />When using secretRef or files, a root CA (ca.crt or rootCA) must be provided if this option is used.<br />When validating against the system CA certificates and this is empty, the certificate must be valid<br />for the SNI sent. |  |  |
| `parameters` _[TLSParameters](#tlsparameters)_ | General TLS parameters. See the [envoy docs](https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/transport_sockets/tls/v3/common.proto#extensions-transport-sockets-tls-v3-tlsparameters)<br />for more information on the meaning of these values. |  |  |
| `alpnProtocols` _string array_ | Set Application Level Protocol Negotiation<br />If empty, defaults to ["h2", "http/1.1"]. |  |  |
| `allowRenegotiation` _boolean_ | Allow Tls renegotiation, the default value is false.<br />TLS renegotiation is considered insecure and shouldn't be used unless absolutely necessary. |  |  |
| `simpleTLS` _boolean_ | If the TLS config has the tls cert and key provided, kgateway uses it to perform mTLS by default.<br />Set simpleTLS to true to disable mTLS in favor of server-only TLS (one-way TLS), even if kgateway has the client cert.<br />If unset, defaults to false. |  |  |


#### TLSFiles







_Appears in:_
- [TLS](#tls)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `tlsCertificate` _string_ |  |  | MinLength: 1 <br /> |
| `tlsKey` _string_ |  |  | MinLength: 1 <br /> |
| `rootCA` _string_ |  |  | MinLength: 1 <br /> |


#### TLSParameters







_Appears in:_
- [TLS](#tls)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `minVersion` _[TLSVersion](#tlsversion)_ | Minimum TLS version. |  | Enum: [AUTO 1.0 1.1 1.2 1.3] <br /> |
| `maxVersion` _[TLSVersion](#tlsversion)_ | Maximum TLS version. |  | Enum: [AUTO 1.0 1.1 1.2 1.3] <br /> |
| `cipherSuites` _string array_ |  |  |  |
| `ecdhCurves` _string array_ |  |  |  |
| `signatureAlgorithms` _string array_ |  |  |  |


#### TLSVersion

_Underlying type:_ _string_

TLSVersion defines the TLS version.

_Validation:_
- Enum: [AUTO 1.0 1.1 1.2 1.3]

_Appears in:_
- [TLSParameters](#tlsparameters)

| Field | Description |
| --- | --- |
| `AUTO` |  |
| `1.0` |  |
| `1.1` |  |
| `1.2` |  |
| `1.3` |  |


#### TokenBucket



TokenBucket configures the burst capacity and refill rate of a token bucket.



_Appears in:_
- [LocalRateLimitPolicy](#localratelimitpolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `maxTokens` _integer_ | MaxTokens specifies the maximum number of tokens that the bucket can hold.<br />This value must be greater than or equal to 1.<br />It determines the burst capacity of the rate limiter. |  | Minimum: 1 <br /> |
| `tokensPerFill` _integer_ | TokensPerFill specifies the number of tokens added to the bucket during each fill interval.<br />If not specified, it defaults to 1. | 1 | Minimum: 1 <br /> |
| `fillInterval` _[Duration](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#duration-v1-meta)_ | FillInterval defines the time duration between consecutive token fills.<br />This value must be a valid duration string (e.g., "1s", "500ms"). |  | MaxLength: 32 <br />Type: string <br /> |


#### Tracing



Tracing represents the top-level Envoy's tracer.
Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/network/http_connection_manager/v3/http_connection_manager.proto#extensions-filters-network-http-connection-manager-v3-httpconnectionmanager-tracing



_Appears in:_
- [HTTPSettings](#httpsettings)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `provider` _[TracingProvider](#tracingprovider)_ | Provider defines the upstream to which envoy sends traces |  | MaxProperties: 1 <br />MinProperties: 1 <br /> |
| `clientSampling` _integer_ | Target percentage of requests managed by this HTTP connection manager that will be force traced if the x-client-trace-id header is set. Defaults to 100% |  | Maximum: 100 <br />Minimum: 0 <br /> |
| `randomSampling` _integer_ | Target percentage of requests managed by this HTTP connection manager that will be randomly selected for trace generation, if not requested by the client or not forced. Defaults to 100% |  | Maximum: 100 <br />Minimum: 0 <br /> |
| `overallSampling` _integer_ | Target percentage of requests managed by this HTTP connection manager that will be traced after all other sampling checks have been applied (client-directed, force tracing, random sampling). Defaults to 100% |  | Maximum: 100 <br />Minimum: 0 <br /> |
| `verbose` _boolean_ | Whether to annotate spans with additional data. If true, spans will include logs for stream events. Defaults to false |  |  |
| `maxPathTagLength` _integer_ | Maximum length of the request path to extract and include in the HttpUrl tag. Used to truncate lengthy request paths to meet the needs of a tracing backend. Default: 256 |  | Minimum: 1 <br /> |
| `attributes` _[CustomAttribute](#customattribute) array_ | A list of attributes with a unique name to create attributes for the active span. |  | MaxProperties: 2 <br />MinProperties: 1 <br /> |
| `spawnUpstreamSpan` _boolean_ | Create separate tracing span for each upstream request if true. Defaults to false<br />Link to envoy docs for more info |  |  |
| `operation` _string_ | Operation is the operation name of the downstream span.<br />It is an Envoy format string, so command operators such as<br />`%REQ(:AUTHORITY)%` may be used; unknown operators are replaced with an empty string.<br />When set, this takes precedence over the route decorator and the<br />`x-envoy-decorator-operation` header.<br />Ref: https://www.envoyproxy.io/docs/envoy/latest/configuration/observability/access_log/usage#command-operators |  | MaxLength: 2048 <br />MinLength: 1 <br /> |
| `upstreamOperation` _string_ | UpstreamOperation is the operation name of the upstream span.<br />It is an Envoy format string, so command operators such as<br />`%REQ(:AUTHORITY)%` may be used; unknown operators are replaced with an empty string.<br />It requires spawnUpstreamSpan to be true (enforced by validation).<br />Ref: https://www.envoyproxy.io/docs/envoy/latest/configuration/observability/access_log/usage#command-operators |  | MaxLength: 2048 <br />MinLength: 1 <br /> |


#### TracingProvider



TracingProvider defines the list of providers for tracing

_Validation:_
- MaxProperties: 1
- MinProperties: 1

_Appears in:_
- [Tracing](#tracing)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `openTelemetry` _[OpenTelemetryTracingConfig](#opentelemetrytracingconfig)_ | Tracing contains various settings for Envoy's OTel tracer. |  |  |


#### TrafficPolicy









| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `apiVersion` _string_ | `gateway.kgateway.dev/v1alpha1` | | |
| `kind` _string_ | `TrafficPolicy` | | |
| `kind` _string_ | Kind is a string value representing the REST resource this object represents.<br />Servers may infer this from the endpoint the client submits requests to.<br />Cannot be updated.<br />In CamelCase.<br />More info: https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#types-kinds |  |  |
| `apiVersion` _string_ | APIVersion defines the versioned schema of this representation of an object.<br />Servers should convert recognized schemas to the latest internal value, and<br />may reject unrecognized values.<br />More info: https://git.k8s.io/community/contributors/devel/sig-architecture/api-conventions.md#resources |  |  |
| `metadata` _[ObjectMeta](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.31/#objectmeta-v1-meta)_ | Refer to Kubernetes API documentation for fields of `metadata`. |  |  |
| `spec` _[TrafficPolicySpec](#trafficpolicyspec)_ |  |  |  |
| `status` _[PolicyStatus](#policystatus)_ |  |  |  |


#### TrafficPolicySpec



TrafficPolicySpec defines the desired state of a traffic policy.



_Appears in:_
- [TrafficPolicy](#trafficpolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `targetRefs` _LocalPolicyTargetReferenceWithSectionName array_ | TargetRefs specifies the target resources by reference to attach the policy to. |  | MaxItems: 16 <br />MinItems: 1 <br /> |
| `targetSelectors` _LocalPolicyTargetSelectorWithSectionName array_ | TargetSelectors specifies the target selectors to select resources to attach the policy to. |  |  |
| `transformation` _[TransformationPolicy](#transformationpolicy)_ | Transformation is used to mutate and transform requests and responses<br />before forwarding them to the destination. |  |  |
| `extProc` _[ExtProcPolicy](#extprocpolicy)_ | ExtProc specifies the external processing configuration for the policy. |  |  |
| `extAuth` _[ExtAuthPolicy](#extauthpolicy)_ | ExtAuth specifies the external authentication configuration for the policy.<br />This controls what external server to send requests to for authentication. |  |  |
| `rateLimit` _[RateLimit](#ratelimit)_ | RateLimit specifies the rate limiting configuration for the policy.<br />This controls the rate at which requests are allowed to be processed. |  |  |
| `cors` _[CorsPolicy](#corspolicy)_ | Cors specifies the CORS configuration for the policy. |  |  |
| `csrf` _[CSRFPolicy](#csrfpolicy)_ | Csrf specifies the Cross-Site Request Forgery (CSRF) policy for this traffic policy. |  |  |
| `headerModifiers` _[HeaderModifiers](#headermodifiers)_ | HeaderModifiers defines the policy to modify request and response headers. |  |  |
| `requestMirror` _[RequestMirrorPolicy](#requestmirrorpolicy)_ | RequestMirror configures the behavior of request mirrors defined by<br />HTTPRoute or GRPCRoute RequestMirror filters. It does not create request mirrors.<br />It can target HTTPRoutes, GRPCRoutes, or Gateways (including individual Gateway listeners<br />via sectionName). When attached above the route level it applies to every mirror on the<br />routes it covers, and a more-specific policy wins the whole block: its settings are not<br />combined field-by-field with a less-specific policy. If a covered route has no request<br />mirror, this has no effect. |  | MinProperties: 1 <br /> |
| `autoHostRewrite` _boolean_ | AutoHostRewrite rewrites the Host header to the DNS name of the selected upstream.<br />NOTE: This field is only honored for HTTPRoute targets.<br />NOTE: If `autoHostRewrite` is set on a route that also has a [URLRewrite filter](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#httpurlrewritefilter)<br />configured to override the `hostname`, the `hostname` value will be used and `autoHostRewrite` will be ignored. |  |  |
| `buffer` _[Buffer](#buffer)_ | Buffer can be used to set the maximum request size that will be buffered.<br />Requests exceeding this size will return a 413 response. |  |  |
| `grpcWeb` _[GRPCWebPolicy](#grpcwebpolicy)_ | GRPCWeb enables gRPC-Web on the targeted routes: browser gRPC-Web requests are converted<br />to gRPC before they reach the backend, and gRPC responses are converted back to gRPC-Web.<br />Requests that are not gRPC-Web (by `content-type`) pass through unchanged.<br />The backend must speak gRPC. A backend that already speaks gRPC-Web does not need this.<br />gRPC-Web is disabled unless a policy enables it. Set `grpcWeb: \{\}` to enable it, or<br />`grpcWeb: \{disable: \{\}\}` to disable it for routes covered by a broader policy that<br />enables it.<br />Browsers making cross-origin gRPC-Web calls also need a CORS policy that allows the<br />`x-grpc-web` and `x-user-agent` request headers and exposes the `grpc-status` and<br />`grpc-message` response headers. |  |  |
| `httpUpgrade` _[ProtocolUpgradeConfig](#protocolupgradeconfig) array_ | HTTPUpgrade configures HTTP protocol upgrades on the targeted routes.<br />Route-level upgrade settings override the matching upgrade type configured<br />on the listener. CONNECT termination is applied per route and cannot be<br />configured on a listener. After an upgrade is established, tunneled payload<br />is not inspected by HTTP filters. Authenticate and authorize the initial<br />upgrade request, enable upgrades only for trusted clients, and avoid request<br />buffering. |  | MaxItems: 16 <br /> |
| `timeouts` _[Timeouts](#timeouts)_ | Timeouts defines the timeouts for requests.<br />It is applicable to HTTPRoutes, GRPCRoutes, and Gateways (including individual<br />Gateway listeners via sectionName), and ignored for other targeted kinds.<br />When attached above the route level, the timeouts apply to all routes it<br />covers; a route-level timeout (from a more specific TrafficPolicy or the<br />built-in HTTPRoute timeouts) takes precedence. |  |  |
| `retry` _[Retry](#retry)_ | Retry defines the policy for retrying requests.<br />It is applicable to HTTPRoutes, GRPCRoutes, Gateways, Gateway listeners, and<br />ListenerSets, and ignored for other targeted kinds.<br />When attached above the route level, the retry policy applies to all routes it<br />covers; a route-level retry policy (from a more specific TrafficPolicy or the<br />built-in HTTPRoute retry) takes precedence. |  |  |
| `internalRedirect` _[InternalRedirect](#internalredirect)_ | InternalRedirect handles upstream 3xx redirects inside the gateway.<br />Applies only to routes that forward traffic to a backend. |  |  |
| `rbac` _[Authorization](#authorization)_ | RBAC specifies the role-based access control configuration for the policy.<br />This defines the rules for authorization based on roles and permissions.<br />RBAC policies applied at different attachment points in the configuration<br />hierarchy are not cumulative, and only the most specific policy is enforced. This means an RBAC policy<br />attached to a route will override any RBAC policies applied to the gateway or listener. |  |  |
| `jwtAuth` _[JWTAuth](#jwtauth)_ | JWT specifies the JWT authentication configuration for the policy.<br />This defines the JWT providers and their configurations. |  |  |
| `urlRewrite` _[URLRewrite](#urlrewrite)_ | UrlRewrite specifies URL rewrite rules for matching requests.<br />NOTE: This field is only honored for HTTPRoute targets. |  |  |
| `compression` _[Compression](#compression)_ | Compression configures response compression (per-route) and request/response<br />decompression (listener-level insertion triggered by route enable).<br />The response compression configuration is only honored for HTTPRoute targets. |  |  |
| `basicAuth` _[BasicAuthPolicy](#basicauthpolicy)_ | BasicAuth specifies the HTTP basic authentication configuration for the policy.<br />This controls authentication using username/password credentials in the Authorization header. |  |  |
| `apiKeyAuth` _[APIKeyAuth](#apikeyauth)_ | APIKeyAuth authenticates users based on a configured API Key. |  |  |
| `oauth2` _[OAuth2Policy](#oauth2policy)_ | OAuth2 specifies the configuration to use for OAuth2/OIDC.<br />Note: the OAuth2 filter does not protect against Cross-Site-Request-Forgery attacks on domains with cached<br />authentication (in the form of cookies). It is recommended to pair this with the CSRF policy to prevent<br />malicious social engineering. |  |  |
| `tracing` _[RouteTracing](#routetracing)_ | Tracing configures per-route tracing overrides.<br />These settings override the listener-level tracing configuration<br />(configured via ListenerPolicy) for matched routes.<br />The tracing provider (e.g., OpenTelemetry collector endpoint) must be<br />configured at the listener level via ListenerPolicy. Without a listener-level<br />tracing provider, route-level settings have no effect.<br />NOTE: This field is only honored for HTTPRoute and GRPCRoute targets. |  |  |
| `faultInjection` _[FaultInjectionPolicy](#faultinjectionpolicy)_ | FaultInjection configures fault injection for chaos engineering and<br />resiliency testing. Supports delay injection, abort injection,<br />and response rate limiting. |  |  |
| `acl` _[ACLPolicy](#aclpolicy)_ | ACL configures IP-based access control for HTTP requests.<br />Rules are evaluated using longest-prefix matching on the effective client IP<br />from envoy base on settings. See the UseRemoteAddress, XffTrustedCIDRs,<br />XffNumTrustedHops settings under ListenerPolicy -> HttpSettings for details.<br /><br />When multiple TrafficPolicy objects target the same route, their ACL fields are<br />deep-merged by default: rules are unioned (higher-priority policy's rules first),<br />and singleton fields (defaultAction, denyResponse) are taken from the higher-priority<br />policy. If singleton fields conflict between policies, the merge falls back to<br />shallow (higher-priority policy wins entirely). Gateway-level and route-level ACL<br />policies are kept in separate merge groups and are never combined with each other;<br />a route-level ACL completely replaces the gateway-level ACL for that route. |  |  |
| `statPrefix` _string_ | StatPrefix sets a custom prefix on the Envoy route so that per-route<br />statistics are emitted for the targeted routes. When set, Envoy emits stats under<br />`vhost.<vhost>.route.<statPrefix>.*`.<br /><br />The value is composed of stat-safe literal characters (letters, digits,<br />and `_ % . -`) and/or `\{\{ ... \}\}` template tokens that are substituted at<br />translation time with metadata from the route the policy is applied to.<br />The supported template variables are:<br />  - `\{\{route_name\}\}`: the name of the route resource (e.g. HTTPRoute).<br />  - `\{\{route_namespace\}\}`: the namespace of the route resource.<br />  - `\{\{rule_name\}\}`: the name of the matched route rule, or empty if the<br />    rule is unnamed.<br /><br />For example, `\{\{route_namespace\}\}.\{\{route_name\}\}` renders to<br />`my-ns.my-route`. Whitespace is permitted only inside the braces of a<br />template token; unmatched braces, unsupported variable names, and any<br />other characters are rejected.<br /><br />Recommended value: `\{\{route_namespace\}\}.\{\{route_name\}\}.\{\{rule_name\}\}`,<br />which uniquely identifies each route rule.<br /><br />NOTE: This field is only honored for HTTPRoute and GRPCRoute targets. |  | MaxLength: 256 <br />MinLength: 1 <br />Pattern: `^([a-zA-Z0-9_%.-]\|\\{\\{\s*(route_name\|route_namespace\|rule_name)\s*\\}\\})+$` <br /> |


#### Transform



Transform defines the operations to be performed by the transformation.
These operations may include changing the actual request/response but may also cause side effects.
Side effects may include setting info that can be used in future steps (e.g. dynamic metadata) and can cause envoy to buffer.



_Appears in:_
- [TransformationPolicy](#transformationpolicy)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `set` _[HeaderTransformation](#headertransformation) array_ | Set is a list of headers and the value they should be set to. |  | MaxItems: 16 <br /> |
| `add` _[HeaderTransformation](#headertransformation) array_ | Add is a list of headers to add to the request and what that value should be set to.<br />If there is already a header with these values then append the value as an extra entry.<br />Add is not supported on arm64 build, see docs/guides/transformation.md for details |  | MaxItems: 16 <br /> |
| `remove` _string array_ | Remove is a list of header names to remove from the request/response. |  | MaxItems: 16 <br /> |
| `body` _[BodyTransformation](#bodytransformation)_ | Body controls both how to parse the body and if needed how to set.<br />If empty, body will not be buffered. |  |  |
| `dynamicMetadata` _[DynamicMetadataTransformation](#dynamicmetadatatransformation) array_ | DynamicMetadata is a list of dynamic metadata entries to set.<br />The values are stored in Envoy dynamic metadata and can be used in access log<br />templates or consumed by other filters down the chain. |  | MaxItems: 16 <br /> |


#### TransformationPolicy



TransformationPolicy config is used to modify envoy behavior at a route level.
These modifications can be performed on the request and response paths.



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `request` _[Transform](#transform)_ | Request is used to modify the request path. |  |  |
| `response` _[Transform](#transform)_ | Response is used to modify the response path. |  |  |


#### Tunnel



Tunnel configures HTTP CONNECT tunneling through a forward proxy.



_Appears in:_
- [BackendConfigPolicySpec](#backendconfigpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `proxy` _[TunnelProxy](#tunnelproxy)_ | Proxy identifies the forward proxy that establishes the tunnel. |  |  |
| `headers` _HTTPHeader array_ | Headers are sent only on CONNECT requests. Each requires a name and<br />exactly one of value or secretRef. |  | MaxItems: 16 <br /> |


#### TunnelProxy



TunnelProxy identifies the forward proxy for a tunnel.



_Appears in:_
- [Tunnel](#tunnel)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `backendRef` _[BackendObjectReference](https://gateway-api.sigs.k8s.io/reference/api-spec/main/spec/#backendobjectreference)_ | BackendRef references the proxy Service or Backend. CONNECT uses that<br />backend's HTTP protocol. |  |  |


#### URLRewrite



URLRewrite specifies URL rewrite rules using regular expressions.



_Appears in:_
- [TrafficPolicySpec](#trafficpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `pathRegex` _[PathRegexRewrite](#pathregexrewrite)_ | Path specifies the path rewrite configuration. |  |  |


#### UpgradeConfig



UpgradeConfig represents configuration for HTTP upgrades.



_Appears in:_
- [HTTPSettings](#httpsettings)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `enabledUpgrades` _string array_ | EnabledUpgrades lists the HTTP upgrade types to enable, such as "websocket"<br />and "CONNECT". Enabling "CONNECT" allows CONNECT requests to be proxied<br />upstream without termination. To terminate CONNECT and forward its payload<br />as raw TCP data, configure httpUpgrade in a TrafficPolicy. |  | MinItems: 1 <br /> |


#### UpstreamProxyProtocol



UpstreamProxyProtocol configures the PROXY protocol for upstream connections.



_Appears in:_
- [BackendConfigPolicySpec](#backendconfigpolicyspec)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `version` _[ProxyProtocolVersion](#proxyprotocolversion)_ | Version is the PROXY protocol version to use. | V1 | Enum: [V1 V2] <br /> |


#### UuidRequestIdConfig



UuidRequestIdConfig configures the UUID request ID extension.
Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/request_id/uuid/v3/uuid.proto



_Appears in:_
- [HTTPSettings](#httpsettings)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `packTraceReason` _boolean_ | PackTraceReason determines if the trace sampling decision is embedded into the UUID.<br />Defaults to true. Set to false to prevent Envoy from mutating the Request ID,<br />which is useful when preserving exact UUIDs from external systems. |  |  |
| `useRequestIdForTraceSampling` _boolean_ | UseRequestIDForTraceSampling determines if the Request ID is used to calculate the<br />trace sampling decision. Defaults to true. This ensures consistent sampling decisions<br />for a given Request ID across the mesh. |  |  |


#### ValidationMode

_Underlying type:_ _string_





_Appears in:_
- [JWT](#jwt)

| Field | Description |
| --- | --- |
| `Strict` | A valid token, issued by a configured issuer, must be present.<br />This is the default option.<br /> |
| `AllowMissing` | If a token exists, validate it.<br />Warning: this allows requests without a JWT token.<br /> |
| `AllowMissingOrFailed` | Validate tokens but never reject a request. Requests with a missing, expired,<br />malformed, or otherwise invalid token are all allowed through.<br />Every JWT is still verified, so a valid token still populates `claimsToHeaders`<br />and the JWT dynamic metadata, and a verification failure is recorded in the<br />dynamic metadata for observability. This is a non-enforcing mode,<br />intended for evaluating a JWT policy against live traffic before enforcing it.<br />Warning: this mode provides no authentication. A downstream `RBAC` policy that<br />matches on JWT claims sees the same empty metadata for an invalid token as it does<br />for a request with no token at all.<br /> |


#### XRateLimitHeadersStandard

_Underlying type:_ _string_

XRateLimitHeadersStandard controls how XRateLimit headers will emitted.



_Appears in:_
- [RateLimitProvider](#ratelimitprovider)

| Field | Description |
| --- | --- |
| `Off` | XRateLimitHeaderOff disables emitting of XRateLimit headers.<br /> |
| `DraftVersion03` | XRateLimitHeaderDraftV03 outputs headers as described in [draft RFC version 03](https://datatracker.ietf.org/doc/id/draft-polli-ratelimit-headers-03.html).<br /> |


#### ZoneAwareForce



ZoneAwareForce configures Envoy forceLocalZone behavior.


Note: This struct is part of an experimental API and subject to breaking changes in future releases.



_Appears in:_
- [ZoneAwarePreferLocal](#zoneawarepreferlocal)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `minEndpointsInZoneThreshold` _integer_ | MinEndpointsInZoneThreshold is the minimum number of endpoints that must<br />exist in the local zone for forced zone-local routing to be active.<br />If the local zone has fewer endpoints than this threshold, the system<br />falls back to standard zone-aware routing behavior.<br />Defaults to 1. | 1 | Format: uint32 <br />Maximum: 4.294967295e+09 <br />Minimum: 1 <br /> |


#### ZoneAwareLoadBalancer



ZoneAwareLoadBalancer configures zone-aware routing behavior.
Currently, preferLocal must be specified.


Note: This struct is part of an experimental API and subject to breaking changes in future releases.



_Appears in:_
- [LoadBalancer](#loadbalancer)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `preferLocal` _[ZoneAwarePreferLocal](#zoneawarepreferlocal)_ | PreferLocal enables Envoy's zone-aware routing which prefers sending traffic<br />to local zone endpoints while maintaining overall traffic balance across zones.<br />On Kubernetes 1.35+, the zone is automatically derived from node label.<br />The KGATEWAY_NODE_* environment variables on the proxy pod can be set as an explicit override.<br />See https://www.envoyproxy.io/docs/envoy/latest/intro/arch_overview/upstream/load_balancing/zone_aware |  |  |


#### ZoneAwarePreferLocal



ZoneAwarePreferLocal configures Envoy's native zone-aware routing.
Envoy will prefer sending traffic to endpoints in the same zone as the proxy,
while still maintaining rough request balance across all upstream hosts.


Note: This struct is part of an experimental API and subject to breaking changes in future releases.



_Appears in:_
- [ZoneAwareLoadBalancer](#zoneawareloadbalancer)

| Field | Description | Default | Validation |
| --- | --- | --- | --- |
| `force` _[ZoneAwareForce](#zoneawareforce)_ | Force enables Envoy forced zone-local routing. Envoy routes to same-zone<br />endpoints while the local endpoint threshold is met. If there are not enough<br />local endpoints, traffic falls back to standard zone-aware routing behavior. |  |  |
| `minEndpointsThreshold` _integer_ | MinEndpointsThreshold is the minimum number of total endpoints in the cluster<br />that must exist for zone-aware routing to be enabled. If the total number<br />of endpoints is below this threshold, zone-aware routing is disabled.<br />This maps to Envoy's min_cluster_size setting.<br />Defaults to 6. | 6 | Minimum: 1 <br /> |
| `routingEnabled` _integer_ | RoutingEnabled is the percentage of requests for which Envoy applies<br />zone-aware routing once the minEndpointsThreshold is met.<br />Defaults to 100. | 100 | Maximum: 100 <br />Minimum: 0 <br /> |



## Shared Types

The following types are defined in the shared package and used across multiple APIs.

#### ACLAction

_Underlying type:_ _string_

ACLAction defines whether to allow or deny traffic.

**Validation:**
- Enum=allow;deny

#### ACLDenyResponse

ACLDenyResponse customizes the response sent when a request is denied.

**Validation:**
- AtLeastOneOf=statusCode;headers;blockedByHeaderName

| Field | Type | Description |
|-------|------|-------------|
| `statusCode` | *int32 | StatusCode is the HTTP status code returned on deny. Defaults to 403. |
| `headers` | [][ACLResponseHeader](#aclresponseheader) | Headers are additional response headers to attach on every deny. |
| `blockedByHeaderName` | *string | BlockedByHeaderName, when set, adds a response header with this name on every deny. The header value mirrors the blocked-by dynamic metadata: the matched rule's name, "rule" for an unnamed rule, or "default" for a default-action deny. |

#### ACLPolicy

ACLPolicy defines IP-based access control rules evaluated on every HTTP request. The filter uses longest-prefix matching so rule order does not matter.

| Field | Type | Description |
|-------|------|-------------|
| `defaultAction` | [ACLAction](#aclaction) | DefaultAction is the action to take when no rule matches the client IP. **Required.** |
| `rules` | [][ACLRule](#aclrule) | Rules is a list of IP/CIDR-based rules. Longest-prefix match wins regardless of rule order. |
| `denyResponse` | *[ACLDenyResponse](#acldenyresponse) | DenyResponse customizes the HTTP response sent when a request is denied. |

#### ACLResponseHeader

ACLResponseHeader defines a response header to include in deny responses.

| Field | Type | Description |
|-------|------|-------------|
| `name` | string | Name is the header name. **Required.** |
| `value` | string | Value is the header value. **Required.** |

#### ACLRule

ACLRule defines an IP/CIDR-based ACL rule.

| Field | Type | Description |
|-------|------|-------------|
| `name` | *string | Name is an optional rule identifier emitted as blocked-by dynamic metadata on deny. |
| `cidrs` | [][IPOrCIDR](#iporcidr) | CIDRs is a list of IP addresses or CIDR ranges (e.g. "10.0.0.0/8", "2001:db8::/32", "192.168.1.1", "::1"). Bare IPs without a prefix are treated as /32 for IPv4 and /128 for IPv6. All entries share the same name and action. **Required.** |
| `action` | [ACLAction](#aclaction) | Action determines what to do when a client IP matches this rule. **Required.** |

#### AlwaysOnConfig

AlwaysOnConfig specified the AlwaysOn samplerc

#### AnyValue

AnyValue is used to represent any type of attribute value. AnyValue may contain a primitive value such as a string or integer or it may contain an arbitrary nested object containing arrays, key-value lists and primitives. This is limited to string and nested values as OTel only supports them

**Validation:**
- MaxProperties=1
- MinProperties=1

| Field | Type | Description |
|-------|------|-------------|
| `stringValue` | *string |  |
| `arrayValue` | [][AnyValue](#anyvalue) | TODO: Add support for ArrayValue && KvListValue |
| `kvListValue` | *[KeyAnyValueList](#keyanyvaluelist) |  |

#### Authorization

Authorization defines the configuration for role-based access control.

| Field | Type | Description |
|-------|------|-------------|
| `policy` | [AuthorizationPolicy](#authorizationpolicy) | Policy specifies the Authorization rule to evaluate. A policy matches when **any** of the conditions evaluates to true. **Required.** |
| `action` | [AuthorizationPolicyAction](#authorizationpolicyaction) | Action defines whether the rule allows or denies the request if matched. If unspecified, the default is "Allow". |

#### AuthorizationPolicy

AuthorizationPolicy defines a single Authorization rule.

| Field | Type | Description |
|-------|------|-------------|
| `matchExpressions` | [][CELExpression](#celexpression) | MatchExpressions defines a set of conditions that must be satisfied for the rule to match. These expression should be in the form of a Common Expression Language (CEL) expression.  **Required.** |

#### AuthorizationPolicyAction

_Underlying type:_ _string_

AuthorizationPolicyAction defines the action to take when the RBACPolicies matches.

#### BackoffStrategy

Configuration defining a jittered exponential back off strategy. Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/backoff.proto#envoy-v3-api-msg-config-core-v3-backoffstrategy

| Field | Type | Description |
|-------|------|-------------|
| `baseInterval` | _metav1.Duration_ | The base interval to be used for the next back off computation. Must be at least 1ms and less than or equal to max_interval. **Required.** |
| `maxInterval` | *_metav1.Duration_ | Specifies the maximum interval between retries. This parameter is optional, but must be greater than or equal to the base_interval if set. The default is 10 times the base_interval. |

#### BodyFormat

BodyFormat configures an Envoy response body using formatting. Either JSON or Text must be specified.

**Validation:**
- ExactlyOneOf=json;text

| Field | Type | Description |
|-------|------|-------------|
| `contentType` | *string | ContentType defines the HTTP Content-Type header to be sent with the response. By default, `text/plain` is used for the Text format and `application/json` for the JSON format. Note: This setting does not currently take effect due to a bug in Envoy, a fix for which is pending release. The option is included for completeness and will become effective with a future version of Envoy. |
| `text` | *string | Text is a format string by which Envoy will format the response body. Mutually exclusive with JSON. See https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/substitution_format_string.proto#envoy-v3-api-field-config-core-v3-substitutionformatstring-text-format for details. |
| `json` | *_apiextensionsv1.JSON_ | JSON is a format object by which Envoy will produce a JSON response body. Mutually exclusive with Text. See https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/substitution_format_string.proto#envoy-v3-api-field-config-core-v3-substitutionformatstring-json-format for details.  Setting a field to `null` in the JSON object requires the use of `kubectl apply --server-side` or equivalent. With the default client-side `kubectl apply`, null values are stripped by kubectl before reaching the API server. |

#### CELExpression

_Underlying type:_ _string_

CELExpression represents a Common Expression Language (CEL) expression.

**Validation:**
- MinLength=1
- MaxLength=16384

#### CELFilter

CELFilter filters requests based on Common Expression Language (CEL).

| Field | Type | Description |
|-------|------|-------------|
| `match` | string | The CEL expressions to evaluate. AccessLogs are only emitted when the CEL expressions evaluates to true. see: https://www.envoyproxy.io/docs/envoy/latest/xds/type/v3/cel.proto#common-expression-language-cel-proto **Required.** |

#### CommonAccessLogGrpcService

Common configuration for gRPC access logs. Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/access_loggers/grpc/v3/als.proto#envoy-v3-api-msg-extensions-access-loggers-grpc-v3-commongrpcaccesslogconfig

| Field | Type | Description |
|-------|------|-------------|
| `logName` | string | name of log stream **Required.** |

#### CommonAccessLogHttpService

Common configuration for HTTP access logs. Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/http_service.proto

| Field | Type | Description |
|-------|------|-------------|
| `logName` | string | name of log stream **Required.** |

#### CommonGrpcService

Common gRPC service configuration created by setting `envoy_grpc“ as the gRPC client Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/grpc_service.proto#envoy-v3-api-msg-config-core-v3-grpcservice Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/grpc_service.proto#envoy-v3-api-msg-config-core-v3-grpcservice-envoygrpc

| Field | Type | Description |
|-------|------|-------------|
| `backendRef` | _gwv1.BackendRef_ | The backend gRPC service. Can be any type of supported backend (Kubernetes Service, kgateway Backend, etc..) **Required.** |
| `authority` | *string | The :authority header in the grpc request. If this field is not set, the authority header value will be cluster_name. Note that this authority does not override the SNI. The SNI is provided by the transport socket of the cluster. |
| `maxReceiveMessageLength` | *int32 | Maximum gRPC message size that is allowed to be received. If a message over this limit is received, the gRPC stream is terminated with the RESOURCE_EXHAUSTED error. Defaults to 0, which means unlimited. |
| `skipEnvoyHeaders` | *bool | This provides gRPC client level control over envoy generated headers. If false, the header will be sent but it can be overridden by per stream option. If true, the header will be removed and can not be overridden by per stream option. Default to false. |
| `timeout` | *_metav1.Duration_ | The timeout for the gRPC request. This is the timeout for a specific request |
| `initialMetadata` | [][HeaderValue](#headervalue) | Additional metadata to include in streams initiated to the GrpcService. This can be used for scenarios in which additional ad hoc authorization headers (e.g. x-foo-bar: baz-key) are to be injected |
| `retryPolicy` | *[RetryPolicy](#retrypolicy) | Indicates the retry policy for re-establishing the gRPC stream. If max interval is not provided, it will be set to ten times the provided base interval |

#### CommonHttpService

Common HTTP service configuration created by setting `http_service` as the OTLP exporter transport. Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/http_service.proto

| Field | Type | Description |
|-------|------|-------------|
| `backendRef` | _gwv1.BackendRef_ | The backend HTTP service. Must have a resolvable hostname: a Kubernetes Service, or, for an external endpoint not fronted by a Kubernetes Service (e.g. a SaaS OTLP collector), a kgateway Backend of type Static. To send the request over TLS with custom CA/SAN/mTLS settings, attach a BackendTLSPolicy or BackendConfigPolicy. **Required.** |
| `path` | *string | The path to use for the OTLP/HTTP request. Defaults to the standard OTLP path (`/v1/logs` for access logs, `/v1/traces` for tracing). Override this if the collector endpoint is exposed at a different path. |
| `timeout` | *_metav1.Duration_ | The timeout for the HTTP request. Defaults to 2s if not set. |
| `requestHeadersToAdd` | [][HeaderValue](#headervalue) | Additional request headers to add to each request sent to the HTTP service. |

#### CustomAttributeMetadata

Metadata type attribute using MetadataKey to retrieve the protobuf value from Metadata, and populate the attribute value with the canonical JSON representation of it. Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/type/tracing/v3/custom_tag.proto#type-tracing-v3-customtag-metadata

| Field | Type | Description |
|-------|------|-------------|
| `kind` | [MetadataKind](#metadatakind) | Specify what kind of metadata to obtain attribute value from **Required.** |
| `metadataKey` | [MetadataKey](#metadatakey) | Metadata key to define the path to retrieve the attribute value. **Required.** |
| `defaultValue` | *string | When no valid metadata is found, the attribute value would be populated with this default value if specified, otherwise no attribute would be populated. |

#### DenominatorType

_Underlying type:_ _string_

DenominatorType defines the fraction percentages support several fixed denominator values.

**Validation:**
- enum=HUNDRED,TEN_THOUSAND,MILLION

#### DurationFilter

_Underlying type:_ _ComparisonFilter_

DurationFilter filters based on request duration. Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#config-accesslog-v3-durationfilter

#### EnvironmentResourceDetectorConfig

EnvironmentResourceDetectorConfig specifies the EnvironmentResourceDetector configuration.

| Field | Type | Description |
|-------|------|-------------|
| `enable` | *bool | Enable controls whether the EnvironmentResourceDetector is used. |

#### FilterType

FilterType represents the type of filter to apply (only one of these should be set). Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#envoy-v3-api-msg-config-accesslog-v3-accesslogfilter

**Validation:**
- MaxProperties=1
- MinProperties=1

| Field | Type | Description |
|-------|------|-------------|
| `statusCodeFilter` | *[StatusCodeFilter](#statuscodefilter) |  |
| `durationFilter` | *[DurationFilter](#durationfilter) |  |
| `notHealthCheckFilter` | *bool | Filters for requests that are not health check requests. Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#config-accesslog-v3-nothealthcheckfilter |
| `traceableFilter` | *bool | Filters for requests that are traceable. Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#config-accesslog-v3-traceablefilter |
| `headerFilter` | *[HeaderFilter](#headerfilter) |  |
| `responseFlagFilter` | *[ResponseFlagFilter](#responseflagfilter) |  |
| `grpcStatusFilter` | *[GrpcStatusFilter](#grpcstatusfilter) |  |
| `celFilter` | *[CELFilter](#celfilter) |  |
| `runtimeFilter` | *[RuntimeFilter](#runtimefilter) | Filters for random sampling of access logs. Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#config-accesslog-v3-runtimefilter |

#### FractionalPercent

FractionalPercent represents a fraction as a numerator and denominator. Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/type/v3/percent.proto#envoy-v3-api-msg-type-v3-fractionalpercent

| Field | Type | Description |
|-------|------|-------------|
| `numerator` | int32 | Specifies the numerator. Defaults to 0. **Required.** |
| `denominator` | *[DenominatorType](#denominatortype) | Specifies the denominator. If the denominator specified is less than the numerator, the final fractional percentage is capped at 1 (100%). Defaults to HUNDRED. |

#### GrpcStatus

_Underlying type:_ _string_

GrpcStatus represents possible gRPC statuses.

**Validation:**
- Enum=OK;CANCELED;UNKNOWN;INVALID_ARGUMENT;DEADLINE_EXCEEDED;NOT_FOUND;ALREADY_EXISTS;PERMISSION_DENIED;RESOURCE_EXHAUSTED;FAILED_PRECONDITION;ABORTED;OUT_OF_RANGE;UNIMPLEMENTED;INTERNAL;UNAVAILABLE;DATA_LOSS;UNAUTHENTICATED

#### GrpcStatusFilter

GrpcStatusFilter filters gRPC requests based on their response status. Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#enum-config-accesslog-v3-grpcstatusfilter-status

| Field | Type | Description |
|-------|------|-------------|
| `statuses` | [][GrpcStatus](#grpcstatus) |  |
| `exclude` | *bool |  |

#### HTTPHeader

HTTPHeader represents a single header name/value pair. Exactly one of value or secretRef must be set. When using secretRef, name and key interact as follows: - Both present: name is the header name, key is the Secret data key. - name absent, key present: the key is also used as the header name. - name present, key absent: the name is also used as the Secret data key. - Both absent: every entry in the Secret is injected as a header (data key -> header name). 

**Validation:**
- ExactlyOneOf=value;secretRef
- XValidation:rule="has(self.value) ? has(self.name) : true",message="name is required when using an inline value"

| Field | Type | Description |
|-------|------|-------------|
| `name` | *_gwv1.HTTPHeaderName_ | Name is the HTTP header field name. Name matching is case-insensitive. (See https://tools.ietf.org/html/rfc7230#section-3.2.) Required when value is set. When secretRef is used, if omitted the Secret data key is used as the header name; if both name and key are omitted every Secret entry is injected as a header. |
| `value` | *string | Value is an inline string value for the header. Mutually exclusive with secretRef. Must consist of printable US-ASCII characters. (See https://tools.ietf.org/html/rfc7230#section-3.2.) |
| `secretRef` | *[SecretRefWithKey](#secretrefwithkey) | SecretRef sources the header value from a key in a Kubernetes Secret. Mutually exclusive with value. |

#### HTTPHeaderFilter

HTTPHeaderFilter defines a filter that modifies the headers of an HTTP request or response. Configuration to set or add multiple values for a header must use RFC 7230 header value formatting, separating each value with a comma. Multiple actions may name the same header. They are applied in the order add, set, remove, so a set overwrites any value contributed by add, and a remove drops the header altogether. Unlike the Gateway API HTTPHeaderFilter, each entry also supports sourcing the value from a Kubernetes Secret via secretRef.

**Validation:**
- AtLeastOneOf=set;add;remove

| Field | Type | Description |
|-------|------|-------------|
| `set` | [][HTTPHeader](#httpheader) | Set overwrites the request with the given header (name, value) before the action.  Input: GET /foo HTTP/1.1 my-header: foo  Config: set: - name: "my-header" value: "bar"  Output: GET /foo HTTP/1.1 my-header: bar  |
| `add` | [][HTTPHeader](#httpheader) | Add adds the given header(s) (name, value) to the request before the action. It appends to any existing values associated with the header name.  Input: GET /foo HTTP/1.1 my-header: foo  Config: add: - name: "my-header" value: "bar,baz"  Output: GET /foo HTTP/1.1 my-header: foo,bar,baz  |
| `remove` | []string | Remove the given header(s) from the HTTP request before the action. The value of Remove is a list of HTTP header names. Note that header names are case-insensitive (see [RFC 2616, Section 4.2](https://datatracker.ietf.org/doc/html/rfc2616#section-4.2)).  Input: GET /foo HTTP/1.1 my-header1: foo my-header2: bar my-header3: baz  Config: remove: ["my-header1", "my-header3"]  Output: GET /foo HTTP/1.1 my-header2: bar  |

#### HeaderFilter

HeaderFilter filters requests based on headers. Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#config-accesslog-v3-headerfilter

| Field | Type | Description |
|-------|------|-------------|
| `header` | _gwv1.HTTPHeaderMatch_ | **Required.** |

#### HeaderModifiers

HeaderModifiers can be used to define the policy to modify request and response headers.

**Validation:**
- AtLeastOneOf=request;response

| Field | Type | Description |
|-------|------|-------------|
| `request` | *[HTTPHeaderFilter](#httpheaderfilter) | Request modifies request headers. |
| `response` | *[HTTPHeaderFilter](#httpheaderfilter) | Response modifies response headers. |

#### HeaderValue

Header name/value pair. Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/base.proto#envoy-v3-api-msg-config-core-v3-headervalue

| Field | Type | Description |
|-------|------|-------------|
| `key` | string | Header name. **Required.** |
| `value` | *string | Header value. |

#### IPOrCIDR

_Underlying type:_ _string_

IPOrCIDR accepts either a bare IP address or an address range in CIDR notation. A bare IP without a prefix length is treated as /32 for IPv4 and /128 for IPv6. Note: The regex for the IP validation patterns was taken from https://www.ditig.com/validating-ipv4-and-ipv6-addresses-with-regexp

**Validation:**
- Pattern=`^((25[0-5]|(2[0-4]|1\d|[1-9]|)\d)\.?\b){4}(\/([0-9]|[1-2][0-9]|3[0-2]))?$|^((?:[0-9A-Fa-f]{1,4}:){7}[0-9A-Fa-f]{1,4}|(?:[0-9A-Fa-f]{1,4}:){1,7}:|:(?::[0-9A-Fa-f]{1,4}){1,7}|(?:[0-9A-Fa-f]{1,4}:){1,6}:[0-9A-Fa-f]{1,4}|(?:[0-9A-Fa-f]{1,4}:){1,5}(?::[0-9A-Fa-f]{1,4}){1,2}|(?:[0-9A-Fa-f]{1,4}:){1,4}(?::[0-9A-Fa-f]{1,4}){1,3}|(?:[0-9A-Fa-f]{1,4}:){1,3}(?::[0-9A-Fa-f]{1,4}){1,4}|(?:[0-9A-Fa-f]{1,4}:){1,2}(?::[0-9A-Fa-f]{1,4}){1,5}|[0-9A-Fa-f]{1,4}:(?:(?::[0-9A-Fa-f]{1,4}){1,6})|:(?:(?::[0-9A-Fa-f]{1,4}){1,6}))(\/(12[0-8]|1[0-1][0-9]|[1-9][0-9]|[0-9]))?$`

#### JWKSAsyncFetch

JWKSAsyncFetch configures asynchronous fetching of the remote JWKS.

| Field | Type | Description |
|-------|------|-------------|
| `fastListener` | *bool | FastListener controls when the listener is considered ready relative to the initial JWKS fetch. If false or unset, the listener waits for the first JWKS fetch to complete before it starts serving traffic, so requests are never validated against an empty key set. If true, the listener starts immediately and the first fetch happens in the background. |
| `failedRefetchDuration` | *_metav1.Duration_ | FailedRefetchDuration is how long to wait before retrying the fetch after a failure. If unspecified, Envoy default of 1 second is used. |

#### JWKSRetryBackOff

JWKSRetryBackOff configures an exponential backoff strategy. Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/backoff.proto#envoy-v3-api-msg-config-core-v3-backoffstrategy

**Validation:**
- XValidation:rule="!has(self.maxInterval) || duration(self.maxInterval) >= duration(self.baseInterval)",message="maxInterval must be greater than or equal to baseInterval"

| Field | Type | Description |
|-------|------|-------------|
| `baseInterval` | _metav1.Duration_ | BaseInterval is the base interval for the exponential backoff computation. It must be greater than zero and less than or equal to MaxInterval. **Required.** |
| `maxInterval` | *_metav1.Duration_ | MaxInterval is the maximum interval between retries. If set, it must be greater than or equal to BaseInterval. Defaults to 10 times the BaseInterval. |

#### JWKSRetryPolicy

JWKSRetryPolicy configures retries with an exponential backoff for fetching the remote JWKS when the server is unavailable. Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/base.proto#envoy-v3-api-msg-config-core-v3-retrypolicy

| Field | Type | Description |
|-------|------|-------------|
| `numRetries` | *int32 | NumRetries is the allowed number of retries when fetching the JWKS fails. Defaults to 1 if unset. |
| `backOff` | *[JWKSRetryBackOff](#jwksretrybackoff) | BackOff configures the exponential backoff strategy between retries. If unset, the default base interval is 1000ms and the default maximum interval is 10 times the base interval. |

#### KeyAnyValue

KeyValue is a key-value pair that is used to store Span attributes, Link attributes, etc.

| Field | Type | Description |
|-------|------|-------------|
| `key` | string | Attribute keys must be unique **Required.** |
| `value` | [AnyValue](#anyvalue) | Value may contain a primitive value such as a string or integer or it may contain an arbitrary nested object containing arrays, key-value lists and primitives. **Required.** |

#### KeyAnyValueList

A list of key-value pair that is used to store Span attributes, Link attributes, etc.

| Field | Type | Description |
|-------|------|-------------|
| `values` | [][KeyAnyValue](#keyanyvalue) | A collection of key/value pairs of key-value pairs. |

#### KubernetesResourceOverlay

KubernetesResourceOverlay provides a mechanism to customize generated Kubernetes resources using [Strategic Merge Patch](https://github.com/kubernetes/community/blob/main/contributors/devel/sig-api-machinery/strategic-merge-patch.md) semantics.  # Overlay Application Order  Overlays are applied **after** all typed configuration fields have been processed. The full merge order is:  1. GatewayClass typed configuration fields (e.g., replicas, image settings from parametersRef) 2. Gateway typed configuration fields (from infrastructure.parametersRef) 3. GatewayClass overlays are applied 4. Gateway overlays are applied  This ordering means Gateway-level configuration overrides GatewayClass-level configuration at each stage. For example, if both levels set the same label, the Gateway value wins.

| Field | Type | Description |
|-------|------|-------------|
| `metadata` | *[ObjectMetadata](#objectmetadata) | metadata defines a subset of object metadata to be customized. Labels and annotations are merged with existing values. If both GatewayClass and Gateway parameters define the same label or annotation key, the Gateway value takes precedence (applied second). |
| `spec` | *_apiextensionsv1.JSON_ | Spec provides an opaque mechanism to configure the resource Spec. This field accepts a complete or partial Kubernetes resource spec (e.g., PodSpec, ServiceSpec) and will be merged with the generated configuration using **Strategic Merge Patch** semantics.  # Application Order  Overlays are applied after all typed configuration fields from both levels. The full merge order is:  1. GatewayClass typed configuration fields 2. Gateway typed configuration fields 3. GatewayClass overlays 4. Gateway overlays (can override all previous values)  # Strategic Merge Patch & Deletion Guide  This merge strategy allows you to override individual fields, merge lists, or delete items without needing to provide the entire resource definition.  **1. Replacing Values (Scalars):** Simple fields (strings, integers, booleans) in your config will overwrite the generated defaults.  **2. Merging Lists (Append/Merge):** Lists with "merge keys" (like `containers` which merges on `name`, or `tolerations` which merges on `key`) will append your items to the generated list, or update existing items if keys match.  **3. Deleting Fields or List Items ($patch: delete):** To remove a field or list item from the generated resource, use the `$patch: delete` directive. This works for both map fields and list items, and is the recommended approach because it works with both client-side and server-side apply.  spec: template: spec: # Delete pod-level securityContext securityContext: $patch: delete # Delete nodeSelector nodeSelector: $patch: delete containers: # Be sure to use the correct proxy name here or you will add a container instead of modifying a container: - name: proxy-name # Delete container-level securityContext securityContext: $patch: delete  **4. Null Values (server-side apply only):** Setting a field to `null` can also remove it, but this ONLY works with `kubectl apply --server-side` or equivalent. With regular client-side `kubectl apply`, null values are stripped by kubectl before reaching the API server, so the deletion won't occur. Prefer `$patch: delete` for consistent behavior across both apply modes.  spec: template: spec: nodeSelector: null  # Removes nodeSelector (server-side apply only!)  **5. Replacing Maps Entirely ($patch: replace):** To replace an entire map with your values (instead of merging), use `$patch: replace`. This removes all existing keys and replaces them with only your specified keys.  spec: template: spec: nodeSelector: $patch: replace custom-key: custom-value  **6. Replacing Lists Entirely ($patch: replace):** If you want to strictly define a list and ignore all generated defaults, use `$patch: replace`.  service: spec: ports: - $patch: replace - name: http port: 80 targetPort: 8080 protocol: TCP - name: https port: 443 targetPort: 8443 protocol: TCP  |

#### LocalPolicyTargetReference

Select the object to attach the policy by Group, Kind, and Name. The object must be in the same namespace as the policy. You can target only one object at a time.

| Field | Type | Description |
|-------|------|-------------|
| `group` | _gwv1.Group_ | The API group of the target resource. For Kubernetes Gateway API resources, the group is `gateway.networking.k8s.io`. **Required.** |
| `kind` | _gwv1.Kind_ | The API kind of the target resource, such as Gateway or HTTPRoute. **Required.** |
| `name` | _gwv1.ObjectName_ | The name of the target resource. **Required.** |

#### LocalPolicyTargetSelector

LocalPolicyTargetSelector selects the object to attach the policy by Group, Kind, and MatchLabels. The object must be in the same namespace as the policy and match the specified labels. Do not use targetSelectors when reconciliation times are critical, especially if you have a large number of policies that target the same resource. Instead, use targetRefs to attach the policy.

| Field | Type | Description |
|-------|------|-------------|
| `group` | _gwv1.Group_ | The API group of the target resource. For Kubernetes Gateway API resources, the group is `gateway.networking.k8s.io`. **Required.** |
| `kind` | _gwv1.Kind_ | The API kind of the target resource, such as Gateway or HTTPRoute. **Required.** |
| `matchLabels` | map[string]string | Label selector to select the target resource. **Required.** |

#### MetadataKey

MetadataKey provides a way to retrieve values from Metadata using a key and a path.

| Field | Type | Description |
|-------|------|-------------|
| `key` | string | The key name of the Metadata from which to retrieve the Struct **Required.** |
| `path` | [][MetadataPathSegment](#metadatapathsegment) | The path used to retrieve a specific Value from the Struct. This can be either a prefix or a full path, depending on the use case **Required.** |

#### MetadataKind

_Underlying type:_ _string_

Describes different types of metadata sources. Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/type/metadata/v3/metadata.proto#envoy-v3-api-msg-type-metadata-v3-metadatakind-request

**Validation:**
- Enum=Request;Route;Cluster;Host

#### MetadataPathSegment

Specifies a segment in a path for retrieving values from Metadata.

| Field | Type | Description |
|-------|------|-------------|
| `key` | string | The key used to retrieve the value in the struct **Required.** |

#### NamespacedObjectReference

Select the object by Name and Namespace. You can target only one object at a time.

| Field | Type | Description |
|-------|------|-------------|
| `name` | _gwv1.ObjectName_ | The name of the target resource. **Required.** |
| `namespace` | *_gwv1.Namespace_ | The namespace of the target resource. If not set, defaults to the namespace of the parent object. |

#### ObjectMetadata

ObjectMetadata contains labels and annotations for metadata overlays.

| Field | Type | Description |
|-------|------|-------------|
| `labels` | map[string]string | Map of string keys and values that can be used to organize and categorize (scope and select) objects. May match selectors of replication controllers and services. More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/labels |
| `annotations` | map[string]string | Annotations is an unstructured key value map stored with a resource that may be set by external tools to store and retrieve arbitrary metadata. They are not queryable and should be preserved when modifying objects. More info: https://kubernetes.io/docs/concepts/overview/working-with-objects/annotations |

#### OpenTelemetryTracingConfig

OpenTelemetryTracingConfig represents the top-level Envoy's OpenTelemetry tracer. See here for more information: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/trace/v3/opentelemetry.proto.html

**Validation:**
- ExactlyOneOf=grpcService;httpService

| Field | Type | Description |
|-------|------|-------------|
| `grpcService` | *[CommonGrpcService](#commongrpcservice) | Send traces to the gRPC service Mutually exclusive with HttpService. |
| `httpService` | *[CommonHttpService](#commonhttpservice) | Send traces to the HTTP service Mutually exclusive with GrpcService. |
| `serviceName` | *string | The name for the service. This will be populated in the ResourceSpan Resource attributes Defaults to the envoy cluster name. Ie: `<gateway-name>.<gateway-namespace>` |
| `resourceDetectors` | [][ResourceDetector](#resourcedetector) | An ordered list of resource detectors. Currently supported values are `EnvironmentResourceDetector` |
| `sampler` | *[Sampler](#sampler) | Specifies the sampler to be used by the OpenTelemetry tracer. This field can be left empty. In this case, the default Envoy sampling decision is used. Currently supported values are `AlwaysOn` |

#### PolicyAncestorStatus

| Field | Type | Description |
|-------|------|-------------|
| `ancestorRef` | _gwv1.ParentReference_ | AncestorRef corresponds with a ParentRef in the spec that this PolicyAncestorStatus struct describes the status of. **Required.** |
| `controllerName` | string | ControllerName is a domain/path string that indicates the name of the controller that wrote this status. This corresponds with the controllerName field on GatewayClass.  Example: "example.net/gateway-controller".  The format of this field is DOMAIN "/" PATH, where DOMAIN and PATH are valid [Kubernetes names](https://kubernetes.io/docs/concepts/overview/working-with-objects/names/#names).  Controllers MUST populate this field when writing status. Controllers should ensure that entries to status populated with their ControllerName are cleaned up when they are no longer necessary. **Required.** |
| `conditions` | []_metav1.Condition_ | Conditions describes the status of the Policy with respect to the given Ancestor.  |

#### PolicyDisable

PolicyDisable is used to disable a policy.

#### PolicyStatus

| Field | Type | Description |
|-------|------|-------------|
| `conditions` | []_metav1.Condition_ |  |
| `ancestors` | [][PolicyAncestorStatus](#policyancestorstatus) | **Required.** |

#### RateLimitDescriptorEntryGeneric

RateLimitDescriptorEntryGeneric defines a generic key-value descriptor entry.

| Field | Type | Description |
|-------|------|-------------|
| `key` | string | Key is the name of this descriptor entry. **Required.** |
| `value` | string | Value is the static value for this descriptor entry. **Required.** |

#### ResourceDetector

ResourceDetector defines the list of supported ResourceDetectors

**Validation:**
- MaxProperties=1
- MinProperties=1

| Field | Type | Description |
|-------|------|-------------|
| `environmentResourceDetector` | *[EnvironmentResourceDetectorConfig](#environmentresourcedetectorconfig) | EnvironmentResourceDetector sets OpenTelemetry resource attributes from the OTEL_RESOURCE_ATTRIBUTES environment variable in the Envoy container. Default enabled if not set. If multiple are set, the last will take precedence. |

#### ResponseFlagFilter

ResponseFlagFilter filters based on response flags. Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#config-accesslog-v3-responseflagfilter

| Field | Type | Description |
|-------|------|-------------|
| `flags` | []string | **Required.** |

#### RetryPolicy

Specifies the retry policy of remote data source when fetching fails. Ref: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/base.proto#envoy-v3-api-msg-config-core-v3-retrypolicy

| Field | Type | Description |
|-------|------|-------------|
| `retryBackOff` | *[BackoffStrategy](#backoffstrategy) | Specifies parameters that control retry backoff strategy. the default base interval is 1000 milliseconds and the default maximum interval is 10 times the base interval. |
| `numRetries` | *int32 | Specifies the allowed number of retries. Defaults to 1. |

#### RuntimeFilter

RuntimeFilter filters for random sampling of access logs. A request will be logged if the runtime key is set and the request's random value is less than the percent_sampled value. Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#config-accesslog-v3-runtimefilter

| Field | Type | Description |
|-------|------|-------------|
| `runtimeKey` | string | RuntimeKey identifies the runtime setting used to decide whether to log each request. **Required.** |
| `percentSampled` | *[FractionalPercent](#fractionalpercent) | By default, the runtime filter will log on every request when the runtime key is set. If this field is set, it additionally applies a fractional percent check so that only a fraction of requests are logged. |
| `useIndependentRandomness` | *bool | If set to true, the filter uses Envoy's independent randomness source. When false (the default), the filter uses the runtime key lookup. |

#### Sampler

Sampler defines the list of supported Samplers

**Validation:**
- MaxProperties=1
- MinProperties=1

| Field | Type | Description |
|-------|------|-------------|
| `alwaysOnConfig` | *[AlwaysOnConfig](#alwaysonconfig) |  |

#### SecretRefWithKey

SecretRefWithKey identifies a Kubernetes Secret and optionally a specific key within it.

| Field | Type | Description |
|-------|------|-------------|
| `name` | _gwv1.ObjectName_ | Name is the name of the Kubernetes Secret. **Required.** |
| `key` | *string | Key is the key within the Secret's data map to use as the header value. When omitted and the parent HTTPHeader.name is set, that name is used as the key. When both key and name are omitted, all entries in the Secret are injected as headers. |
| `namespace` | *_gwv1.Namespace_ | Namespace is the namespace of the Secret. If omitted, defaults to the namespace of the referencing policy. Cross-namespace references require a ReferenceGrant in the target namespace permitting access from the policy's namespace. |

#### StatusCodeFilter

_Underlying type:_ _ComparisonFilter_

StatusCodeFilter filters based on HTTP status code. Based on: https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/accesslog/v3/accesslog.proto#envoy-v3-api-msg-config-accesslog-v3-statuscodefilter

#### Timeouts

| Field | Type | Description |
|-------|------|-------------|
| `request` | *_metav1.Duration_ | Request specifies a timeout for an individual request from the gateway to a backend. This spans between the point at which the entire downstream request (i.e. end-of-stream) has been processed and when the backend response has been completely processed. A value of 0 effectively disables the timeout. It is specified as a sequence of decimal numbers, each with optional fraction and a unit suffix, such as "1s" or "500ms".  |
| `streamIdle` | *_metav1.Duration_ | StreamIdle specifies a timeout for a requests' idle streams. A value of 0 effectively disables the timeout.  |
