# Video 29 — OpenTelemetry and Tracing LLM Calls

Module: 7: Observability and cost | Level: Advanced | Estimated length: 25 minutes

Watch: [Video 29](https://youtu.be/O7ZEX2Cx9Qw) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: manual-only — hardware, external dependency or long-running lab.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; OTEL_COLLECTOR=v0.167.0; OTEL_CHART=0.184.3; TEMPO=v3.1.2; TEMPO_CHART=1.24.4; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Send traces to an OTLP Collector and a Tempo backend.

Builds on: [Video 28](../28-prometheus-grafana/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Clean kind, 8 GiB minimum; Grafana optional.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [01-tempo-datasource.yaml](01-tempo-datasource.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [collector-values.yaml](collector-values.yaml) | Configuration or supporting example |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [tempo-values.yaml](tempo-values.yaml) | Configuration or supporting example |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 29
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/29-opentelemetry-tracing/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Port-forward collector service 4318 and POST an OTLP JSON trace to /v1/traces. Gateway trace exporter values vary by version; use the pinned chart values and do not send prompts or API keys to traces. No end-to-end instrumentation is claimed.

```bash
make verify LESSON=29
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 29, slide 18 (deck-derived; any terminal output is illustrative).
- No traces in Tempo
- # requests succeed as normal # Tempo: Search finds nothing # exporter log: connection refused #   or: gRPC sent to the HTTP port
- Check the scheme and port: gRPC is 4317, HTTP is 4318. Set the insecure option for plain gRPC. Read the Collector log.
- Two traces instead of one
- # gateway trace: ends at the gateway # vllm trace: a separate root # no parent link between them
- Make sure each hop forwards traceparent. Use parent-based samplers so every hop agrees.
- Careful: a trace that stops at the gateway is almost always a broken hop, not a broken model.
- 18

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 29, slide 17 (deck-derived; any terminal output is illustrative).
- Follow one ID
- $ TID=$(openssl rand -hex 16) $ SID=$(openssl rand -hex 8) $ H="traceparent: 00-$TID-$SID-01" $ curl -H "$H" -d @req.json $URL # Grafana: search for $TID
- WHAT YOU SEE
- One trace holds the gateway span and the vLLM span.
- Watch the queue
- $ # send load (Video 19)   # open a trace over 2 s   # expand the vLLM span   # read the queue step
- WHAT YOU SEE
- The queue step grows as the replicas fill up.
- Break it
- $ kubectl -n monitoring scale \     deploy otel-collector \     --replicas=0 $ # send a request. It works.
- WHAT YOU SEE
- Requests succeed. The new traces are simply missing.
- Tip: before you trust a tracing setup, switch off a piece of it and see what the platform does.
- 17

## Cleanup

```bash
bash lessons/29-opentelemetry-tracing/cleanup.sh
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

[Video 30](../30-inference-metrics-slos/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
