#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k apply -f "$here/01-chaos-target.yaml"
k -n chaos-drill rollout status deployment/chaos-demo --timeout=3m
k apply -f "$here/02-pod-kill.yaml"
k -n chaos-drill get pods -w &
sleep 15
kill "$!" 2>/dev/null || true
k delete -f "$here/02-pod-kill.yaml" --ignore-not-found
k -n chaos-drill rollout status deploy/chaos-demo --timeout=3m
