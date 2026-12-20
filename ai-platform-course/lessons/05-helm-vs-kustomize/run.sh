#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
helm lint "$here/helm/hello"
helm upgrade --install hello-dev "$here/helm/hello" -n helm-dev --kube-context "$COURSE_CONTEXT" -f "$here/helm/hello/values-dev.yaml" --wait --timeout 3m
k apply -k "$here/kustomize/overlays/prod"
k -n kust-prod rollout status deploy/hello --timeout=180s
