#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
bash "$COURSE_ROOT/lessons/08-argocd-install/setup.sh"
# Clear the single hand-made Application before the generator takes ownership.
k -n argocd delete applicationset hello --ignore-not-found
k -n argocd delete application hello-dev hello-prod --ignore-not-found
