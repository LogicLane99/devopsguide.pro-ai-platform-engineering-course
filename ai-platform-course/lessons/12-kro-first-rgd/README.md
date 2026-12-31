# Video 12 — kro, Your First ResourceGraphDefinition

Module: 3: Platform API | Level: Intermediate | Estimated length: 25 minutes

Watch: [Video 12](https://youtu.be/XJ1Dqjxctls) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: implemented — cluster testing pending.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; HELM=v4.3.3; KRO=v0.9.4; KRO_CHART=0.9.4; NGINX=1.30.7-alpine; date=not run

All command output descriptions are **illustrative output** until a recorded kind run. Run the commands on your lab to reproduce outcomes.

## Goal and builds on

Goal: Turn one small request into a Deployment, a Service and an Ingress. Your first custom platform API.

Builds on: the thin API from Video 11, the team namespaces from Video 6 and GitOps from Videos 7 to 9.

## Prerequisites and starting state

Team policy from Video 6 and kro controller; setup installs both. Start with no other team-a demo workloads. The pinned chart uses 0.9.4 SimpleSchema.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Lesson guide |
| [cleanup.sh](cleanup.sh) | Restore starting state |
| [rbac/webapp-access.yaml](rbac/webapp-access.yaml) | Example or source-derived configuration |
| [rgd/webapp.yaml](rgd/webapp.yaml) | Example or source-derived configuration |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Prepare starting cluster state |
| [teams/team-a/apps/hello.yaml](teams/team-a/apps/hello.yaml) | Example or source-derived configuration |
| [verify.sh](verify.sh) | Check real state; nonzero on failure |

## Steps

1. From the repository root, prepare the lab.

```bash
bash scripts/start-at.sh 12
source scripts/common.sh
require_context
```

Expected (illustrative): required starting resources become ready.

2. Run the main demo.

```bash
bash lessons/12-kro-first-rgd/run.sh
```

Expected: the lab resources are applied. The exact text depends on the tool versions.

3. Inspect the result.

```bash
k get rgd webapp -o wide
k get crd webapps.kro.run
k -n team-a get webapp hello
k -n team-a get deploy,svc,ingress
```

Expected (illustrative): Active graph, Ready instance and three generated resources. Ingress requires the controller from Video 3 to serve external traffic.

4. Verify the result.

```bash
make verify LESSON=12
```

Expected: PASS for each required check. No real cluster run is recorded yet.

## Break it

1. In a disposable copy of the RGD, change an expression to reference a missing field. Apply that copy (with a different RGD name and generated Kind to avoid conflict), inspect status, and delete the invalid RGD.
2. CEL inside a longer string must return string: use string(schema.spec.replicas) rather than a bare integer when constructing a name. Inspect `k describe rgd webapp` and restore the working file.

## Experiments

```bash
k -n team-a delete svc hello
k -n team-a wait --for=create svc/hello --timeout=120s
k -n team-a patch webapp hello --type=merge --dry-run=server -p '{"spec":{"replicas":6}}'
k -n team-a delete webapp hello
k -n team-a get deploy,svc,ingress
```

Expected: service recreated, invalid replicas rejected, children removed after deleting the parent. Run run.sh to restore.

## Cleanup

Stop any terminal watches/port-forwards you started. Restore the baseline:

```bash
bash lessons/12-kro-first-rgd/cleanup.sh
```

For a clean independent lab, `make clean` removes only ai-platform; it destroys local cluster state.

## Troubleshooting

- For the first failure, see the first Break it case above.
- For the second failure, see the second Break it case above.
- If CRD is absent, inspect kro controller logs and RGD conditions before applying instances.

## Next video

[Video 13](../13-kro-model-endpoint/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
