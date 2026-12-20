#!/usr/bin/env bash
set -uo pipefail
# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
fail=0
check_tool() {
  local tool=$1
  if command -v "$tool" >/dev/null; then printf 'PASS  %s installed\n' "$tool"
  else printf 'FAIL  %s missing\n' "$tool"; fail=1; fi
}
check_version() {
  local key=$1 label=$2 expected out
  shift 2
  expected="$(pin "$key")" || { fail=1; return; }
  if out=$("$@" 2>&1) && grep -Fq -- "$expected" <<< "$out"; then
    printf 'PASS  %s %s\n' "$label" "$expected"
  else
    printf 'FAIL  %s expected %s; got %s\n' "$label" "$expected" "$out"
    fail=1
  fi
}
for tool in docker kind kubectl helm git curl bash python3; do check_tool "$tool"; done
check_version DOCKER Docker docker version --format '{{.Server.Version}}'
check_version KIND kind kind version
check_version KUBERNETES kubectl kubectl version --client -o json
check_version HELM Helm helm version --short
if command -v argocd >/dev/null; then check_version ARGOCD ArgoCD argocd version --client --short
else echo 'INFO  argocd CLI absent (needed in delivery lessons)'; fi
if command -v velero >/dev/null; then check_version VELERO Velero velero version --client-only
else echo 'INFO  velero CLI absent (needed in lesson 36)'; fi
if command -v docker >/dev/null && docker info >/dev/null 2>&1; then
  docker info --format 'Docker CPUs={{.NCPU}} RAM bytes={{.MemTotal}}'
else echo 'FAIL  Docker daemon unavailable'; fail=1; fi
exit "$fail"
