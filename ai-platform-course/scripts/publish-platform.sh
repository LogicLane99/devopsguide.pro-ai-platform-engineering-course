#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
require_context
mkdir -p "$COURSE_ROOT/.cache"
temp="$(mktemp -d "$COURSE_ROOT/.cache/capstone.XXXXXX")"
trap 'rm -rf "$temp"' EXIT
mkdir "$temp/source"
cp -R "$COURSE_ROOT/platform" "$COURSE_ROOT/teams" "$temp/source/"
url=http://course-git.argocd.svc.cluster.local/course.git
export url
python3 - "$temp/source" <<'PY2'
from pathlib import Path
import os,sys
for p in Path(sys.argv[1]).glob("platform/apps/*.yaml"):
    p.write_text(p.read_text().replace("https://github.com/<your-github-username>/ai-platform-course.git",os.environ["url"]))
PY2
git -C "$temp/source" init -q -b main
git -C "$temp/source" add .
git -C "$temp/source" -c user.name=Course -c user.email=course@example.invalid commit -qm "feat: publish lab snapshot"
git clone --quiet --bare --no-local "$temp/source" "$temp/course.git"
git -C "$temp/course.git" update-server-info
tar -czf "$temp/repo.tgz" -C "$temp" course.git
[[ "$(wc -c < "$temp/repo.tgz")" -lt 700000 ]]
k -n argocd create configmap course-git-content --from-file=repo.tgz="$temp/repo.tgz" --dry-run=client -o yaml | k apply --server-side -f -
k apply -f "$COURSE_ROOT/lessons/08-argocd-install/git-server.yaml"
k -n argocd rollout restart deployment/course-git
k -n argocd rollout status deployment/course-git --timeout=180s
sed "s|https://github.com/<your-github-username>/ai-platform-course.git|$url|" "$COURSE_ROOT/bootstrap/root-app.yaml" | k apply -f -
