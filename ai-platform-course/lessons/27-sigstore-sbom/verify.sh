#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
[[ -s "$here/sbom.local.json" ]] || { echo "FAIL  generate the SBOM with run.sh first"; exit 1; }
python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert d["bomFormat"]=="CycloneDX"' "$here/sbom.local.json"
echo "PASS  CycloneDX SBOM parses"
