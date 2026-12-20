# PR Approver

Request a GitHub pull request approval from your terminal or coding agent.
PR Approver selects an eligible reviewer, submits the review under that
reviewer’s GitHub account and posts the result in Slack.

The CLI and skill are public. To request an approval, you need a supported
repository and membership in your team’s private Slack channel.

## Install the CLI

Install the latest release on macOS or Linux (amd64 or arm64).

```sh
curl -fsSL https://raw.githubusercontent.com/mikhail-fedosenko/pr-approver/main/install.sh | sh
```

The [installer](install.sh) downloads the matching binary from the
[latest release](https://github.com/mikhail-fedosenko/pr-approver/releases/latest),
checks it against `SHA256SUMS` and installs it in `~/.local/bin`. Run the same
command to update. It uses `curl` and either `sha256sum` or `shasum`.

If needed, add the install directory to your shell profile.

```sh
export PATH="$HOME/.local/bin:$PATH"
```

### Sign in

```sh
pr-approver version
pr-approver login
pr-approver whoami
```

Open the printed URL in a trusted browser, sign in with Slack and enter the
code from your own terminal within 10 minutes. You can use a browser on
another device, including when working over SSH. You only need a GitHub token
if you choose to join the reviewer pool.

### Install a specific version

Download the script first to review it or choose a specific release.
This example installs [v0.1.0](https://github.com/mikhail-fedosenko/pr-approver/releases/tag/v0.1.0)
in `~/.local/bin`. Set `PR_APPROVER_INSTALL_DIR` to another absolute path to change the destination.

```sh
curl -fsSL https://raw.githubusercontent.com/mikhail-fedosenko/pr-approver/main/install.sh -o install.sh
PR_APPROVER_INSTALL_DIR="$HOME/.local/bin" sh install.sh v0.1.0
```

You can also download the binaries and checksums directly from
[GitHub Releases](https://github.com/mikhail-fedosenko/pr-approver/releases).
Choose `darwin` for macOS or `linux` for Linux, and `arm64` for Apple silicon
or 64-bit ARM, or `amd64` for Intel and AMD x86-64.

## Install the skill

Run the following command and select your coding agent in the installer.

```sh
npx skills add mikhail-fedosenko/pr-approver --skill confirm-pr --global
```

Ask your agent to request an approval for a PR. The
[confirm-pr skill](skills/confirm-pr/SKILL.md) checks existing reviews, uses the
CLI and verifies the result on GitHub. Give it a PR link or ask about the
current branch. The agent can identify the repository from Git and GitHub.

With the CLI installed, the skill never uses Slack MCP, even if sign-in or a
request fails. If the CLI is missing, the skill can post from your Slack
account using Slack MCP. It uses a configured channel or looks for a unique
private `#pr-approver` channel. If it cannot identify the destination, it asks
for the channel link. Slack may send you thread notifications on this path.

## Request an approval

```sh
pr-approver approve 'repo-name#123'
```

You can also pass the full GitHub PR URL. The CLI and the skill request
approval for the current PR head when the server processes the request.
To pin a commit manually, pass `--head <full-sha>`. Use `--json` for
machine-readable output.

For each new approval, the bot posts the requester, reviewer and commit
under its own name in Slack. If the connection drops, run
`pr-approver status <request-id> --json` and check GitHub before retrying.

## Manage access

- `pr-approver account` prints a link to manage your devices.
- `pr-approver logout` revokes this device.
- `pr-approver github connect` prints a link to connect or replace a reviewer
  token in the browser. Joining the reviewer pool lets other channel members
  request approvals under your GitHub identity.
