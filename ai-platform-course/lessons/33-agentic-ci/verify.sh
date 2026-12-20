#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
python3 "$here/review.py" "$COURSE_ROOT/platform"
echo "PASS  No cluster checks: static allowlist review"
