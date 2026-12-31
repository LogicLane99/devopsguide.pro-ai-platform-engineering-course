# Video 17 — GPU Basics for Kubernetes

Module: 4: Serving and scheduling | Level: Intermediate | Estimated length: 25 minutes

Watch: [Video 17](https://youtu.be/PwpZr0wD1_A) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: isolated lab candidate.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; GPU_OPERATOR=v26.7.3; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Understand GPU device resources, quotas, isolation and time-slicing.

Builds on: [Video 16](../16-kserve-inferenceservice/README.md). Review the course map for dependencies.

## Prerequisites and starting state

No cluster changes.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [reference/gpu-quota.yaml](reference/gpu-quota.yaml) | Configuration or supporting example |
| [reference/time-slicing.yaml](reference/time-slicing.yaml) | Configuration or supporting example |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 17
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/17-gpu-basics/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

GPU manifests are references only; never apply them on CPU kind. Time-slicing shares scheduling capacity, not isolated VRAM.

```bash
make verify LESSON=17
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 17, slide 17 (deck-derived; any terminal output is illustrative).
- The pod stays Pending
- 0/1 nodes are available: 1 Insufficient nvidia.com/gpu. # FailedScheduling
- No GPU node, the device plugin is not ready, or all GPUs are taken. Check node capacity, then the device plugin pods.
- The config map change did nothing
- $ kubectl edit cm time-slicing-config-all \     -n gpu-operator # capacity on the node is unchanged
- The operator does not watch it. Run kubectl rollout restart on the device plugin DaemonSet.
- Careful: time-sliced replicas share compute and memory with no isolation. One pod can starve the others.
- 17

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 17, slide 16 (deck-derived; any terminal output is illustrative).
- Read the node
- $ kubectl describe node \     <gpu-node> | grep -i nvidia
- Labels and capacity: what the operator did.
- Name the jobs
- $ kubectl get pods \     -n gpu-operator
- Each pod is one of the four jobs.
- Change the replicas
- $ # edit replicas: 4 to 2   kubectl rollout restart \     -n gpu-operator daemonset/...
- Capacity follows after the restart.
- Tip: read the node first. Labels and capacity tell you most of what you need.
- 16

## Cleanup

```bash
bash lessons/17-gpu-basics/cleanup.sh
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

[Video 18](../18-kueue/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
