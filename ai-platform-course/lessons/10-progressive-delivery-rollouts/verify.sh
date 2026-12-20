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
check 'rollouts controller available' k -n argo-rollouts rollout status deploy/argo-rollouts --timeout=120s
check 'rollout synced and healthy' bash "$COURSE_ROOT/scripts/wait-app.sh" hello-rollout
check 'rollout replicas available' k -n kust-rollout wait --for=jsonpath='{.status.availableReplicas}'=5 rollout/hello --timeout=120s
check 'canary health analysis exists' k -n kust-rollout get analysistemplate healthcheck
exit "$fail"
