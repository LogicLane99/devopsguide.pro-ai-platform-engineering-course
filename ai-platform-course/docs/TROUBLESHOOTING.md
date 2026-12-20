# Troubleshooting

Start with the symptom, choose the layer, run the first command. Use the lab context only. Commands assume the appropriate lesson profile; use the local kind context.

## Capstone failure map (Video 35, slide 29)

| Symptom | Layer | First command |
| --- | --- | --- |
| Application OutOfSync; no matches for kind | Delivery or order | `kubectl -n argocd get applications` then `kubectl get crd` |
| Endpoint stuck in progress | Platform API | `kubectl -n team-a describe modelendpoint qwen-chat` |
| Predictor never ready | Serving | `kubectl -n team-a describe isvc qwen-chat` |
| Pod Pending | Quota or scheduling | `kubectl -n team-a describe resourcequota` then describe the Pod |
| Gateway error for valid model | Traffic | `kubectl -n team-a get aigatewayroute -o yaml` |
| Apply denied | Policy | `kubectl get policyreport -A` |
| Dashboard empty | Observability | Prometheus UI: Status → Targets |

## Failure slides by lesson

All example errors in this section are illustrative, extracted from the supplied decks, not actual cluster logs. Compare fixes with the current lesson configuration and version lock.

### Video 1

Conceptual roadmap; no cluster failure to reproduce.

### Video 2 — slide 10

[Lesson](../lessons/02-lab-setup/README.md)

**Docker is not running**

Illustrative symptom:

```text
Cannot connect to the Docker daemon
```

Fix: Start Docker, run docker version to confirm, then retry the create command.

**Port 8080 is already in use**

Illustrative symptom:

```text
Bind for 0.0.0.0:8080 failed: port is already allocated
```

Fix: Stop the other program or change hostPort in kind-config.yaml, then recreate.

### Video 3 — slide 11

[Lesson](../lessons/03-core-objects/README.md)

**Service has no endpoints**

Illustrative symptom:

```text
kubectl -n hello get endpoints hello
hello   <none>
```

Fix: The Service selector must match the pod labels exactly. Fix the label and apply again.

**Pod stuck in ContainerCreating**

Illustrative symptom:

```text
configmap "hello-page" not found
```

Fix: Check the name and namespace, and apply the ConfigMap in hello. Look in: kubectl describe pod.

### Video 4 — slide 11

[Lesson](../lessons/04-crds-and-operators/README.md)

**The kind does not exist yet**

Illustrative symptom:

```text
no matches for kind "Greeting" in version "course.devops-guide.pro/v1"
```

Fix: Apply the CRD first, then run kubectl wait --for=condition=Established on it.

**A Greeting, but no ConfigMap**

Illustrative symptom:

```text
kubectl -n lab4 get configmap
# no greeting-welcome
```

Fix: Nothing is acting on it. Start controller.sh. For a real operator, check the controller pod logs.

### Video 5 — slide 11

[Lesson](../lessons/05-helm-vs-kustomize/README.md)

**Helm: a value is missing**

Illustrative symptom:

```text
Error: template: hello/templates/
deployment.yaml:19:35: ... nil pointer
evaluating interface {}.tag
```

Fix: A key in the template is not in the values. Run helm lint and helm template to find the line, then fix the key name.

**Kustomize: a patch matches nothing**

Illustrative symptom:

```text
Error: no matches for Id Deployment.v1.apps/
helo.[noNs]; failed to find unique target
for patch
```

Fix: A patch must match kind and metadata.name in the base exactly. Check the name in replicas.yaml.

### Video 6 — slide 10

[Lesson](../lessons/06-namespaces-rbac-quotas/README.md)

**RBAC: the wrong namespace or group**

Illustrative symptom:

```text
Error from server (Forbidden): pods is
forbidden: User "jane" cannot list resource
"pods" in API group "" in the namespace
"team-b"
```

Fix: Run kubectl auth can-i with --as. Check the RoleBinding is in that namespace and the group name matches exactly.

**Quota: limits are missing**

Illustrative symptom:

```text
Error from server (Forbidden): pods "probe" is
forbidden: failed quota: team-quota: must
specify limits.cpu,limits.memory,
requests.cpu,requests.memory for: probe
```

