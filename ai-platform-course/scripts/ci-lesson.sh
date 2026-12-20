#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
lesson="$("$root/scripts/lesson-path.sh" "${1:?lesson number required}")"
n="${lesson##*/}"
if grep -q '^Status: TODO' "$lesson/README.md"; then
  echo "SKIP  $n — not implemented in this phase. No lesson PASS claimed."
  exit 0
fi
if grep -q '^CI: manual-only' "$lesson/README.md"; then
  echo "SKIP  $n — requires student hardware or capped provider key."
  exit 0
fi
if [[ -x "$lesson/setup.sh" ]]; then
  bash "$lesson/setup.sh"
fi
if [[ -x "$lesson/run.sh" ]]; then
  bash "$lesson/run.sh"
fi
bash "$root/scripts/verify-lesson.sh" "$1"
