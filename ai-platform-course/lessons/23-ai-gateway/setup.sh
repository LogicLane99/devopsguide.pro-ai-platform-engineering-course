#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
bash "$COURSE_ROOT/lessons/21-gateway-api-basics/setup.sh"
bash "$COURSE_ROOT/lessons/21-gateway-api-basics/run.sh"
helm template eg-crds oci://docker.io/envoyproxy/gateway-crds-helm --version "$(pin ENVOY_GATEWAY)" --set crds.gatewayAPI.enabled=false --set crds.envoyGateway.enabled=true | k apply --server-side -f -
helm upgrade --install eg oci://docker.io/envoyproxy/gateway-helm --version "$(pin ENVOY_GATEWAY)" -n envoy-gateway-system --create-namespace --skip-crds --wait --timeout 10m
helm upgrade --install eg oci://docker.io/envoyproxy/gateway-helm --version "$(pin ENVOY_GATEWAY)" -n envoy-gateway-system --skip-crds -f "https://raw.githubusercontent.com/theagentrouter/agent-router/$(pin AGENT_ROUTER)/manifests/envoy-gateway-values.yaml" --wait --timeout 10m
helm upgrade --install aieg-crd oci://docker.io/envoyproxy/ai-gateway-crds-helm --version "$(pin AGENT_ROUTER)" -n envoy-ai-gateway-system --create-namespace --wait
helm upgrade --install aieg oci://docker.io/envoyproxy/ai-gateway-helm --version "$(pin AGENT_ROUTER)" -n envoy-ai-gateway-system --wait --timeout 10m
bash "$COURSE_ROOT/lessons/15-vllm-cpu-basics/setup.sh"
bash "$COURSE_ROOT/lessons/15-vllm-cpu-basics/run.sh"
