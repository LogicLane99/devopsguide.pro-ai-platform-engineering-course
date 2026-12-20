#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
raw=${1:?usage: scripts/lesson-path.sh NN}
[[ "$raw" =~ ^[0-9]{1,2}$ ]] || { echo 'Expected lesson number 1–37' >&2; exit 2; }
num=$((10#$raw))
(( num >= 1 && num <= 37 )) || { echo 'Expected lesson number 1–37' >&2; exit 2; }
printf -v nn '%02d' "$num"
shopt -s nullglob
matches=("$root/lessons/$nn"-*)
(( ${#matches[@]} == 1 )) || { echo "Expected one lesson folder for $nn" >&2; exit 2; }
printf '%s\n' "${matches[0]}"
