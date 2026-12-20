# Set up the course lab

This is the consolidated reconstruction setup guide. The commands have not been run against a live kind cluster in this environment.
Do not run this against a work or production cluster.

## Machine sizing

Foundation: 4 Docker CPU cores, 8 GiB memory, 30 GiB free disk.
CPU model/capstone: 8 cores, 16–24 GiB memory, 60 GiB free disk.
These are planning estimates. Model startup and large image downloads can take
several minutes. Watch actual allocatable resources. Apple Silicon students
must use ARM64-compatible CPU images; if an image is x86-only, use a supported
x86 lab machine rather than treating emulation as verified.

## Install the host tools

Use the exact candidates in [versions.md](../versions.md) and check release notes
before installing. The Docker Desktop app has separate version numbering from
Docker Engine; the script reports the server version. A supported patch release
may differ, in which case record the difference instead of claiming an exact match.

### macOS

Install [Docker Desktop for Mac](https://docs.docker.com/desktop/setup/install/mac-install/),
choose the installer for Apple Silicon or Intel, start Docker and allocate resources.
Install Bash 4+ for lint (macOS ships an older Bash). Install Git and curl via Xcode Command Line Tools or your package manager.
For each CLI below, use the macOS/Darwin artifact from the exact release, select
arm64 for Apple Silicon or amd64 for Intel, and place the executable in
`$HOME/.local/bin`. Homebrew is convenient but unversioned installs may not match
the course pin.

### Linux

Install [Docker Engine](https://docs.docker.com/engine/install/) for your distribution,
using the official package instructions and selected supported release. Start the
daemon and confirm `docker info` works as your normal user. Membership in the Docker
group grants root-equivalent access; follow your local security policy.
Install Git, curl, Python 3 and archive utilities through your distribution.
Use the Linux artifact for your architecture for each CLI below.

### Windows (WSL2)

Install [WSL2](https://learn.microsoft.com/windows/wsl/install), a Linux distribution
such as Ubuntu, and [Docker Desktop for Windows](https://docs.docker.com/desktop/setup/install/windows-install/).
Enable integration for your WSL distribution. Run commands inside that Linux
shell, not PowerShell. Store the repository in the Linux filesystem (e.g.
`~/src`) for better performance. Use the Linux CLI artifacts, not Windows binaries.
Confirm Docker has enough memory through the applicable WSL configuration.

### CLI downloads (all three environments)

Choose OS and architecture from the release assets. Verify published checksums
where supplied before placing executables on PATH.

| Tool | Installation reference | When needed |
| --- | --- | --- |
| Git | [Git](https://git-scm.com/downloads) | Start |
| kind | [kind releases](https://github.com/kubernetes-sigs/kind/releases) | Start |
| kubectl | [Kubernetes tools](https://kubernetes.io/docs/tasks/tools/) | Start |
| Helm | [Helm releases](https://github.com/helm/helm/releases) | Start |
| Kustomize | [Kustomize releases](https://github.com/kubernetes-sigs/kustomize/releases) | Video 5; kubectl also embeds it |
| Argo CD CLI | [Argo CD releases](https://github.com/argoproj/argo-cd/releases) | Video 8 |
| kubectl-argo-rollouts | [Argo Rollouts releases](https://github.com/argoproj/argo-rollouts/releases) | Video 10 |
| Cosign | [Cosign releases](https://github.com/sigstore/cosign/releases) | Video 27 |
| Syft | [Syft releases](https://github.com/anchore/syft/releases) | Video 27 |
| Kyverno CLI | [Kyverno releases](https://github.com/kyverno/kyverno/releases) | Video 26 |
| HolmesGPT | [HolmesGPT releases](https://github.com/HolmesGPT/holmesgpt/releases) | Video 32, opt-in |
| Velero CLI | [Velero releases](https://github.com/velero-io/velero/releases) | Video 36 |
| kubeconform | [kubeconform releases](https://github.com/yannh/kubeconform/releases) | Lint |
| ShellCheck | [ShellCheck releases](https://github.com/koalaman/shellcheck/releases) | Lint |
| yamllint | [yamllint releases](https://github.com/adrienverge/yamllint/releases) | Lint |
| markdownlint-cli | [markdownlint releases](https://github.com/igorshubovych/markdownlint-cli/releases) | Lint |
| lychee | [lychee releases](https://github.com/lycheeverse/lychee/releases) | Lint |

For convenience, the CI tool installer supports Linux amd64. Mac and ARM64
students should use the correct native release assets above. Keep `$HOME/.local/bin`
on PATH:

```bash
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"
```

## Check the tools

From the repository root:

```bash
bash scripts/check-prereqs.sh
```

The script prints the installed and expected versions for the foundation tools.
Missing or mismatched required pins cause a non-zero exit. Optional CLIs are
checked if present. It also prints the Docker CPU and RAM allocation.

## Create the lab

```bash
make cluster
kubectl --context kind-ai-platform get nodes -o wide
```

The cluster is `ai-platform`, with one control plane and one worker.
Only localhost port 8080 is mapped. If it is in use, stop the process or change
`bootstrap/kind-config.yaml` intentionally and recreate the lab. The cluster
script never deletes an existing cluster.

## Bootstrap Argo CD

After you have a public fork that contains the final platform files, set the
repository URL (the placeholder is intentionally invalid until changed):

```bash
export COURSE_REPO_URL="https://github.com/your-github-username/ai-platform-course.git"
make bootstrap
kubectl --context kind-ai-platform -n argocd get applications
```

Argo CD is installed from its exact release tag before the root Application.
The root app contains wave-managed Applications. For the ZIP, use the local snapshot instructions in Video 35 instead of a public fork. Do not expose the Argo CD UI publicly. For a local UI:

```bash
kubectl --context kind-ai-platform -n argocd port-forward svc/argocd-server 8443:443
```

Use a local browser at localhost:8443. Obtain the initial credential using
the official [Argo CD access instructions](https://argo-cd.readthedocs.io/en/stable/getting_started/).
Never copy it into Git, a screenshot, or an issue.

## Lesson setup and cleanup

For practical lessons, start with:

```bash
bash scripts/start-at.sh 2
bash lessons/02-lab-setup/run.sh
make verify LESSON=2
```

Unimplemented lessons deliberately fail. Each lesson will document what
`setup.sh` installs and how to restore its start state. Conceptual lessons
will state that they have no cluster checks.

```bash
make clean
make cluster
```

The first command destroys the cluster named ai-platform and its local data.
Do not run it if that cluster contains anything you need. Other cluster names
are never targeted.

## Optional agent and paid services

Use a dedicated provider key with a hard spending cap if available, never a
personal unrestricted key. Suggested cap: $1 per interactive lab and $5 per
month for experimental CI. Keep credentials in environment variables or a
local ignored .env file; never commit them. Model keys and GPU/cloud resources
are not needed for the foundation labs.

## What to enable on a laptop

Follow Video 35's profile: always-on core (Argo CD, kro, KServe, gateways,
Kyverno and Prometheus), optional KEDA, Kueue, OpenTelemetry, OpenCost and
External Secrets one at a time, optional capped agents, no GPU operator on
CPU-only kind. The final implementation will provide the exact profile controls.
