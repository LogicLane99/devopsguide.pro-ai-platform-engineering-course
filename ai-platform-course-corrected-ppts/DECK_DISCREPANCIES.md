# Deck discrepancies — reconstructed course errata

The first table records the original review and proposed resolutions. The implementation status is recorded below; live validation is pending. Expand this ledger as code is implemented and checked against the exact release. Slide numbers refer to the supplied deck's actual slide position.

| Video | Slide | Deck evidence | Proposed resolution | Reason |
|---|---:|---|---|---|
| 1 | — | Filename uses spaces, initially missed by parser | Recovered original deck and conceptual guide | All 37 decks available |
| 2 | 6, 8 | Node tag and chart version are unspecified | Pin compatible kind node and exact podinfo chart | Reproducible lab |
| 5 | 6 | cd lessons/05-helm-kustomize | lessons/05-helm-vs-kustomize | Requested canonical folder |
| 5 | 5 | Deployment template omits selectors/labels | Implement matching selectors, labels, probes | Full manifest required |
| 6, 13, 15, 35 | 6; 13,16; 9–13; 11,16 | Early 1Gi quota / 500m limit cannot fit 4–6Gi CPU model; later quota increases | Use distinct lesson profiles; explicitly raise quota/LimitRange at serving transition | Intentional failure lesson vs runnable CPU endpoint |
| 11, 13, 35 | 5; 4,11; 14 | platform.example.com vs kro.run API group; chat-small vs qwen-chat | Select one actual generated API group, endpoint qwen-chat | Request must match live CRD |
| 12 | 6–8,12 | Partial RGD, simplified field syntax, no full Ingress definition in excerpt | Validate against pinned kro schema, add complete graph | CEL expressions and API group are version-dependent |
| 13, 15, 16, 35 | 11; 6,11; 8,11; 14,16 | qwen2.5-0.5b alias, qwen-llm, chat-small, full upstream model ID | qwen-chat public alias; Qwen/Qwen2.5-0.5B-Instruct upstream model | Separate API alias from artifact ID |
| 16 | 6,8,11 | KServe install + runtime shapes omit full CPU runtime settings | Pin cert-manager, KServe charts/CRDs/runtime; validate Standard mode, custom CPU runtime and readiness | Runtime/image must run without GPU |
| 17 | 6,8,11 | Installs GPU operator and requests GPU | configuration/notes only; never scheduled on CPU kind | User scope and V35 laptop slide |
| 18 | 7,9 | LocalQueue and ResourceFlavor API headers omitted; generateName example repeated | Complete resources; idempotent named jobs or deliberate create for queue demo | Real apply behavior |
| 19, 35 | 13; 17 | Keda and KServe scaling ownership; global sum query | Confirm one autoscaler owner, scope query by endpoint and namespace | Avoid conflicting HPA/global scaling |
| 20 | 14 | Catalog keys and PVC URI example | canonical model alias + exact supported storageUri / mount convention; remove placeholder mapping | Namespace-bound storage |
| 21, 22, 35 | 8,10; 7; 18 | Gateway shared namespace platform-system vs gateway | platform-system; allow routes from labeled team namespaces | One shared Gateway and explicit cross-namespace references |
| 21 | 7 | GatewayClass shown together with No resources found when no controller | Resource exists if applied; Accepted condition is controller-dependent | Clarify actual API behavior |
| 23, 35 | 9,10; 18 | v1beta1 route vs v1alpha1, backend omitted in capstone five-child outline | Use served API from pinned Agent Router; define Backend and AIServiceBackend in correct namespaces or shared catalog with references | Routing needs valid backend object chain |
| 24 | 6–8 | Inference pool and objective shapes; upstream EPP chart/location changed | Verify current InferencePool API and llm-d EPP; label unsupported teaching-only objective if removed | Upstream migration; no obsolete manifests |
| 25, 35 | 9–11; 19 | SecretStore vs ClusterSecretStore; remote key placeholder | Namespaced store by default for isolation, functional optional integration for capstone | Avoid broad access, handle optional CRD |
| 26, 35, 37 | 7,18; 12,19; 5 | V26 warns ClusterPolicy creation blocked in Kyverno 1.20; capstone/production use legacy ClusterPolicy | Use supported policy kinds and actions; audit then deny; validate signature/SBOM policy kind | Same intent, modern API |
| 28, 35 | 8,14; 17,20 | Prometheus URL, service selector and port are illustrative | Derive exact names/labels/port from Helm render + actual service | Metrics/autoscaler need real target |
| 29 | 10,12 | ai-eg release name differs from V23 aieg; trace config shapes | Canonical Helm release and pinned config; never collect prompt bodies by default | Reproducible observability/privacy |
| 34 | 8,9,15 | models namespace in Role and events vs team-a throughout course | Bind namespace-scoped read-only Role in team-a; validate actual server flags | Least privilege and naming consistency |
| 35 | 9,10 | Serving sync-wave 40 vs wave table 30 | Wave table is canonical | Unambiguous progression |
| 35 | 5,10,15 | API wave before serving/gateway/observability but full RGD references their CRDs | Separate kro install from full graph readiness, ensure referenced CRDs before graph activation | Graph reconciliation requires discovery |
| 35 | 6,13–20 | Optional components vs five unconditional generated resources | Core and opt-in composition profiles; full graph only with dependencies | Laptop profile cannot rely on absent CRDs |
| 35 | 28 | size: tiny accepted and causes OOM, enum in V13 forbids tiny | Trigger OOM using isolated authorized lab profile/temporary resource limit, not invalid request field | Distinguish validation rejection from runtime failure |
| 35 | 29 | Shell pipeline inside table and grep group placeholder | Use exact CRD names and quote values; keep symptom/layer map | Copy-pasteable troubleshooting |
| 35 | 31 | verify.sh shape invokes checks that are not provided | Implement each check with real assertion and logs | No fake PASS |
| 36 | 8,11 | Backup schedule and PodChaos shape; backend and runtime configuration omitted | Pinned Velero + compatible object-store plugin, node-agent configuration, local S3-compatible storage and scoped Chaos Mesh experiment | A backup must restore, pod kill must recover |
| 37 | 10 | Deletes cluster then runs installer without explicit recreate | Recreate kind before install; apply root app before verify | Full clean rebuild |
| All provided | Various | Many placeholders, abbreviated commands, and illustrative terminal results | Track exact slides as rewritten; complete commands and validate; label unrun output | Never misrepresent test evidence |

