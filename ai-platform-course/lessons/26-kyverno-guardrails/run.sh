#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k apply -f "$here/01-require-queue-label.yaml"
k patch validatingpolicy require-queue-label --type=merge -p '{"spec":{"validationActions":["Deny"]}}'
k apply --dry-run=server -f "$here/examples/job-ok.yaml"
if k apply --dry-run=server -f "$here/examples/job-bad.yaml"; then echo 'Expected denial'; exit 1; fi
