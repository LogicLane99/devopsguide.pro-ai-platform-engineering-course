#!/usr/bin/env bash
# Install exact tool versions for a Linux amd64 GitHub runner.
set -euo pipefail
# shellcheck source=scripts/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
[[ "$(uname -s)" == Linux && "$(uname -m)" == x86_64 ]] || {
  echo 'Use native release assets (see docs/SETUP.md) on non-Linux-amd64 machines.' >&2; exit 2;
}
dest="${COURSE_TOOL_BIN:-$HOME/.local/bin}"
mkdir -p "$dest"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
download() { curl --fail --silent --show-error --location --retry 3 "$1" -o "$2"; }
kind_ver="$(pin KIND)"
download "https://github.com/kubernetes-sigs/kind/releases/download/$kind_ver/kind-linux-amd64" "$work/kind"
install -m 0755 "$work/kind" "$dest/kind"
kubectl_ver="$(pin KUBERNETES)"
download "https://dl.k8s.io/release/$kubectl_ver/bin/linux/amd64/kubectl" "$work/kubectl"
download "https://dl.k8s.io/release/$kubectl_ver/bin/linux/amd64/kubectl.sha256" "$work/kubectl.sha256"
printf '%s  %s\n' "$(cat "$work/kubectl.sha256")" "$work/kubectl" | sha256sum --check
install -m 0755 "$work/kubectl" "$dest/kubectl"
helm_ver="$(pin HELM)"
download "https://get.helm.sh/helm-$helm_ver-linux-amd64.tar.gz" "$work/helm.tar.gz"
download "https://get.helm.sh/helm-$helm_ver-linux-amd64.tar.gz.sha256sum" "$work/helm.sha256"
expected="$(awk '{print $1; exit}' "$work/helm.sha256")"
printf '%s  %s\n' "$expected" "$work/helm.tar.gz" | sha256sum --check
tar -xzf "$work/helm.tar.gz" -C "$work"
install -m 0755 "$work/linux-amd64/helm" "$dest/helm"
if [[ "${1:-}" == --lint ]]; then
  kc="$(pin KUBECONFORM)"
  download "https://github.com/yannh/kubeconform/releases/download/$kc/kubeconform-linux-amd64.tar.gz" "$work/kubeconform.tar.gz"
  tar -xzf "$work/kubeconform.tar.gz" -C "$work"
  install -m 0755 "$work/kubeconform" "$dest/kubeconform"
  sc="$(pin SHELLCHECK)"
  download "https://github.com/koalaman/shellcheck/releases/download/$sc/shellcheck-$sc.linux.x86_64.tar.xz" "$work/shellcheck.tar.xz"
  tar -xJf "$work/shellcheck.tar.xz" -C "$work"
  install -m 0755 "$work/shellcheck-$sc/shellcheck" "$dest/shellcheck"
  lc="$(pin LYCHEE)"
  download "https://github.com/lycheeverse/lychee/releases/download/lychee-v$lc/lychee-x86_64-unknown-linux-musl.tar.gz" "$work/lychee.tar.gz"
  tar -xzf "$work/lychee.tar.gz" -C "$work"
  lychee_bin="$(find "$work" -type f -name lychee -print -quit)"
  [[ -n "$lychee_bin" ]] || { echo 'lychee binary not found' >&2; exit 1; }
  install -m 0755 "$lychee_bin" "$dest/lychee"
  python3 -m venv "$COURSE_ROOT/.venv"
  "$COURSE_ROOT/.venv/bin/python" -m pip install "yamllint==$(pin YAMLLINT)"
  npm install --prefix "$COURSE_ROOT/.cache/npm" "markdownlint-cli@$(pin MARKDOWNLINT)"
  if [[ -n "${GITHUB_PATH:-}" ]]; then
    printf '%s\n' "$COURSE_ROOT/.venv/bin" "$COURSE_ROOT/.cache/npm/node_modules/.bin" >> "$GITHUB_PATH"
  fi
fi
if [[ -n "${GITHUB_PATH:-}" ]]; then printf '%s\n' "$dest" >> "$GITHUB_PATH"; fi
