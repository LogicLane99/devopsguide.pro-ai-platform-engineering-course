#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
helm repo add traefik https://traefik.github.io/charts --force-update
helm upgrade --install traefik traefik/traefik --version "$(pin TRAEFIK_CHART)" -n traefik --create-namespace --kube-context "$COURSE_CONTEXT" -f "$here/controller/traefik-values.yaml" --wait --timeout 5m
