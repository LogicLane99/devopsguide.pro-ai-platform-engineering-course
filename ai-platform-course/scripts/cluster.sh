#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
command -v docker >/dev/null && docker info >/dev/null
command -v kind >/dev/null
if kind get clusters | grep -Fxq ai-platform; then
  kind export kubeconfig --name ai-platform
else
  kind create cluster --name ai-platform --config "$COURSE_ROOT/bootstrap/kind-config.yaml" --wait 5m
fi
require_context
k wait nodes --all --for=condition=Ready --timeout=5m
k get nodes -o wide
