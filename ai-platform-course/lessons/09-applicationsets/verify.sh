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
owner() { [[ "$(k -n argocd get app "$1" -o jsonpath='{.metadata.ownerReferences[0].kind}')" == ApplicationSet ]]; }
replicas() { [[ "$(k -n kust-prod get deploy hello -o jsonpath='{.spec.replicas}')" == 3 ]]; }
check 'dev synced healthy' bash "$COURSE_ROOT/scripts/wait-app.sh" hello-dev
check 'prod synced healthy' bash "$COURSE_ROOT/scripts/wait-app.sh" hello-prod
check 'dev owned by ApplicationSet' owner hello-dev
check 'prod owned by ApplicationSet' owner hello-prod
check 'prod three replicas' replicas
exit "$fail"
