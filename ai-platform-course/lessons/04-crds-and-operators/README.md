# Video 4 — CRDs and Operators, Explained

Module: 1: Foundation | Level: Basic | Estimated length: 15 minutes

Watch: [Video 4](https://youtu.be/41nY27C0Djs) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: implemented — cluster testing pending.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; date=not run

All command output descriptions are **illustrative output** until a recorded kind run. Run the commands on your lab to reproduce outcomes.

## Goal and builds on

Goal: Teach Kubernetes a new kind of object, then run a controller that acts on it.

Builds on: earlier lessons in the course map.

## Prerequisites and starting state

Ready kind cluster; local Bash and Python. Setup creates the Greeting CRD and lab4 namespace, but no Greeting.

## Files in this folder

| File | What it does |
| --- | --- |
| [00-namespace.yaml](00-namespace.yaml) | Example or source-derived configuration |
| [01-greeting-crd.yaml](01-greeting-crd.yaml) | Example or source-derived configuration |
| [README.md](README.md) | Lesson guide |
| [cleanup.sh](cleanup.sh) | Restore starting state |
| [controller/controller.sh](controller/controller.sh) | Example or source-derived configuration |
| [examples/welcome.yaml](examples/welcome.yaml) | Example or source-derived configuration |
| [invalid/bad-greeting.yaml](invalid/bad-greeting.yaml) | Example or source-derived configuration |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Prepare starting cluster state |
| [verify.sh](verify.sh) | Check real state; nonzero on failure |

## Steps

1. From the repository root, prepare the lab.

```bash
bash scripts/start-at.sh 4
source scripts/common.sh
require_context
```

Expected (illustrative): required starting resources become ready.

2. Run the main demo.

```bash
bash lessons/04-crds-and-operators/run.sh
```

Expected: the lab resources are applied. The exact text depends on the tool versions.

3. Inspect the result.

Observe a custom object before a controller runs:

```bash
k apply -f lessons/04-crds-and-operators/examples/welcome.yaml
k -n lab4 get greetings,configmaps
bash lessons/04-crds-and-operators/controller/controller.sh --once
k -n lab4 get cm greeting-welcome -o jsonpath='{.data.text}'
```

Expected (illustrative): two lines of the configured greeting. To continuously reconcile, run the controller without --once in a separate terminal; stop with Ctrl-C.

4. Verify the result.

```bash
make verify LESSON=4
```

Expected: PASS for each required check. No real cluster run is recorded yet.

## Break it

1. The CRD is absent on a new cluster. Applying examples/welcome.yaml before setup gives "no matches for kind". Run setup to establish the CRD.
2. Greeting exists but ConfigMap is missing: stop the controller, delete the child, and run the loop again.

```bash
k -n lab4 delete cm greeting-welcome
k -n lab4 get greeting welcome
bash lessons/04-crds-and-operators/controller/controller.sh --once
```

## Experiments

```bash
k -n lab4 patch greeting welcome --type=merge -p '{"spec":{"message":"Updated"}}'
bash lessons/04-crds-and-operators/controller/controller.sh --once
k -n lab4 get cm greeting-welcome -o jsonpath='{.data.text}'
k -n lab4 delete greeting welcome
k -n lab4 get cm greeting-welcome
k apply --dry-run=server -f lessons/04-crds-and-operators/invalid/bad-greeting.yaml
```

Expected: updated data, garbage-collected ConfigMap (may take a moment), and admission rejection for repeat=9. Rerun run.sh to restore.

## Cleanup

Stop any terminal watches/port-forwards you started. Restore the baseline:

```bash
bash lessons/04-crds-and-operators/cleanup.sh
```

For a clean independent lab, `make clean` removes only ai-platform; it destroys local cluster state.

## Troubleshooting

- For the first failure, see the first Break it case above.
- For the second failure, see the second Break it case above.
- If the loop stops, run it interactively and inspect the error; it is intentionally scoped to lab4.

## Next video

[Video 5](../05-helm-vs-kustomize/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
