# Build an Internal AI Platform on Kubernetes

[![Lint](https://github.com/your-github-username/ai-platform-course/actions/workflows/lint.yml/badge.svg)](https://github.com/your-github-username/ai-platform-course/actions/workflows/lint.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Learn how to build a Kubernetes platform that turns one ModelEndpoint YAML file into
a deployed, routed, scaled and observable model endpoint. Start with a local kind
cluster. Add GitOps, a platform API, model serving, routing, policy, observability
and read-only agent tools, then prove the platform can be rebuilt.

> Consolidated reconstruction: all 37 lessons have guides and verification scripts.
> Real kind and full schema tests are pending. See [final report](docs/FINAL_REPORT.md) for coverage and limitations.

## Architecture

```mermaid
flowchart LR
  subgraph Deploy["Deploy path"]
    Dev[Developer: ModelEndpoint YAML] --> Git[Git]
    Git --> Argo[Argo CD]
    Argo --> Kro[kro]
    Kro --> ISVC[InferenceService]
    Kro -. optional scaling .-> Scale[ScaledObject]
    Kro --> Route[AIGatewayRoute]
    Kro --> Mon[ServiceMonitor]
    Kro -. optional secrets .-> Sec[ExternalSecret]
  end
  subgraph Request["Request path"]
    Client[Client] --> Gateway[Envoy AI Gateway / Agent Router]
    Gateway --> Server[KServe + CPU vLLM]
  end
  ISVC --> Server
  Route --> Gateway
  Scale --> Server
  Sec -. optional lab only .-> Server
  Server --> Mon
  Mon --> Metrics[Prometheus / Grafana]
  Policy[Kyverno; optional Sigstore] -. admission .-> ISVC
  Metrics --> Agent[Read-only investigation]
```

Optional components require their corresponding profile. The default laptop
profile will not create custom resources for controllers that are not installed.

## Quick start

After the full course is published, substitute your GitHub account and use your
own public fork containing the course manifests. Set `COURSE_REPO_URL` to that
fork URL before running these five commands. Replace the CI badge account after publishing.

```bash
git clone "${COURSE_REPO_URL:?Set COURSE_REPO_URL to your fork URL}" ai-platform-course && cd ai-platform-course
make cluster
bash scripts/start-at.sh 35
bash lessons/35-assemble-platform/run.sh
make verify LESSON=35
```

The fourth command publishes a local, read-only Git snapshot and applies the root App. For the ZIP, unpack and enter the repository root, then start at the second command. No GitHub account is required. See [setup](docs/SETUP.md).

## Machine requirements

These are initial sizing estimates, not tested benchmarks.

| Profile | Docker CPU | Docker memory | Free disk |
| --- | ---: | ---: | ---: |
| Foundation and GitOps | 4 cores | 8 GiB | 30 GiB |
| CPU model and capstone | 8 cores | 16–24 GiB | 60 GiB |

Video 35 slide 6 separates the laptop profile:

- Always on: Argo CD, kro, KServe, Envoy Gateway/AI Gateway, Kyverno, Prometheus.
- Enable one at a time: KEDA, Kueue, OpenTelemetry, OpenCost, External Secrets.
- Optional capped model key: HolmesGPT and the CI agent.
- Configuration only on kind: GPU Operator, GPU nodes, time-slicing.

## Course map

| Module | Video | Title | Level | Lesson | YouTube |
| --- | ---: | --- | --- | --- | --- |
| 1: Foundation | 1 | Roadmap and architecture | Basic | [Open](lessons/01-roadmap-and-architecture/README.md) | [Watch](https://youtu.be/OnPLOgD76WU) |
| 1: Foundation | 2 | Lab Setup with kind, kubectl, Helm and the Repo | Basic | [Open](lessons/02-lab-setup/README.md) | [Watch](https://youtu.be/0TYfb42WECY) |
| 1: Foundation | 3 | Core Kubernetes Objects, Walked Through | Basic | [Open](lessons/03-core-objects/README.md) | [Watch](https://youtu.be/rGgGMm-uo4s) |
| 1: Foundation | 4 | CRDs and Operators, Explained | Basic | [Open](lessons/04-crds-and-operators/README.md) | [Watch](https://youtu.be/41nY27C0Djs) |
| 1: Foundation | 5 | Helm vs Kustomize, with Code | Basic | [Open](lessons/05-helm-vs-kustomize/README.md) | [Watch](https://youtu.be/f0jMQHY0K6s) |
| 1: Foundation | 6 | Namespaces, RBAC and Quotas for Teams | Basic | [Open](lessons/06-namespaces-rbac-quotas/README.md) | [Watch](https://youtu.be/9KK91ZZQhME) |
| 2: GitOps and delivery | 7 | GitOps Principles and Repo Structure | Basic | [Open](lessons/07-gitops-principles/README.md) | [Watch](https://youtu.be/ctfolEpEdgQ) |
| 2: GitOps and delivery | 8 | Argo CD, Install and First App | Intermediate | [Open](lessons/08-argocd-install/README.md) | [Watch](https://youtu.be/1L1EjqaLPJs) |
| 2: GitOps and delivery | 9 | ApplicationSets for Multi-Environment Delivery | Intermediate | [Open](lessons/09-applicationsets/README.md) | [Watch](https://youtu.be/3Qsc69bIZ9A) |
| 2: GitOps and delivery | 10 | Progressive Delivery with Argo Rollouts | Intermediate | [Open](lessons/10-progressive-delivery-rollouts/README.md) | [Watch](https://youtu.be/IJmu47eNV_U) |
| 3: Platform API | 11 | Platform as a Product and Golden Paths | Basic | [Open](lessons/11-platform-golden-paths/README.md) | [Watch](https://youtu.be/RPNiSLw1wKQ) |
| 3: Platform API | 12 | kro, Your First ResourceGraphDefinition | Intermediate | [Open](lessons/12-kro-first-rgd/README.md) | [Watch](https://youtu.be/XJ1Dqjxctls) |
| 3: Platform API | 13 | kro, Build a ModelEndpoint API | Intermediate | [Open](lessons/13-kro-model-endpoint/README.md) | [Watch](https://youtu.be/uy9al5Udsf4) |
| 3: Platform API | 14 | kro vs Crossplane vs Terraform | Intermediate | [Open](lessons/14-kro-vs-crossplane-vs-terraform/README.md) | [Watch](https://youtu.be/lX0cVDahMKY) |
| 4: Serving and scheduling | 15 | LLM Serving Basics with vLLM on CPU | Intermediate | [Open](lessons/15-vllm-cpu-basics/README.md) | [Watch](https://youtu.be/UWfNzsknU3c) |
| 4: Serving and scheduling | 16 | KServe and InferenceService | Intermediate | [Open](lessons/16-kserve-inferenceservice/README.md) | [Watch](https://youtu.be/cNLDTd_ZUb0) |
| 4: Serving and scheduling | 17 | GPU Basics for Kubernetes | Intermediate | [Open](lessons/17-gpu-basics/README.md) | [Watch](https://youtu.be/PwpZr0wD1_A) |
| 4: Serving and scheduling | 18 | Queueing and Scheduling with Kueue | Intermediate | [Open](lessons/18-kueue/README.md) | [Watch](https://youtu.be/QewLTva5dEA) |
| 4: Serving and scheduling | 19 | Autoscaling Inference with KEDA | Intermediate | [Open](lessons/19-keda-autoscaling/README.md) | [Watch](https://youtu.be/Dv2YQJk47j8) |
| 4: Serving and scheduling | 20 | Model Storage and Delivery | Intermediate | [Open](lessons/20-model-storage/README.md) | [Watch](https://youtu.be/TmbI4jGW818) |
| 5: Traffic | 21 | Gateway API Basics | Intermediate | [Open](lessons/21-gateway-api-basics/README.md) | [Watch](https://youtu.be/fKYrIYqclZ4) |
| 5: Traffic | 22 | Envoy Gateway Setup | Intermediate | [Open](lessons/22-envoy-gateway/README.md) | [Watch](https://youtu.be/BPGttLAkBPA) |
| 5: Traffic | 23 | Envoy AI Gateway, Route by Model Name | Advanced | [Open](lessons/23-ai-gateway/README.md) | [Watch](https://youtu.be/_fX442q7BMA) |
| 5: Traffic | 24 | Rate Limits and Failover | Advanced | [Open](lessons/24-inference-extension-rate-limits/README.md) | [Watch](https://youtu.be/FEaYI-Bun7Y) |
| 6: Security | 25 | Secrets With External Secrets or Vault | Advanced | [Open](lessons/25-secrets/README.md) | [Watch](https://youtu.be/sNBoX92pN3c) |
| 6: Security | 26 | Kyverno Guardrails | Advanced | [Open](lessons/26-kyverno-guardrails/README.md) | [Watch](https://youtu.be/SjdFiwnLSFE) |
| 6: Security | 27 | Image Signing and SBOMs With Sigstore | Advanced | [Open](lessons/27-sigstore-sbom/README.md) | [Watch](https://youtu.be/6oMcfnE1i_Y) |
| 7: Observability and cost | 28 | Prometheus and Grafana for the Platform | Advanced | [Open](lessons/28-prometheus-grafana/README.md) | [Watch](https://youtu.be/iDRLOqh9e_Y) |
| 7: Observability and cost | 29 | OpenTelemetry and Tracing LLM Calls | Advanced | [Open](lessons/29-opentelemetry-tracing/README.md) | [Watch](https://youtu.be/O7ZEX2Cx9Qw) |
| 7: Observability and cost | 30 | Inference Metrics and SLOs | Advanced | [Open](lessons/30-inference-metrics-slos/README.md) | [Watch](https://youtu.be/MZE_rYiHbRY) |
| 7: Observability and cost | 31 | Cost Visibility With OpenCost | Advanced | [Open](lessons/31-opencost/README.md) | [Watch](https://youtu.be/mKWDSNnd28o) |
| 8: Agents | 32 | Incident Investigation With HolmesGPT | Advanced | [Open](lessons/32-holmesgpt/README.md) | [Watch](https://youtu.be/T3XuuPaVENQ) |
| 8: Agents | 33 | Agentic CI With Guardrails | Advanced | [Open](lessons/33-agentic-ci/README.md) | [Watch](https://youtu.be/9hDolHm02i4) |
| 8: Agents | 34 | MCP Servers for Infrastructure, Safely | Advanced | [Open](lessons/34-mcp-servers/README.md) | [Watch](https://youtu.be/VtJkjEnEn-k) |
| 9: Capstone and Day 2 | 35 | Assemble the Platform End to End | Advanced | [Open](lessons/35-assemble-platform/README.md) | [Part 1](https://youtu.be/YdzlHFQggIY) / [Part 2](https://youtu.be/Tj35rljBYh0) |
| 9: Capstone and Day 2 | 36 | Day-2 Operations: Upgrades, Backups, Chaos Testing | Advanced | [Open](lessons/36-day2-operations/README.md) | [Watch](https://youtu.be/KbTGO7VNelA) |
| 10: Production | 37 | Production Checklist and Wrap-up | Advanced | [Open](lessons/37-production/README.md) | [Watch](https://youtu.be/Uj33Y0opaHg) |

## How each lesson works

Each lesson starts with a problem and a concept. Walk through the code, run the demo,
verify the result, recap, then break one thing and fix it. Experiments show what
changes and why.

## Follow along

Start with Video 2 if you already know the course roadmap. Open the [course
map](docs/COURSE_MAP.md), watch the video, and follow the matching lesson.
When a lab is implemented, run `bash scripts/start-at.sh 13` (substitute the
video number) to arrange its starting state, run that lesson's `run.sh` from the root, then `make verify LESSON=13` to
check it. Verify scripts fail if a required check fails; unfinished lessons
also fail explicitly.

## Reset and report issues

`make clean` deletes only the named kind lab cluster and its local state.
Back up anything you need first. Run `make cluster` to create it again.
For errors, see [troubleshooting](docs/TROUBLESHOOTING.md) and open an issue
using the supplied template. Include lesson number, tool versions, and
redacted logs (never tokens or API keys).

[Contribute](CONTRIBUTING.md) · [Code of conduct](CODE_OF_CONDUCT.md) ·
[Version lock](versions.md) · [Glossary](docs/GLOSSARY.md)

created by devops-guide.pro
