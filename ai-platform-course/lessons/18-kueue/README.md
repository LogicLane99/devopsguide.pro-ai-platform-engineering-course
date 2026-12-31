# Video 18 — Queueing and Scheduling with Kueue

Module: 4: Serving and scheduling | Level: Intermediate | Estimated length: 25 minutes

Watch: [Video 18](https://youtu.be/QewLTva5dEA) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: isolated lab candidate.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; KUEUE=v0.21.2; BUSYBOX=1.37.0; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Queue a CPU batch job and observe admission.

Builds on: [Video 17](../17-gpu-basics/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Clean CPU kind lab.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [01-queue.yaml](01-queue.yaml) | Configuration or supporting example |
| [02-job.yaml](02-job.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 18
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/18-kueue/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Inspect `kubectl --context kind-ai-platform -n team-a get workloads,jobs`. A second job can be queued by changing its name; quota limits admission, not CPU speed.

```bash
make verify LESSON=18
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 18, slide 16 (deck-derived; any terminal output is illustrative).
- The job stays suspended forever
- $ kubectl -n team-a get workloads # the workload is not admitted # the Job shows suspend: true
- The queue-name label must name a LocalQueue in the same namespace. Check the LocalQueue, and that the ClusterQueue has a ResourceFlavor.
- The job ignores the queue
- # no kueue.x-k8s.io/queue-name label $ kubectl -n team-a get pods # pods run at once. No workload exists.
- Add the label. Kueue only manages labeled jobs by default. Enforce the label with a policy (Video 26).
- Careful: a ClusterQueue with no ResourceFlavor leaves its workloads inadmissible.
- 16

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 18, slide 15 (deck-derived; any terminal output is illustrative).
- Look at the line
- $ kubectl get clusterqueue -o wide
- Cohort, pending and admitted counts at a glance.
- Read a waiting job
- $ kubectl -n team-a describe \     workload <name>
- Conditions and events say why it is not admitted.
- Free some quota
- $ kubectl -n team-a delete \     job <admitted-job>
- The next job in line is admitted.
- Tip: if a job does not start, read the workload before the pods. There are no pods yet.
- 15

## Cleanup

```bash
bash lessons/18-kueue/cleanup.sh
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

[Video 19](../19-keda-autoscaling/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
