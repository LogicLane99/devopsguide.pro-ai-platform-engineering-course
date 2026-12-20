# Glossary

| Term | Meaning |
| --- | --- |
| kind | Local Kubernetes cluster running nodes inside containers |
| kubectl | Kubernetes command-line client |
| Helm | Packages Kubernetes resources as charts |
| Kustomize | Patches a base set of YAML for a particular environment |
| Pod | Smallest Kubernetes scheduling unit |
| Deployment | Maintains replicas and rolls out changes |
| Service | Stable address for a group of Pods |
| Ingress | An HTTP routing resource requiring a controller |
| Namespace | Scope for Kubernetes resources and team isolation |
| RBAC | Role-based access control |
| ResourceQuota | Limits total resource usage in a namespace |
| LimitRange | Bounds or defaults Pod/container requests and limits |
| CRD | CustomResourceDefinition; adds a resource kind to Kubernetes |
| Operator | Controller that continuously reconciles declared intent |
| GitOps | Git is the versioned source of desired state |
| Argo CD | Reconciles Git into a cluster |
| ApplicationSet | Generates Argo CD Applications from a template |
| Argo Rollouts | Progressive delivery with canary or blue/green strategies |
| Golden path | Supported workflow that makes the safe choice easy |
| kro | Kube Resource Orchestrator; composes Kubernetes resources |
| RGD | ResourceGraphDefinition; schema and graph of resources |
| CEL | Common Expression Language, used for expressions and policies |
| ModelEndpoint | Course's developer-facing model endpoint API |
| vLLM | Inference server providing an OpenAI-compatible interface |
| KServe | Kubernetes model serving controller |
| InferenceService | KServe resource describing model serving |
| Kueue | Admission and queueing for workloads |
| KEDA | Event-driven scaling for Kubernetes workloads |
| HPA | HorizontalPodAutoscaler |
| PVC | PersistentVolumeClaim |
| Gateway API | Kubernetes routing API family |
| Envoy Gateway | Gateway API controller using Envoy proxies |
| Agent Router | Formerly Envoy AI Gateway, model/tool routing and policies |
| InferencePool | API for a set of model-serving endpoints |
| External Secrets | Synchronizes remote secrets into Kubernetes Secrets |
| Kyverno | Kubernetes admission policy engine |
| Sigstore / Cosign | Tools for signing and verifying artifacts |
| SBOM | Software bill of materials |
| Prometheus | Scrapes and queries time-series metrics |
| Grafana | Visualizes observability data |
| OpenTelemetry | Standardized telemetry collection and propagation |
| Trace | Connected spans representing a request's path |
| TTFT | Time to first token |
| SLI / SLO | Service-level indicator and objective |
| Error budget | Allowed unreliability over an SLO window |
| OpenCost | Kubernetes resource cost allocation |
| HolmesGPT | Agent for evidence-backed incident investigation |
| MCP | Model Context Protocol for exposing tools to agents |
| Velero | Kubernetes backup and restore |
| Chaos Mesh | Controlled fault injection |
| Day 2 | Operating, upgrading, recovering a platform after installation |
