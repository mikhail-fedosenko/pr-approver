#!/bin/sh
# Install the latest PR Approver release, or pass a tag such as v0.1.0.
set -eu

fail() {
  printf 'pr-approver: %s\n' "$*" >&2
  exit 1
}

download() {
  curl --proto '=https' --proto-redir '=https' -fsSL --retry 2 \
    --connect-timeout 15 --max-time 120 -o "$tmp/$1" "$url/$1"
}

main() {
  [ "$#" -le 1 ] || fail 'usage: install.sh [vX.Y.Z]'
  releases=https://github.com/mikhail-fedosenko/pr-approver/releases
  if [ "$#" -eq 0 ]; then
    url=$releases/latest/download
  else
    case "$1" in *[!v0-9.]*) fail 'expected a version such as v0.1.0' ;; esac
    printf '%s\n' "$1" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$' ||
      fail 'expected a version such as v0.1.0'
    url=$releases/download/$1
  fi

  case "$(uname -s)" in
    Darwin) os=darwin ;;
    Linux) os=linux ;;
    *) fail 'supported systems are macOS and Linux' ;;
  esac
  case "$(uname -m)" in
    arm64|aarch64) arch=arm64 ;;
    x86_64|amd64) arch=amd64 ;;
    *) fail 'supported architectures are arm64 and amd64' ;;
  esac
  asset=pr-approver-$os-$arch
  bin=${PR_APPROVER_INSTALL_DIR:-"$HOME/.local/bin"}
  case "$bin" in /*) ;; *) fail 'PR_APPROVER_INSTALL_DIR must be an absolute path' ;; esac
  [ ! -d "$bin/pr-approver" ] || fail "$bin/pr-approver is a directory"
  mkdir -p "$bin"
  tmp=$(mktemp -d "$bin/.pr-approver.XXXXXXXX")
  trap 'rm -rf "$tmp"' EXIT
  trap 'exit 1' HUP INT TERM

  download SHA256SUMS
  expected=$(awk -v name="$asset" '$2 == name && NF == 2 {print $1}' "$tmp/SHA256SUMS")
  [ "${#expected}" -eq 64 ] || fail "missing or invalid checksum for $asset"
  download "$asset"
  if command -v sha256sum >/dev/null 2>&1; then
    actual=$(sha256sum < "$tmp/$asset")
  else
    actual=$(shasum -a 256 < "$tmp/$asset")
  fi
  [ "${actual%% *}" = "$expected" ] || fail "checksum mismatch for $asset"

  chmod 755 "$tmp/$asset"
  mv -f "$tmp/$asset" "$bin/pr-approver"
  printf 'Installed %s (SHA-256 verified)\n' "$bin/pr-approver"
  case ":${PATH:-}:" in
    *":$bin:"*) ;;
    *) printf 'Add %s to your PATH to run pr-approver.\n' "$bin" ;;
  esac
}

main "$@"
