#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
k apply -f "$here/00-namespace.yaml" -f "$here/01-greeting-crd.yaml"
k wait --for=condition=Established crd/greetings.course.devops-guide.pro --timeout=120s
