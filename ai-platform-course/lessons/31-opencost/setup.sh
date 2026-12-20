#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
helm upgrade --install kube-prometheus-stack oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack --version "$(pin PROMETHEUS_STACK)" -n monitoring --create-namespace --wait --timeout 15m -f "$COURSE_ROOT/lessons/28-prometheus-grafana/monitoring-values.yaml"
helm repo add opencost https://opencost.github.io/opencost-helm-chart --force-update
helm upgrade --install opencost opencost/opencost --version "$(pin OPENCOST_CHART)" -n opencost --create-namespace --wait --timeout 15m -f "$here/opencost-values.yaml"
