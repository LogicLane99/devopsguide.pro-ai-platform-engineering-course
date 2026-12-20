#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k apply -f "$here/rgd/webapp.yaml"
k wait --for=condition=Established crd/webapps.kro.run --timeout=180s
k apply -f "$here/rbac/webapp-access.yaml"
k apply --dry-run=server -f "$here/teams/team-a/apps/hello.yaml"
k apply -f "$here/teams/team-a/apps/hello.yaml"
k -n team-a wait --for=condition=Ready webapp/hello --timeout=180s
