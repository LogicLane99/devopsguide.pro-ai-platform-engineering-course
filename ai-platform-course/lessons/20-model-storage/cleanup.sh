#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k delete -f "$here/02-cached-serving.yaml" --ignore-not-found
k delete -f "$here/01-pvc-and-job.yaml" --ignore-not-found
