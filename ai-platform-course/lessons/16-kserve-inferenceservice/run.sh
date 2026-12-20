#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k apply -f "$here/01-inferenceservice.yaml"
k -n team-a wait --for=condition=Ready inferenceservice/qwen-chat --timeout=25m
