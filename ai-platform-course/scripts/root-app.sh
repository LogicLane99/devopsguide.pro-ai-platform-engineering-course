#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
require_context
repo=${COURSE_REPO_URL:-}
if [[ ! "$repo" =~ ^https://github\.com/[A-Za-z0-9_.-]+/ai-platform-course(\.git)?$ ]]; then
  echo 'Set COURSE_REPO_URL to your HTTPS GitHub fork URL (no credentials).' >&2
  exit 2
fi
# The value is validated above; the delimiter cannot occur in a valid URL.
sed "s|https://github.com/<your-github-username>/ai-platform-course.git|$repo|" \
  "$COURSE_ROOT/bootstrap/root-app.yaml" | k apply -f -
