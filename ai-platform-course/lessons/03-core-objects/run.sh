#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k apply -f "$here/manifests/00-namespace.yaml"
k apply -f "$here/manifests/"
k -n hello rollout status deployment/hello --timeout=180s
