#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
bash "$COURSE_ROOT/lessons/08-argocd-install/setup.sh"
k create ns argo-rollouts --dry-run=client -o yaml | k apply -f -
k apply --server-side -n argo-rollouts -f "https://github.com/argoproj/argo-rollouts/releases/download/$(pin ROLLOUTS)/install.yaml"
k -n argo-rollouts rollout status deploy/argo-rollouts --timeout=180s
work="$COURSE_ROOT/.cache/gitops-delivery"
mkdir -p "$work/apps"
if [[ ! -d "$work/apps/rollout" ]]; then
  cp -R "$here/git-source/apps/rollout" "$work/apps/"
  git -C "$work" add apps/rollout
  git -C "$work" commit -qm 'feat: add canary rollout'
fi
bash "$COURSE_ROOT/scripts/gitops-lab.sh" publish
