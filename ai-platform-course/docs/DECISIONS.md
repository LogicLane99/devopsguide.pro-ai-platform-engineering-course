# Decisions — Phase 1 (proposed)

Date: 2026-12-20. Status: awaiting approval. No deployment or cluster testing has occurred.

| ID | Decision | Reason |
|---|---|---|
| D01 | Video 1 remains a TODO; do not reconstruct it from other decks. Use Video 35 slide 3, explicitly attributed, for the eventual root architecture diagram. | Only Videos 2–37 arrived. |
| D02 | Module boundaries: 1 = 1–6; 2 = 7–10; 3 = 11–14; 4 = 15–20; 5 = 21–24; 6 = 25–27; 7 = 28–31; 8 = 32–34; 9 = 35–36; 10 = 37. Levels and durations are editorial estimates. | Matches the deck transitions and requested ten modules. |
| D03 | Cluster/context: ai-platform / kind-ai-platform; team-a and team-b for isolation; canonical endpoint and public model alias qwen-chat; upstream model ID Qwen/Qwen2.5-0.5B-Instruct. Earlier stand-in containers retain the same endpoint name, not the same implementation. | One name in Git, routing, metrics and troubleshooting. |
| D04 | Prefer the teaching API group platform.example.com/v1alpha1 if the pinned kro supports a custom schema group; otherwise use the generated kro.run/v1alpha1 throughout and explain the migration. Confirm against actual generated CRD before freezing. | Video 13 custom group conflicts with Video 35. |
| D05 | Namespaces: argocd, argo-rollouts, kyverno, external-secrets, vault (local optional), kro, kserve, cert-manager, keda, kueue-system, envoy-gateway-system, envoy-ai-gateway-system, platform-system (shared Gateway), monitoring, opencost, ai-tools (MCP/Holmes), velero, chaos-mesh. team-a owns endpoint objects; hello/lab4/helm-dev/kust-prod are isolated lesson namespaces. | Video 35 wave table names folders, not namespaces. Preserve namespaces in individual install slides, choose platform-system as shared gateway from Video 21 rather than gateway in Video 35. |
| D06 | Waves: gitops 0, policy 10, apis 20, serving 30, gateway 40, observability 50, agents 60, teams 70. Install CRDs before RGD that refers to them; split API wave into controller + early prerequisites, defer activation of full RGD until referenced CRDs/controllers exist via readiness gate or subwave. | V35 slides 5,9,10,15; serving example says 40, table says 30. Ordering alone is insufficient for child types. |
| D07 | Default laptop profile from V35 slide 6: Argo CD, kro, KServe with CPU vLLM, Envoy Gateway/Agent Router, Kyverno, Prometheus. KEDA, Kueue, OTel, OpenCost and External Secrets are opt-in; HolmesGPT and CI agent require capped keys; GPUs config only. Use composition variants or conditional resources with validated CRD dependencies, never let disabled CRDs render invalid required objects. Full profile demonstrates the five generated objects. | A single unconditional full graph cannot reconcile on a reduced profile. |
| D08 | Initial recommended sizing (not measured): core lessons 4 vCPU/8 GiB Docker RAM/30 GiB free disk; CPU serving/capstone 8 vCPU/16–24 GiB Docker RAM/60 GiB disk. Model size, image architecture and actual allocatable memory determine feasibility. Distinguish host from Docker allocation. | No numeric machine requirements in capstone laptop slide; quota and vLLM are memory-intensive. |
| D09 | Kubernetes candidate v1.37.0 because kind supplies an exact matching image and Gateway support matrix covers 1.37; upstream v1.38.0 is separately recorded, not chosen automatically. Validate security patch availability and all support matrices before final pins. | Latest independent release versions are not necessarily a compatible stack. |
| D10 | Use only explicit stable versions, chart versions and image tags/digests, distinguish app version from chart version. Use release links and compatibility evidence; unresolved release metadata remains pending, not a guessed pin. | Prevent non-reproducible installs. |
| D11 | Local labs use idempotent setup and cleanup and guard context before destructive commands; start-at uses isolated dependency profiles. For GitOps lessons use a student fork URL supplied by environment/configuration, or a local Git source for CI if feasible. No remote push without user confirmation. | GitOps needs an accessible repository, strict cluster context and reset safety. |
| D12 | Use the V35 check() pattern and explicit PASS/FAIL with useful logs. Verify scripts inspect real state; missing optional dependency is explicit SKIP only if the lesson profile excludes it. Never report PASS for an untested required check. | Exit nonzero on failures. |
| D13 | CI: lint rendered YAML with kubeconform strict and checked-in/derived schemas from pinned CRDs; Helm templates and non-manifest config validated with appropriate independent tools. Never blanket ignore missing schemas. Cheap smoke lessons PR; CPU serving, capstone, chaos schedule/manual; manual-only constraints documented. Pin actions to immutable SHA where resolved. | Honest validation and realistic resource limits. |
| D14 | Make the deck's example outputs illustrative until genuine runs can be captured; no tested date before test. Every README will expose a Tested with line that separates pinned versions from actual run status. | Prevent invented output. |
| D15 | Set lab agent budgets to a $1 max per lab session and CI model key provider cap $5/month as recommended default; 10 minute timeout, turn cap, opt-in, no key for untrusted PRs, separate read-only analysis from write comment job, sanitized output, no automatic apply. Provider caps must be verified by user; script budget alone cannot guarantee billing cap. | Decks 32–34 require explicit limits, not a particular amount. |
| D16 | Keep local mock secrets separate from real keys; .env.example only blank placeholder variables. Use public tiny model where possible; pull keys are optional. For Vault dev demo use runtime-generated disposable token, not fixed committed credentials. | Safe public repo. |
| D17 | KEDA owns scaling when enabled; avoid a competing HPA and use endpoint-specific metrics. Respect CPU requests, quotas, and ownership of generated KServe workloads; do not hard-code predictor deployment name until verified. | Decks show simplified ownership and global queue metrics. |
| D18 | Keep deck artifacts and extraction/inventory outside the Git repository; they are private review materials, not public course code. Phase 1 commit includes only decision and version drafts + missing stub. | Exact final layout, no accidentally published original decks. |
| D19 | Use local git identity 'Course build' with non-personal example.invalid email for the phase commit. User owns public repo and MIT license; no GitHub repository will be created or pushed until confirmed. | Preserve Conventional Commits and avoid assuming identity. |
| D20 | No actual container runtime, kind, kubectl, Helm or kubeconform found in this executor at inventory time; verify all labs on a suitable machine/CI and maintain evidence. | Cannot claim any cluster tests yet. |

