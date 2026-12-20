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
model_config() { [[ "$(k -n team-a get cm qwen-chat-config -o jsonpath='{.data.MODEL_NAME}')" == Qwen/Qwen2.5-0.5B-Instruct ]]; }
invalid_size() { local out; if out=$(k -n team-a patch modelendpoint qwen-chat --dry-run=server --type=merge -p '{"spec":{"size":"xl"}}' 2>&1); then return 1; fi; grep -Eqi 'size|unsupported' <<<"$out"; }
allowed() { [[ "$(k auth can-i create modelendpoints.platform.example.com --as=jane --as-group=team-a-devs -n team-a)" == yes ]]; }
check 'ModelEndpoint CRD established' k wait --for=condition=Established crd/modelendpoints.platform.example.com --timeout=30s
check 'endpoint ready' k -n team-a wait --for=condition=Ready modelendpoint/qwen-chat --timeout=90s
check 'deployment ready' k -n team-a rollout status deploy/qwen-chat --timeout=90s
check 'service created' k -n team-a get svc qwen-chat
check 'model config matches' model_config
check 'team A permitted' allowed
check 'unsupported size rejected' invalid_size
exit "$fail"
