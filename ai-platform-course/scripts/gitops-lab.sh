#!/usr/bin/env bash
# Serve a tiny local committed Git repository over read-only dumb HTTP, for the lab only.
set -euo pipefail
# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
require_context
work="$COURSE_ROOT/.cache/gitops-delivery"
command=${1:?usage: scripts/gitops-lab.sh init|publish}
case "$command" in
  init)
    if [[ ! -d "$work/.git" ]]; then
      mkdir -p "$work"
      cp -R "$COURSE_ROOT/lessons/08-argocd-install/git-source/." "$work/"
      git -C "$work" init -q -b main
      git -C "$work" config user.name 'Course Student'
      git -C "$work" config user.email 'student@example.invalid'
      git -C "$work" add .
      git -C "$work" commit -qm 'feat: initialize hello application'
    fi
    ;;
  publish) ;;
  *) echo 'Expected init or publish' >&2; exit 2 ;;
esac
[[ -d "$work/.git" ]] || { echo 'Run init first' >&2; exit 2; }
git -C "$work" diff --quiet && git -C "$work" diff --cached --quiet || {
  echo 'Commit changes before publication.' >&2; exit 2;
}
temp="$(mktemp -d "$COURSE_ROOT/.cache/gitops-publish.XXXXXX")"
trap 'rm -rf "$temp"' EXIT
git clone --quiet --bare --no-local "$work" "$temp/course.git"
git -C "$temp/course.git" update-server-info
tar -czf "$temp/repo.tgz" -C "$temp" course.git
bytes="$(wc -c < "$temp/repo.tgz")"
(( bytes < 700000 )) || { echo 'Lab Git bundle exceeds ConfigMap size budget' >&2; exit 2; }
k -n argocd create configmap course-git-content --from-file=repo.tgz="$temp/repo.tgz" --dry-run=client -o yaml | k apply --server-side -f -
k apply -f "$COURSE_ROOT/lessons/08-argocd-install/git-server.yaml"
k -n argocd rollout restart deployment/course-git
k -n argocd rollout status deployment/course-git --timeout=180s
echo "Published commit $(git -C "$work" rev-parse HEAD)"
