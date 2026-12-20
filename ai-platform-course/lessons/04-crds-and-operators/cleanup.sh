#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k delete namespace lab4 --ignore-not-found
k delete crd greetings.course.devops-guide.pro --ignore-not-found
