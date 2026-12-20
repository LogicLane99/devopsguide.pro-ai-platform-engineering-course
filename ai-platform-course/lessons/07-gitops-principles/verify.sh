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
work="$COURSE_ROOT/.cache/gitops-practice"
check 'Git history exists' git -C "$work" log -1
check 'render cluster' k kustomize "$work/clusters/dev"
check 'live state matches Git' k diff -k "$work/clusters/dev"
exit "$fail"
