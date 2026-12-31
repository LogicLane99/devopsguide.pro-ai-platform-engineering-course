# Video 10 — Progressive Delivery with Argo Rollouts

Module: 2: GitOps and delivery | Level: Intermediate | Estimated length: 15 minutes

Watch: [Video 10](https://youtu.be/IJmu47eNV_U) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: implemented — cluster testing pending.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; ARGOCD=v3.6.7; ROLLOUTS=v1.11.0; NGINX=1.30.7-alpine; CURL_IMAGE=8.24.0; date=not run

All command output descriptions are **illustrative output** until a recorded kind run. Run the commands on your lab to reproduce outcomes.

## Goal and builds on

Goal: Release a new version to a few pods first, check it, then roll it out. Abort if it looks bad.

Builds on: the hello app and the Argo CD setup from Videos 5, 8 and 9.

## Prerequisites and starting state

Argo CD, local Git, Argo Rollouts controller and kubectl-argo-rollouts plugin matching versions.md. Setup seeds a separate kust-rollout namespace to avoid sharing Service selectors with Video 8.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Lesson guide |
| [cleanup.sh](cleanup.sh) | Restore starting state |
| [git-source/apps/rollout/analysis.yaml](git-source/apps/rollout/analysis.yaml) | Example or source-derived configuration |
| [git-source/apps/rollout/kustomization.yaml](git-source/apps/rollout/kustomization.yaml) | Example or source-derived configuration |
| [git-source/apps/rollout/rollout.yaml](git-source/apps/rollout/rollout.yaml) | Example or source-derived configuration |
| [git-source/apps/rollout/service.yaml](git-source/apps/rollout/service.yaml) | Example or source-derived configuration |
| [hello-rollout.yaml](hello-rollout.yaml) | Example or source-derived configuration |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Prepare starting cluster state |
| [verify.sh](verify.sh) | Check real state; nonzero on failure |

## Steps

1. From the repository root, prepare the lab.

```bash
bash scripts/start-at.sh 10
source scripts/common.sh
require_context
```

Expected (illustrative): required starting resources become ready.

2. Run the main demo.

```bash
bash lessons/10-progressive-delivery-rollouts/run.sh
```

Expected: the lab resources are applied. The exact text depends on the tool versions.

3. Inspect the result.

```bash
k -n kust-rollout get rollout,svc,analysistemplate
kubectl argo rollouts --context kind-ai-platform get rollout hello -n kust-rollout
```

Expected (illustrative): five available stable replicas. For a new release edit the annotation course.dev/revision in .cache/gitops-delivery/apps/rollout/rollout.yaml (v1 to v2), then commit and publish:

```bash
git -C .cache/gitops-delivery add apps/rollout
git -C .cache/gitops-delivery commit -m "feat: release hello v2"
bash scripts/gitops-lab.sh publish
k -n argocd annotate app hello-rollout argocd.argoproj.io/refresh=hard --overwrite
kubectl argo rollouts --context kind-ai-platform get rollout hello -n kust-rollout --watch
```

Stop watch with Ctrl-C after the indefinite pause. In another terminal:

```bash
kubectl argo rollouts --context kind-ai-platform promote hello -n kust-rollout
```

Expected: the inline analysis probes the canary service, then 60% for 30 seconds, then stable. The revision annotation triggers a new ReplicaSet without requiring an obsolete image.

4. Verify the result.

```bash
make verify LESSON=10
```

Expected: PASS for each required check. No real cluster run is recorded yet.

## Break it

1. Canary paused: a pause without duration is intentional. Promote or abort with `kubectl argo rollouts --context kind-ai-platform abort hello -n kust-rollout`, then revert and publish the Git change.
2. Mixed selectors: do not run a Deployment with app=hello alongside this Rollout in kust-rollout. Inspect `k -n kust-rollout get deploy,rollout,svc`; remove the duplicate workload after confirming ownership.

## Experiments

- Watch a new release as above.
- Run `kubectl argo rollouts --context kind-ai-platform dashboard` locally with the plugin installed.
- In the practice repo change the AnalysisTemplate URL to a nonexistent service and the rollout revision annotation; commit/publish, promote, and observe a failed AnalysisRun. Revert the experiment commit and publish to recover. Never bypass an unsuccessful analysis to promote production traffic.

## Cleanup

Stop any terminal watches/port-forwards you started. Restore the baseline:

```bash
bash lessons/10-progressive-delivery-rollouts/cleanup.sh
```

For a clean independent lab, `make clean` removes only ai-platform; it destroys local cluster state.

## Troubleshooting

- For the first failure, see the first Break it case above.
- For the second failure, see the second Break it case above.
- If rollout health is Degraded, inspect AnalysisRun and Job events with `k -n kust-rollout get analysisruns,jobs`.

## Next video

[Video 11](../11-platform-golden-paths/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
