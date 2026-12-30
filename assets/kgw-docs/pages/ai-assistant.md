The `kgateway-oss-kubernetes` skill gives an AI coding assistant a workflow for {{< reuse "/kgw-docs/snippets/kgateway.md" >}} on Kubernetes. The assistant reads the current {{< reuse "/kgw-docs/snippets/kgateway.md" >}} and Kubernetes Gateway API documentation, and checks the release that your cluster runs before it writes configuration. It can help you install {{< reuse "/kgw-docs/snippets/kgateway.md" >}}, configure listeners, routes, and policies, troubleshoot failures, and verify traffic in the clusters that you let it use.

**Target: {{< reuse "/kgw-docs/snippets/kgateway.md" >}} with Envoy on Kubernetes.** For Solo Enterprise for kgateway, use the [`kgateway-enterprise-kubernetes` skill](https://docs.solo.io/kgateway/latest/ai-assistant/). For LLM, MCP, or agent traffic, use the [agentgateway skill](https://agentgateway.dev/docs/kubernetes/latest/documentation/quickstart/ai-assistant/).

The skill contains instructions for your assistant. Installing it does not install {{< reuse "/kgw-docs/snippets/kgateway.md" >}}, give the assistant access to your clusters, or change your configuration. The skill uses only public sources, such as the [documentation index](https://kgateway.dev/llms.txt). It does not need a Solo account, private repositories, or internal support tools.

> [!NOTE]
> The skill is a preview. Review every change that the assistant generates before you apply it. To set up {{< reuse "/kgw-docs/snippets/kgateway.md" >}} without an assistant, follow the [Get started]({{< link-hextra path="/quickstart/" >}}) guide.

## Before you begin

1. Review the [skill source](https://github.com/solo-io/doc-examples/tree/main/skills/kgateway-oss-kubernetes). If your organization requires changes, customize your copy of the skill.
2. Install a current [Node.js long-term support (LTS) release](https://nodejs.org/en/download). The `npx` installer needs Node.js.
3. Use an AI assistant that can load a skill folder and fetch public HTTPS documentation, such as Claude Code or Codex CLI.
4. Install `kubectl` and `helm`. The assistant uses these tools to inspect and change your cluster.
5. Decide which kube contexts and namespaces you let the assistant use, and give the assistant access to them. To deploy and verify a change, the assistant needs access to the cluster and to your project files. For a plan or a review only, you can limit the assistant to read access.

## Install the skill

Install the skill from the public Solo doc examples repository, then check that your assistant loads it.

1. From your project directory, install the skill with the [skills installer](https://github.com/vercel-labs/skills). The `--project` flag installs the skill into the current project and the `-y` flag skips the installer's confirmation prompts. To install the skill for your user in all projects instead, replace `--project` with `-g`.

   {{< tabs >}}
   {{% tab name="Claude Code" %}}
   ```sh
   npx skills add https://github.com/solo-io/doc-examples --skill kgateway-oss-kubernetes --agent claude-code --project -y
   ```
   {{% /tab %}}
   {{% tab name="Codex CLI" %}}
   ```sh
   npx skills add https://github.com/solo-io/doc-examples --skill kgateway-oss-kubernetes --agent codex --project -y
   ```
   {{% /tab %}}
   {{% tab name="Other assistants" %}}
   Use your client's `--agent` identifier from the [skills installer](https://github.com/vercel-labs/skills). You can also copy the complete `kgateway-oss-kubernetes` folder into your client's project skill directory.
   {{% /tab %}}
   {{< /tabs >}}

2. Start a new assistant session in the project, and check that the skill loaded. Invoke `/kgateway-oss-kubernetes` in Claude Code or `$kgateway-oss-kubernetes` in Codex CLI. Then, ask the assistant which edition and documentation sources it uses.

   ```text
   Which kgateway edition and documentation sources do you use for this project?
   ```

   The assistant names open source {{< reuse "/kgw-docs/snippets/kgateway.md" >}} with Envoy, and the kgateway.dev and Kubernetes Gateway API documentation.

## Use the skill

Work with the assistant in stages. Give it context, ask for a plan, review the plan, and then ask for the change. The skill does not change a cluster until you name a kube context, so name one in every request.

1. **Give the assistant context.** Tell the assistant which project directory to write files to, which kube context to use, and which namespaces it can change. Also name the app and the traffic behavior that you want.

   ```text
   Use kgateway-oss-kubernetes. Write files to this project directory.
   Use only kube context staging and the kgateway-system and catalog
   namespaces. I want to expose the catalog app over HTTPS.
   ```

2. **Start with a read-only request.** Ask the assistant to inspect the cluster and prepare a plan, with no changes. The assistant uses the {{< reuse "/kgw-docs/snippets/kgateway.md" >}} release that your cluster runs. For a new installation, it selects a published release and tells you which one.

   ```text
   Use kgateway-oss-kubernetes to inspect kube context staging. Do not change
   the cluster yet. Report the kgateway and Gateway API versions and the Helm
   owner, and plan HTTPS for the catalog service at catalog.example.com.
   ```

3. **Review the plan, then ask for the change.** Check that the versions, Helm values, and namespaces in the plan match what you want. Then, ask the assistant to make the change.

   ```text
   Use kgateway-oss-kubernetes in kube context staging to expose the catalog
   service over HTTPS at catalog.example.com. Show the Helm and Gateway API
   changes, verify a request through the listener, and show a scoped rollback.
   ```

4. **Review the report.** When the assistant finishes, check which checks ran, which checks did not run and why, the files that changed, and the rollback commands. An `Accepted` condition on a route does not prove that traffic works. Make sure that the report includes the result of a real request.

   ```text
   List the checks that ran and their results, the checks that did not run
   and why, the files that you changed, and the rollback commands.
   ```

### Other requests

After your first request, you can ask for other tasks in the same way.

* Add a [local rate limit]({{< link-hextra path="/security/ratelimit/local/" >}}) to a route:

  ```text
  Use kgateway-oss-kubernetes in kube context staging to add a local rate
  limit of 5 requests per minute to the catalog route. Verify that the first
  5 requests return 200 and the next request returns 429.
  ```

* Troubleshoot a route without changes:

  ```text
  Use kgateway-oss-kubernetes to find out why requests to catalog.example.com
  return 404 in kube context staging. Do not change the cluster. Report the
  cause and the fix that you recommend.
  ```

* Add authentication with [your own external auth service]({{< link-hextra path="/security/extauth/byo-ext-auth-service/" >}}). Tell the assistant where the service runs. {{< reuse "/kgw-docs/snippets/kgateway.md" >}} connects to it through a GatewayExtension.

  ```text
  Use kgateway-oss-kubernetes in kube context staging to add authentication
  to the payments route with my existing external auth service. Check the
  policy attachment, test an allowed and a denied request, and keep the
  current Gateway owner.
  ```

## Update the skill

The installed skill does not update automatically. When the source changes, update your copy.

1. Review what changed in the [skill history](https://github.com/solo-io/doc-examples/commits/main/skills/kgateway-oss-kubernetes). Compare the changes with any local customizations.
2. From the same project, update the skill. If you installed the skill with `-g`, use `-g` instead of `--project`.

   ```sh
   npx skills update kgateway-oss-kubernetes --project
   ```

3. Start a new assistant session so that the assistant loads the updated skill.
