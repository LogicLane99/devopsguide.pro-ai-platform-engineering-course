# Video 27 — Image Signing and SBOMs With Sigstore

Module: 6: Security | Level: Advanced | Estimated length: 25 minutes

Watch: [Video 27](https://youtu.be/6oMcfnE1i_Y) · [Full playlist](https://www.youtube.com/playlist?list=PLEhqBfmPLCDA)

Status: reconstructed — integration testing pending.
CI: manual-only — hardware, external dependency or long-running lab.

Tested with: KUBERNETES=v1.37.0; KIND=v0.33.0; KIND_NODE=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5; COSIGN=v3.1.7; SYFT=v1.58.0; NGINX=1.30.7-alpine; date=not run

**All expected output is illustrative.** No cluster execution has been recorded.

## Goal and builds on

Goal: Generate and inspect an SBOM; learn to verify signatures.

Builds on: [Video 26](../26-kyverno-guardrails/README.md). Review the course map for dependencies.

## Prerequisites and starting state

Syft and Cosign installed locally; registry access; no cluster needed.

Start from a clean disposable cluster when changing between incompatible labs. Never use a production context.

## Files in this folder

| File | What it does |
| --- | --- |
| [README.md](README.md) | Guide |
| [cleanup.sh](cleanup.sh) | Remove demonstration resources |
| [run.sh](run.sh) | Perform main demo |
| [setup.sh](setup.sh) | Arrange starting state |
| [verify.sh](verify.sh) | Actual check: exits nonzero on failure |

## Steps

1. From the repository root, prepare the starting state.

```bash
bash scripts/start-at.sh 27
```

Expected: prerequisites installed or a clear explanation for a conceptual lesson.

2. Run the lab.

```bash
bash lessons/27-sigstore-sbom/run.sh
```

Expected: resources applied or the local exercise completed.

3. Inspect and verify.

Run `cosign verify --certificate-identity "$SIGNING_IDENTITY" --certificate-oidc-issuer "$SIGNING_ISSUER" "$SIGNED_IMAGE"` after setting those variables to a digest-pinned image and trusted signer. No signing is performed automatically.

```bash
make verify LESSON=27
```

Expected: PASS for each relevant check. A failure exits nonzero; do not treat resource existence as proof of end-to-end behavior.

## Break it

Video 27, slide 18 (deck-derived; any terminal output is illustrative).
- No expected identity matched
- no matching signatures: none of the expected identities matched what was in the certificate # got subject: .../build.yml@refs/pull/12/merge
- Pin the exact subject you expect. A pull request or a tag run has a different subject than main.
- The signature is not found
- # signed a tag, then the tag moved # or: signed with Cosign 2, verified with 3 # no signatures found
- Sign and verify by digest. Pin the Cosign version in CI and in the cluster tools.
- Careful: the signing identity includes the branch or ref. Control which refs can run the signing workflow.
- 18

Only reproduce failures in the disposable lab. Deck commands may differ from the reconstructed files; inspect the current manifest and use the lab context. Correct the manifest and rerun verification.

## Experiments

Video 27, slide 17 (deck-derived; any terminal output is illustrative).
- Move the tag
- $ # sign by digest, verify   # push new content, same tag   # verify the tag again
- The old signature does not cover new content.
- Audit, then deny
- $ # run an unsigned image   kubectl get policyreport -A
- See the report, then the denial message.
- Trace a finding
- $ syft ... ; grype sbom:...
- Find the vulnerable package in the SBOM.
- Tip: always test the failing case. A gate you never saw close might not be a gate.
- 17

## Cleanup

```bash
bash lessons/27-sigstore-sbom/cleanup.sh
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

[Video 28](../28-prometheus-grafana/README.md)

[Back to course map](../../docs/COURSE_MAP.md)
