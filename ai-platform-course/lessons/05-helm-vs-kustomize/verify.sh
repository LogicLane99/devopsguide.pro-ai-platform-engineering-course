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
replicas() { [[ "$(k -n "$1" get deploy "$2" -o jsonpath='{.spec.replicas}')" == "$3" ]]; }
check 'Helm lint' helm lint "$here/helm/hello"
check 'Helm workload ready' k -n helm-dev rollout status deploy/hello-dev --timeout=90s
check 'Helm dev two replicas' replicas helm-dev hello-dev 2
check 'Kustomize prod ready' k -n kust-prod rollout status deploy/hello --timeout=90s
check 'Kustomize prod three replicas' replicas kust-prod hello 3
exit "$fail"
