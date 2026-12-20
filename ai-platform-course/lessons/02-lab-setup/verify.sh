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
check 'both nodes ready' k wait nodes --all --for=condition=Ready --timeout=60s
check 'control plane exists' k get node ai-platform-control-plane
check 'worker exists' k get node ai-platform-worker
check 'podinfo available' k -n demo rollout status deployment/podinfo --timeout=90s
check 'podinfo service' k -n demo get svc podinfo
exit "$fail"
