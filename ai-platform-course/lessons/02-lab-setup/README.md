# Video 2 — Lab Setup with kind, kubectl, Helm and the Repo

Module: 1: Foundation | Level: Basic | Estimated length: 15 minutes

Watch: [Video 2](https://youtu.be/0TYfb42WECY) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: implemented — cluster testing pending.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; DOCKER=29.10.2; HELM=v4.3.3; PODINFO_CHART=6.14.1; date=not run

All command output descriptions are **illustrative output** until a recorded kind run. Run the commands on your lab to reproduce outcomes.

## Goal and builds on

Goal: Build a local cluster and a repo you can trust, so every later lesson runs the same way.

Builds on: earlier lessons in the course map.

## Prerequisites and starting state

Docker daemon running; kind, kubectl, Helm, Git, curl and Python 3 installed. No existing ai-platform cluster is required. See [setup](../../docs/SETUP.md).

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Lesson guide |
| [cleanup.sh](cleanup.sh) | Restore starting state |
| [kind-config.yaml](kind-config.yaml) | Example or source-derived configuration |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Prepare starting cluster state |
| [verify.sh](verify.sh) | Check real state; nonzero on failure |

## Steps

1. From the repository root, prepare the lab.

```bash
bash scripts/start-at.sh 2
source scripts/common.sh
require_context
```

Expected (illustrative): required starting resources become ready.

2. Run the main demo.

```bash
bash lessons/02-lab-setup/run.sh
```

Expected: the lab resources are applied. The exact text depends on the tool versions.

3. Inspect the result.

Run the host and cluster checks:

```bash
bash scripts/check-prereqs.sh
k get nodes
k get pods -A
helm --kube-context kind-ai-platform -n demo list
```

Expected (illustrative): two Ready nodes; core system Pods healthy; podinfo deployed.

4. Verify the result.

```bash
make verify LESSON=2
```

Expected: PASS for each required check. No real cluster run is recorded yet.

## Break it

1. Docker unavailable: stop Docker Desktop (only on your lab machine), then run `docker info`. It fails to reach the daemon. Restart Docker and retry setup.
2. Port 8080 already in use: inspect `docker ps` and existing host listeners. Stop only the conflicting lab process or choose a new localhost port in the kind config, then recreate. Do not delete unrelated containers.

## Experiments

Video 2 has no separate experiment slide; these are optional lab-review checks.

- Inspect `kind get clusters` and compare `k get nodes -o wide` with Docker containers.
- Inspect the chart using `helm --kube-context kind-ai-platform -n demo get manifest podinfo`.
- Run cleanup and rerun the lab to observe idempotent setup.

## Cleanup

Stop any terminal watches/port-forwards you started. Restore the baseline:

```bash
bash lessons/02-lab-setup/cleanup.sh
```

For a clean independent lab, `make clean` removes only ai-platform; it destroys local cluster state.

## Troubleshooting

- For the first failure, see the first Break it case above.
- For the second failure, see the second Break it case above.
- If nodes remain NotReady, check Docker memory and `k get events -A`.

## Next video

[Video 3](../03-core-objects/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
