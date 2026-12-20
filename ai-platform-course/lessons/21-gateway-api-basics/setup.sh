#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
k apply --server-side -f "https://github.com/kubernetes-sigs/gateway-api/releases/download/$(pin GATEWAY_API)/standard-install.yaml"
k apply -f "$here/00-namespaces.yaml"
