#!/usr/bin/env bash
# Print one exact value from the lock registry. Never eval a Markdown file.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
key=${1:?usage: scripts/pin.sh KEY}
[[ "$key" =~ ^[A-Z][A-Z0-9_]*$ ]] || { echo 'Invalid pin key' >&2; exit 2; }
awk -v key="$key" '
  /^<!-- BEGIN COURSE PINS -->$/ { in_block=1; next }
  /^<!-- END COURSE PINS -->$/ { in_block=0 }
  in_block && index($0,key "=")==1 { print substr($0,length(key)+2); count++ }
  END { if (count != 1) exit 1 }
' "$root/versions.md"
