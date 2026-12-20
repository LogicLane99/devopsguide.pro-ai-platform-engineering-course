#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k apply -k "$here/gitops/clusters/dev"
# The practice Git history is retained; delete .cache/gitops-practice only if you want to restart it.
