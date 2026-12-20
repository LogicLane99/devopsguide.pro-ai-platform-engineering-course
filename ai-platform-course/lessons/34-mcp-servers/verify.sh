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
allowed() { [[ "$(k auth can-i list pods --as=system:serviceaccount:ai-tools:mcp-k8s-ro -n team-a)" == yes ]]; }
denied() { [[ "$(k auth can-i get secrets --as=system:serviceaccount:ai-tools:mcp-k8s-ro -n team-a)" == no ]] && [[ "$(k auth can-i create pods/exec --as=system:serviceaccount:ai-tools:mcp-k8s-ro -n team-a)" == no ]]; }
check "read access" allowed
check "secrets and exec denied" denied
exit "$fail"