## Approval gate

Proceed only after user says go. In Phase 2, finish exact chart/component pin verification, build skeleton and CI, and retain the original deck-derived scope. No final student-ready ZIP yet.

## Phase 2 addendum — 2026-12-20

- D21: The Phase 2 skeleton has explicit TODO status and failing verify scripts
  for lessons 2–37. The missing Video 1 verifier returns zero with an explicit
  no-cluster-checks message. A CI skip reports implementation pending rather than
  claiming a verified lab. The bootstrap root only points at an empty app list
  until Phase 6; no team request is applied early.
- D22: Added a parseable registry in versions.md. README templates reference
  the specific candidates used in the deck. The structural checker rejects
  a mismatched pin; date remains not run. The Helm/chart dependency pin queue
  is still blocking implementations until resolved.
- D23: Root bootstrap requires a validated HTTPS fork URL through COURSE_REPO_URL.
  A placeholder Application template is rendered without credentials. Kind port
  mapping binds to localhost, and CLI operations check and explicitly use the
  lab context.
- D24: CI uses exact release tags for checkout and upload-artifact, not moving
  major tags. Resolve full immutable SHAs before final release. The free-runner
  heavy matrix will be refined according to real CPU memory requirements and
  per-lesson manual-only labels, not pretend to fit every workload.
- D25: The user requested corrected PowerPoint pages as well as the corrected
  code. Preserve the original decks. Make edits against verified implementation
  rather than provisional skeleton pins, including notes and illustrative
  output labels; render and review modified slides. Deliver a separate deck
  folder in the final ZIP. No PPT changes in this checkpoint.
- D26: Initial CODEOWNERS contains commented team placeholders because actual
  GitHub organization/team identities are unknown. Activate ownership after
  repository creation. No GitHub push has been made.

## Phase 3 addendum — implementation of Videos 2–14

