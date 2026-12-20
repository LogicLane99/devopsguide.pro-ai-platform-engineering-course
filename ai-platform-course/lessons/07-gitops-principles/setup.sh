#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
k apply -k "$here/gitops/clusters/dev"
work="$COURSE_ROOT/.cache/gitops-practice"
if [[ ! -d "$work/.git" ]]; then
  mkdir -p "$work"
  cp -R "$here/gitops/." "$work/"
  git -C "$work" init -q -b main
  git -C "$work" config user.name 'Course Student'
  git -C "$work" config user.email 'student@example.invalid'
  git -C "$work" add .
  git -C "$work" commit -qm 'feat: initial desired team state'
fi
