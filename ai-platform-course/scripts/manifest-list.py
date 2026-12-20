#!/usr/bin/env python3
"""Separate Kubernetes objects from workflows, charts, kind and Kustomize config."""
import sys
from pathlib import Path
import yaml

root = Path(__file__).resolve().parents[1]
for folder in ('bootstrap','platform','teams','lessons'):
    for p in sorted((root/folder).rglob('*')):
        if p.suffix not in ('.yaml','.yml') or 'templates' in p.parts:
            continue
        if 'schemas' in p.parts or 'invalid' in p.parts or (p.name == 'replicas.yaml' and 'overlays' in p.parts):
            continue
        docs=list(yaml.safe_load_all(p.read_text()))
        objects=[x for x in docs if isinstance(x,dict) and 'apiVersion' in x and 'kind' in x]
        objects=[x for x in objects if not x['apiVersion'].startswith(('kind.x-k8s.io/','kustomize.config.k8s.io/','cli.kyverno.io/')) and x['kind'] not in ('Kustomization','Component')]
        if objects:
            # Keep only complete files here; mixed config/objects is not a supported manifest file.
            if len(objects) != len([x for x in docs if x is not None]):
                raise SystemExit(f'{p}: mixed Kubernetes and other YAML; split the file')
            print(p.relative_to(root))
