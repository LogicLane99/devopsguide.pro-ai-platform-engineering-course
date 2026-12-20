#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
work="$COURSE_ROOT/.cache/gitops-practice"
k apply -k "$work/clusters/dev"
k diff -k "$work/clusters/dev"
