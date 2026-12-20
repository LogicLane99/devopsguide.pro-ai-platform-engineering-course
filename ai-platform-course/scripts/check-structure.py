#!/usr/bin/env python3
"""Check the course folder contract and version-labelled README headers."""
from pathlib import Path
import re
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
errors = []
pins_text = (root / 'versions.md').read_text().split('<!-- BEGIN COURSE PINS -->',1)[1].split('<!-- END COURSE PINS -->',1)[0]
pins = dict(re.findall(r'^([A-Z][A-Z0-9_]*)=(\S+)$', pins_text, re.M))
expected = """roadmap-and-architecture lab-setup core-objects crds-and-operators helm-vs-kustomize namespaces-rbac-quotas gitops-principles argocd-install applicationsets progressive-delivery-rollouts platform-golden-paths kro-first-rgd kro-model-endpoint kro-vs-crossplane-vs-terraform vllm-cpu-basics kserve-inferenceservice gpu-basics kueue keda-autoscaling model-storage gateway-api-basics envoy-gateway ai-gateway inference-extension-rate-limits secrets kyverno-guardrails sigstore-sbom prometheus-grafana opentelemetry-tracing inference-metrics-slos opencost holmesgpt agentic-ci mcp-servers assemble-platform day2-operations production""".split()
headings = ['Goal and builds on', 'Prerequisites and starting state', 'Files in this folder', 'Steps', 'Break it', 'Experiments', 'Cleanup', 'Troubleshooting', 'Next video']
names = [f'{i:02}-{name}' for i,name in enumerate(expected,1)]
actual = sorted(p.name for p in (root/'lessons').iterdir() if p.is_dir())
if actual != names:
    errors.append(f'Lesson folder mismatch: actual {actual}')
for i,name in enumerate(names, 1):
    lesson = root/'lessons'/name
    if not (lesson/'README.md').is_file() or not (lesson/'verify.sh').is_file():
        errors.append(f'{name}: missing README.md or verify.sh')
        continue
    text = (lesson/'README.md').read_text()
    if not (lesson/'verify.sh').stat().st_mode & 0o111:
        errors.append(f'{name}: verify.sh is not executable')
    # Exact version=value entries keep the README lock synchronized.
    line = next((s for s in text.splitlines() if s.startswith('Tested with: ')), '')
    if not line:
        errors.append(f'{name}: missing Tested with line')
        continue
    if i == 1 and 'TODO: deck not provided' in text:
        if 'date=not run' not in line:
            errors.append(f'{name}: missing deck must not imply tested')
        continue
    values = dict(re.findall(r'(?:^|; |Tested with: )([A-Z][A-Z0-9_]*)=([^;]+)', line))
    for key in ['KUBERNETES', 'KIND', 'KIND_NODE']:
        if key not in values:
            errors.append(f'{name}: missing {key} pin')
    for key, val in values.items():
        if pins.get(key) != val:
            errors.append(f'{name}: {key}={val}, expected {pins.get(key)}')
    if not re.search(r'; date=(not run|\d{4}-\d{2}-\d{2})$',line):
        errors.append(f'{name}: date missing or malformed')
    for heading in headings:
        if f'## {heading}' not in text:
            errors.append(f'{name}: missing {heading} heading')
    if 'Back to course map' not in text:
        errors.append(f'{name}: back link missing')
    if 'Status: TODO' not in text and 'date=not run' in line:
        print(f'INFO  {name}: implemented but not cluster-tested')
    if 'Status: TODO' not in text and not (lesson/'setup.sh').is_file() and 'No cluster checks' not in (lesson/'verify.sh').read_text():
        errors.append(f'{name}: implemented practical lesson has no setup.sh')
image=pins.get('KIND_NODE','')
config=(root/'bootstrap/kind-config.yaml').read_text()
if not image or config.count('image: '+image) != 2:
    errors.append('kind config image mismatch')
for err in errors:
    print('FAIL ',err)
if errors:
    sys.exit(1)
print(f'PASS  37 lesson folders, README structure, lock and kind image')
