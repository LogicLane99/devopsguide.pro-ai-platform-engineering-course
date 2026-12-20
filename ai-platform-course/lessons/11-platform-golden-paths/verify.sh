#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
test -s "$here/modelendpoint-draft.yaml"
echo 'PASS  ModelEndpoint draft exists'
echo 'No cluster checks: design-only lesson; do not apply the draft before Video 13.'
