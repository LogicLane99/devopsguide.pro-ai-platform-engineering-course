#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
k create namespace team-a --dry-run=client -o yaml | k apply -f -
k label namespace team-a team=team-a platform.example.com/gateway-access=true --overwrite
# Replace the deliberately tiny Video 6 limits only in the lab.
k -n team-a delete limitrange team-defaults --ignore-not-found
k -n team-a delete resourcequota team-quota --ignore-not-found
[[ "$(uname -m)" == x86_64 ]] || { echo 'CPU image requires amd64; use an amd64 lab host.'; exit 2; }
