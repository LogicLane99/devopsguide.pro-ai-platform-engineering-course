# Video 22 — Envoy Gateway Setup

Module: 5: Traffic | Level: Intermediate | Estimated length: 25 minutes

Watch: [Video 22](https://youtu.be/BPGttLAkBPA) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: isolated lab candidate.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; GATEWAY_API=v1.6.1; ENVOY_GATEWAY=v1.10.0; NGINX=1.30.7-alpine; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Program an Envoy Gateway and route to an nginx stand-in.

Builds on: [Video 21](../21-gateway-api-basics/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Video 21 API objects.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [01-stand-in.yaml](01-stand-in.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 22
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/22-envoy-gateway/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Find the generated Envoy service with `kubectl --context kind-ai-platform get svc -A -l gateway.envoyproxy.io/owning-gateway-name=ai-gateway`. Port-forward its HTTP port, then curl with Host models.localhost and path /team-a/qwen-chat.

```bash
make verify LESSON=22
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 22, slide 16 (deck-derived; any terminal output is illustrative).
- The Helm install is rejected
- # the safe-upgrades.gateway.networking.k8s.io # admission policy blocks a CRD downgrade # the chart bundles older Gateway API CRDs
- Install the CRDs separately, and install the chart with the flag that skips its bundled CRDs.
- A 404 from the gateway
- $ curl -i http://localhost:8888/team-a/chat-small/... HTTP/1.1 404 Not Found # the proxy is alive. No route matched.
- Send the Host header the route matches (models.localhost). Check hostnames, paths, and the route status.
- Careful: a 404 from Envoy means the proxy works and no route matched. Check the Host header first.
- 16

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 22, slide 15 (deck-derived; any terminal output is illustrative).
- Read the status
- $ kubectl -n platform-system \     describe gateway ai-gateway
- Accepted, Programmed, and the listener status.
- Scale the model to 0
- $ kubectl -n team-a scale \     deploy chat-small --replicas=0
- The gateway answers 503: no healthy upstream. The backend is gone.
- Remove the label
- $ kubectl label ns team-a \     platform.example.com/gateway-access-
- The route stops being accepted. Put it back to recover.
- Tip: status first, then the proxy, then the backend.
- 15

## Cleanup

```bash
bash lessons/22-envoy-gateway/cleanup.sh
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

[Video 23](../23-ai-gateway/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
