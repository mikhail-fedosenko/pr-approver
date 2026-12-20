# PR Approver

Request a GitHub pull request approval from your terminal or coding agent.
PR Approver selects an eligible reviewer, submits the review under that
reviewer’s GitHub account and posts the result in Slack.

To request an approval, you need a supported
repository and membership in your team’s private Slack channel.

To let other channel members request approvals under your GitHub identity - join the reviewer pool.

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

## Install the skill

Run the following command and select your coding agent in the installer.

```sh
npx skills add mikhail-fedosenko/pr-approver --skill confirm-pr --global
```

When discussing a PR, tell your agent “approve that PR” or “подтверди ПР”.
You can also include a PR link or ask about the current branch. The
[confirm-pr skill](skills/confirm-pr/SKILL.md) checks existing reviews, uses the
CLI and verifies the result on GitHub.

With the CLI installed, the skill never uses Slack MCP. If the CLI is missing, the skill can post from your Slack
account using Slack MCP.

## Request an approval

```sh
pr-approver approve 'repo-name#123'
```

You can also pass the full GitHub PR URL.

For each new approval, the bot posts an info message in Slack.

## Manage access

- `pr-approver account` prints a link to manage your devices.
- `pr-approver logout` revokes this device.
- `pr-approver github connect` prints a link to connect or replace a reviewer
  token in the browser. Joining the reviewer pool lets other channel members
  request approvals under your GitHub identity.
