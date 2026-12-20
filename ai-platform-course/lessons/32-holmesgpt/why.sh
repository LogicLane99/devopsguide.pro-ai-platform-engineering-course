#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
: "${OPENAI_API_KEY:?Set the key in your shell, never in Git}"
: "${HOLMES_MODEL:?Set your provider model identifier}"
: "${HOLMES_KUBECONFIG:?Set a separate read-only kubeconfig for the Holmes service account}"
KUBECONFIG="$HOLMES_KUBECONFIG" holmes ask "Why is qwen-chat in team-a unhealthy? Read only; give evidence, cause, next diagnostic." --model "$HOLMES_MODEL"
