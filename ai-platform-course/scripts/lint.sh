#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
cd "$COURSE_ROOT"
python3 scripts/check-offline.py
for tool in yamllint kubeconform shellcheck markdownlint lychee helm kubectl curl velero; do
  command -v "$tool" >/dev/null || { echo "FAIL  $tool is required for full lint" >&2; exit 1; }
done
# Ignore Helm source templates (Go template syntax); Helm renders them below.
yamllint -d '{extends: default, rules: {line-length: disable, document-start: disable, truthy: disable}, ignore: ["**/templates/", ".git/", ".venv/", ".cache/", "artifacts/"]}' .
find scripts bootstrap lessons -type f -name '*.sh' -print0 | xargs -0 shellcheck -x -S warning
markdownlint --config scripts/markdownlint.json README.md CONTRIBUTING.md CODE_OF_CONDUCT.md versions.md 'docs/**/*.md' 'lessons/**/*.md' '.github/**/*.md'
# Link checker includes local relative paths; external URLs can fail transiently.
lychee --no-progress --include-fragments --root-dir "$COURSE_ROOT" \
  --exclude 'github.com/(your-github-username|<your-github-username>|%3Cyour-github-username%3E)' \
  README.md CONTRIBUTING.md CODE_OF_CONDUCT.md versions.md 'docs/**/*.md' 'lessons/**/*.md'
temp="$(mktemp -d)"
trap 'rm -rf "$temp"' EXIT
# Use the exact Argo CD release CRDs, and any additional pinned CRD manifests saved in lessons/platform.
curl --fail --silent --show-error --location \
  "https://raw.githubusercontent.com/argoproj/argo-cd/$(pin ARGOCD)/manifests/install.yaml" \
  -o "$temp/argocd.yaml"
python3 scripts/crd-schemas.py "$temp/schemas" "$temp/argocd.yaml"
curl --fail --silent --show-error --location \
  "https://github.com/argoproj/argo-rollouts/releases/download/$(pin ROLLOUTS)/install.yaml" \
  -o "$temp/rollouts.yaml"
python3 scripts/crd-schemas.py "$temp/schemas" "$temp/rollouts.yaml"
helm template kro oci://registry.k8s.io/kro/charts/kro --version "$(pin KRO_CHART)" --include-crds > "$temp/kro.yaml"
python3 scripts/crd-schemas.py "$temp/schemas" "$temp/kro.yaml"
# Download the release CRDs and derive strict custom-resource schemas.
curl --fail --silent --show-error --location "https://github.com/kubernetes-sigs/gateway-api/releases/download/$(pin GATEWAY_API)/standard-install.yaml" -o "$temp/gateway-api.yaml"
curl --fail --silent --show-error --location "https://github.com/kubernetes-sigs/kueue/releases/download/$(pin KUEUE)/manifests.yaml" -o "$temp/kueue.yaml"
helm template eg-crds oci://docker.io/envoyproxy/gateway-crds-helm --version "$(pin ENVOY_GATEWAY)" --set crds.gatewayAPI.enabled=false --set crds.envoyGateway.enabled=true --include-crds > "$temp/eg.yaml"
helm template aieg-crd oci://docker.io/envoyproxy/ai-gateway-crds-helm --version "$(pin AGENT_ROUTER)" --include-crds > "$temp/aieg.yaml"
helm template kserve-crd oci://ghcr.io/kserve/charts/kserve-crd --version "$(pin KSERVE)" --include-crds > "$temp/kserve.yaml"
helm template prom oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack --version "$(pin PROMETHEUS_STACK)" --include-crds > "$temp/prom.yaml"
helm repo add kedacore https://kedacore.github.io/charts --force-update
helm template keda kedacore/keda --version "$(pin KEDA_CHART)" --include-crds > "$temp/keda.yaml"
helm repo add external-secrets https://charts.external-secrets.io --force-update
helm template eso external-secrets/external-secrets --version "$(pin ESO_CHART)" --include-crds > "$temp/eso.yaml"
helm repo add kyverno https://kyverno.github.io/kyverno/ --force-update
helm template kyverno kyverno/kyverno --version "$(pin KYVERNO_CHART)" --include-crds > "$temp/kyverno.yaml"
helm repo add chaos-mesh https://charts.chaos-mesh.org --force-update
helm template chaos chaos-mesh/chaos-mesh --version "$(pin CHAOS_MESH)" --include-crds > "$temp/chaos.yaml"
for file in gateway-api kueue eg aieg kserve prom keda eso kyverno chaos; do
  python3 scripts/crd-schemas.py "$temp/schemas" "$temp/$file.yaml"
done
# Velero publishes CRDs as a release chart; obtain them through the pinned CLI.
velero install --crds-only --dry-run -o yaml > "$temp/velero.yaml"
python3 scripts/crd-schemas.py "$temp/schemas" "$temp/velero.yaml"
python3 scripts/rgd-schemas.py "$temp/schemas" lessons/12-kro-first-rgd/rgd/webapp.yaml lessons/13-kro-model-endpoint/rgd/modelendpoint-rgd.yaml
while IFS= read -r -d '' crd; do
  python3 scripts/crd-schemas.py "$temp/schemas" "$crd"
done < <(find platform lessons -type f \( -name '*crd*.yaml' -o -name '*crd*.yml' \) -print0)
# Explicit default server schema and pinned CRD-derived schema. No blanket missing-schema skips.
schema="$temp/schemas/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json"
python3 scripts/manifest-list.py > "$temp/manifests.txt"
mapfile -t manifests < "$temp/manifests.txt"
if (("${#manifests[@]}")); then
  kubeconform -strict -summary -kubernetes-version "$(pin KUBERNETES)" \
    -schema-location default -schema-location "$schema" "${manifests[@]}"
fi
while IFS= read -r -d '' chart; do
  dir="$(dirname "$chart")"
  helm lint "$dir"
  helm template course-lint "$dir" > "$temp/rendered.yaml"
  kubeconform -strict -summary -kubernetes-version "$(pin KUBERNETES)" \
    -schema-location default -schema-location "$schema" "$temp/rendered.yaml"
done < <(find lessons platform -type f -name Chart.yaml -print0)
# Validate complete Kustomize overlays after rendering; never validate patch fragments as Deployments.
while IFS= read -r -d '' overlay; do
  dir="$(dirname "$overlay")"
  kubectl kustomize "$dir" > "$temp/kustomize.yaml"
  kubeconform -strict -summary -kubernetes-version "$(pin KUBERNETES)" \
    -schema-location default -schema-location "$schema" "$temp/kustomize.yaml"
done < <(find lessons -path '*/overlays/*/kustomization.yaml' -print0)
# The invalid Greeting must be rejected, not quietly skipped.
if kubeconform -strict -kubernetes-version "$(pin KUBERNETES)" -schema-location default \
  -schema-location "$schema" lessons/04-crds-and-operators/invalid/bad-greeting.yaml; then
  echo 'FAIL  invalid Greeting unexpectedly accepted' >&2
  exit 1
fi
echo 'PASS  lint'
