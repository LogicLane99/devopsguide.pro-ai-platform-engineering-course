#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k -n team-a delete modelendpoint qwen-chat --ignore-not-found
k delete rgd modelendpoint --ignore-not-found
k -n team-a delete role/modelendpoint rolebinding/modelendpoint --ignore-not-found
