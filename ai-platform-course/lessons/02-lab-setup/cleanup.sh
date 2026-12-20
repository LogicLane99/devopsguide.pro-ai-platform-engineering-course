#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
helm uninstall podinfo -n demo --kube-context "$COURSE_CONTEXT" --ignore-not-found
k delete namespace demo --ignore-not-found
