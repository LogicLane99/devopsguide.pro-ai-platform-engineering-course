#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
require_context
app=${1:?Application name required}
k -n argocd wait --for=create "application/$app" --timeout=180s
k -n argocd wait --for=jsonpath='{.status.sync.status}'=Synced "application/$app" --timeout=300s
k -n argocd wait --for=jsonpath='{.status.health.status}'=Healthy "application/$app" --timeout=300s
