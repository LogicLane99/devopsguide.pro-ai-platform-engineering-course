#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
helm upgrade --install podinfo oci://ghcr.io/stefanprodan/charts/podinfo --version "$(pin PODINFO_CHART)" --kube-context "$COURSE_CONTEXT" -n demo --create-namespace --wait --timeout 5m
k -n demo get deploy,svc
