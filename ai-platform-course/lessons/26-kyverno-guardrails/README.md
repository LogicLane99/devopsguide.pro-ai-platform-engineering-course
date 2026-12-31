# Video 26 — Kyverno Guardrails

Module: 6: Security | Level: Advanced | Estimated length: 25 minutes

Watch: [Video 26](https://youtu.be/SjdFiwnLSFE) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: isolated lab candidate.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; KYVERNO=v1.20.0; KYVERNO_CHART=3.10.0; BUSYBOX=1.37.0; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Observe audit mode and enforce the queue label for team jobs.

Builds on: [Video 25](../25-secrets/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Fresh kind; Video 6 namespace labels.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [01-require-queue-label.yaml](01-require-queue-label.yaml) | Configuration or supporting example |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [examples/job-bad.yaml](examples/job-bad.yaml) | Configuration or supporting example |
| [examples/job-ok.yaml](examples/job-ok.yaml) | Configuration or supporting example |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 26
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/26-kyverno-guardrails/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Audit first, then switch to Deny. The production capstone uses ValidatingPolicy rather than legacy ClusterPolicy.

```bash
make verify LESSON=26
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 26, slide 18 (deck-derived; any terminal output is illustrative).
- An old ClusterPolicy
- # apiVersion: kyverno.io/v1 # kind: ClusterPolicy # creating legacy policies is blocked in 1.20
- Rewrite it as a ValidatingPolicy, MutatingPolicy or GeneratingPolicy. Use the migration guide.
- A policy that blocks nothing
- # validationActions: [Audit] # or: the namespace selector matches nothing # the request is never evaluated
- Check validationActions and matchConstraints. Read the policy report to see whether it matched.
- Careful: a policy that exists but does nothing is the worst kind. Always test the failing example.
- 18

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 26, slide 17 (deck-derived; any terminal output is illustrative).
- Audit, then deny
- $ # audit: the Job succeeds   kubectl get policyreport -A   # deny: it is blocked
- Read the report. Then read the denial message.
- Try a literal secret
- $ # env: HF_TOKEN   #   value: hf_example
- Blocked. Fix it with secretKeyRef.
- Break a policy
- $ kyverno test .   # edit the policy, run again
- The failing example shows the change.
- Tip: every policy needs a passing example and a failing example, checked in CI.
- 17

## Cleanup

```bash
bash lessons/26-kyverno-guardrails/cleanup.sh
```

This removes the demo resources, not all installed controllers. To reset to a truly fresh lab, run `make clean` then the starting-state command; this deletes only the course cluster.

## Troubleshooting

| Symptom | First action |
| --- | --- |
| Wrong context | Run `kubectl config current-context`; use kind-ai-platform |
| API kind not recognized | Check controller installation and CRD establishment |
| Pending or not ready | Inspect pod events, requests, logs and controller status |
| Version mismatch | Consult versions.md and verify the pinned chart with Helm |

## Next video

[Video 27](../27-sigstore-sbom/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
