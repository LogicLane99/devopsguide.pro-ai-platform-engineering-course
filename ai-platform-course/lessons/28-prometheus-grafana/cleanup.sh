#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k delete -f "$here/04-dashboard.yaml" --ignore-not-found
k delete -f "$here/03-alerts.yaml" --ignore-not-found
k delete -f "$here/01-service-monitor.yaml" --ignore-not-found