## Phase 3 implementation resolutions

| Video | Slide | Deck shape | Repository implementation | Why |
| --- | ---: | --- | --- | --- |
| 2 | 6,8,9 | Node pin placeholder, chart unpinned | Shared node digest, podinfo OCI candidate pin, lesson-local config mirrors bootstrap | Reproducibility |
| 3,5,6,10,12 | 5; 4–8; 7; 4; 7 | nginx:1.27-alpine | nginx:1.30.7-alpine (observed stable patch) | Avoid outdated runtime |
| 3 | 8,9 | Controller command has no version; hostname DNS assumed | Pinned Traefik chart, localhost-bound kind mapping, explicit Host header | Portable host request |
| 4 | 8–9 | Pseudocode for shell operator with ellipses | Lab4-only JSON parser, owner UID and idempotent apply, continuous or one-shot mode | Handles spaces/newlines and ownership correctly |
| 5 | 6,8 | Wrong folder and partial Deployment/patch | Complete chart and canonical path, separate base/overlays | Real rendered objects |
| 6 | 4,7 | Broad mixed apiGroups, quota saturation | Resource-specific verbs/groups, 12 replicas with LimitRange resource defaults | Accurate permissions/defaulting |
| 7 | 6–10 | Repo layout and GitHub push | Isolated Git tree copied from lesson under .cache; real local commits/diff/revert | No remote account dependency |
| 8,9 | 5,8; 5–7 | GitHub URL and remote pushes | Read-only lab-only static Git HTTP repository, local commit + publish; complete list and Git generators | No credentials or external repository required |
| 10 | 5–8 | Replace old dev Deployment, new image tag, health check hits shared Service | Separate kust-rollout namespace, Pod revision annotation, distinct stable/canary Service, inline Job analysis of canary | Avoid mixed selector and test the new replica |
| 11,13,14 | 5; 3,4,11; 7 | chat-small / qwen2.5-0.5b, custom group vs later kro.run | qwen-chat / full artifact ID, platform.example.com group; draft not applyable until 13 | Uniform contract |
| 12 | 5,7,10 | Unspecified chart, partial graph | Chart 0.9.4, full resources + team role, namespace kro per course | Official versioned docs, valid intent |
| 13 | 7,8 | Stand-in image omitted, 8000 target | Pinned nginx with HTTP port 80, resource-size CEL, model config; port-forward 8000:80 | Working simple model-independent stand-in |
| 14 | 4,5 | HCL and Crossplane partial resources | .example notes only, optional real kro drift experiment in lesson 13 | Comparative lesson, no external provisioners or costs |

