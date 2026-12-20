#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
k apply -f "$here/01-pvc-and-job.yaml"
k -n team-a wait --for=condition=complete job/fetch-qwen --timeout=25m
k apply -f "$here/02-cached-serving.yaml"
k -n team-a rollout status deployment/qwen-chat --timeout=20m
