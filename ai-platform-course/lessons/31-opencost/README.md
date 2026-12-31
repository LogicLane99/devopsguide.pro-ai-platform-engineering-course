# Video 31 — Cost Visibility With OpenCost

Module: 7: Observability and cost | Level: Advanced | Estimated length: 25 minutes

Watch: [Video 31](https://youtu.be/mKWDSNnd28o) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: manual-only — hardware, external dependency or long-running lab.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; OPENCOST=v1.121.3; OPENCOST_CHART=2.5.33; PROMETHEUS_STACK=96.8.2; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Inspect allocated CPU/memory cost by namespace.

Builds on: [Video 30](../30-inference-metrics-slos/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Prometheus stack with node metrics; lab rates are estimates.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [opencost-values.yaml](opencost-values.yaml) | Configuration or supporting example |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 31
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/31-opencost/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Port-forward service opencost port 9003. Query `curl --fail "http://127.0.0.1:9003/allocation/compute?window=1h&aggregate=namespace"`. Prices are estimates, not a cloud invoice.

```bash
make verify LESSON=31
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 31, slide 18 (deck-derived; any terminal output is illustrative).
- Cost sits in unallocated
- # UI: most cost under __unallocated__ # aggregate=label:team: few teams # kubectl get pods --show-labels #   the team label is there
- Allow the labels in kube-state-metrics (metricLabelsAllowlist) and restart it. Check the label is on the pod template.
- The OpenCost UI is empty
- # the pod is Running # opencost log: cannot reach Prometheus # or: no data for the window # the UI shows zero everywhere
- Check serviceName, namespaceName and port in the values. Wait a few minutes, then try a short window.
- Careful: unallocated cost is a sign that labels are missing. It is not a bug in the numbers.
- 18

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 31, slide 17 (deck-derived; any terminal output is illustrative).
- Read the bill
- $ kubectl -n opencost \     port-forward svc/opencost \     9003 9090 # UI: localhost:9090 # API: allocation/compute #   ?window=24h&aggregate=...
- WHAT YOU SEE
- Cost by namespace and by team. Find the biggest user, and the shared cost.
- Add load
- $ # send load, as in Video 19 # open the cost row in Grafana # watch cost per 1M tokens # while the endpoint fills up
- WHAT YOU SEE
- Cost per token falls as the endpoint gets busier. The hourly cost barely moves.
- Waste some
- $ kubectl -n team-a scale \     deploy chat-small --replicas=3 $ # send no traffic for an hour # watch the idle share and the # cost per million tokens
- WHAT YOU SEE
- Hourly cost triples. The tokens do not. Cost per token triples too.
- Tip: pause Argo CD auto-sync and the KEDA scaler first, or they put the replicas back.
- 17

## Cleanup

```bash
bash lessons/31-opencost/cleanup.sh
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

[Video 32](../32-holmesgpt/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
