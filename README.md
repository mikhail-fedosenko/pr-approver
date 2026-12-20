# PR Approver

Request a GitHub pull request approval from your terminal or coding agent.
This repository distributes the **confirm-pr** agent skill and CLI binaries for
macOS and Linux on amd64 and arm64.

Downloads are public. Requesting approvals requires a supported GitHub repository
and membership in the team's private Slack channel. The service selects a
connected reviewer and submits the GitHub approval under that account.

## Install the skill

Run the following command and select your agent in the installer.

```sh
npx skills add mikhail-fedosenko/pr-approver --skill confirm-pr --global
```

The [skill](skills/confirm-pr/SKILL.md) checks the current commit and existing
reviews. When the CLI is missing, it can use Slack MCP in the team's designated
channel. This posts from your account and can generate thread notifications.

## Install the CLI

Check [Releases](https://github.com/mikhail-fedosenko/pr-approver/releases)
for available builds. Until the first release is published, use the Slack
fallback. Once a stable release is available, the following commands download
the matching binary and verify its SHA-256 checksum. They require GitHub CLI
and a standard macOS or Linux shell.

```sh
(
  set -eu
  repo=mikhail-fedosenko/pr-approver
  tag=$(gh release view -R "$repo" --json tagName --jq .tagName)
  case "$(uname -s)" in
    Darwin) os=darwin ;;
    Linux) os=linux ;;
    *) exit 1 ;;
  esac
  case "$(uname -m)" in
    arm64|aarch64) arch=arm64 ;;
    x86_64) arch=amd64 ;;
    *) exit 1 ;;
  esac
  asset="pr-approver-$os-$arch"
  dir=$(mktemp -d)
  trap 'rm -rf "$dir"' EXIT
  cd "$dir"
  gh release download "$tag" -R "$repo" -p "$asset" -p SHA256SUMS
  grep "  $asset$" SHA256SUMS > selected.sha256
  if command -v sha256sum >/dev/null; then
    sha256sum -c selected.sha256
  else
    shasum -a 256 -c selected.sha256
  fi
  mkdir -p "$HOME/.local/bin"
  install -m 755 "$asset" "$HOME/.local/bin/pr-approver"
)
```

Add `$HOME/.local/bin` to your PATH, then sign in.

```sh
export PATH="$HOME/.local/bin:$PATH"
pr-approver version
pr-approver login
pr-approver whoami
```

Open the printed URL in a trusted browser and enter the code from your own
terminal. The browser can run on a different device. A GitHub token is optional
and only needed to join the reviewer pool.

## Request an approval

```sh
pr-approver approve 'repo-name#123'
```

By default, the CLI and the `confirm-pr` skill request approval for the current
PR head when the server processes the request. To pin a specific commit
manually, pass `--head <full-sha>`. Use `--json` for machine-readable output.
If the connection drops, run `pr-approver status <request-id> --json` and check
GitHub before retrying. The bot posts a summary in Slack under its own name.

Use `pr-approver account` to manage devices, `pr-approver github connect` to
connect or rotate a reviewer token in the browser, and `pr-approver logout`
to revoke the current device. Joining the reviewer pool allows other channel
members to request approvals under your GitHub identity.
