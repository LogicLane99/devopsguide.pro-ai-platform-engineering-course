# Consolidated course reconstruction

Date: 2026-12-20.

## Delivered

37 lesson folders, guides, verification scripts, model serving and infrastructure
examples, bootstrap, course docs, GitOps app-of-apps, team request, and CI.

## Validation and limits

**No lessons were run on a real kind cluster.**
Docker, kind, kubectl, Helm, kubeconform and other tools were absent. Full lint,
Helm rendering, actual CRD validation and real request/scale/restore tests remain
release gates. No illustrative terminal output is presented as a real run.

All lessons carry a date of not run. Manual labs include CPU model workloads,
GPU references, large observability stacks and paid/external services. Verify
scripts test actual state when run, with deliberately limited assertions; an
object existing is not proof of functionality.

## Open work before public release

- Render and verify all pinned charts and CRDs; add their exact schemas to lint.
- Run every lesson on clean kind, capture output, test actual API, traces, autoscaling.
- Pin immutable model revision; verify image architecture and dependency versions.
- Wire EPP, global token/Redis limits, gateway trace exporter, Kyverno signature
  policy, MCP deployment and optional graph scaling/secret resources.
- Verify backup restores volume bytes, not just metadata; exercise SLOs and cost.
- Replace repository account placeholder in CI badge and root app URLs.

## Publish only after review

From inside the repository:

```bash
git status
gh auth login
gh repo create ai-platform-course --public --source=. --push
```

Suggested description: Build an internal AI platform on Kubernetes, one lab at
a time. Topics: kubernetes, platform-engineering, gitops, ai-platform, kserve,
kro, argocd, envoy-gateway, observability, devops. Enable Discussions. Protect
main: require pull requests, successful lint and kind checks, and reviewer
approval. Do not require unconfigured paid or self-hosted jobs.

Review the lesson guides and repository issues for current follow-up work.
