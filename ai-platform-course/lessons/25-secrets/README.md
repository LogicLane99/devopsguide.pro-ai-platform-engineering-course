# Video 25 — Secrets With External Secrets or Vault

Module: 6: Security | Level: Advanced | Estimated length: 25 minutes

Watch: [Video 25](https://youtu.be/sNBoX92pN3c) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: isolated lab candidate.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; EXTERNAL_SECRETS=v2.15.0; ESO_CHART=2.14.0; VAULT=v2.2.2; VAULT_CHART=0.34.1; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Synchronize a disposable fake secret from lab Vault to Kubernetes.

Builds on: [Video 24](../24-inference-extension-rate-limits/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Clean kind; dev-mode Vault only; no real credentials.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [01-secret-store.yaml](01-secret-store.yaml) | Configuration or supporting example |
| [02-external-secret.yaml](02-external-secret.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 25
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/25-secrets/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Dev Vault is unauthenticated from a production perspective and loses state. Its random lab root token is injected at runtime; never use it outside kind. Rotate a dummy value and watch Secret metadata, not the secret data.

```bash
make verify LESSON=25
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 25, slide 17 (deck-derived; any terminal output is illustrative).
- The ExternalSecret is not synced
- STATUS: SecretSyncedError # the secret does not exist at that path $ kubectl -n team-a describe externalsecret hf-token
- Check the key, the mount path, and version v2 in the store. Give the key without the data segment.
- Vault says permission denied
- # 403: permission denied # the login worked, but the policy does not # cover the path, or the role is bound elsewhere
- Read the Vault policy and the role. Match the service account, the namespace and the path.
- Careful: if a value ever reached Git, rotate it first. Then fix the pipeline.
- 17

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 25, slide 16 (deck-derived; any terminal output is illustrative).
- Force a sync
- $ kubectl -n team-a annotate \     externalsecret hf-token \     force-sync=$(date +%s) --overwrite
- The change arrives now, not in an hour.
- Read the status
- $ kubectl -n team-a describe \     externalsecret hf-token
- Conditions and events say what happened.
- Test the negatives
- $ kubectl auth can-i get secrets \     -n team-a $A
- No. And team A's store cannot read team B's path.
- Tip: test the negative. A secret system that only works is half tested.
- 16

## Cleanup

```bash
bash lessons/25-secrets/cleanup.sh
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

[Video 26](../26-kyverno-guardrails/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
