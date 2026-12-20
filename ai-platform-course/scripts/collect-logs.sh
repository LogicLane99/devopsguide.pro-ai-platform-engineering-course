#!/usr/bin/env bash
set -uo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$root/artifacts"
# No Secret reads or generic container logs: they might contain model/provider keys.
kubectl --context kind-ai-platform get nodes -o wide > "$root/artifacts/nodes.txt" 2>&1 || true
kubectl --context kind-ai-platform get pods -A -o wide > "$root/artifacts/pods.txt" 2>&1 || true
kubectl --context kind-ai-platform get events -A --sort-by=.lastTimestamp > "$root/artifacts/events.txt" 2>&1 || true
# kind system logs require a separate opt-in because workloads can log sensitive data.
