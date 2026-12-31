# Video 9 — ApplicationSets for Multi-Environment Delivery

Module: 2: GitOps and delivery | Level: Intermediate | Estimated length: 15 minutes

Watch: [Video 9](https://youtu.be/3Qsc69bIZ9A) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: implemented — cluster testing pending.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; ARGOCD=v3.6.7; KUSTOMIZE=v5.8.1; NGINX=1.30.7-alpine; date=not run

All command output descriptions are **illustrative output** until a recorded kind run. Run the commands on your lab to reproduce outcomes.

## Goal and builds on

Goal: One template, many environments. Stop writing one Application per environment by hand.

Builds on: the Video 5 overlays for dev and prod and the Application from Video 8.

## Prerequisites and starting state

Argo CD and local Git source from Video 8 (setup installs them if absent). Setup removes the previous hello-dev Application, so use a lab only. The list generator is the default.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Lesson guide |
| [cleanup.sh](cleanup.sh) | Restore starting state |
| [hello-appset.yaml](hello-appset.yaml) | Example or source-derived configuration |
| [hello-git-appset.yaml](hello-git-appset.yaml) | Example or source-derived configuration |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Prepare starting cluster state |
| [verify.sh](verify.sh) | Check real state; nonzero on failure |

## Steps

1. From the repository root, prepare the lab.

```bash
bash scripts/start-at.sh 9
source scripts/common.sh
require_context
```

Expected (illustrative): required starting resources become ready.

2. Run the main demo.

```bash
bash lessons/09-applicationsets/run.sh
```

Expected: the lab resources are applied. The exact text depends on the tool versions.

3. Inspect the result.

```bash
k -n argocd get applicationset,applications
k -n kust-prod get deploy hello
k -n argocd get app hello-dev -o jsonpath='{.metadata.ownerReferences[0].kind}'
```

Expected (illustrative): two Synced/Healthy apps and an ApplicationSet owner; prod has three replicas.

4. Verify the result.

```bash
make verify LESSON=9
```

Expected: PASS for each required check. No real cluster run is recorded yet.

## Break it

1. Make a temporary copy of hello-appset.yaml, change the template variable from .env to .missing, and apply it. The missingkey=error setting reports a template error. Restore hello-appset.yaml.
2. Existing hand-made Application: remove the set, apply Video 8 hello-dev.yaml, then attempt the set. Compare owner references. Delete the hand-made Application before the set takes ownership.

## Experiments

- Add a local staging overlay:

```bash
cp -R .cache/gitops-delivery/apps/hello/overlays/dev .cache/gitops-delivery/apps/hello/overlays/stg
sed 's/kust-dev/kust-stg/g;s/hello-dev.localhost/hello-stg.localhost/g' .cache/gitops-delivery/apps/hello/overlays/dev/kustomization.yaml > .cache/gitops-delivery/apps/hello/overlays/stg/kustomization.yaml
git -C .cache/gitops-delivery add apps/hello/overlays/stg
git -C .cache/gitops-delivery commit -m "feat: add staging"
bash scripts/gitops-lab.sh publish
k apply -f lessons/09-applicationsets/hello-git-appset.yaml
k -n argocd get apps
```

- Remove staging using `git -C .cache/gitops-delivery revert --no-edit HEAD` and republish; observe the Git generator delete its Application.
- Inspect the dev owner reference again; reapply the list generator file to restore the baseline.

## Cleanup

Stop any terminal watches/port-forwards you started. Restore the baseline:

```bash
bash lessons/09-applicationsets/cleanup.sh
```

For a clean independent lab, `make clean` removes only ai-platform; it destroys local cluster state.

## Troubleshooting

- For the first failure, see the first Break it case above.
- For the second failure, see the second Break it case above.
- If a Git directory is not detected, check the published revision and path glob; discovery is not instant.

## Next video

[Video 10](../10-progressive-delivery-rollouts/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
