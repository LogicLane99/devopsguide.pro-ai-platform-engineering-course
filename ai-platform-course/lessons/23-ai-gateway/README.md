# Video 23 — Envoy AI Gateway, Route by Model Name

Module: 5: Traffic | Level: Advanced | Estimated length: 25 minutes

Watch: [Video 23](https://youtu.be/_fX442q7BMA) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: manual-only — hardware, external dependency or long-running lab.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; VLLM=v0.35.0; VLLM_CPU=v0.35.0-x86_64; GATEWAY_API=v1.6.1; ENVOY_GATEWAY=v1.10.0; AGENT_ROUTER=v1.3.0; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Route OpenAI-compatible requests by model alias through Agent Router (formerly Envoy AI Gateway).

Builds on: [Video 22](../22-envoy-gateway/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Clean amd64 kind; CPU model memory; Video 21 API.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [01-ai-backend.yaml](01-ai-backend.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 23
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/23-ai-gateway/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Use the Envoy Service port-forward from Video 22. Send POST /v1/chat/completions with model qwen-chat. Confirm current AI Gateway values and compatibility matrix before applying; the rename retains API group and chart names.

```bash
make verify LESSON=23
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 23, slide 17 (deck-derived; any terminal output is illustrative).
- vLLM says the model does not exist
- {"error": {"message": "The model  `qwen2.5-0.5b` does not exist."}} # the server got the catalog name
- Add modelNameOverride on the rule, with the name the server serves.
- No rule matches
- # model: Qwen/Qwen2.5-0.5B-Instruct # header match is exact: qwen2.5-0.5b # no rule matches. An error.
- Use the catalog name. Check spelling and case. Check Envoy Gateway has the AI values file.
- Careful: if Envoy Gateway lacks the AI values file, the header is never set and nothing matches.
- 17

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 23, slide 16 (deck-derived; any terminal output is illustrative).
- Read the status
- $ kubectl -n platform-system \     get aigatewayroute models -o yaml
- Was the route accepted? Is an HTTPRoute generated?
- Try both names
- $ # model: qwen2.5-0.5b   # model: Qwen/Qwen2.5-0.5B-Instruct
- Only the catalog name matches a rule.
- Add a weight
- $ # 90 and 10, then   # send 20 requests
- Count where they go. About 90 to 10.
- Tip: route status first, then the exact spelling of the model name.
- 16

## Cleanup

```bash
bash lessons/23-ai-gateway/cleanup.sh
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

[Video 24](../24-inference-extension-rate-limits/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
