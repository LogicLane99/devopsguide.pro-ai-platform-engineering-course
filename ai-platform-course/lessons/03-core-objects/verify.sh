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
page() { curl --fail --silent --show-error --max-time 10 -H 'Host: hello.localhost' http://127.0.0.1:8080/ | grep -Fq 'Hello from the ai-platform lab'; }
check 'deployment ready' k -n hello rollout status deployment/hello --timeout=90s
check 'backend service' k -n hello get svc hello
check 'Ingress host' k -n hello get ingress hello
check 'HTTP body through Traefik' page
exit "$fail"