- D27: Custom API group finalized for the course as
  `platform.example.com/v1alpha1`. The official kro 0.9.4 documentation
  supports `spec.schema.group`. Retain the default `kro.run/v1alpha1` for
  WebApp. Video 13 uses qwen-chat as its endpoint name and the Qwen upstream
  artifact ID; nginx is the HTTP stand-in until Video 15.
- D28: Videos 8–10 use a locally committed tiny Git repository, published
  read-only via a lab-only nginx Service in argocd. No Git credentials/public
  fork are needed; local commits and revisions are real. This deliberately
  replaces GitHub pushes in the deck. The final capstone will use the fork
  and root app. The local dumb HTTP clone passed a loopback test; actual Argo
  CD sync has not been tested. Leave shallow cloning disabled for this lab.
- D29: Use a separate namespace kust-rollout in Video 10 so the previous
  hello Deployment and canary Service never share selectors. A Pod-template
  revision annotation triggers the new ReplicaSet without pulling an old
  vulnerable nginx tag. The canary health analysis targets its own service.
- D30: Each practical lesson 2–10 and 12–13 now has setup, run, verify and
  cleanup scripts. setup arranges the start state; run performs the demo.
  CI executes both then verifies. After another lesson, a fresh kind cluster
  is safest. The Git practice repositories persist outside Git in .cache;
  to reset them, remove only those named local directories when no lab is
  using them. Conceptual lessons 11 and 14 are notes/examples and no cluster
  checks.
- D31: Keep the 0.9.4 kro teaching baseline (chart 0.9.4); official versioned
  docs demonstrate Helm 3, so Helm 4 compatibility needs actual testing. Use
  current observed stable nginx 1.30.7-alpine and curl 8.24.0 image tags.
  Podinfo chart 6.14.1 is a candidate from indexed release evidence; verify
  exact OCI artifact before final lock. No release or compatibility claim
  substitutes for a Helm render/live test.
- D32: Strict kubeconform configuration sources Argo CD, Rollouts and kro
  CRDs from their pinned releases. A local SimpleSchema subset validator
  supplies the generated instance input schemas; kubeconform is not a CEL
  evaluator. Server dry-run verifies generated CRDs in the actual lab.
  Intentionally invalid Greeting and partial Kustomize patch fragments are
  not treated as deployable manifests. The invalid fixture has its own
  negative validation check.
- D33: No live kind or Helm test in this phase (executables unavailable).
  The Phase 3 local checks used Python YAML parsing, shell syntax, actual
  jsonschema validation of draft inputs and a localhost Git HTTP clone;
  they do not establish cluster readiness.

## Reconstructed implementation, Phases 4–7

- D33: The Video 1 filename contains spaces; recovered all 37 source decks.
- D34: Use cluster ai-platform, team-a, gateway namespace gateway, endpoint
  qwen-chat, custom API group platform.example.com. Model artifact ID differs
  from public alias. AMD64 CPU image and public Qwen model.
- D35: Remove the deliberately small Video 6 quotas before isolated model labs.
  The capstone adds a larger namespace quota. CPU resources are estimates.
- D36: KEDA standalone uses a cron trigger with nginx; optional Prometheus
  query is a teaching configuration, not validated autoscaling of KServe.
- D37: KServe custom predictor avoids GPU defaults. Gateway API 1.6.1 and
  Envoy Gateway 1.10.0 selected for the Agent Router compatibility line.
- D38: Vault dev mode only; use runtime-generated token and dummy data.
  Modern Kyverno ValidatingPolicy. Signing remains explicit manual exercise.
- D39: Agent RBAC tested only by intended verifier, paid investigation opt-in
  with hard provider cap. No AI output executed by CI.
- D40: Controller prerequisites installed by lesson setup; Argo CD deploys
  foundation, policy, gateway, observability, graph and team manifests from
  a read-only committed local Git snapshot. Core graph creates six resources.
  KEDA, ESO, trace exporter, cost and backup remain separate opt-in exercises.
- D41: External backup bucket supplied by student; no cloud resource provisioned.
  Chaos restricted to chaos-drill. Restore resource existence is not proof of
  restored volume bytes. Production is a checklist, not a claim.
- D42: Workspace rollback lost prior Phase 4–7 files. Rebuilt from original
  decks. Full chart rendering, schema validation and live kind tests could
  not run in this environment. Original slides are preserved, not overwritten;
  use the discrepancy ledger as the companion errata.
