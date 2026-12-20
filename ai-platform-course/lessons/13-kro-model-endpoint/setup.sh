#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
bash "$COURSE_ROOT/lessons/12-kro-first-rgd/setup.sh"
# Do not let the earlier WebApp compete with the quota demonstration.
if k get crd webapps.kro.run >/dev/null 2>&1; then k -n team-a delete webapp hello --ignore-not-found; fi
