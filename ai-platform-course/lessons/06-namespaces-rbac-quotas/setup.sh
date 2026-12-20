#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
k apply -f "$here/rbac/"
for team in team-a team-b; do
  k apply -f "$here/teams/$team/00-namespace.yaml"
  k apply -f "$here/teams/$team/"
done
