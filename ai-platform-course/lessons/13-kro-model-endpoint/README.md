# Video 13 — kro, Build a ModelEndpoint API

Module: 3: Platform API | Level: Intermediate | Estimated length: 25 minutes

Watch: [Video 13](https://youtu.be/uy9al5Udsf4) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: implemented — cluster testing pending.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; KRO=v0.9.4; KRO_CHART=0.9.4; NGINX=1.30.7-alpine; date=not run

All command output descriptions are **illustrative output** until a recorded kind run. Run the commands on your lab to reproduce outcomes.

## Goal and builds on

Goal: Turn the draft request from Video 11 into a real API. A model endpoint from one small YAML file.

Builds on: the draft request from Video 11 and the RGD skills from Video 12.

## Prerequisites and starting state

Video 12 controller and Video 6 team policy. Setup removes the earlier WebApp demonstration so quota is available. The endpoint is an nginx stand-in, not a chat model.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Lesson guide |
| [cleanup.sh](cleanup.sh) | Restore starting state |
| [qwen-chat.yaml](qwen-chat.yaml) | Example or source-derived configuration |
| [rbac/modelendpoint-access.yaml](rbac/modelendpoint-access.yaml) | Example or source-derived configuration |
| [rgd/modelendpoint-rgd.yaml](rgd/modelendpoint-rgd.yaml) | Example or source-derived configuration |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Prepare starting cluster state |
| [verify.sh](verify.sh) | Check real state; nonzero on failure |

## Steps

1. From the repository root, prepare the lab.

```bash
bash scripts/start-at.sh 13
source scripts/common.sh
require_context
```

Expected (illustrative): required starting resources become ready.

2. Run the main demo.

```bash
bash lessons/13-kro-model-endpoint/run.sh
```

Expected: the lab resources are applied. The exact text depends on the tool versions.

3. Inspect the result.

```bash
k get rgd modelendpoint -o wide
k explain modelendpoint.spec
k -n team-a get modelendpoint qwen-chat -o yaml
k -n team-a port-forward svc/qwen-chat 8000:80
```

In another terminal:

```bash
curl --fail http://127.0.0.1:8000/
```

Expected (illustrative): HTML describes the stand-in. The model artifact value is available in the generated ConfigMap; real inference starts in Video 15.

4. Verify the result.

```bash
make verify LESSON=13
```

Expected: PASS for each required check. No real cluster run is recorded yet.

## Break it

1. Large size exceeds the 500m CPU LimitRange. Patch size large, inspect Pod admission events, restore small:

```bash
k -n team-a patch modelendpoint qwen-chat --type=merge -p '{"spec":{"size":"large"}}'
k -n team-a get events --field-selector reason=FailedCreate
k -n team-a patch modelendpoint qwen-chat --type=merge -p '{"spec":{"size":"small","replicas":2}}'
```

2. Invalid enum: `k -n team-a patch modelendpoint qwen-chat --type=merge --dry-run=server -p '{"spec":{"size":"xl"}}'`. Expect admission rejection before scheduling.

## Experiments

```bash
k -n team-a patch modelendpoint qwen-chat --type=merge -p '{"spec":{"size":"medium","replicas":2}}'
k -n team-a get modelendpoint qwen-chat -o yaml
k explain modelendpoint.spec
k -n team-a patch modelendpoint qwen-chat --type=merge -p '{"spec":{"size":"medium","replicas":5}}'
k -n team-a describe quota team-quota
k -n team-a patch modelendpoint qwen-chat --type=merge -p '{"spec":{"size":"small","replicas":2}}'
```

The 5-replica medium request exceeds quota. The API accepts a valid size but Pod creation is limited. To evolve the API, test adding an optional defaulted field in a disposable RGD, never change the type of a live field.

## Cleanup

Stop any terminal watches/port-forwards you started. Restore the baseline:

```bash
bash lessons/13-kro-model-endpoint/cleanup.sh
```

For a clean independent lab, `make clean` removes only ai-platform; it destroys local cluster state.

## Troubleshooting

- For the first failure, see the first Break it case above.
- For the second failure, see the second Break it case above.
- If the endpoint is not Ready, describe the instance first; check quota, and verify the controller can manage children.

## Next video

[Video 14](../14-kro-vs-crossplane-vs-terraform/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
