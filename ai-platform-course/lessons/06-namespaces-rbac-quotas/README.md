# Video 6 — Namespaces, RBAC and Quotas for Teams

Module: 1: Foundation | Level: Basic | Estimated length: 15 minutes

Watch: [Video 6](https://youtu.be/9KK91ZZQhME) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: implemented — cluster testing pending.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; NGINX=1.30.7-alpine; date=not run

All command output descriptions are **illustrative output** until a recorded kind run. Run the commands on your lab to reproduce outcomes.

## Goal and builds on

Goal: Give each team its own space, its own permissions and its own limits on one shared cluster.

Builds on: earlier lessons in the course map.

## Prerequisites and starting state

Fresh lab cluster with no other team-a workloads. Setup creates team-a and team-b with the deck quotas, RBAC and LimitRange. Avoid running this saturation experiment on a later serving cluster.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Lesson guide |
| [cleanup.sh](cleanup.sh) | Restore starting state |
| [examples/web.yaml](examples/web.yaml) | Example or source-derived configuration |
| [rbac/00-clusterrole.yaml](rbac/00-clusterrole.yaml) | Example or source-derived configuration |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Prepare starting cluster state |
| [teams/team-a/00-namespace.yaml](teams/team-a/00-namespace.yaml) | Example or source-derived configuration |
| [teams/team-a/01-rbac.yaml](teams/team-a/01-rbac.yaml) | Example or source-derived configuration |
| [teams/team-a/02-quota.yaml](teams/team-a/02-quota.yaml) | Example or source-derived configuration |
| [teams/team-a/03-limitrange.yaml](teams/team-a/03-limitrange.yaml) | Example or source-derived configuration |
| [teams/team-b/00-namespace.yaml](teams/team-b/00-namespace.yaml) | Example or source-derived configuration |
| [teams/team-b/01-rbac.yaml](teams/team-b/01-rbac.yaml) | Example or source-derived configuration |
| [teams/team-b/02-quota.yaml](teams/team-b/02-quota.yaml) | Example or source-derived configuration |
| [teams/team-b/03-limitrange.yaml](teams/team-b/03-limitrange.yaml) | Example or source-derived configuration |
| [verify.sh](verify.sh) | Check real state; nonzero on failure |

## Steps

1. From the repository root, prepare the lab.

```bash
bash scripts/start-at.sh 6
source scripts/common.sh
require_context
```

Expected (illustrative): required starting resources become ready.

2. Run the main demo.

```bash
bash lessons/06-namespaces-rbac-quotas/run.sh
```

Expected: the lab resources are applied. The exact text depends on the tool versions.

3. Inspect the result.

```bash
k auth can-i create deployments -n team-a --as=jane --as-group=team-a-devs
k auth can-i create deployments -n team-b --as=jane --as-group=team-a-devs
k -n team-a describe resourcequota team-quota
k -n team-a get events --field-selector reason=FailedCreate
```

Expected (illustrative): yes, no, ten Pod slots used, FailedCreate for the remaining replicas. Quota accounting is eventual.

4. Verify the result.

```bash
make verify LESSON=6
```

Expected: PASS for each required check. No real cluster run is recorded yet.

## Break it

1. Wrong namespace/group: run `k auth can-i list pods -n team-b --as=jane --as-group=team-a-devs`. Expect no; bind the correct Role only where access is intended.
2. Quota limit: run the 12-replica demonstration and inspect FailedCreate. Scale down with `k -n team-a scale deploy web --replicas=3`. Limits/defaults and quota both affect admission.

## Experiments

```bash
k auth can-i --list -n team-a --as=jane --as-group=team-a-devs
k -n team-b get pods --as=jane --as-group=team-a-devs
k -n team-a scale deploy web --replicas=3
k -n team-a describe quota team-quota
```

Expected: permitted verbs, Forbidden in team-b, and eventual resource usage drop. Run run.sh to restore 12 desired replicas.

## Cleanup

Stop any terminal watches/port-forwards you started. Restore the baseline:

```bash
bash lessons/06-namespaces-rbac-quotas/cleanup.sh
```

For a clean independent lab, `make clean` removes only ai-platform; it destroys local cluster state.

## Troubleshooting

- For the first failure, see the first Break it case above.
- For the second failure, see the second Break it case above.
- If quota usage is unexpected, list all Pods in team-a and remove only your lesson workloads.

## Next video

[Video 7](../07-gitops-principles/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
