#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
lesson="$("$root/scripts/lesson-path.sh" "${1:?usage: scripts/verify-lesson.sh NN}")"
cd "$lesson"
exec bash verify.sh
