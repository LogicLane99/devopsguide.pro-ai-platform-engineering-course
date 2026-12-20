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
helm repo add external-secrets https://charts.external-secrets.io --force-update
helm upgrade --install external-secrets external-secrets/external-secrets --version "$(pin ESO_CHART)" -n external-secrets --create-namespace --wait --timeout 15m 
VAULT_DEV_TOKEN="$(openssl rand -hex 24)"
helm repo add vault https://helm.releases.hashicorp.com --force-update
helm upgrade --install vault vault/vault --version "$(pin VAULT_CHART)" -n vault --create-namespace --wait --timeout 15m --set server.dev.enabled=true --set injector.enabled=false --set server.dev.devRootToken="$VAULT_DEV_TOKEN"
k -n team-a create secret generic vault-token --from-literal=token="$VAULT_DEV_TOKEN" --dry-run=client -o yaml | k apply -f -
k -n vault exec vault-0 -- env VAULT_TOKEN="$VAULT_DEV_TOKEN" vault kv put secret/team-a/hf-token token=course-demo-not-a-real-key >/dev/null
unset VAULT_DEV_TOKEN
