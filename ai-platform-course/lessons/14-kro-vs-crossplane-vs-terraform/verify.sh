#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
test -s "$here/decision.md"
test -s "$here/examples/terraform.tf.example"
test -s "$here/examples/crossplane.yaml.example"
echo 'PASS  comparison notes and examples exist'
echo 'No cluster checks: concept comparison; optional kro experiment uses Video 13.'
