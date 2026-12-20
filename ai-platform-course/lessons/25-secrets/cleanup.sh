#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k delete -f "$here/02-external-secret.yaml" --ignore-not-found
k delete -f "$here/01-secret-store.yaml" --ignore-not-found
k -n team-a delete secret vault-token hf-token --ignore-not-found
helm uninstall vault -n vault --ignore-not-found
