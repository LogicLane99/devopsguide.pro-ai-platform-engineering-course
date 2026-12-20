#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k -n argocd delete application hello-dev --ignore-not-found
k delete namespace kust-dev --ignore-not-found
# Keep Argo CD and the local Git source for Video 9.
