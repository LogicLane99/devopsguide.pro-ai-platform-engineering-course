# Video 35 — Assemble the Platform End to End

Module: 9: Capstone and Day 2 | Level: Advanced | Estimated length: 45 minutes

Watch: [Video 35 Part 1](https://youtu.be/YdzlHFQggIY) · [Video 35 Part 2](https://youtu.be/Tj35rljBYh0) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: manual-only — hardware, external dependency or long-running lab.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; ARGOCD=v3.6.7; KRO=v0.9.4; KRO_CHART=0.9.4; CERT_MANAGER=v1.22.0; KSERVE=v0.21.0; VLLM=v0.35.0; VLLM_CPU=v0.35.0-x86_64; GATEWAY_API=v1.6.1; ENVOY_GATEWAY=v1.10.0; AGENT_ROUTER=v1.3.0; KYVERNO=v1.20.0; KYVERNO_CHART=3.10.0; PROMETHEUS_STACK=96.8.2; PROMETHEUS=v3.17.0; GRAFANA=v13.4.0; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Deliver one ModelEndpoint and observe its generated serving, AI routing and monitoring resources.

Builds on: [Video 34](../34-mcp-servers/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Fresh amd64 kind; 8 CPUs and 24 GiB Docker memory recommended. No paid services. Controller installations are setup, then Argo manages graph and endpoint.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [qwen-chat.yaml](qwen-chat.yaml) | Configuration or supporting example |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 35
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/35-assemble-platform/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

The core graph creates a custom KServe predictor, dedicated backend Service, Envoy Backend, AIServiceBackend, AIGatewayRoute and ServiceMonitor. Scale and secrets remain optional lab configuration: do not apply the KEDA trigger to a KServe-managed HPA without establishing single ownership. Video 35's global full-stack claims are illustrative until a live run. Controller charts are installed before GitOps delivery. Use a fresh cluster for this capstone. The local HTTP snapshot is lab-only; use a trusted Git remote in production.

```bash
make verify LESSON=35
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 35, slide 30 (deck-derived; any terminal output is illustrative).
- The teams app syncs too early
- # teams: SyncFailed # no matches for kind "ModelEndpoint" #  in version "kro.run/v1alpha1" # the apis app is still Progressing # a second sync works
- The teams wave ran before the CRD existed. Put teams last (wave 70), make the apis wave wait for the CRD, and add SkipDryRunOnMissingResource on the teams app.
- The gateway cannot find the model
- # curl: model "qwen" -> error, no route # the endpoint is ACTIVE and Ready # route header value: qwen-chat # request model name: qwen # the names do not match
- The model name in the request must equal the route's value. Fix the client or the endpoint name. Check kubectl get aigatewayroute -o yaml.
- Careful: never fix an ordering bug by syncing by hand and moving on. Fix the waves, or it returns on the next rebuild.
- 30

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

No dedicated slide for this section. Review the diagram and speaker notes.

## Cleanup

```bash
bash lessons/35-assemble-platform/cleanup.sh
```

This removes the demo resources, not all installed controllers. To reset to a truly fresh lab, run `make clean` then the starting-state command; this deletes only the course cluster.

## Troubleshooting

| Symptom | First action |
| --- | --- |
| Wrong context | Run `kubectl config current-context`; use kind-ai-platform |
| API kind not recognized | Check controller installation and CRD establishment |
| Pending or not ready | Inspect pod events, requests, logs and controller status |
| Version mismatch | Consult versions.md and verify the pinned chart with Helm |

## Next video

[Video 36](../36-day2-operations/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
