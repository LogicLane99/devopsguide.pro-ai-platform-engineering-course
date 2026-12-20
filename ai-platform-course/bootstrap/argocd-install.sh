#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../scripts/common.sh"
require_context
version="$(pin ARGOCD)"
k create namespace argocd --dry-run=client -o yaml | k apply -f -
k apply --server-side --force-conflicts -n argocd \
  -f "https://raw.githubusercontent.com/argoproj/argo-cd/${version}/manifests/install.yaml"
k wait --for=condition=Established crd/applications.argoproj.io --timeout=180s
k -n argocd rollout status deployment/argocd-server --timeout=5m
k -n argocd rollout status deployment/argocd-repo-server --timeout=5m
k -n argocd rollout status statefulset/argocd-application-controller --timeout=5m
