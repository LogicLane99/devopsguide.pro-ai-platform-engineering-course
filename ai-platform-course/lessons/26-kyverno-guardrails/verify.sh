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
check "guardrail policy exists" k get validatingpolicy require-queue-label
allowed() { k apply --dry-run=server -f "$here/examples/job-ok.yaml"; }
denied() { local output; if output=$(k apply --dry-run=server -f "$here/examples/job-bad.yaml" 2>&1); then return 1; fi; grep -Eqi "queue-label|queue label" <<<"$output"; }
check "valid job allowed" allowed
check "missing label denied" denied
exit "$fail"
