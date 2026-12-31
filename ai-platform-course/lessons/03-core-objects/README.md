# Video 3 — Core Kubernetes Objects, Walked Through

Module: 1: Foundation | Level: Basic | Estimated length: 15 minutes

Watch: [Video 3](https://youtu.be/rGgGMm-uo4s) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: implemented — cluster testing pending.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; HELM=v4.3.3; TRAEFIK_CHART=43.3.1; NGINX=1.30.7-alpine; date=not run

All command output descriptions are **illustrative output** until a recorded kind run. Run the commands on your lab to reproduce outcomes.

## Goal and builds on

Goal: Deploy one small app and see how Deployment, Service, Ingress and ConfigMap fit together.

Builds on: earlier lessons in the course map.

## Prerequisites and starting state

Video 2 cluster and Helm. Setup installs Traefik on the control-plane node. Run from the repository root.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Lesson guide |
| [cleanup.sh](cleanup.sh) | Restore starting state |
| [controller/traefik-values.yaml](controller/traefik-values.yaml) | Example or source-derived configuration |
| [manifests/00-namespace.yaml](manifests/00-namespace.yaml) | Example or source-derived configuration |
| [manifests/01-configmap.yaml](manifests/01-configmap.yaml) | Example or source-derived configuration |
| [manifests/02-deployment.yaml](manifests/02-deployment.yaml) | Example or source-derived configuration |
| [manifests/03-service.yaml](manifests/03-service.yaml) | Example or source-derived configuration |
| [manifests/04-ingress.yaml](manifests/04-ingress.yaml) | Example or source-derived configuration |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Prepare starting cluster state |
| [verify.sh](verify.sh) | Check real state; nonzero on failure |

## Steps

1. From the repository root, prepare the lab.

```bash
bash scripts/start-at.sh 3
source scripts/common.sh
require_context
```

Expected (illustrative): required starting resources become ready.

2. Run the main demo.

```bash
bash lessons/03-core-objects/run.sh
```

Expected: the lab resources are applied. The exact text depends on the tool versions.

3. Inspect the result.

Inspect every layer:

```bash
k -n hello get configmap,deploy,pods,svc,ingress
k -n hello get endpointslices -l kubernetes.io/service-name=hello
curl --fail -H 'Host: hello.localhost' http://127.0.0.1:8080/
```

Expected (illustrative): two Ready replicas, endpoint addresses, HTML body containing Hello from the ai-platform lab.

4. Verify the result.

```bash
make verify LESSON=3
```

Expected: PASS for each required check. No real cluster run is recorded yet.

## Break it

1. Break the selector, then inspect the endpoints:

```bash
k -n hello patch svc hello --type=merge -p '{"spec":{"selector":{"app":"wrong"}}}'
k -n hello get endpointslices -l kubernetes.io/service-name=hello
k apply -f lessons/03-core-objects/manifests/03-service.yaml
```

Expected: no matching endpoints until selector restored.

2. Missing ConfigMap: delete it and restart the lab Deployment. Expect ContainerCreating or FailedMount. Restore and wait:

```bash
k -n hello delete cm hello-page
k -n hello rollout restart deploy/hello
k -n hello get events --sort-by=.lastTimestamp
k apply -f lessons/03-core-objects/manifests/01-configmap.yaml
k -n hello rollout status deploy/hello --timeout=180s
```

## Experiments

```bash
k -n hello delete pods -l app=hello
k -n hello scale deploy hello --replicas=3
k -n hello patch cm hello-page --type=merge -p '{"data":{"index.html":"<h1>Updated</h1>"}}'
k -n hello get pods
```

The Deployment replaces Pods, a third replica joins the Service, and projected files eventually refresh. Restore with run.sh.

## Cleanup

Stop any terminal watches/port-forwards you started. Restore the baseline:

```bash
bash lessons/03-core-objects/cleanup.sh
```

For a clean independent lab, `make clean` removes only ai-platform; it destroys local cluster state.

## Troubleshooting

- For the first failure, see the first Break it case above.
- For the second failure, see the second Break it case above.
- If the host request fails, inspect `k -n traefik get pods -o wide` and the localhost port mapping.

## Next video

[Video 4](../04-crds-and-operators/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
