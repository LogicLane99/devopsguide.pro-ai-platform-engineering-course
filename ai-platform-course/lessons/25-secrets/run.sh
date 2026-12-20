#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k apply -f "$here/01-secret-store.yaml"
k apply -f "$here/02-external-secret.yaml"
k -n team-a wait --for=condition=Ready externalsecret/hf-token --timeout=3m