Fix: A CPU and memory quota needs requests and limits on every container. Add a LimitRange with defaults.

### Video 7 — slide 11

[Lesson](../lessons/07-gitops-principles/README.md)

**Kustomize: a file outside the folder**

Illustrative symptom:

```text
Error: security; file
'.../platform/teams/team-a.yaml' is not in
or below '.../clusters/dev'
```

Fix: Point at a folder that has its own kustomization.yaml, not at a file in another folder.

**A secret was committed to Git**

Illustrative symptom:

```text
$ git log -p | grep -i token
+  token: <redacted-example-token>
# still in history after you delete it
```

Fix: Rotate the secret first, then remove it. Video 25 keeps secrets out of Git.

### Video 8 — slide 11

[Lesson](../lessons/08-argocd-install/README.md)

**The path does not exist**

Illustrative symptom:

```text
ComparisonError: rpc error:
apps/hello/overlays/stg:
app path does not exist
```

Fix: Check repoURL, targetRevision and path against the repo. Names must match exactly.

**Argo CD cannot read the repo**

Illustrative symptom:

```text
Unable to generate manifests:
failed to list refs:
authentication required
```

Fix: Add the repo under Settings, Repositories, with a read-only token.

### Video 9 — slide 11

[Lesson](../lessons/09-applicationsets/README.md)

**The template uses a missing key**

Illustrative symptom:

```text
ApplicationSet condition:
error executing template:
map has no entry for key "env"
```

Fix: Compare template names with the generator values. List values are .env. Git values are .path.basename.

**An old Application has the same name**

Illustrative symptom:

```text
hello-dev exists from Video 8
# the set does not manage it
# no ApplicationSet owner is shown
```

Fix: Delete the hand written Application first, then apply the set. Its objects keep running.

### Video 10 — slide 11

[Lesson](../lessons/10-progressive-delivery-rollouts/README.md)

**The rollout is stuck on Paused**

Illustrative symptom:

```text
Status:  Paused (CanaryPauseStep)
Step:    1/4
# nothing moves
```

Fix: A pause with no duration waits for a human. Run promote, or add a duration.

**Two workloads, same labels**

Illustrative symptom:

```text
# deployment.yaml is still in the base
# the Service picks pods from both
# traffic is mixed
```

Fix: Remove the Deployment from the base and the kustomization. Argo CD prunes it.

### Video 11 — slide 11

[Lesson](../lessons/11-platform-golden-paths/README.md)

**A platform nobody uses**

Illustrative symptom:

```text
$ kubectl get deploy -A | wc -l
# many raw Deployments
# few platform objects
```

Fix: Ask users why the path was slower. Fix the path. A stricter rule only adds resentment.

**An API with too many fields**

Illustrative symptom:

```text
spec:
  # forty fields: cpu, memory, probes,
  # ports, env, volumes, ...
```

Fix: Expose five to eight fields. Default the rest. Add one escape hatch for unusual needs.

### Video 12 — slide 16

[Lesson](../lessons/12-kro-first-rgd/README.md)

**The RGD is not Active**

Illustrative symptom:

```text
$ kubectl get rgd webapp
NAME    KIND    STATE     AGE
webapp  WebApp  Inactive  9s
```

Fix: Run kubectl describe rgd webapp. Read the condition message. It names the bad expression.

**A number inside a string**

Illustrative symptom:

```text
name: "web-${schema.spec.replicas}"
# fails: the expression returns a number
name: "web-${string(schema.spec.replicas)}"
```

Fix: Inside a longer string every expression must return a string. Wrap numbers in string().

### Video 13 — slide 16

[Lesson](../lessons/13-kro-model-endpoint/README.md)

**A size over the team limit**

Illustrative symptom:

```text
Error creating: pods "qwen-chat-large-..." is
forbidden: maximum cpu usage per
Container is 500m, but limit is 1
```

Fix: Fix it in the platform: lower the large size, or raise the team LimitRange maximum on purpose.

**A size that is not allowed**

Illustrative symptom:

```text
The ModelEndpoint "chat-xl" is invalid:
spec.size: Unsupported value: "xl":
supported values: "small", "medium", "large"
```

