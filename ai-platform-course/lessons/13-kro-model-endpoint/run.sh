#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k apply -f "$here/rgd/modelendpoint-rgd.yaml"
k wait --for=condition=Established crd/modelendpoints.platform.example.com --timeout=180s
k apply -f "$here/rbac/modelendpoint-access.yaml"
k apply --dry-run=server -f "$here/qwen-chat.yaml"
k apply -f "$here/qwen-chat.yaml"
k -n team-a wait --for=condition=Ready modelendpoint/qwen-chat --timeout=180s
