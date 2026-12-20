#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
command -v syft >/dev/null
syft "nginx:$(pin NGINX)" -o cyclonedx-json > "$here/sbom.local.json"
echo "SBOM saved; no signature or remote push was performed."
