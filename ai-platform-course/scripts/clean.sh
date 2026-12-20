#!/usr/bin/env bash
set -euo pipefail
# This is intentionally scoped to the one lab cluster. Never deletes other clusters.
kind delete cluster --name ai-platform
