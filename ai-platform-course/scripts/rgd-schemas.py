#!/usr/bin/env python3
"""Derive a strict *input* schema for the Phase 3 SimpleSchema subset.

Actual generated CRDs are still checked by server dry-run in the kind labs.
This is not a replacement for controller CEL validation.
"""
import re
import json
from pathlib import Path
import sys
import yaml

def parse(value):
    if isinstance(value, dict):
        properties, required = {}, []
        for k,v in value.items():
            properties[k] = parse(v)
            if isinstance(v,str) and 'required=true' in v:
                required.append(k)
        return {'type':'object','properties':properties,'required':required,'additionalProperties':False}
    kind,_,options=value.partition('|')
    schema={'type':kind.strip()}
    if schema['type'] not in ('string','integer','boolean','number'):
        raise ValueError(f'Unsupported SimpleSchema {value}')
    for match in re.finditer(r'(minimum|maximum)=(\d+)',options):
        schema[match[1]]=int(match[2])
    if match:=re.search(r'enum="([^"]+)"',options):
        schema['enum']=match[1].split(',')
    return schema

out=Path(sys.argv[1])
for path in sys.argv[2:]:
    for doc in yaml.safe_load_all(Path(path).read_text()):
        if not isinstance(doc,dict) or doc.get('kind') != 'ResourceGraphDefinition':
            continue
        rgd=doc['spec']['schema']
        group=rgd.get('group','kro.run')
        target=out/group/f"{rgd['kind'].lower()}_{rgd['apiVersion']}.json"
        target.parent.mkdir(parents=True,exist_ok=True)
        target.write_text(json.dumps({'type':'object','additionalProperties':False,'required':['apiVersion','kind','metadata','spec'],'properties':{'apiVersion':{'const':group+'/'+rgd['apiVersion']},'kind':{'const':rgd['kind']},'metadata':{'type':'object'},'spec':parse(rgd['spec']),'status':{'type':'object'}}})+'\n')
