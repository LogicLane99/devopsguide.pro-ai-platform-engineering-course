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
allowed() { [[ "$(k auth can-i create webapps.kro.run --as=jane --as-group=team-a-devs -n team-a)" == yes ]]; }
reject() { local out; if out=$(k -n team-a patch webapp hello --dry-run=server --type=merge -p '{"spec":{"replicas":6}}' 2>&1); then return 1; fi; grep -Eqi 'replicas|maximum' <<<"$out"; }
check 'WebApp CRD established' k wait --for=condition=Established crd/webapps.kro.run --timeout=30s
check 'instance Ready' k -n team-a wait --for=condition=Ready webapp/hello --timeout=90s
check 'deployment ready' k -n team-a rollout status deploy/hello --timeout=90s
check 'service and Ingress exist' k -n team-a get svc/hello ingress/hello
check 'team may create WebApp' allowed
check 'replicas 6 rejected' reject
exit "$fail"
