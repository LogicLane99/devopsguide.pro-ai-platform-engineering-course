#!/usr/bin/env bash
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
fail=0
check() {
  local label=$1; shift
  if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$label"
  else printf 'FAIL  %s\n' "$label"; fail=1; fi
}
if ! require_context; then echo 'FAIL  lab context'; exit 1; fi
check "ServiceMonitor exists" k -n team-a get servicemonitor qwen-chat
check "PrometheusRule exists" k -n monitoring get prometheusrule model-endpoints
check "Prometheus server exists" k -n monitoring get svc kube-prometheus-stack-prometheus
exit "$fail"
