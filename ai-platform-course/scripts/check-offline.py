#!/usr/bin/env python3
"""Offline syntax and structure review. Not an API schema or cluster test."""
import ast, pathlib, re, subprocess, sys, yaml
root=pathlib.Path(__file__).resolve().parents[1]
subprocess.run([sys.executable,str(root/"scripts/check-structure.py")],check=True)
subprocess.run([sys.executable,str(root/"scripts/manifest-list.py")],check=True,stdout=subprocess.DEVNULL)
paths=[p for d in ("scripts","bootstrap","lessons","platform","teams",".github","docs") for p in (root/d).rglob("*") if p.is_file()]
errors=[]
for p in paths:
    try:
        if p.suffix==".sh": subprocess.run(["bash","-n",str(p)],check=True)
        elif p.suffix==".py": ast.parse(p.read_text())
        elif p.suffix in (".yaml",".yml") and "templates" not in p.parts: list(yaml.safe_load_all(p.read_text()))
        elif p.suffix==".md":
            for link in re.findall(r"\]\(([^)]+)\)",p.read_text()):
                if link.startswith(("http","mailto:","#")): continue
                f=link.split("#")[0]
                if f and not (p.parent/f).exists(): errors.append(f"{p}: missing local link {f}")
    except Exception as e: errors.append(f"{p}: {e}")
for e in errors: print("FAIL",e)
if errors: sys.exit(1)
print(f"PASS offline YAML, Bash, Python, links and course structure ({len(paths)} files); no cluster or schema validation")
