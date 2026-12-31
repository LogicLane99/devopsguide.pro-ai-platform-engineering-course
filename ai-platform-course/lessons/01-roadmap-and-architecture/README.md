# Video 1 — Roadmap and the Platform We Will Build

Module: 1: Foundation | Level: Basic | Estimated length: 10 minutes

Watch: [Video 1](https://youtu.be/OnPLOgD76WU) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: isolated lab candidate.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Understand the deploy and request paths, and the ten-module roadmap.

Builds on: No earlier lesson.

## Prerequisites and starting state

No cluster changes.

### Architecture

```mermaid
flowchart LR
  Developer --> Git --> ArgoCD --> kro --> ModelEndpoint --> InferenceService
  Client --> Gateway --> InferenceService
  InferenceService --> Metrics
```

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 1
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/01-roadmap-and-architecture/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

The developer submits one ModelEndpoint; kro creates child resources and GitOps delivers them. The request path uses a gateway to reach a model server. The actual platform is assembled in Video 35.

```bash
make verify LESSON=1
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

No dedicated slide for this section. Review the diagram and speaker notes.

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

No dedicated slide for this section. Review the diagram and speaker notes.

## Cleanup

```bash
bash lessons/01-roadmap-and-architecture/cleanup.sh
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

[Video 2](../02-lab-setup/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
