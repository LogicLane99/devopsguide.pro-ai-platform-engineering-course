#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../scripts/common.sh"
require_context
: "${VELERO_BUCKET:?Use an existing disposable bucket}"
: "${VELERO_REGION:?Set bucket region}"
: "${VELERO_CREDENTIALS_FILE:?Set a credentials file outside this repo}"
[[ -f "$VELERO_CREDENTIALS_FILE" ]]
velero --kubecontext "$COURSE_CONTEXT" install --provider aws --plugins "velero/velero-plugin-for-aws:$(pin VELERO_AWS_PLUGIN)" --bucket "$VELERO_BUCKET" --backup-location-config "region=$VELERO_REGION" --secret-file "$VELERO_CREDENTIALS_FILE" --use-node-agent --use-volume-snapshots=false
k -n velero rollout status deploy/velero --timeout=10m
id="drill-$(date +%s)"
velero --kubecontext "$COURSE_CONTEXT" backup create "$id" --include-namespaces chaos-drill --default-volumes-to-fs-backup --wait
velero --kubecontext "$COURSE_CONTEXT" restore create "$id" --from-backup "$id" --namespace-mappings "chaos-drill:$id" --wait
k -n "$id" get deploy chaos-demo
echo "Inspect restored objects and data, then delete isolated namespace $id and expire the backup using Velero."
