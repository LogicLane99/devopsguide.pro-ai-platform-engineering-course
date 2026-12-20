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
check 'Git server running' k -n argocd rollout status deploy/course-git --timeout=60s
check 'application synced and healthy' bash "$COURSE_ROOT/scripts/wait-app.sh" hello-dev
check 'hello deployment ready' k -n kust-dev rollout status deploy/hello --timeout=120s
same_revision() { [[ "$(git -C "$COURSE_ROOT/.cache/gitops-delivery" rev-parse HEAD)" == "$(k -n argocd get app hello-dev -o jsonpath='{.status.sync.revision}')" ]]; }
check 'Git revision matches' same_revision
exit "$fail"
