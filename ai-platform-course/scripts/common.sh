#!/usr/bin/env bash
# shellcheck shell=bash
# Shared helpers. Source this file from a course script.
COURSE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COURSE_CONTEXT=kind-ai-platform
export COURSE_ROOT COURSE_CONTEXT
require_context() {
  local current
  current="$(kubectl config current-context 2>/dev/null)" || {
    echo "No kubectl context. Run make cluster." >&2; return 1;
  }
  if [[ "$current" != "$COURSE_CONTEXT" ]]; then
    printf 'Refusing to use context %s; expected %s.\n' "$current" "$COURSE_CONTEXT" >&2
    return 1
  fi
}
# Always use the explicit lab context, even if another shell changes the default.
k() { kubectl --context "$COURSE_CONTEXT" "$@"; }
pin() { "$COURSE_ROOT/scripts/pin.sh" "$1"; }
