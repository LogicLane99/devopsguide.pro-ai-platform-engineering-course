#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k -n argocd delete applicationset hello --ignore-not-found
k -n argocd delete application hello-dev hello-prod hello-stg --ignore-not-found
k delete namespace kust-dev kust-prod kust-stg --ignore-not-found
