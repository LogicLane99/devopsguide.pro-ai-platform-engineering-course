# Video 19 — Autoscaling Inference with KEDA

Module: 4: Serving and scheduling | Level: Intermediate | Estimated length: 25 minutes

Watch: [Video 19](https://youtu.be/Dv2YQJk47j8) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: isolated lab candidate.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; KEDA=v2.21.1; KEDA_CHART=2.21.1; NGINX=1.30.7-alpine; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Observe KEDA create and manage an HPA.

Builds on: [Video 18](../18-kueue/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Clean kind; lightweight stand-in first; actual inference metric trigger needs Video 28.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [01-target.yaml](01-target.yaml) | Configuration or supporting example |
| [02-scaledobject.yaml](02-scaledobject.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [optional/prometheus-scaledobject.yaml](optional/prometheus-scaledobject.yaml) | Configuration or supporting example |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 19
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/19-keda-autoscaling/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Inspect `kubectl --context kind-ai-platform -n team-a get scaledobject,hpa,deployment`. The deterministic cron trigger is a substitute for unavailable Prometheus in the isolated lesson. The optional Prometheus trigger requires live vLLM metrics; never assign KEDA and another HPA to the same target.

```bash
make verify LESSON=19
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 19, slide 17 (deck-derived; any terminal output is illustrative).
- The ScaledObject is not ready
- $ kubectl -n team-a get scaledobject NAME        READY  ACTIVE chat-small  False  Unknown
- KEDA cannot read the metric. Check the URL, and use the pod port with aggregation. Check the Service has endpoints. Read the events.
- The replica count flaps back
- # replicas: 3 (autoscaler) # replicas: 1 (set by kro or Argo CD) # back and forth, every sync
- Two owners for one field. Let the autoscaler own replicas. Omit it when autoscaling, or ignore it in Argo CD.
- Careful: one owner per field. The autoscaler, kro and Argo CD must not all write replicas.
- 17

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 19, slide 16 (deck-derived; any terminal output is illustrative).
- Read the HPA
- $ kubectl -n team-a get hpa   kubectl -n team-a describe \     scaledobject chat-small
- Target, current value and conditions.
- Time a cold start
- $ kubectl -n team-a get pods -w
- How long until the new pod is Ready? That is your cold start.
- Stop the load
- $ # stop the curl loop   kubectl -n team-a get hpa -w
- Scale down waits for the stabilization window.
- Tip: measure your cold start before you choose a threshold.
- 16

## Cleanup

```bash
bash lessons/19-keda-autoscaling/cleanup.sh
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

[Video 20](../20-model-storage/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
