#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
k create namespace team-a --dry-run=client -o yaml | k apply -f -
k label namespace team-a team=team-a platform.example.com/gateway-access=true --overwrite
# Replace the deliberately tiny Video 6 limits only in the lab.
k -n team-a delete limitrange team-defaults --ignore-not-found
k -n team-a delete resourcequota team-quota --ignore-not-found
bash "$COURSE_ROOT/bootstrap/argocd-install.sh"
k apply --server-side --force-conflicts -f "$COURSE_ROOT/bootstrap/app-health.yaml"
helm upgrade --install kro oci://registry.k8s.io/kro/charts/kro --version "$(pin KRO_CHART)" -n kro --create-namespace --wait --timeout 10m
k apply --server-side -f "https://github.com/kubernetes-sigs/gateway-api/releases/download/$(pin GATEWAY_API)/standard-install.yaml"
k apply -f "https://github.com/cert-manager/cert-manager/releases/download/$(pin CERT_MANAGER)/cert-manager.yaml"
k -n cert-manager rollout status deployment/cert-manager-webhook --timeout=5m
helm upgrade --install kserve-crd oci://ghcr.io/kserve/charts/kserve-crd --version "$(pin KSERVE)" -n kserve --create-namespace --wait
helm upgrade --install kserve oci://ghcr.io/kserve/charts/kserve-resources --version "$(pin KSERVE)" -n kserve --set kserve.controller.deploymentMode=Standard --wait --timeout 15m
k wait --for=condition=Established crd/inferenceservices.serving.kserve.io --timeout=120s
helm template eg-crds oci://docker.io/envoyproxy/gateway-crds-helm --version "$(pin ENVOY_GATEWAY)" --set crds.gatewayAPI.enabled=false --set crds.envoyGateway.enabled=true | k apply --server-side -f -
helm upgrade --install eg oci://docker.io/envoyproxy/gateway-helm --version "$(pin ENVOY_GATEWAY)" -n envoy-gateway-system --create-namespace --skip-crds --wait --timeout 10m
helm upgrade --install eg oci://docker.io/envoyproxy/gateway-helm --version "$(pin ENVOY_GATEWAY)" -n envoy-gateway-system --skip-crds -f "https://raw.githubusercontent.com/theagentrouter/agent-router/$(pin AGENT_ROUTER)/manifests/envoy-gateway-values.yaml" --wait --timeout 10m
helm upgrade --install aieg-crd oci://docker.io/envoyproxy/ai-gateway-crds-helm --version "$(pin AGENT_ROUTER)" -n envoy-ai-gateway-system --create-namespace --wait
helm upgrade --install aieg oci://docker.io/envoyproxy/ai-gateway-helm --version "$(pin AGENT_ROUTER)" -n envoy-ai-gateway-system --wait --timeout 10m
helm repo add kyverno https://kyverno.github.io/kyverno/ --force-update
helm upgrade --install kyverno kyverno/kyverno --version "$(pin KYVERNO_CHART)" -n kyverno --create-namespace --wait --timeout 15m 
helm upgrade --install kube-prometheus-stack oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack --version "$(pin PROMETHEUS_STACK)" -n monitoring --create-namespace --wait --timeout 15m -f "$COURSE_ROOT/lessons/28-prometheus-grafana/monitoring-values.yaml"
