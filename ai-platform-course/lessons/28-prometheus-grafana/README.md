# Video 28 — Prometheus and Grafana for the Platform

Module: 7: Observability and cost | Level: Advanced | Estimated length: 25 minutes

Watch: [Video 28](https://youtu.be/iDRLOqh9e_Y) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: manual-only — hardware, external dependency or long-running lab.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; PROMETHEUS_STACK=96.8.2; PROMETHEUS=v3.17.0; GRAFANA=v13.4.0; VLLM=v0.35.0; VLLM_CPU=v0.35.0-x86_64; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Scrape model metrics and install a small dashboard and alert.

Builds on: [Video 27](../27-sigstore-sbom/README.md). Review the course map for dependencies.

## Prerequisites and starting state

CPU model ready; 16–24 GiB recommended.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [01-service-monitor.yaml](01-service-monitor.yaml) | Configuration or supporting example |
| [02-service.yaml](02-service.yaml) | Configuration or supporting example |
| [03-alerts.yaml](03-alerts.yaml) | Configuration or supporting example |
| [04-dashboard.yaml](04-dashboard.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [monitoring-values.yaml](monitoring-values.yaml) | Configuration or supporting example |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 28
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/28-prometheus-grafana/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Port-forward `svc/kube-prometheus-stack-prometheus` in monitoring to 9090 and query `up` and `vllm:num_requests_waiting`. Grafana uses a generated secret; do not commit or print it in shared logs.

```bash
make verify LESSON=28
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 28, slide 18 (deck-derived; any terminal output is illustrative).
- The target never appears
- # kubectl apply works. No error. # Status, Targets: nothing for chat-small # the monitor is silently not selected
- Set the four selectors to false, or add the release label. Check the Service labels, the port name and the endpoints.
- The target is DOWN
- Status, Targets: chat-small  DOWN Get "http://10.x.x.x:8000/metrics": connection refused  /  404 Not Found
- Wrong port or path. Port-forward to the pod and open /metrics yourself.
- Careful: Prometheus ignores monitors it does not select. It shows no error. Check the selectors first.
- 18

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 28, slide 17 (deck-derived; any terminal output is illustrative).
- Find the target
- $ # Prometheus: Status, Targets   # find chat-small. Is it up?
- Note the labels. You will group by them.
- Watch the load
- $ # send load (Video 19)   # watch waiting, and tokens/s
- Does the dashboard show it?
- Break it
- $ kubectl -n team-a scale \     deploy chat-small --replicas=0
- The target disappears. Write a query that detects it.
- Tip: before you trust a dashboard, break something and see if the dashboard notices.
- 17

## Cleanup

```bash
bash lessons/28-prometheus-grafana/cleanup.sh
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

[Video 29](../29-opentelemetry-tracing/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
