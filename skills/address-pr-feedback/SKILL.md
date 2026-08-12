---
name: address-pr-feedback
description: Read the unresolved review comments on a pull request, implement the requested changes via the architect pipeline, push them to the same branch, and reply to (and resolve) the comments that were addressed. Use when asked to address PR feedback, check/apply review comments, handle requested changes, or respond to what a reviewer said on a pull request.
argument-hint: "[optional PR number or URL, otherwise the current branch's open PR]"
---

Request: $ARGUMENTS

Use the connected GitHub MCP tools (pull-request toolset) directly, and the `Agent` tool to delegate implementation. Tool names below are GitHub's documented ones (`pull_request_read`, `add_reply_to_pull_request_comment`, `pull_request_review_write`) — if a connected tool's real name differs, use the closest match by description.

## Steps

1. **Identify the PR.** A number or URL in `$ARGUMENTS` → use it directly. Otherwise find the open PR whose head branch matches the current branch (`git branch --show-current`). None found → stop and say so; don't guess which PR was meant.

2. **Check out the PR's branch.** Fetch and check it out if you aren't already on it, before making any changes — implementation must land on the PR's actual branch, not whatever was checked out before.

3. **Fetch feedback.** Use `pull_request_read` (`get_review_comments` for inline code comments, `get_comments` for general PR comments). Keep only unresolved threads / not-yet-addressed comments — skip anything already resolved.

4. **Turn feedback into concrete changes.** For each comment, decide: is this an actual request to change something (bug, requested edit, "please do X"), or just a question/discussion/approval with nothing to act on? Only act on the former. If a comment is a real request but its intent is ambiguous, don't guess — note it and ask which reading is correct, or reply asking for clarification instead of silently skipping it.

5. **Delegate implementation.** Use the `Agent` tool to delegate to `architect` with the concrete list of changes (include each comment's file/line context). Let it design the approach, delegate to the backend/frontend specialists, and confirm tests pass. Don't implement anything yourself.

6. **Commit and push.** Commit the changes and push to the PR's branch — this updates the existing PR automatically, no separate "update PR" call needed for the code itself.

7. **Draft replies.** One per comment you addressed, briefly noting what changed (or, for a comment you decided not to act on and why). Write them the way a developer would — factual, brief, no AI preamble.

8. **Confirm, then post.** Show the drafted replies and which threads you'd mark resolved, and ask (`AskUserQuestion`): Post as-is / Let me revise / Skip posting replies. "Revise" → apply the edit and post that version, no second confirmation round. "Skip" → push the code changes but don't reply or resolve anything; say so in the report. Otherwise, for each addressed comment: `add_reply_to_pull_request_comment`, then `pull_request_review_write` → `resolve_thread`.

9. **Report.** What was addressed and how, what was skipped/left for clarification and why, the commit(s) pushed, and which replies/resolutions were posted (or that posting was skipped).

## Rules

- Never resolve a thread you didn't actually address.
- Never guess at an ambiguous request — ask, in the reply or in the conversation, rather than implementing the wrong thing.
- Never post replies or resolve threads without the confirm step in 8.
- If nothing unresolved is found, say so and stop — don't invent work.
