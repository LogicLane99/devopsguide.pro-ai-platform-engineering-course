#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k apply -f "$here/examples/web.yaml"
k -n team-a get deploy web
k -n team-a describe quota team-quota
