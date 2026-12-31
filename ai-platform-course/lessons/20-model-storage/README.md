# Video 20 — Model Storage and Delivery

Module: 4: Serving and scheduling | Level: Intermediate | Estimated length: 25 minutes

Watch: [Video 20](https://youtu.be/TmbI4jGW818) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: manual-only — hardware, external dependency or long-running lab.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; VLLM=v0.35.0; VLLM_CPU=v0.35.0-x86_64; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Download once into a PVC and start a server from that volume.

Builds on: [Video 19](../19-keda-autoscaling/README.md). Review the course map for dependencies.

## Prerequisites and starting state

amd64 and 5 GiB model storage; clean kind with a default provisioner.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [01-pvc-and-job.yaml](01-pvc-and-job.yaml) | Configuration or supporting example |
| [02-cached-serving.yaml](02-cached-serving.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 20
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/20-model-storage/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Cleanup deletes the disposable PVC and its cached data. RWO may not mount across different nodes; use RWX storage or a node-local cache for production.

```bash
make verify LESSON=20
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 20, slide 17 (deck-derived; any terminal output is illustrative).
- The PVC stays Pending
- $ kubectl -n team-a get pvc models STATUS: Pending waiting for first consumer to be created before binding
- Normal on kind. The claim binds when the first pod uses it. Apply the Job.
- Multi-Attach error on the second replica
- Multi-Attach error for volume "pvc-...": Volume is already used by pod(s) qwen-llm-predictor-...
- A ReadWriteOnce volume is on another node. Use ReadWriteMany storage, a model image, or a node cache.
- Careful: ReadWriteOnce is fine for one node. Several nodes need ReadWriteMany, or another option.
- 17

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 20, slide 16 (deck-derived; any terminal output is illustrative).
- Time the restart
- $ kubectl -n team-a rollout restart \     deploy/qwen-llm-predictor   time kubectl -n team-a rollout status ...
- Compare hf:// and pvc://. The difference is your download.
- Delete the pod
- $ kubectl -n team-a delete pod \     -l app=...
- The volume stays. The new pod mounts it again.
- Use a wrong path
- $ # storageUri: pvc://models/typo   kubectl -n team-a describe pod ...
- Read the error. Clear path errors are a good sign.
- Tip: measure before and after. Decide on numbers, not on a feeling.
- 16

## Cleanup

```bash
bash lessons/20-model-storage/cleanup.sh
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

[Video 21](../21-gateway-api-basics/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
