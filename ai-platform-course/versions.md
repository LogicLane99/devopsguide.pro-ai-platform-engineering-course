# Version lock — reconstructed release candidate

Release research date: 2026-12-20. **Not yet a tested lock.** The versions below
are official stable release candidates for the lab, not claims of interoperability.
A pending field is deliberately not a guessed version. No runtime tests happened.
The implementation uses the machine-readable candidate pins below; live chart and schema confirmation remains a release gate.

## Proposed baseline and upstream releases

| Tool | Candidate pin | Official release / evidence | Notes |
|---|---|---|---|
| Docker Engine | 29.10.2 | [Engine 29 release notes](https://docs.docker.com/engine/release-notes/29/) | Docker Desktop and WSL2 packages have separate releases; verify host prerequisites |
| kind | v0.33.0 | [release](https://github.com/kubernetes-sigs/kind/releases/tag/v0.33.0) | node image below |
| Kubernetes / kubectl | v1.37.0 | [kind release](https://github.com/kubernetes-sigs/kind/releases/tag/v0.33.0), [Kubernetes releases](https://kubernetes.io/releases/) | compatibility candidate; latest upstream v1.38.0, newer supported 1.37 patch v1.37.4; prefer verified patched node if available |
| kind node image | kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5 | [official image from kind release](https://github.com/kubernetes-sigs/kind/releases/tag/v0.33.0) | verify architecture and schema |
| Helm | v4.3.3 | [release](https://github.com/helm/helm/releases/tag/v4.3.3) | v3.22.1 is published fallback if a chart or Argo CD requires Helm 3 |
| Kustomize | v5.8.1 | [release](https://github.com/kubernetes-sigs/kustomize/releases/tag/kustomize/v5.8.1) | CLI vs bundled kubectl version to confirm |
| Argo CD / CLI | v3.6.7 | [release](https://github.com/argoproj/argo-cd/releases/tag/v3.6.7) | pinned release manifest and matching CLI |
| Argo Rollouts / plugin | v1.11.0 | [release](https://github.com/argoproj/argo-rollouts/releases/tag/v1.11.0) | pinned install.yaml |
| kro | v0.9.4 | [release list](https://github.com/kubernetes-sigs/kro/releases) | most recent visible non-RC in indexed list, recheck freshness; chart and custom group check pending |
| cert-manager | v1.22.0 | [release](https://github.com/cert-manager/cert-manager/releases/tag/v1.22.0) | prerequisite for KServe |
| KServe | v0.21.0 | [release](https://github.com/kserve/kserve/releases/tag/v0.21.0) | v0.22.0-rc1 excluded; verify matching chart and runtime |
| vLLM | v0.35.0 | [release](https://github.com/vllm-project/vllm/releases/tag/v0.35.0) | CPU image exact tag/architecture pending; do not infer from GPU image |
| NVIDIA GPU Operator | v26.7.3 | [installation docs](https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/26.7/getting-started.html) | reference only |
| Kueue | v0.21.2 | [release](https://github.com/kubernetes-sigs/kueue/releases/tag/v0.21.2) | upstream recommends Kubernetes >=1.35 |
| KEDA | v2.21.1 | [release list](https://github.com/kedacore/keda/releases) | confirm chart version and Kubernetes support |
| Gateway API | v1.6.1 lab; v1.7.1 upstream | [release](https://github.com/kubernetes-sigs/gateway-api/releases/tag/v1.7.1) | use API version supported by Agent Router / Envoy Gateway matrix |
| Envoy Gateway | v1.10.0 candidate | [release](https://github.com/envoyproxy/gateway/releases/tag/v1.10.0), [matrix](https://gateway.envoyproxy.io/news/releases/matrix/) | verify Agent Router matrix; newer version line may exist |
| Agent Router (Envoy AI Gateway) | v1.3.0 | [release list](https://github.com/theagentrouter/agent-router/releases) | renamed project retains old APIs and install chart names |
| Inference Extension | v1.6.2 | [release list](https://github.com/kubernetes-sigs/gateway-api-inference-extension/releases), [migration FAQ](https://gateway-api-inference-extension.sigs.k8s.io/faq/) | EPP moved; validate implementation and pool API |
| External Secrets | v2.15.0 | [release list](https://github.com/external-secrets/external-secrets/releases) | latest observed stable; chart separate |
| Vault | v2.2.2 | [release](https://github.com/hashicorp/vault/releases/tag/v2.2.2) | lab dev mode opt-in; chart separate |
| Kyverno / CLI | v1.20.0 | [release](https://github.com/kyverno/kyverno/releases/tag/v1.20.0) | use modern policy types |
| Cosign | v3.1.7 | [release](https://github.com/sigstore/cosign/releases/tag/v3.1.7) | use v3 signing/bundle CLI syntax |
| Syft | v1.58.0 | [release](https://github.com/anchore/syft/releases/tag/v1.58.0) | SBOM CLI |
| kube-prometheus-stack chart | 96.8.2 | [release](https://github.com/prometheus-community/helm-charts/releases/tag/kube-prometheus-stack-96.8.2) | use chart-pinned dependency images; derive app versions from rendered chart |
| Prometheus | v3.17.0 upstream | [release](https://github.com/prometheus/prometheus/releases/tag/v3.17.0) | chart actual component version pending; don't override arbitrarily |
| Grafana | v13.4.0 upstream | [release](https://github.com/grafana/grafana/releases/tag/v13.4.0) | chart actual component version pending |
| OTel Collector | v0.167.0 | [release](https://github.com/open-telemetry/opentelemetry-collector-releases/releases/tag/v0.167.0) | use pinned contrib image if needed; Helm chart pin separate |
| Tempo | v3.1.2 | [release](https://github.com/grafana/tempo/releases/tag/v3.1.2) | chart pin separate |
| OpenCost | v1.121.3 observed | [release list](https://github.com/opencost/opencost/releases) | chart candidate 2.5.33, confirm actual appVersion |
| OpenCost chart | 2.5.33 observed | [chart releases](https://github.com/opencost/opencost-helm-chart/releases) | verify image/dependency lock |
| HolmesGPT | 0.50.0 | [release](https://github.com/HolmesGPT/holmesgpt/releases/tag/0.50.0) | chart and CLI pin check |
| Kubernetes MCP server | v0.2.0 | [release](https://github.com/containers/kubernetes-mcp-server/releases/tag/v0.2.0) | validate read-only operation and image |
| Velero / CLI | v1.19.0 | [release](https://github.com/velero-io/velero/releases/tag/v1.19.0) | compatible plugin version must be verified; do not combine with 1.18 plugin blindly |
| Chaos Mesh | v2.8.8 observed | [release list](https://github.com/chaos-mesh/chaos-mesh/releases) | chart/runtime socket check |
| kubeconform | v0.8.0 | [release list](https://github.com/yannh/kubeconform/releases) | strict, use selected Kubernetes schema + version-matched CRDs |
| ShellCheck | v0.11.0 | [release list](https://github.com/koalaman/shellcheck/releases) | CI |
| yamllint | v1.38.0 | [release list](https://github.com/adrienverge/yamllint/releases) | CI |
| markdownlint-cli | v0.48.0 | [release list](https://github.com/igorshubovych/markdownlint-cli/releases) | CI |
| lychee | v0.24.2 | [release list](https://github.com/lycheeverse/lychee/releases) | CI |
| actions/checkout | v7.0.1 | [release](https://github.com/actions/checkout/releases/tag/v7.0.1) | resolve full commit SHA |
| actions/upload-artifact | v7.0.2 | [release](https://github.com/actions/upload-artifact/releases/tag/v7.0.2) | resolve full commit SHA |
| helm/kind-action | v1.15.2 | [release list](https://github.com/helm/kind-action/releases) | optional; direct pinned kind binary may be simpler |

## Chart and artifact pin queue — blocking implementation of dependent lessons

These values must be researched from the official artifact index, not inferred
from application versions. Candidate chart names below are from the provided
slides / upstream installation guide and still need render checks.

| Lesson | Artifact | Source |
|---:|---|---|
| 2 | podinfo chart | [project releases](https://github.com/stefanprodan/podinfo/releases) |
| 3 | Traefik chart; nginx image | [chart](https://github.com/traefik/traefik-helm-chart/releases), [official nginx images](https://hub.docker.com/_/nginx) |
| 4–13 | nginx and curl/sleep demo images; local chart version | [nginx](https://hub.docker.com/_/nginx), [busybox](https://hub.docker.com/_/busybox) |
| 12–13 | kro chart OCI; generated CRD schema | [kro](https://kro.run/) |
| 14 | Crossplane, Terraform/OpenTofu reference versions only | [Crossplane](https://github.com/crossplane/crossplane/releases), [Terraform](https://github.com/hashicorp/terraform/releases), [OpenTofu](https://github.com/opentofu/opentofu/releases) |
| 15–16 | vLLM CPU tag per architecture, model revision, cert-manager chart, kserve-crd, kserve-resources, runtime images | [vLLM docs](https://docs.vllm.ai/), [KServe docs](https://kserve.github.io/website/) |
| 17 | GPU operator chart; CUDA sample | [NVIDIA docs](https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/) |
| 18–20 | Kueue/KEDA chart pins, download/cache image and model revision | [Kueue](https://kueue.sigs.k8s.io/), [KEDA](https://keda.sh/) |
| 21–24 | Gateway CRD compatibility, gateway-crds-helm, gateway-helm, ai-gateway-crds-helm, ai-gateway-helm, EPP artifact, rate-limit / Redis dependency | [Envoy matrix](https://gateway.envoyproxy.io/news/releases/matrix/), [Agent Router install](https://github.com/theagentrouter/agent-router/blob/main/site/docs/getting-started/installation.md), [llm-d router](https://github.com/llm-d/llm-d-router) |
| 25–27 | external-secrets, vault, kyverno chart; registry/signing sample image | [ESO](https://external-secrets.io/), [Vault](https://developer.hashicorp.com/vault/docs/platform/k8s/helm), [Kyverno](https://kyverno.io/) |
| 28–31 | kube-prometheus-stack actual app versions; otel-collector and Tempo charts; OpenCost chart version/app version match | [stack releases](https://github.com/prometheus-community/helm-charts/releases), [OTel charts](https://github.com/open-telemetry/opentelemetry-helm-charts), [Tempo charts](https://github.com/grafana/helm-charts), [OpenCost charts](https://github.com/opencost/opencost-helm-chart/releases) |
| 32–34 | Holmes chart, agent runner/SDK, MCP image and supported flags, provider model IDs | [Holmes](https://github.com/HolmesGPT/holmesgpt), [MCP](https://github.com/containers/kubernetes-mcp-server) |
| 36 | Velero plugin compatible with selected release, S3-compatible lab backend, Chaos Mesh chart | [Velero](https://velero.io/docs/), [AWS plugin compatibility](https://github.com/velero-io/velero-plugin-for-aws), [Chaos Mesh](https://chaos-mesh.org/) |
| CI | exact action SHAs, selected Python/Node runtimes, Git/curl/jq CLI requirements | upstream release repositories / runner image manifest |

## Verification procedure

1. Confirm non-prerelease version tags and compatibility matrix; record why any
   older stable release is selected instead of upstream newest.
2. Resolve chart versions independently using official chart indexes, run
   `helm show chart` and `helm show values`, record actual dependency/app versions.
3. Render with the final pinned values and inspect container tags/architecture.
4. Extract schemas for each pinned CRD and confirm with kubeconform and server dry-run.
5. Run on kind and record observed tool versions, tested dates and expected output.
   Until then, mark all README outputs illustrative and tested status not run.

No final pins should be inferred from a placeholder in a slide. An unavailable
artifact should block only its dependent lesson, not unrelated local labs.

## Machine-readable course pins

The entries between these markers are read by scripts and CI. They are the
canonical command pins for implemented infrastructure. Keep the explanatory
tables above synchronized. Values for still-unimplemented labs are candidates,
not a claim they were tested together.

<!-- BEGIN COURSE PINS -->
```text
KUBERNETES=v1.37.0
KIND=v0.33.0
KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5
DOCKER=29.10.2
HELM=v4.3.3
KUSTOMIZE=v5.8.1
ARGOCD=v3.6.7
ROLLOUTS=v1.11.0
KRO=v0.9.4
CERT_MANAGER=v1.22.0
KSERVE=v0.21.0
VLLM=v0.35.0
GPU_OPERATOR=v26.7.3
KUEUE=v0.21.2
KEDA=v2.21.1
GATEWAY_API=v1.6.1
ENVOY_GATEWAY=v1.10.0
AGENT_ROUTER=v1.3.0
INFERENCE_EXTENSION=v1.6.2
EXTERNAL_SECRETS=v2.15.0
VAULT=v2.2.2
KYVERNO=v1.20.0
COSIGN=v3.1.7
SYFT=v1.58.0
PROMETHEUS_STACK=96.8.2
PROMETHEUS=v3.17.0
GRAFANA=v13.4.0
OTEL_COLLECTOR=v0.167.0
TEMPO=v3.1.2
OPENCOST=v1.121.3
OPENCOST_CHART=2.5.33
HOLMESGPT=0.50.0
MCP_SERVER=v0.2.0
VELERO=v1.19.0
CHAOS_MESH=v2.8.8
KUBECONFORM=v0.8.0
SHELLCHECK=v0.11.0
YAMLLINT=1.38.0
MARKDOWNLINT=0.48.0
LYCHEE=0.24.2
CHECKOUT=v7.0.1
UPLOAD_ARTIFACT=v7.0.2
TRAEFIK_CHART=43.3.1
PODINFO_CHART=6.14.1
NGINX=1.30.7-alpine
CURL_IMAGE=8.24.0
KRO_CHART=0.9.4
VLLM_CPU=v0.35.0-x86_64
KEDA_CHART=2.21.1
KYVERNO_CHART=3.10.0
ESO_CHART=2.14.0
VAULT_CHART=0.34.1
OTEL_CHART=0.184.3
TEMPO_CHART=1.24.4
VELERO_AWS_PLUGIN=v1.15.0
BUSYBOX=1.37.0
HOLMES_IMAGE=0.50.0
```
<!-- END COURSE PINS -->

Traefik chart candidate: [v43.3.1](https://github.com/traefik/traefik-helm-chart/releases/tag/v43.3.1).


## Phase 3 lab artifacts

- Podinfo chart 6.14.1: [release list](https://github.com/stefanprodan/podinfo/releases); latest visible stable release in indexed source, exact chart render pending.
- nginx:1.30.7-alpine: [official image tag](https://hub.docker.com/layers/library/nginx/1.30.7-alpine/images/sha256-975cb06b5b37fe70918f43dcfb062f7fedd17b52751c4330d16455bd2f25a824), stable patch replacing the deck's older 1.27 line.
- curlimages/curl:8.24.0: [published tags](https://hub.docker.com/r/curlimages/curl/tags?ordering=last_updated).
- kro chart 0.9.4: [versioned installation instructions](https://kro.run/0.9.4/docs/getting-started/Installation/). Keep the 0.9.4 RGD teaching baseline rather than changing to the 0.10 architecture during this course phase. Helm 3 is documented by kro; Helm 4 compatibility remains a runtime test item.
- ModelEndpoint custom group: [versioned schema documentation](https://kro.run/0.9.4/docs/concepts/rgd/schema/).
- The GitOps lab server uses the nginx pin; no external provider account. Argo CD shallow cloning must remain disabled because this is a read-only dumb HTTP repository.

## Reconstructed chart candidates

- [KEDA chart releases](https://github.com/kedacore/charts/releases): 2.21.1.
- [Vault chart releases](https://github.com/hashicorp/vault-helm/releases): 0.34.1 (chart default Vault app version differs from newest upstream).
- [ESO releases](https://github.com/external-secrets/external-secrets/releases): chart 2.14.0 candidate.
- [Kyverno releases](https://github.com/kyverno/kyverno/releases): chart 3.10.0 candidate for 1.20.
- [KServe installation](https://kserve.github.io/website/latest/admin/kubernetes_deployment/): kserve-crd and kserve-resources.
- [Agent Router installation](https://github.com/theagentrouter/agent-router/blob/main/site/docs/getting-started/installation.md): separate CRD and controller charts; naming retained.
- [OTel chart](https://github.com/open-telemetry/opentelemetry-helm-charts/pkgs/container/opentelemetry-helm-charts%2Fopentelemetry-collector): 0.184.3.
- [Tempo chart](https://github.com/grafana/helm-charts/pkgs/container/helm-charts%2Ftempo): 1.24.4.
- [Velero plugin compatibility](https://github.com/velero-io/velero-plugin-for-aws): 1.15.x for Velero 1.19.x, exact candidate 1.15.0.
- [Envoy Gateway compatibility](https://gateway.envoyproxy.io/news/releases/matrix/): verify against Agent Router values before lab.

Exact candidate pins do not imply that charts have been downloaded or tested.
