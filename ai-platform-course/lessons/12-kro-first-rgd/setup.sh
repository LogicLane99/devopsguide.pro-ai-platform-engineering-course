#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
"$COURSE_ROOT/scripts/cluster.sh"
require_context
bash "$COURSE_ROOT/lessons/06-namespaces-rbac-quotas/setup.sh"
# Other labs may have deliberately saturated quota. Remove only the demo workload from Video 6.
k -n team-a delete deploy web --ignore-not-found
helm upgrade --install kro oci://registry.k8s.io/kro/charts/kro --version "$(pin KRO_CHART)" -n kro --create-namespace --kube-context "$COURSE_CONTEXT" --wait --timeout 5m
k wait --for=condition=Established crd/resourcegraphdefinitions.kro.run --timeout=120s
