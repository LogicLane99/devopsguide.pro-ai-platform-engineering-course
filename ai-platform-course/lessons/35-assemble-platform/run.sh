#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
bash "$COURSE_ROOT/scripts/publish-platform.sh"
k -n argocd get applications
k wait --for=condition=Established crd/modelendpoints.platform.example.com --timeout=10m
k -n team-a wait --for=condition=Ready modelendpoint/qwen-chat --timeout=25m