Fix: Pick one of the listed sizes. The enum gives the developer a clear message.

### Video 14 — slide 14

[Lesson](../lessons/14-kro-vs-crossplane-vs-terraform/README.md)

**Two owners for one object**

Illustrative symptom:

```text
# Terraform and kro both manage the Service
$ terraform plan
~ update in-place   # every single run
```

Fix: One owner per object. Terraform for the base, kro for the ModelEndpoint objects.

**A v1 tutorial on a v2 cluster**

Illustrative symptom:

```text
# the tutorial creates a claim
# v2 Namespaced XRs do not support claims
# the example does not apply
```

Fix: Create the XR directly in the team namespace. Or use the LegacyCluster scope for the old style.

### Video 15 — slide 16

[Lesson](../lessons/15-vllm-cpu-basics/README.md)

**The pod is OOM killed**

Illustrative symptom:

```text
$ kubectl -n team-a describe pod ...
Last State: Terminated
  Reason:    OOMKilled
```

Fix: Weights, KV cache and overhead went over the limit. Raise the limit, or lower the KV cache or max model length.

**The pod stays Pending**

Illustrative symptom:

```text
0/1 nodes are available:
1 Insufficient memory.
# FailedScheduling
```

Fix: The node has less memory than the pod requests. Give Docker more memory, or choose a smaller size.

### Video 16 — slide 14

[Lesson](../lessons/16-kserve-inferenceservice/README.md)

**A GPU request copied from the docs**

Illustrative symptom:

```text
0/1 nodes are available:
1 Insufficient nvidia.com/gpu.
# FailedScheduling
```

Fix: Remove the nvidia.com/gpu lines from requests and limits. GPUs come in Video 17.

**An InferenceService in the wrong namespace**

Illustrative symptom:

```text
No such file or directory: '/mnt/models'
# no storage initializer was injected
# the namespace is a control-plane one
```

Fix: Use a normal namespace like team-a. KServe skips control-plane namespaces on purpose.

### Video 17 — slide 17

[Lesson](../lessons/17-gpu-basics/README.md)

**The pod stays Pending**

Illustrative symptom:

```text
0/1 nodes are available:
1 Insufficient nvidia.com/gpu.
# FailedScheduling
```

Fix: No GPU node, the device plugin is not ready, or all GPUs are taken. Check node capacity, then the device plugin pods.

**The config map change did nothing**

Illustrative symptom:

```text
$ kubectl edit cm time-slicing-config-all \
    -n gpu-operator
# capacity on the node is unchanged
```

Fix: The operator does not watch it. Run kubectl rollout restart on the device plugin DaemonSet.

### Video 18 — slide 16

[Lesson](../lessons/18-kueue/README.md)

**The job stays suspended forever**

Illustrative symptom:

```text
$ kubectl -n team-a get workloads
# the workload is not admitted
# the Job shows suspend: true
```

Fix: The queue-name label must name a LocalQueue in the same namespace. Check the LocalQueue, and that the ClusterQueue has a ResourceFlavor.

**The job ignores the queue**

Illustrative symptom:

```text
# no kueue.x-k8s.io/queue-name label
$ kubectl -n team-a get pods
# pods run at once. No workload exists.
```

Fix: Add the label. Kueue only manages labeled jobs by default. Enforce the label with a policy (Video 26).

### Video 19 — slide 17

[Lesson](../lessons/19-keda-autoscaling/README.md)

**The ScaledObject is not ready**

Illustrative symptom:

```text
$ kubectl -n team-a get scaledobject
NAME        READY  ACTIVE
qwen-chat  False  Unknown
```

Fix: KEDA cannot read the metric. Check the URL, and use the pod port with aggregation. Check the Service has endpoints. Read the events.

**The replica count flaps back**

Illustrative symptom:

```text
# replicas: 3 (autoscaler)
# replicas: 1 (set by kro or Argo CD)
# back and forth, every sync
```

Fix: Two owners for one field. Let the autoscaler own replicas. Omit it when autoscaling, or ignore it in Argo CD.

### Video 20 — slide 17

