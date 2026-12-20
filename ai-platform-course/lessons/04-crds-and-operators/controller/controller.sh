#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$here/../../../scripts/common.sh"
require_context
reconcile() {
  k -n lab4 get greetings -o json | python3 -c '
import json,sys
for obj in json.load(sys.stdin)["items"]:
    m,s=obj["metadata"],obj["spec"]
    o={"apiVersion":"v1","kind":"ConfigMap","metadata":{"name":"greeting-"+m["name"],"namespace":"lab4","ownerReferences":[{"apiVersion":obj["apiVersion"],"kind":"Greeting","name":m["name"],"uid":m["uid"],"controller":True}]},"data":{"text":"\n".join([s["message"]]*s.get("repeat",1))}}
    print(json.dumps(o))
' | while IFS= read -r resource; do
    printf '%s\n' "$resource" | k apply -f -
  done
}
if [[ "${1:-}" == --once ]]; then reconcile; exit; fi
echo 'controller started, checking every 5s'
while true; do reconcile; sleep 5; done
