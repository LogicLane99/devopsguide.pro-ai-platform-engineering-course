#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k -n argocd delete application hello-rollout --ignore-not-found
k delete ns kust-rollout --ignore-not-found