[Lesson](../lessons/20-model-storage/README.md)

**The PVC stays Pending**

Illustrative symptom:

```text
$ kubectl -n team-a get pvc models
STATUS: Pending
waiting for first consumer to be created
before binding
```

Fix: Normal on kind. The claim binds when the first pod uses it. Apply the Job.

**Multi-Attach error on the second replica**

Illustrative symptom:

```text
Multi-Attach error for volume
"pvc-...": Volume is already used by
pod(s) qwen-llm-predictor-...
```

Fix: A ReadWriteOnce volume is on another node. Use ReadWriteMany storage, a model image, or a node cache.

### Video 21 — slide 18

[Lesson](../lessons/21-gateway-api-basics/README.md)

**The route is not accepted**

Illustrative symptom:

```text
status.parents[].conditions:
  Accepted  False
  Reason: NotAllowedByListeners
```

Fix: The Gateway does not allow this namespace. Add the gateway-access label to the team namespace.

**The backend is not resolved**

Illustrative symptom:

```text
status.parents[].conditions:
  ResolvedRefs  False
  Reason: BackendNotFound
```

Fix: Check the Service name and port. A Service in another namespace needs a ReferenceGrant (RefNotPermitted).

### Video 22 — slide 16

[Lesson](../lessons/22-envoy-gateway/README.md)

**The Helm install is rejected**

Illustrative symptom:

```text
# the safe-upgrades.gateway.networking.k8s.io
# admission policy blocks a CRD downgrade
# the chart bundles older Gateway API CRDs
```

Fix: Install the CRDs separately, and install the chart with the flag that skips its bundled CRDs.

**A 404 from the gateway**

Illustrative symptom:

```text
$ curl -i http://localhost:8888/team-a/qwen-chat/...
HTTP/1.1 404 Not Found
# the proxy is alive. No route matched.
```

Fix: Send the Host header the route matches (models.localhost). Check hostnames, paths, and the route status.

### Video 23 — slide 17

[Lesson](../lessons/23-ai-gateway/README.md)

**vLLM says the model does not exist**

Illustrative symptom:

```text
{"error": {"message": "The model
 `qwen2.5-0.5b` does not exist."}}
# the server got the catalog name
```

Fix: Add modelNameOverride on the rule, with the name the server serves.

**No rule matches**

Illustrative symptom:

```text
# model: Qwen/Qwen2.5-0.5B-Instruct
# header match is exact: qwen2.5-0.5b
# no rule matches. An error.
```

Fix: Use the catalog name. Check spelling and case. Check Envoy Gateway has the AI values file.

### Video 24 — slide 18

[Lesson](../lessons/24-inference-extension-rate-limits/README.md)

**The limit never triggers**

Illustrative symptom:

```text
# requests have no x-team-id header
# or llm_total_token is not declared
# the rule does not apply. No limit.
```

Fix: A rule applies only when all selectors match. Set the header at the gateway, and declare the cost key in llmRequestCosts.

**The pool selects nothing**

Illustrative symptom:

```text
$ kubectl -n team-a get pods -l app=qwen-chat
No resources found
# or the picker is down: see failureMode
```

Fix: Fix the labels. Check the picker's logs. FailOpen sends anywhere. FailClose returns errors.

### Video 25 — slide 17

[Lesson](../lessons/25-secrets/README.md)

**The ExternalSecret is not synced**

Illustrative symptom:

```text
STATUS: SecretSyncedError
# the secret does not exist at that path
$ kubectl -n team-a describe externalsecret hf-token
```

Fix: Check the key, the mount path, and version v2 in the store. Give the key without the data segment.

**Vault says permission denied**

Illustrative symptom:

```text
# 403: permission denied
# the login worked, but the policy does not
# cover the path, or the role is bound elsewhere
```

Fix: Read the Vault policy and the role. Match the service account, the namespace and the path.

### Video 26 — slide 18

[Lesson](../lessons/26-kyverno-guardrails/README.md)

**An old ClusterPolicy**

Illustrative symptom:

```text
# apiVersion: kyverno.io/v1
# kind: ClusterPolicy
# creating legacy policies is blocked in 1.20
```

