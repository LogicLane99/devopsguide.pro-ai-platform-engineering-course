# Video 30 — Inference Metrics and SLOs

Module: 7: Observability and cost | Level: Advanced | Estimated length: 25 minutes

Watch: [Video 30](https://youtu.be/MZE_rYiHbRY) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: manual-only — hardware, external dependency or long-running lab.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; PROMETHEUS_STACK=96.8.2; PROMETHEUS=v3.17.0; GRAFANA=v13.4.0; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Define availability and time-to-first-token SLIs.

Builds on: [Video 29](../29-opentelemetry-tracing/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Prometheus stack; actual metrics depend on traffic and exporter.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [01-slo-rules.yaml](01-slo-rules.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 30
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/30-inference-metrics-slos/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Target 99.5% availability and TTFT under 2.5s for 95% of requests, as in the deck. A zero denominator is unknown, not a perfect SLO. Inspect actual metric labels and bucket boundaries; do not claim a measured SLO without traffic.

```bash
make verify LESSON=30
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 30, slide 17 (deck-derived; any terminal output is illustrative).
- The SLI shows no data
- # the rule is in Git and applied # Prometheus: Status, Rules: missing # or: the query returns nothing # no 5xx yet, so no error series
- Check the rule labels and the rule selector from Video 28. Add or vector(0) so a missing error series counts as zero.
- A page for one failed request
- # 3 a.m., almost no traffic # 1 failed request out of 3 # error rate 33%, burn rate 67x # the fast burn alert fires
- Add a minimum request rate to the alert expression. Few requests mean wide uncertainty. Use the long window only at low traffic.
- Careful: both mistakes make people stop trusting the SLO. An alert that cries wolf gets muted.
- 17

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 30, slide 16 (deck-derived; any terminal output is illustrative).
- Read the SLI
- $ # send load, as in Video 19 # Grafana: open the SLO row # read the four tiles # or in Prometheus, run: #   sli:availability:ratio_rate5m
- WHAT YOU SEE
- The SLI sits near 1. The budget barely moves.
- Burn it
- $ kubectl -n team-a scale \     deploy chat-small --replicas=0 $ # send requests. Expect errors # watch the burn rate climb $ kubectl -n team-a scale \     deploy chat-small --replicas=1
- WHAT YOU SEE
- Burn rate jumps. The alert goes Pending, then Firing, then clears.
- Tighten it
- # in the first token rule: #   le="2.5"  ->  le="0.5" # commit, let Argo CD sync # watch the first token budget
- WHAT YOU SEE
- More requests count as bad. The budget drains. A target is a choice.
- Tip: pause Argo CD auto-sync for the app first. Otherwise it puts the replicas back for you.
- 16

## Cleanup

```bash
bash lessons/30-inference-metrics-slos/cleanup.sh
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

[Video 31](../31-opencost/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
