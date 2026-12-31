# Video 8 — Argo CD, Install and First App

Module: 2: GitOps and delivery | Level: Intermediate | Estimated length: 15 minutes

Watch: [Video 8](https://youtu.be/1L1EjqaLPJs) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: implemented — cluster testing pending.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; ARGOCD=v3.6.7; KUSTOMIZE=v5.8.1; NGINX=1.30.7-alpine; date=not run

All command output descriptions are **illustrative output** until a recorded kind run. Run the commands on your lab to reproduce outcomes.

## Goal and builds on

Goal: Install the agent that pulls our repo into the cluster, then deploy the hello app from Git.

Builds on: the platform-gitops repo from Video 7 and the Kustomize dev overlay from Video 5.

## Prerequisites and starting state

Kind cluster with sufficient memory for Argo CD, local Git and Helm. Setup installs Argo CD and a read-only in-cluster Git server from the lesson seed. It publishes committed state in .cache/gitops-delivery, never pushes externally.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Lesson guide |
| [cleanup.sh](cleanup.sh) | Restore starting state |
| [git-server.yaml](git-server.yaml) | Example or source-derived configuration |
| [git-source/apps/hello/base/configmap.yaml](git-source/apps/hello/base/configmap.yaml) | Example or source-derived configuration |
| [git-source/apps/hello/base/deployment.yaml](git-source/apps/hello/base/deployment.yaml) | Example or source-derived configuration |
| [git-source/apps/hello/base/ingress.yaml](git-source/apps/hello/base/ingress.yaml) | Example or source-derived configuration |
| [git-source/apps/hello/base/kustomization.yaml](git-source/apps/hello/base/kustomization.yaml) | Example or source-derived configuration |
| [git-source/apps/hello/base/service.yaml](git-source/apps/hello/base/service.yaml) | Example or source-derived configuration |
| [git-source/apps/hello/overlays/dev/kustomization.yaml](git-source/apps/hello/overlays/dev/kustomization.yaml) | Example or source-derived configuration |
| [git-source/apps/hello/overlays/dev/replicas.yaml](git-source/apps/hello/overlays/dev/replicas.yaml) | Example or source-derived configuration |
| [git-source/apps/hello/overlays/prod/kustomization.yaml](git-source/apps/hello/overlays/prod/kustomization.yaml) | Example or source-derived configuration |
| [git-source/apps/hello/overlays/prod/replicas.yaml](git-source/apps/hello/overlays/prod/replicas.yaml) | Example or source-derived configuration |
| [hello-dev.yaml](hello-dev.yaml) | Example or source-derived configuration |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Prepare starting cluster state |
| [verify.sh](verify.sh) | Check real state; nonzero on failure |

## Steps

1. From the repository root, prepare the lab.

```bash
bash scripts/start-at.sh 8
source scripts/common.sh
require_context
```

Expected (illustrative): required starting resources become ready.

2. Run the main demo.

```bash
bash lessons/08-argocd-install/run.sh
```

Expected: the lab resources are applied. The exact text depends on the tool versions.

3. Inspect the result.

```bash
k -n argocd get applications
k -n kust-dev get deploy,svc
k -n argocd get app hello-dev -o jsonpath='{.status.sync.revision}'
git -C .cache/gitops-delivery rev-parse HEAD
```

Expected (illustrative): Synced, Healthy, two hello Pods and matching commit IDs.
Optional UI: `k -n argocd port-forward svc/argocd-server 8081:443`. Sign in at localhost:8081 using the initial admin credentials per the official Argo CD guide. Do not commit the credential.

4. Verify the result.

```bash
make verify LESSON=8
```

Expected: PASS for each required check. No real cluster run is recorded yet.

## Break it

1. Wrong path: patch the Application source path to a nonexistent folder; describe the app and restore it.

```bash
k -n argocd patch app hello-dev --type=merge -p '{"spec":{"source":{"path":"not-a-folder"}}}'
k -n argocd describe app hello-dev
k apply -f lessons/08-argocd-install/hello-dev.yaml
```

2. Repository unreadable: scale the lab Git server to zero, hard refresh the Application, then restore:

```bash
k -n argocd scale deploy course-git --replicas=0
k -n argocd annotate app hello-dev argocd.argoproj.io/refresh=hard --overwrite
k -n argocd scale deploy course-git --replicas=1
k -n argocd rollout status deploy/course-git --timeout=120s
```

## Experiments

- Read the Application status and events (Steps).
- Scale the Deployment to three with `k -n kust-dev scale deploy hello --replicas=3`; Argo CD self-heals to the Git value.
- Edit .cache/gitops-delivery/apps/hello/overlays/dev/replicas.yaml, commit, run `bash scripts/gitops-lab.sh publish`, hard-refresh the Application and compare revisions. Revert the commit and publish again. To see pruning, remove the Ingress from the base Kustomization and its file in the practice repository; commit/publish/revert similarly.

## Cleanup

Stop any terminal watches/port-forwards you started. Restore the baseline:

```bash
bash lessons/08-argocd-install/cleanup.sh
```

For a clean independent lab, `make clean` removes only ai-platform; it destroys local cluster state.

## Troubleshooting

- For the first failure, see the first Break it case above.
- For the second failure, see the second Break it case above.
- If repo-server reports fetch failures, inspect course-git readiness and ensure shallow cloning is not configured.

## Next video

[Video 9](../09-applicationsets/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
