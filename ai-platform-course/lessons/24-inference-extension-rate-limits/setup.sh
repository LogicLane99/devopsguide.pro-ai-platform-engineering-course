#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
bash "$COURSE_ROOT/lessons/22-envoy-gateway/setup.sh"
bash "$COURSE_ROOT/lessons/22-envoy-gateway/run.sh"
