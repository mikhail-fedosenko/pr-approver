---
name: confirm-pr
description: 'Request a GitHub pull request approval for instructions like "approve PR", "approve <PR URL> "подтверди ПР" or "подтверди PR". Also use when an explicitly requested merge needs a missing approval. Exclude code review alone and quoted examples.'
---

# Confirm a pull request

1. Check that the user authorized this approval. A code review request, a quotation or an edit to this skill does not authorize approval. Merging requires separate authorization.
2. Use the supplied GitHub PR URL or the single PR clearly under discussion, even if another branch is checked out. For a current-branch request or when there is no other context, use Git remotes and GitHub PR tools to find the branch’s open PR. Ask for the link if the target is missing or ambiguous. Confirm the canonical URL and base repository (owner and name) on GitHub, including for forks. Stop for a draft, closed PR or unsupported repository.
3. Check the PR's review history across all commits and GitHub's current review requirements.
   - If the PR has never been approved, proceed to step 4.
   - If the PR has been approved, report the existing approval and stop unless GitHub explicitly requires another approval (for example, `reviewDecision: REVIEW_REQUIRED`). A new commit, pending CI or a generic merge blocker alone never justifies another request.
   - When GitHub explicitly requires another approval, allow one additional request per PR across all commits and sessions. Check prior requests and reviews first. If the extra request was already submitted or its outcome is uncertain, report the blocker and stop.
4. Use the [CLI](#cli) whenever installed. Look for `pr-approver` on PATH and in `${PR_APPROVER_INSTALL_DIR:-$HOME/.local/bin}`. Use its full path if necessary. Only use the [Slack fallback](#slack-fallback) when the CLI is absent and no request has been submitted. If the user prefers to [install the CLI](https://github.com/mikhail-fedosenko/pr-approver#install-the-cli), resume here after installation.
5. After either path, verify the reviewer, approval and current review requirements on GitHub. If approval is still required after the extra request, report the blocker and stop.

## CLI

1. Run `pr-approver whoami --json`. On `login-required`, run `pr-approver login`, show the user the URL and device code, and wait for sign-in. Stop if sign-in fails or access is denied. Keep credentials out of chat.
2. Run `pr-approver approve '<canonical PR URL>' --json` once. The server uses the current PR head when processing the request.
3. If the outcome is uncertain, check `pr-approver status <request-id> --json` when an ID is available and inspect GitHub. Report any remaining error. Never switch to Slack MCP for a CLI error, access denial or timeout.

## Slack fallback

1. If Slack MCP is unavailable, give the user the PR URL and the exact thread reply from step 4 for manual submission, then stop.
2. Use a channel link or ID from the user's instructions if provided. Otherwise, look for an active private channel named exactly `pr-approver` in the user's Slack workspace. List the user's channels with `types=private_channel` and `name_prefix=pr-approver`, or search channels with `channel_types=private_channel` and the keyword `pr-approver`. Filter out archived channels and partial matches.
3. Use the channel ID only when the workspace and destination are unambiguous. If you cannot verify a unique destination, ask for the channel link before posting.
4. Post the canonical PR URL from the user's Slack account as a top-level message. Reply in that thread with `yes <repo>#<number>` for the authorized PR only. Wait for the bot to update the card, then verify on GitHub.
