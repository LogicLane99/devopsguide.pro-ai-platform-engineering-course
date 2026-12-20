#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k apply -f "$here/hello-appset.yaml"
for app in hello-dev hello-prod; do bash "$COURSE_ROOT/scripts/wait-app.sh" "$app"; done