Fix: Rewrite it as a ValidatingPolicy, MutatingPolicy or GeneratingPolicy. Use the migration guide.

**A policy that blocks nothing**

Illustrative symptom:

```text
# validationActions: [Audit]
# or: the namespace selector matches nothing
# the request is never evaluated
```

Fix: Check validationActions and matchConstraints. Read the policy report to see whether it matched.

### Video 27 — slide 18

[Lesson](../lessons/27-sigstore-sbom/README.md)

**No expected identity matched**

Illustrative symptom:

```text
no matching signatures: none of the expected
identities matched what was in the certificate
# got subject: .../build.yml@refs/pull/12/merge
```

Fix: Pin the exact subject you expect. A pull request or a tag run has a different subject than main.

**The signature is not found**

Illustrative symptom:

```text
# signed a tag, then the tag moved
# or: signed with Cosign 2, verified with 3
# no signatures found
```

Fix: Sign and verify by digest. Pin the Cosign version in CI and in the cluster tools.

### Video 28 — slide 18

[Lesson](../lessons/28-prometheus-grafana/README.md)

**The target never appears**

Illustrative symptom:

```text
# kubectl apply works. No error.
# Status, Targets: nothing for qwen-chat
# the monitor is silently not selected
```

Fix: Set the four selectors to false, or add the release label. Check the Service labels, the port name and the endpoints.

**The target is DOWN**

Illustrative symptom:

```text
Status, Targets: qwen-chat  DOWN
Get "http://10.x.x.x:8000/metrics":
connection refused  /  404 Not Found
```

Fix: Wrong port or path. Port-forward to the pod and open /metrics yourself.

### Video 29 — slide 18

[Lesson](../lessons/29-opentelemetry-tracing/README.md)

**No traces in Tempo**

Illustrative symptom:

```text
# requests succeed as normal
# Tempo: Search finds nothing
# exporter log: connection refused
#   or: gRPC sent to the HTTP port
```

Fix: Check the scheme and port: gRPC is 4317, HTTP is 4318. Set the insecure option for plain gRPC. Read the Collector log.

**Two traces instead of one**

Illustrative symptom:

```text
# gateway trace: ends at the gateway
# vllm trace: a separate root
# no parent link between them
```

Fix: Make sure each hop forwards traceparent. Use parent-based samplers so every hop agrees.

### Video 30 — slide 17

[Lesson](../lessons/30-inference-metrics-slos/README.md)

**The SLI shows no data**

Illustrative symptom:

```text
# the rule is in Git and applied
# Prometheus: Status, Rules: missing
# or: the query returns nothing
# no 5xx yet, so no error series
```

Fix: Check the rule labels and the rule selector from Video 28. Add or vector(0) so a missing error series counts as zero. Use label-aware zero-fill for missing error series; do not treat missing total traffic as a good SLI.

**A page for one failed request**

Illustrative symptom:

```text
# 3 a.m., almost no traffic
# 1 failed request out of 3
# error rate 33%, burn rate 67x
# the fast burn alert fires
```

Fix: Add a minimum request rate to the alert expression. Few requests mean wide uncertainty. Use the long window only at low traffic.

### Video 31 — slide 18

[Lesson](../lessons/31-opencost/README.md)

**Cost sits in unallocated**

Illustrative symptom:

```text
# UI: most cost under __unallocated__
# aggregate=label:team: few teams
# kubectl get pods --show-labels
#   the team label is there
```

Fix: Allow the labels in kube-state-metrics (metricLabelsAllowlist) and restart it. Check the label is on the pod template.

**The OpenCost UI is empty**

Illustrative symptom:

```text
# the pod is Running
# opencost log: cannot reach Prometheus
# or: no data for the window
# the UI shows zero everywhere
```

Fix: Check serviceName, namespaceName and port in the values. Wait a few minutes, then try a short window.

### Video 32 — slide 18

[Lesson](../lessons/32-holmesgpt/README.md)

**No metrics in the answer**

Illustrative symptom:

```text
# the answer uses only events and logs
# it says it cannot query metrics
# or: connection refused to Prometheus
# the port-forward is not running
```

Fix: Start the port-forward, then check prometheus_url in the config. Ask a metrics question again to test it.

