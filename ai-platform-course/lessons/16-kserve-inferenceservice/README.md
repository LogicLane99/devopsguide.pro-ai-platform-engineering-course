# Video 16 — KServe and InferenceService

Module: 4: Serving and scheduling | Level: Intermediate | Estimated length: 20 minutes

Watch: [Video 16](https://youtu.be/cNLDTd_ZUb0) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: manual-only — hardware, external dependency or long-running lab.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; KSERVE=v0.21.0; CERT_MANAGER=v1.22.0; VLLM=v0.35.0; VLLM_CPU=v0.35.0-x86_64; GATEWAY_API=v1.6.1; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Deploy a custom CPU vLLM predictor using InferenceService.

Builds on: [Video 15](../15-vllm-cpu-basics/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Clean lab, amd64, enough memory; no Knative or GPU.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [01-inferenceservice.yaml](01-inferenceservice.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 16
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/16-kserve-inferenceservice/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Inspect `kubectl --context kind-ai-platform -n team-a get inferenceservice,pods,svc`. This uses a custom predictor to avoid a GPU default runtime. Port-forward the predictor Service after checking its port with `kubectl --context kind-ai-platform -n team-a get svc`. If the controller requires Gateway settings, inspect its versioned installation documentation before continuing.

```bash
make verify LESSON=16
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 16, slide 14 (deck-derived; any terminal output is illustrative).
- A GPU request copied from the docs
- 0/1 nodes are available: 1 Insufficient nvidia.com/gpu. # FailedScheduling
- Remove the nvidia.com/gpu lines from requests and limits. GPUs come in Video 17.
- An InferenceService in the wrong namespace
- No such file or directory: '/mnt/models' # no storage initializer was injected # the namespace is a control-plane one
- Use a normal namespace like team-a. KServe skips control-plane namespaces on purpose.
- Careful: this KServe release needs Kubernetes 1.32 or higher. Check that before you debug anything else.
- 14

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 16, slide 13 (deck-derived; any terminal output is illustrative).
- Read the conditions
- $ kubectl -n team-a describe \     isvc qwen-llm
- Conditions say what KServe is waiting for.
- Watch it start
- $ kubectl -n team-a get pods -w
- The init container finishes before the server starts.
- Scale it
- $ kubectl -n team-a patch isvc \     qwen-llm --type=merge -p \     '{..."minReplicas":2...}'
- A second pod appears. Check your quota first.
- Tip: read the InferenceService conditions before you read the pod logs.
- 13

## Cleanup

```bash
bash lessons/16-kserve-inferenceservice/cleanup.sh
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

[Video 17](../17-gpu-basics/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
