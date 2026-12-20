#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k apply -f "$here/02-service.yaml"
k apply -f "$here/01-service-monitor.yaml"
k apply -f "$here/03-alerts.yaml"
k apply -f "$here/04-dashboard.yaml"
