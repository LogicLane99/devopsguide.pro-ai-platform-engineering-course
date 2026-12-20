#!/usr/bin/env bash
set -uo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
case "${1:-}" in
  --offline) exec python3 "$root/scripts/check-offline.py";;
  --plan)
    for n in $(seq 1 37); do
      lesson=$("$root/scripts/lesson-path.sh" "$n")
      if grep -q '^CI: manual-only' "$lesson/README.md"; then echo "SKIP manual: ${lesson##*/}"; else echo "RUN isolated: ${lesson##*/}"; fi
    done
    exit 0;;
  '') ;;
  *) echo 'Usage: verify-all.sh [--offline|--plan]'; exit 2;;
esac
if [[ "${COURSE_VERIFY_ALL_RESET:-}" != yes ]]; then
  echo 'This deletes the disposable ai-platform lab between lessons. Run --plan, then set COURSE_VERIFY_ALL_RESET=yes explicitly.'
  exit 2
fi
fail=0
for n in $(seq 1 37); do
  lesson=$("$root/scripts/lesson-path.sh" "$n")
  if grep -q '^CI: manual-only' "$lesson/README.md"; then echo "SKIP manual: ${lesson##*/}"; continue; fi
  "$root/scripts/clean.sh" || exit 1
  "$root/scripts/ci-lesson.sh" "$n" || fail=1
done
exit "$fail"