**The answer is generic**

Illustrative symptom:

```text
# "check your pods and logs"
# no tool calls in the output
# or: the model loops, or stops early
# the model is small, or cannot call tools
```

Fix: Use a hosted model, or a larger one with tool calling. Test with one simple question first.

### Video 33 — slide 18

[Lesson](../lessons/33-agentic-ci/README.md)

**The agent does not run on forks**

Illustrative symptom:

```text
# fork PR: the model key is empty
# analyze: missing API key
# comment: 403, resource not accessible
# the same PR from a branch works
```

Fix: That is the guardrail working. Run on branches in the repo, or let a person start it after reading the fork code.

**The agent never stops**

Illustrative symptom:

```text
# the job runs until the runner limit
# the model loops on a failing tool
# one run per push, all in parallel
# the model bill jumps
```

Fix: Set timeout-minutes, a turn limit and concurrency. Cap the key. A loop is a bug in the toolbox.

### Video 34 — slide 18

[Lesson](../lessons/34-mcp-servers/README.md)

**The agent sees no resources**

Illustrative symptom:

```text
# the tool call returns an error:
# pods is forbidden: User
#  "system:serviceaccount:ai-tools:
#  mcp-k8s-ro" cannot list resource
#  "pods" in the namespace "models"
```

Fix: The RoleBinding is missing, or sits in the wrong namespace. Check kubectl auth can-i --list, then bind the Role in models. Do not reach for cluster-admin.

**The agent can do far too much**

Illustrative symptom:

```text
# the agent restarted a Deployment
# the server had no --read-only
# the ServiceAccount was bound to
#  cluster-admin, copied from a blog
# can-i '*' '*' --as $SA  -> yes
```

Fix: Remove the cluster-admin binding. Add the Role. Then add --read-only. Either layer alone would have stopped it. That is why we have both.

### Video 35 — slide 30

[Lesson](../lessons/35-assemble-platform/README.md)

**The teams app syncs too early**

Illustrative symptom:

```text
# teams: SyncFailed
# no matches for kind "ModelEndpoint"
#  in version "kro.run/v1alpha1"
# the apis app is still Progressing
# a second sync works
```

Fix: The teams wave ran before the CRD existed. Put teams last (wave 70), make the apis wave wait for the CRD, and add SkipDryRunOnMissingResource on the teams app.

**The gateway cannot find the model**

Illustrative symptom:

```text
# curl: model "qwen" -> error, no route
# the endpoint is ACTIVE and Ready
# route header value: qwen-chat
# request model name: qwen
# the names do not match
```

Fix: The model name in the request must equal the route's value. Fix the client or the endpoint name. Check kubectl get aigatewayroute -o yaml.

### Video 36 — slide 18

[Lesson](../lessons/36-day2-operations/README.md)

**A green backup, an empty restore**

Illustrative symptom:

```text
# velero backup get: Completed
# after the restore the PVC is empty
# backup describe --details:
#   no Pod Volume Backups listed
```

Fix: The volume was never selected. Turn on defaultVolumesToFsBackup or annotate the pod. Check the node agent runs, back up again, and read the details.

**The new controller crashes**

Illustrative symptom:

```text
# after a chart bump, a pod crash-loops
# log: no matches for kind "X"
#   in version "y/v1beta1"
# Helm did not upgrade the CRDs
```

Fix: Apply the new CRDs first with server-side apply, then sync. Or revert the pull request. Read the release notes before the next try.

### Video 37 — slide 11

[Lesson](../lessons/37-production/README.md)

**Enforce blocks the platform**

Illustrative symptom:

```text
# Application: SyncFailed
# admission webhook denied the request
# policy matched a platform namespace
# the bootstrap cannot finish
```

Fix: Exclude platform namespaces in the policy. Read the policy reports in Audit mode first. Test the change on a branch, then merge it.

**Works on kind, fails on a cluster**

Illustrative symptom:

```text
# PVC stays Pending
# no default StorageClass
# the Gateway has no address
# no LoadBalancer available
```

Fix: Set a storage class for the volumes. Use a load balancer for the gateway. Run verify.sh on the new cluster. Put each fix in Git.
