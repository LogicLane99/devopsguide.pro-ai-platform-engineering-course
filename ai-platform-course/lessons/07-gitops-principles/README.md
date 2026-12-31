# Video 7 — GitOps Principles and Repo Structure

Module: 2: GitOps and delivery | Level: Basic | Estimated length: 15 minutes

Watch: [Video 7](https://youtu.be/ctfolEpEdgQ) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: implemented — cluster testing pending.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; KUSTOMIZE=v5.8.1; date=not run

All command output descriptions are **illustrative output** until a recorded kind run. Run the commands on your lab to reproduce outcomes.

## Goal and builds on

Goal: Make Git the source of truth, and let the cluster follow it. Then design the repo that holds it all.

Builds on: the Video 5 overlays and the Video 6 team files become folders in one repo.

## Prerequisites and starting state

Kind cluster with a working kubectl and local Git. Setup creates a separate practice Git working tree at .cache/gitops-practice. No public remote is necessary.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Lesson guide |
| [cleanup.sh](cleanup.sh) | Restore starting state |
| [gitops/clusters/dev/kustomization.yaml](gitops/clusters/dev/kustomization.yaml) | Example or source-derived configuration |
| [gitops/platform/rbac/00-clusterrole.yaml](gitops/platform/rbac/00-clusterrole.yaml) | Example or source-derived configuration |
| [gitops/platform/rbac/kustomization.yaml](gitops/platform/rbac/kustomization.yaml) | Example or source-derived configuration |
| [gitops/platform/teams/team-a/00-namespace.yaml](gitops/platform/teams/team-a/00-namespace.yaml) | Example or source-derived configuration |
| [gitops/platform/teams/team-a/01-rbac.yaml](gitops/platform/teams/team-a/01-rbac.yaml) | Example or source-derived configuration |
| [gitops/platform/teams/team-a/02-quota.yaml](gitops/platform/teams/team-a/02-quota.yaml) | Example or source-derived configuration |
| [gitops/platform/teams/team-a/03-limitrange.yaml](gitops/platform/teams/team-a/03-limitrange.yaml) | Example or source-derived configuration |
| [gitops/platform/teams/team-a/kustomization.yaml](gitops/platform/teams/team-a/kustomization.yaml) | Example or source-derived configuration |
| [gitops/platform/teams/team-b/00-namespace.yaml](gitops/platform/teams/team-b/00-namespace.yaml) | Example or source-derived configuration |
| [gitops/platform/teams/team-b/01-rbac.yaml](gitops/platform/teams/team-b/01-rbac.yaml) | Example or source-derived configuration |
| [gitops/platform/teams/team-b/02-quota.yaml](gitops/platform/teams/team-b/02-quota.yaml) | Example or source-derived configuration |
| [gitops/platform/teams/team-b/03-limitrange.yaml](gitops/platform/teams/team-b/03-limitrange.yaml) | Example or source-derived configuration |
| [gitops/platform/teams/team-b/kustomization.yaml](gitops/platform/teams/team-b/kustomization.yaml) | Example or source-derived configuration |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Prepare starting cluster state |
| [verify.sh](verify.sh) | Check real state; nonzero on failure |

## Steps

1. From the repository root, prepare the lab.

```bash
bash scripts/start-at.sh 7
source scripts/common.sh
require_context
```

Expected (illustrative): required starting resources become ready.

2. Run the main demo.

```bash
bash lessons/07-gitops-principles/run.sh
```

Expected: the lab resources are applied. The exact text depends on the tool versions.

3. Inspect the result.

```bash
k kustomize .cache/gitops-practice/clusters/dev
git -C .cache/gitops-practice log --oneline -3
k diff -k .cache/gitops-practice/clusters/dev
```

Expected (illustrative): nine rendered objects; no diff after apply. This lesson still pushes by hand; Argo CD in Video 8 pulls.

4. Verify the result.

```bash
make verify LESSON=7
```

Expected: PASS for each required check. No real cluster run is recorded yet.

## Break it

1. File outside root: edit a disposable Kustomization to reference a file outside its folder instead of a base directory. A render may fail load restrictions. Use folder-level Kustomizations.
2. A committed secret survives file deletion. Practise only with a literal harmless string in the isolated practice repository; never enter a real token. Revoke a real exposed token immediately, remove it from history using your approved remediation process, and review Git access.

## Experiments

```bash
k -n team-a patch quota team-quota --type=merge -p '{"spec":{"hard":{"pods":"50"}}}'
k diff -k .cache/gitops-practice/clusters/dev
k apply -k .cache/gitops-practice/clusters/dev
```

Edit .cache/gitops-practice/platform/teams/team-a/02-quota.yaml from 10 to 15; preview with kubectl diff, then:

```bash
git -C .cache/gitops-practice add .
git -C .cache/gitops-practice commit -m "feat: raise pod quota"
k apply -k .cache/gitops-practice/clusters/dev
git -C .cache/gitops-practice revert --no-edit HEAD
k apply -k .cache/gitops-practice/clusters/dev
```

Expected: drift detected and corrected; both commits remain in history.

## Cleanup

Stop any terminal watches/port-forwards you started. Restore the baseline:

```bash
bash lessons/07-gitops-principles/cleanup.sh
```

For a clean independent lab, `make clean` removes only ai-platform; it destroys local cluster state.

## Troubleshooting

- For the first failure, see the first Break it case above.
- For the second failure, see the second Break it case above.
- kubectl diff uses exit 1 for changes, not a command failure; a status greater than 1 indicates error.

## Next video

[Video 8](../08-argocd-install/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
