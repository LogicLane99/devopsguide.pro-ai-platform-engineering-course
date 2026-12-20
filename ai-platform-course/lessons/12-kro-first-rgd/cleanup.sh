#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k -n team-a delete webapp hello --ignore-not-found
k delete rgd webapp --ignore-not-found
k -n team-a delete role/webapp rolebinding/webapp --ignore-not-found
# Leave kro installed; the generated CRD may be retained by the controller.
