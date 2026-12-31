# Video 11 — Platform as a Product and Golden Paths

Module: 3: Platform API | Level: Basic | Estimated length: 15 minutes

Watch: [Video 11](https://youtu.be/RPNiSLw1wKQ) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: implemented — cluster testing pending.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; date=not run

All command output descriptions are **illustrative output** until a recorded kind run. Run the commands on your lab to reproduce outcomes.

## Goal and builds on

Goal: Module 3 starts. Stop thinking of the platform as tools. Start thinking of it as a product with users.

Builds on: everything in Modules 1 and 2. Videos 12 and 13 turn this design into a real API.

## Prerequisites and starting state

Conceptual lesson; no cluster required. Review Video 3 and GitOps concepts.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Lesson guide |
| [modelendpoint-draft.yaml](modelendpoint-draft.yaml) | Example or source-derived configuration |
| [verify.sh](verify.sh) | Check real state; nonzero on failure |

## Steps

1. From the repository root, review the notes and example.

Draw the path: developer request → platform API → controller → generated workload, Service, routing and observation. The draft exposes model, size and replicas; the platform owns image, memory, permissions and monitoring.

```bash
cat lessons/11-platform-golden-paths/modelendpoint-draft.yaml
wc -l lessons/11-platform-golden-paths/modelendpoint-draft.yaml
make verify LESSON=11
```

The draft is intentionally not applied until Video 13. The team label makes it slightly longer than the deck's ten-line aspiration.

## Break it

- Platform nobody uses: interview a developer and compare time-to-first-endpoint against a raw Deployment. Remove friction rather than tightening policy.
- API has too many fields: remove infrastructure choices from the draft. Expose typed sizes instead of container tuning.

## Experiments

1. Write one user story: As a developer, I want a model endpoint so I can test my application.
2. Count files in Video 5 kustomize/base and compare with the draft.
3. Draft one additional optional field only if the user story needs it; justify it.

## Cleanup

No cluster resources are created by this conceptual lesson. Restore only changes you made to the draft/notes.

## Troubleshooting

- For the first failure, see the first Break it case above.
- For the second failure, see the second Break it case above.
- If the request becomes an infrastructure template, move defaults behind the API.

## Next video

[Video 12](../12-kro-first-rgd/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
