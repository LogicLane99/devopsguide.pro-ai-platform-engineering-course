# Video 36 — Day-2 Operations: Upgrades, Backups, Chaos Testing

Module: 9: Capstone and Day 2 | Level: Advanced | Estimated length: 25 minutes

Watch: [Video 36](https://youtu.be/KbTGO7VNelA) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: manual-only — hardware, external dependency or long-running lab.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; CHAOS_MESH=v2.8.8; VELERO=v1.19.0; VELERO_AWS_PLUGIN=v1.15.0; NGINX=1.30.7-alpine; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Prove a disposable workload recovers from a pod fault; practice backup and restore separately.

Builds on: [Video 35](../35-assemble-platform/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Fresh kind with Chaos Mesh support; existing S3 bucket and credentials only for opt-in backup.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [.env.example](.env.example) | Configuration or supporting example |
| [01-chaos-target.yaml](01-chaos-target.yaml) | Configuration or supporting example |
| [02-pod-kill.yaml](02-pod-kill.yaml) | Configuration or supporting example |
| [03-schedule.yaml](03-schedule.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [backup-drill.sh](backup-drill.sh) | Configuration or supporting example |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 36
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/36-day2-operations/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Only run chaos in the disposable opted-in namespace. PDB does not prevent an involuntary failure. Optional backup-drill.sh uses a pre-existing S3 bucket and restores into a new namespace; it checks objects, not a PVC sentinel. Validate restored volume data manually before calling recovery successful. No automatic daily backup scheduling.

```bash
make verify LESSON=36
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 36, slide 18 (deck-derived; any terminal output is illustrative).
- A green backup, an empty restore
- # velero backup get: Completed # after the restore the PVC is empty # backup describe --details: #   no Pod Volume Backups listed
- The volume was never selected. Turn on defaultVolumesToFsBackup or annotate the pod. Check the node agent runs, back up again, and read the details.
- The new controller crashes
- # after a chart bump, a pod crash-loops # log: no matches for kind "X" #   in version "y/v1beta1" # Helm did not upgrade the CRDs
- Apply the new CRDs first with server-side apply, then sync. Or revert the pull request. Read the release notes before the next try.
- Careful: never fix an upgrade by hand and move on. Put the fix in Git, or it returns on the next rebuild.
- 18

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 36, slide 17 (deck-derived; any terminal output is illustrative).
- Stop a worker
- $ docker stop ai-platform-worker $ kubectl get nodes -w # needs a worker node in the # kind config
- WHAT YOU SEE
- The node goes NotReady. Pods move after about five minutes. With two replicas the chat keeps answering.
- Pause the secret store
- $ kubectl -n external-secrets \     scale deploy --all --replicas=0 $ kubectl -n team-a get \     externalsecret
- WHAT YOU SEE
- Existing Secrets keep working. Refreshes stop. The ExternalSecret status shows the problem.
- Stop the gateway controller
- $ kubectl -n envoy-gateway-system \     scale deploy envoy-gateway \     --replicas=0 # then call the model again
- WHAT YOU SEE
- Routes you already have keep serving. A new route does not apply until the controller is back.
- Tip: test cluster only. Scale everything back up, then run verify.sh until it passes.
- 17

## Cleanup

```bash
bash lessons/36-day2-operations/cleanup.sh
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

[Video 37](../37-production/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
