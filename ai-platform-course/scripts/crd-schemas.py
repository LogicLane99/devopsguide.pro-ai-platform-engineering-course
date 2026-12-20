#!/usr/bin/env python3
"""Extract versioned structural CRD schemas from exact release manifests."""
import json
import sys
from pathlib import Path
import yaml

destination = Path(sys.argv[1])
for source in sys.argv[2:]:
    for doc in yaml.safe_load_all(Path(source).read_text()):
        if not isinstance(doc, dict) or doc.get('kind') != 'CustomResourceDefinition':
            continue
        spec = doc['spec']
        for version in spec['versions']:
            if not version.get('served'):
                continue
            schema = version['schema']['openAPIV3Schema']
            # Preserve Kubernetes metadata and preserve-unknown-fields semantics.
            # Do not disallow fields on objects where CRD explicitly preserves them.
            def convert(node):
                if not isinstance(node, dict):
                    return
                if node.get('x-kubernetes-int-or-string'):
                    node.setdefault('anyOf', [{'type':'integer'}, {'type':'string'}])
                if node.get('type') == 'object' and 'properties' in node and not node.get('x-kubernetes-preserve-unknown-fields') and 'additionalProperties' not in node:
                    node['additionalProperties'] = False
                if node.get('nullable') and 'type' in node and isinstance(node['type'],str):
                    node['type'] = [node['type'],'null']
                for val in node.values():
                    if isinstance(val, dict):
                        convert(val)
                    elif isinstance(val, list):
                        for entry in val:
                            convert(entry)
            convert(schema)
            schema.setdefault('properties', {}).update({
                'apiVersion': {'type':'string'},
                'kind': {'type':'string'},
                'metadata': {'type':'object', 'additionalProperties': True},
            })
            p = destination/spec['group']/f"{spec['names']['kind'].lower()}_{version['name']}.json"
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(json.dumps(schema, indent=2)+'\n')
