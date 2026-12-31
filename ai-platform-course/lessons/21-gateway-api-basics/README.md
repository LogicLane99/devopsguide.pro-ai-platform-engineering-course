# Video 21 — Gateway API Basics

Module: 5: Traffic | Level: Intermediate | Estimated length: 25 minutes

Watch: [Video 21](https://youtu.be/fKYrIYqclZ4) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: isolated lab candidate.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; GATEWAY_API=v1.6.1; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Create Gateway API resources before installing a controller.

Builds on: [Video 20](../20-model-storage/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Fresh cluster; no controller in this demo.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [00-namespaces.yaml](00-namespaces.yaml) | Configuration or supporting example |
| [01-gateway.yaml](01-gateway.yaml) | Configuration or supporting example |
| [02-http-route.yaml](02-http-route.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 21
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/21-gateway-api-basics/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

The Gateway is not Programmed without a controller. HTTPRoute and Gateway creation alone do not route any traffic.

```bash
make verify LESSON=21
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 21, slide 18 (deck-derived; any terminal output is illustrative).
- The route is not accepted
- status.parents[].conditions:   Accepted  False   Reason: NotAllowedByListeners
- The Gateway does not allow this namespace. Add the gateway-access label to the team namespace.
- The backend is not resolved
- status.parents[].conditions:   ResolvedRefs  False   Reason: BackendNotFound
- Check the Service name and port. A Service in another namespace needs a ReferenceGrant (RefNotPermitted).
- Careful: with no controller running, status stays empty. Check the controller before anything else.
- 18

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 21, slide 17 (deck-derived; any terminal output is illustrative).
- Explain the API
- $ kubectl explain \     httproute.spec.rules.matches
- The CRD is the documentation.
- Read the status
- $ kubectl -n platform-system \     describe gateway ai-gateway
- Waiting for controller. That is the right answer today.
- Plan the label
- $ kubectl get ns team-a \     --show-labels
- Does it have the gateway-access label? Think what happens if not.
- Tip: explain first, status second, docs third.
- 17

## Cleanup

```bash
bash lessons/21-gateway-api-basics/cleanup.sh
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

[Video 22](../22-envoy-gateway/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
