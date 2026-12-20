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
check "AIGatewayRoute exists" k -n team-a get aigatewayroute qwen-chat
check "model ready" k -n team-a rollout status deploy/qwen-chat --timeout=30s
check "Gateway programmed" k -n gateway wait --for=condition=Programmed gateway/ai-gateway --timeout=30s
exit "$fail"
