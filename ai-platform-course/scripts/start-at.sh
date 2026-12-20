#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
lesson="$("$root/scripts/lesson-path.sh" "${1:?usage: scripts/start-at.sh NN}")"
if [[ ! -x "$lesson/setup.sh" ]]; then
  if grep -q "No cluster checks" "$lesson/verify.sh"; then
    echo "Concept lesson: no starting cluster required."
    exit 0
  fi
  echo "Missing setup.sh for $(basename "$lesson")" >&2
  exit 2
fi
# Each setup script must arrange its specific starting state idempotently.
exec "$lesson/setup.sh"
