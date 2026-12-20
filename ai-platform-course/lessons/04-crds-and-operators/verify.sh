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
correct_text() { [[ "$(k -n lab4 get cm greeting-welcome -o jsonpath='{.data.text}')" == $'Hello from a custom resource\nHello from a custom resource' ]]; }
owner() { [[ "$(k -n lab4 get cm greeting-welcome -o jsonpath='{.metadata.ownerReferences[0].uid}')" == "$(k -n lab4 get greeting welcome -o jsonpath='{.metadata.uid}')" ]]; }
reject_bad() { local result; if result=$(k apply --dry-run=server -f "$here/invalid/bad-greeting.yaml" 2>&1); then return 1; fi; grep -Eqi 'repeat|maximum' <<<"$result"; }
check 'Greeting CRD established' k wait --for=condition=Established crd/greetings.course.devops-guide.pro --timeout=20s
check 'repeated text' correct_text
check 'owner UID matches' owner
check 'repeat 9 rejected' reject_bad
exit "$fail"
