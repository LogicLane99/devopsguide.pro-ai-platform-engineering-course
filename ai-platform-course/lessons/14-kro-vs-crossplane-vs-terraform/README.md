# Video 14 — kro vs Crossplane vs Terraform

Module: 3: Platform API | Level: Intermediate | Estimated length: 20 minutes

Watch: [Video 14](https://youtu.be/lX0cVDahMKY) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: implemented — cluster testing pending.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; KRO=v0.9.4; date=not run

All command output descriptions are **illustrative output** until a recorded kind run. Run the commands on your lab to reproduce outcomes.

## Goal and builds on

Goal: Three tools, three jobs. When to choose each, and how they fit together.

Builds on: the kro RGDs from Videos 12 and 13, and the platform design from Video 11.

## Prerequisites and starting state

Conceptual lesson. No Terraform, OpenTofu, or Crossplane install is required. Optionally keep Video 13 endpoint running.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Lesson guide |
| [decision.md](decision.md) | Example or source-derived configuration |
| [examples/crossplane.yaml.example](examples/crossplane.yaml.example) | Example or source-derived configuration |
| [examples/terraform.tf.example](examples/terraform.tf.example) | Example or source-derived configuration |
| [verify.sh](verify.sh) | Check real state; nonzero on failure |

## Steps

1. From the repository root, review the notes and example.

Read decision.md and examples. Terraform/OpenTofu provision infrastructure with plans and state; Crossplane reconciles external infrastructure through a control plane; kro composes Kubernetes graph resources. Use one owner per object.

```bash
cat lessons/14-kro-vs-crossplane-vs-terraform/decision.md
make verify LESSON=14
```

The example suffixes are intentional: these snippets are reference shapes, not runnable provisioners.

## Break it

- Two owners: if Terraform and kro both manage the same Service, each can overwrite the other. Pick one owner. Do not provision cloud resources for this experiment.
- Crossplane version mismatch: v2 namespaced XRs differ from legacy claim tutorials. Check the exact provider API and schema before applying.

## Experiments

1. Optional live experiment (Video 13 running): `k -n team-a delete svc qwen-chat`, then `k -n team-a wait --for=create svc/qwen-chat --timeout=120s`; kro restores it.
2. Imagine Terraform's plan on the same drift; without apply, it would not continuously reconcile. Do not run incomplete Terraform.
3. Add a real team job to decision.md and select the owner.

## Cleanup

No cluster resources are created by this conceptual lesson. Restore only changes you made to the draft/notes.

## Troubleshooting

- For the first failure, see the first Break it case above.
- For the second failure, see the second Break it case above.
- If ownership is unclear, inspect controller owner references and document the desired owner before any change.

## Next video

[Video 15](../15-vllm-cpu-basics/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
