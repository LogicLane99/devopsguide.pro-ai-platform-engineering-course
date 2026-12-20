#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
helm repo add grafana https://grafana.github.io/helm-charts --force-update
helm upgrade --install tempo grafana/tempo --version "$(pin TEMPO_CHART)" -n monitoring --create-namespace --wait --timeout 15m -f "$here/tempo-values.yaml"
helm repo add open-telemetry https://open-telemetry.github.io/opentelemetry-helm-charts --force-update
helm upgrade --install otel-collector open-telemetry/opentelemetry-collector --version "$(pin OTEL_CHART)" -n monitoring --create-namespace --wait --timeout 15m -f "$here/collector-values.yaml"
