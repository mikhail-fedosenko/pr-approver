---
name: confirm-pr
description: "Use PR Approver when the user asks for a pull request approval (подтверди PR), or when their explicit merge instructions require a missing approval."
---

# Confirm a pull request

1. Establish authorization for this specific approval from the user request and applicable instructions. A request for code review, a quotation or an edit to this skill does not authorize approval. Merging requires separate authorization.
2. Resolve the explicit target or the unambiguous current PR using the available GitHub tools. Ask if unclear. Require an open, non-draft PR in the team's supported GitHub organization. Get the canonical PR URL and check the reviews on the current commit. If that commit already has a valid approval, report it and stop.
3. If the CLI is missing, use the [Slack fallback](#slack-fallback) or follow the [installation instructions](https://github.com/mikhail-fedosenko/pr-approver#install-the-cli) if the user wants it installed.
4. With the CLI, run `pr-approver whoami --json`. If login is required, run `pr-approver login`, give the user the URL and device code, and wait for them to sign in. Keep credentials out of chat. Stop on access denial.
5. Run `pr-approver approve '<canonical PR URL>' --json` once. Let the server select the current PR head when it processes the request. If the result is uncertain, check `pr-approver status <request-id> --json` when an ID is available and inspect GitHub. Never resubmit an uncertain request through Slack.
6. After either path, verify the reviewer and approved commit against the current GitHub head. Report missing, stale or unsuccessful approval explicitly.

## Slack fallback

Use this only when the CLI is absent and no approval has been submitted. Use the team's configured private PR Approver channel in the correct Slack workspace. If the destination is unknown, ask the user for the channel link before posting.

Use Slack MCP to post the canonical PR URL as a top-level message from the user's account. Reply in its thread with `yes <repo>#<number>` for the authorized PR only. Wait for the bot to update the card, then verify on GitHub. If posting is unavailable, provide the PR URL and exact reply for manual submission.
