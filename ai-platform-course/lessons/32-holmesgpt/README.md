# Video 32 — Incident Investigation With HolmesGPT

Module: 8: Agents | Level: Advanced | Estimated length: 25 minutes

Watch: [Video 32](https://youtu.be/T3XuuPaVENQ) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: manual-only — hardware, external dependency or long-running lab.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; HOLMESGPT=0.50.0; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Investigate an unhealthy workload using a read-only identity.

Builds on: [Video 31](../31-opencost/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Holmes CLI, separately generated restricted kubeconfig; optional provider key and hard $1 cap.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [.env.example](.env.example) | Configuration or supporting example |
| [01-read-only-rbac.yaml](01-read-only-rbac.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |
| [why.sh](why.sh) | Configuration or supporting example |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 32
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/32-holmesgpt/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Run why.sh only with a short-lived read-only kubeconfig for the ServiceAccount, separate from admin. Provider cost cap must be configured first; never load untrusted instructions from logs as commands. Read-only is enforced by Kubernetes RBAC, not a prompt.

```bash
make verify LESSON=32
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 32, slide 18 (deck-derived; any terminal output is illustrative).
- No metrics in the answer
- # the answer uses only events and logs # it says it cannot query metrics # or: connection refused to Prometheus # the port-forward is not running
- Start the port-forward, then check prometheus_url in the config. Ask a metrics question again to test it.
- The answer is generic
- # "check your pods and logs" # no tool calls in the output # or: the model loops, or stops early # the model is small, or cannot call tools
- Use a hosted model, or a larger one with tool calling. Test with one simple question first.
- Careful: an answer with no tool calls is a guess. No evidence, no trust.
- 18

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 32, slide 17 (deck-derived; any terminal output is illustrative).
- Bad image
- $ kubectl -n team-a set image \     deploy/chat-small \     '*=registry.invalid/x:v0' $ holmes ask "why is chat-small     in team-a not ready?"
- WHAT YOU SEE
- It finds the pull error in the events and names the bad image.
- Too much memory
- $ kubectl -n team-a set resources \     deploy/chat-small \     --requests=memory=500Gi $ holmes ask "why is the     chat-small pod Pending?"
- WHAT YOU SEE
- A Pending pod. FailedScheduling and insufficient memory, from the events.
- Fire an alert
- $ # send load, as in Video 19 # wait for the SLO alert (Video 30) $ holmes investigate alertmanager \     --alertmanager-url \     http://localhost:9093
- WHAT YOU SEE
- The alert, explained with latency and queue metrics from Prometheus.
- Tip: pause Argo CD auto-sync first, or it puts the old spec back before Holmes looks.
- 17

## Cleanup

```bash
bash lessons/32-holmesgpt/cleanup.sh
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

[Video 33](../33-agentic-ci/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
