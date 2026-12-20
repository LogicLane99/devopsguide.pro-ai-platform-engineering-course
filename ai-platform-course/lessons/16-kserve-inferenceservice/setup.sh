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
k apply --server-side -f "https://github.com/kubernetes-sigs/gateway-api/releases/download/$(pin GATEWAY_API)/standard-install.yaml"
k apply -f "https://github.com/cert-manager/cert-manager/releases/download/$(pin CERT_MANAGER)/cert-manager.yaml"
k -n cert-manager rollout status deployment/cert-manager-webhook --timeout=5m
helm upgrade --install kserve-crd oci://ghcr.io/kserve/charts/kserve-crd --version "$(pin KSERVE)" -n kserve --create-namespace --wait
helm upgrade --install kserve oci://ghcr.io/kserve/charts/kserve-resources --version "$(pin KSERVE)" -n kserve --set kserve.controller.deploymentMode=Standard --wait --timeout 15m
k wait --for=condition=Established crd/inferenceservices.serving.kserve.io --timeout=120s
