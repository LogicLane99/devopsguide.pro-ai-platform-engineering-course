# Video 37 — Production Checklist and Wrap-up

Module: 10: Production | Level: Advanced | Estimated length: 20 minutes

Watch: [Video 37](https://youtu.be/Uj33Y0opaHg) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: isolated lab candidate.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; ARGOCD=v3.6.7; KYVERNO=v1.20.0; GATEWAY_API=v1.6.1; VELERO=v1.19.0; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Turn the lab into a production readiness plan.

Builds on: [Video 36](../36-day2-operations/README.md). Review the course map for dependencies.

## Prerequisites and starting state

No cluster changes.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [reference/gateway-tls.yaml](reference/gateway-tls.yaml) | Configuration or supporting example |
| [reference/require-team-label-deny.yaml](reference/require-team-label-deny.yaml) | Configuration or supporting example |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 37
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/37-production/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Gate on repeatable bootstrap, reviewed admission policy, TLS/authentication, recovery evidence, measured SLOs, budgets and incident ownership. Do not expose the local gateway publicly.

```bash
make verify LESSON=37
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 37, slide 11 (deck-derived; any terminal output is illustrative).
- Enforce blocks the platform
- # Application: SyncFailed # admission webhook denied the request # policy matched a platform namespace # the bootstrap cannot finish
- Exclude platform namespaces in the policy. Read the policy reports in Audit mode first. Test the change on a branch, then merge it.
- Works on kind, fails on a cluster
- # PVC stays Pending # no default StorageClass # the Gateway has no address # no LoadBalancer available
- Set a storage class for the volumes. Use a load balancer for the gateway. Run verify.sh on the new cluster. Put each fix in Git.
- Careful: never patch production by hand and move on. Put every fix in Git, or it returns on the next rebuild.
- 11

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 37, slide 10 (deck-derived; any terminal output is illustrative).
- Rebuild from scratch
- $ kind delete cluster \     --name ai-platform $ bash bootstrap/argocd-install.sh $ bash lessons/35-assemble-platform/\     verify.sh
- WHAT YOU SEE
- The platform rebuilds from Git. Every line of verify.sh says PASS.
- Try Enforce
- $ kubectl apply --dry-run=server \     -f bad-endpoint.yaml # bad-endpoint.yaml has no # team label
- WHAT YOU SEE
- The API server denies it, and the message says why.
- Run a game day
- # pick one Video 36 experiment # write the hypothesis first $ kubectl apply -f chaos/\     kill-qwen-predictor.yaml
- WHAT YOU SEE
- The SLO stays green with two replicas. Write down anything that surprised you.
- Tip: use a test cluster. Scale everything back up and run verify.sh until it passes.
- 10

## Cleanup

```bash
bash lessons/37-production/cleanup.sh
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

Course complete. Return to the map.

[Back to course map](../../docs/COURSE_MAP.md)
