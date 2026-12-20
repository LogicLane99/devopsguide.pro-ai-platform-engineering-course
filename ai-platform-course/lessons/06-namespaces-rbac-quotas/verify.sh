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
allowed() { [[ "$(k auth can-i create deployments --as=jane --as-group=team-a-devs -n team-a)" == yes ]]; }
denied() { local answer; answer=$(k auth can-i "$@" --as=jane --as-group=team-a-devs 2>/dev/null || true); [[ "$answer" == no ]]; }
quota() { [[ "$(k -n team-a get resourcequota team-quota -o jsonpath='{.spec.hard.pods}')" == 10 ]]; }
limited() {
  for ((i=0;i<60;i++)); do
    local used desired
    used=$(k -n team-a get resourcequota team-quota -o jsonpath='{.status.used.pods}')
    desired=$(k -n team-a get deploy web -o jsonpath='{.spec.replicas}')
    [[ "$used" == 10 && "$desired" == 12 ]] && return 0
    sleep 2
  done
  return 1
}
check 'team A can create deployments' allowed
check 'team A cannot create deployments in B' denied create deployments -n team-b
check 'team A cannot read secrets' denied get secrets -n team-a
check 'team A cannot delete namespace' denied delete namespaces
check 'quota limit is ten' quota
check 'twelve desired, ten permitted' limited
exit "$fail"
