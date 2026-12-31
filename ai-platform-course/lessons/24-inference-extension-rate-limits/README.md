# Video 24 — Rate Limits and Failover

Module: 5: Traffic | Level: Advanced | Estimated length: 25 minutes

Watch: [Video 24](https://youtu.be/FEaYI-Bun7Y) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: isolated lab candidate.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; GATEWAY_API=v1.6.1; ENVOY_GATEWAY=v1.10.0; AGENT_ROUTER=v1.3.0; INFERENCE_EXTENSION=v1.6.2; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Apply a local request rate limit; compare token budgets and inference pools.

Builds on: [Video 23](../23-ai-gateway/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Video 22 running; inference extension is configuration study only until EPP compatibility confirmed.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [01-local-rate-limit.yaml](01-local-rate-limit.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 24
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/24-inference-extension-rate-limits/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Send repeated requests through the forwarded gateway; after quota exhaustion expect HTTP 429 (illustrative). Local limit is per proxy; global token-based limits need Redis/rate-limit service and trusted identity. Review InferencePool and EPP migration docs; no guessed InferenceObjective API is applied.

```bash
make verify LESSON=24
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 24, slide 18 (deck-derived; any terminal output is illustrative).
- The limit never triggers
- # requests have no x-team-id header # or llm_total_token is not declared # the rule does not apply. No limit.
- A rule applies only when all selectors match. Set the header at the gateway, and declare the cost key in llmRequestCosts.
- The pool selects nothing
- $ kubectl -n team-a get pods -l app=chat-small No resources found # or the picker is down: see failureMode
- Fix the labels. Check the picker's logs. FailOpen sends anywhere. FailClose returns errors.
- Careful: an untested limit may not apply at all. Missing headers silently switch a rule off.
- 18

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 24, slide 17 (deck-derived; any terminal output is illustrative).
- Compare the spread
- $ # 2 replicas, 20 parallel   # requests: pool vs Service
- Compare the slowest request. The pool should be fairer.
- Find the 429
- $ # a small token budget   # loop until the first 429
- Count the tokens used. Does it match?
- Kill a replica
- $ kubectl -n team-a delete \     pod <one-replica>
- The pool avoids the dead pod. Watch for errors.
- Tip: test every limit with a number small enough to hit. An untested limit is only a hope.
- 17

## Cleanup

```bash
bash lessons/24-inference-extension-rate-limits/cleanup.sh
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

[Video 25](../25-secrets/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
