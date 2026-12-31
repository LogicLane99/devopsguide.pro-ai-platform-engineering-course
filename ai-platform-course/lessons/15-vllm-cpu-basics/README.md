# Video 15 — LLM Serving Basics with vLLM on CPU

Module: 4: Serving and scheduling | Level: Intermediate | Estimated length: 25 minutes

Watch: [Video 15](https://youtu.be/UWfNzsknU3c) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: manual-only — hardware, external dependency or long-running lab.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; VLLM=v0.35.0; VLLM_CPU=v0.35.0-x86_64; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Serve Qwen on CPU with an OpenAI-compatible HTTP endpoint.

Builds on: [Video 14](../14-kro-vs-crossplane-vs-terraform/README.md). Review the course map for dependencies.

## Prerequisites and starting state

amd64 Docker, 8 GiB available to model container; internet for image and public model.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [00-namespace.yaml](00-namespace.yaml) | Configuration or supporting example |
| [01-vllm.yaml](01-vllm.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 15
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/15-vllm-cpu-basics/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Port-forward in one terminal: `kubectl --context kind-ai-platform -n team-a port-forward svc/qwen-chat 8000:80`. In another:

```bash
curl --fail http://127.0.0.1:8000/v1/models
curl --fail http://127.0.0.1:8000/v1/chat/completions -H 'Content-Type: application/json' -d '{"model":"qwen-chat","messages":[{"role":"user","content":"Hi"}],"max_tokens":16}'
```

Expected (illustrative): JSON model list and generated text. Use `/metrics` to inspect queue length. CPU only; public model needs no key. HF model revision is unpinned; pin a reviewed immutable commit for production.

```bash
make verify LESSON=15
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 15, slide 16 (deck-derived; any terminal output is illustrative).
- The pod is OOM killed
- $ kubectl -n team-a describe pod ... Last State: Terminated   Reason:    OOMKilled
- Weights, KV cache and overhead went over the limit. Raise the limit, or lower the KV cache or max model length.
- The pod stays Pending
- 0/1 nodes are available: 1 Insufficient memory. # FailedScheduling
- The node has less memory than the pod requests. Give Docker more memory, or choose a smaller size.
- Careful: a missing startup probe kills the container while the model is still loading.
- 16

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 15, slide 15 (deck-derived; any terminal output is illustrative).
- Read the metrics
- $ curl -s localhost:8000/metrics \     | grep vllm
- Request and token counters. We use them in Module 7.
- Time a longer answer
- $ time curl ... \     -d '{... "max_tokens": 128}'
- More tokens, more time. Decode is one token at a time.
- Time a cold start
- $ kubectl -n team-a rollout \     restart deploy chat-small
- The model downloads again. Video 20 fixes that.
- Tip: the cold start is slow because the model is downloaded every time. Video 20 fixes it.
- 15

## Cleanup

```bash
bash lessons/15-vllm-cpu-basics/cleanup.sh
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

[Video 16](../16-kserve-inferenceservice/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
