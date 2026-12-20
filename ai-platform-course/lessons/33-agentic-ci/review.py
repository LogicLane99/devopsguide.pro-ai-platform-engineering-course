#!/usr/bin/env python3
"""Deterministic review of manifest source; no model, shell or deployment permissions."""
from pathlib import Path
import re, sys
root = Path(sys.argv[1]).resolve()
if not root.is_dir():
    raise SystemExit("Supply a manifest directory")
issues = []
for p in sorted(root.rglob("*.yaml")):
    if p.is_symlink():
        continue
    for n, line in enumerate(p.read_text().splitlines(), 1):
        if re.search(r"image:\s*[^\s]+:latest\s*$", line):
            issues.append({"file": str(p), "line": n, "issue": "floating image"})
import json
print(json.dumps(issues, indent=2))
raise SystemExit(bool(issues))
