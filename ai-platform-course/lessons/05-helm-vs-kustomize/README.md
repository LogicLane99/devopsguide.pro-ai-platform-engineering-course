# Video 5 — Helm vs Kustomize, with Code

Module: 1: Foundation | Level: Basic | Estimated length: 15 minutes

Watch: [Video 5](https://youtu.be/f0jMQHY0K6s) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: implemented — cluster testing pending.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; HELM=v4.3.3; KUSTOMIZE=v5.8.1; NGINX=1.30.7-alpine; date=not run

All command output descriptions are **illustrative output** until a recorded kind run. Run the commands on your lab to reproduce outcomes.

## Goal and builds on

Goal: Package and customize the same app two ways, then decide which fits your platform.

Builds on: earlier lessons in the course map.

## Prerequisites and starting state

Kind cluster and Helm. Setup creates helm-dev and kust-prod; Traefik is optional for rendering and workload checks. See Video 3 for routing.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Lesson guide |
| [cleanup.sh](cleanup.sh) | Restore starting state |
| [helm/hello/Chart.yaml](helm/hello/Chart.yaml) | Example or source-derived configuration |
| [helm/hello/templates/configmap.yaml](helm/hello/templates/configmap.yaml) | Example or source-derived configuration |
| [helm/hello/templates/deployment.yaml](helm/hello/templates/deployment.yaml) | Example or source-derived configuration |
| [helm/hello/templates/ingress.yaml](helm/hello/templates/ingress.yaml) | Example or source-derived configuration |
| [helm/hello/templates/service.yaml](helm/hello/templates/service.yaml) | Example or source-derived configuration |
| [helm/hello/values-dev.yaml](helm/hello/values-dev.yaml) | Example or source-derived configuration |
| [helm/hello/values-prod.yaml](helm/hello/values-prod.yaml) | Example or source-derived configuration |
| [helm/hello/values.yaml](helm/hello/values.yaml) | Example or source-derived configuration |
| [kustomize/base/configmap.yaml](kustomize/base/configmap.yaml) | Example or source-derived configuration |
| [kustomize/base/deployment.yaml](kustomize/base/deployment.yaml) | Example or source-derived configuration |
| [kustomize/base/ingress.yaml](kustomize/base/ingress.yaml) | Example or source-derived configuration |
| [kustomize/base/kustomization.yaml](kustomize/base/kustomization.yaml) | Example or source-derived configuration |
| [kustomize/base/service.yaml](kustomize/base/service.yaml) | Example or source-derived configuration |
| [kustomize/overlays/dev/kustomization.yaml](kustomize/overlays/dev/kustomization.yaml) | Example or source-derived configuration |
| [kustomize/overlays/dev/replicas.yaml](kustomize/overlays/dev/replicas.yaml) | Example or source-derived configuration |
| [kustomize/overlays/prod/kustomization.yaml](kustomize/overlays/prod/kustomization.yaml) | Example or source-derived configuration |
| [kustomize/overlays/prod/replicas.yaml](kustomize/overlays/prod/replicas.yaml) | Example or source-derived configuration |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Prepare starting cluster state |
| [verify.sh](verify.sh) | Check real state; nonzero on failure |

## Steps

1. From the repository root, prepare the lab.

```bash
bash scripts/start-at.sh 5
source scripts/common.sh
require_context
```

Expected (illustrative): required starting resources become ready.

2. Run the main demo.

```bash
bash lessons/05-helm-vs-kustomize/run.sh
```

Expected: the lab resources are applied. The exact text depends on the tool versions.

3. Inspect the result.

```bash
helm template hello lessons/05-helm-vs-kustomize/helm/hello -f lessons/05-helm-vs-kustomize/helm/hello/values-prod.yaml | grep replicas
k kustomize lessons/05-helm-vs-kustomize/kustomize/overlays/prod | grep replicas
helm --kube-context kind-ai-platform -n helm-dev list
```

Expected (illustrative): both renders show three replicas; the live Helm dev release has two.

4. Verify the result.

```bash
make verify LESSON=5
```

Expected: PASS for each required check. No real cluster run is recorded yet.

## Break it

1. Missing Helm value: render with an empty image map using `helm template hello lessons/05-helm-vs-kustomize/helm/hello --set image=null`. Observe the template error (or invalid image); fix the values.
2. Kustomize patch mismatch: in a disposable copy of the kustomize folder, change replicas.yaml metadata.name to helo. Rendering fails; restore hello.

## Experiments

- Render prod without installing (see Steps).
- In the prod replicas.yaml, temporarily change three to four; run `k diff -k lessons/05-helm-vs-kustomize/kustomize/overlays/prod`. Restore the file afterwards.
- Perform a Helm upgrade and rollback:

```bash
helm --kube-context kind-ai-platform -n helm-dev upgrade hello-dev lessons/05-helm-vs-kustomize/helm/hello --reuse-values --set replicaCount=3
helm --kube-context kind-ai-platform -n helm-dev history hello-dev
helm --kube-context kind-ai-platform -n helm-dev rollback hello-dev 1 --wait
```

Rerun run.sh to restore the baseline dev values.

## Cleanup

Stop any terminal watches/port-forwards you started. Restore the baseline:

```bash
bash lessons/05-helm-vs-kustomize/cleanup.sh
```

For a clean independent lab, `make clean` removes only ai-platform; it destroys local cluster state.

## Troubleshooting

- For the first failure, see the first Break it case above.
- For the second failure, see the second Break it case above.
- For a Pod stuck Pending, inspect quota and scheduling events; check the rendered resources.

## Next video

[Video 6](../06-namespaces-rbac-quotas/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