All changes remain pending real kind validation. Correct the source slides and
speaker notes against validated code in the presentation pass.

## Reconstructed Phase 4–7 resolutions

| Video | Slide | Deck example | Repository choice and reason |
| --- | --- | --- | --- |
| 15 | 10–14 | Placeholder CPU tag, chat-small | Pinned amd64 vLLM tag, qwen-chat alias, standalone serving. No model revision pin yet. |
| 16 | 8, 11–12 | Hugging Face runtime, RGD replacement | Custom CPU container in Standard InferenceService; avoids implicit GPU runtime. |
| 17 | 8, 11, 14 | GPU workload | Reference config only; no GPU workload on kind. |
| 18 | 7, 9 | Omitted apiVersions, generateName | Explicit v1beta2, fixed job name, CPU flavor. |
| 19 | 7–9, 16 | Prometheus trigger, global metrics | Isolated cron demo; optional scoped Prometheus trigger. Do not compete with KServe HPA. |
| 20 | 6–14 | PVC URI and cache shapes | PVC download Job and direct vLLM volume mount; local cache API not applied. |
| 21–22 | 7–10 | platform-system and no GatewayClass | gateway namespace; applied class exists without controller, not Programmed. |
| 23 | 7–10 | Envoy AI Gateway name, placeholder URL | Agent Router release, chart and API group retained; model alias qwen-chat. |
| 24 | 6–14 | EPP, token global rates, retries | Local request rate limit; EPP/Redis integration not reconstructed. |
| 25 | 8–13 | Vault dev root token | Generated at runtime; namespaced SecretStore; dummy public-model token. |
| 26 | 7–18 | Modern policy and legacy notes | ValidatingPolicy with Audit then Deny; no legacy ClusterPolicy. |
| 27 | 12 | ImageValidatingPolicy shape | Local SBOM CLI; signature verification manual with signer identity and digest. No image admission policy claimed. |
| 28 | 8, 12, 14 | Selector, dashboard and alert shapes | Named Service port, explicit label, small dashboard and alert. |
| 29 | 8–12 | Helm values and gateway tracing | Collector and Tempo backend; gateway trace export not wired. |
| 30 | 9, 14 | Incomplete SLO rules and graph | Recording rules, no measured SLO or graph-generated SLO. |
| 31 | 8 | Chart-specific values | Pinned OpenCost chart and Prometheus URL; no invoice claim. |
| 32–34 | 9–17; 10; 8–15 | Broad agent/kubeconfig and flags | Read-only namespace RBAC, provider keys opt-in, deterministic CI review; no autonomous tool execution or MCP network deployment. |
| 35 | 9–31 | Full graph, waves, all resources | Core graph and GitOps app-of-apps; controller bootstrap explicit, optional KEDA and ESO not graph-managed. Full runtime pending. |
| 36 | 8–13 | Delete namespace and restore, pod kill model | Isolated restore namespace and lightweight chaos target; proof of PVC contents is TODO. |
| 37 | 5–10 | Legacy policy and production TLS | Modern Deny reference and TLS example; do not apply without actual cert and auth. |

Original PowerPoints are supplied unchanged in the ZIP. Use this ledger alongside
the decks; their illustrative output is not an execution record.
