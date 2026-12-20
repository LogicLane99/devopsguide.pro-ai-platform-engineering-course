#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k apply -f "$here/01-stand-in.yaml"
k -n gateway wait --for=condition=Programmed gateway/ai-gateway --timeout=5m
