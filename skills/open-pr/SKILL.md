---
name: open-pr
description: Push the current branch and open a GitHub pull request for it — drafts a title and description from the branch's commits, shows the draft, and confirms before creating. Use when asked to open, create, or submit a pull request, or when a feature/fix on the current branch is ready for review.
argument-hint: "[optional target branch, or extra context for the PR description]"
---

Request: $ARGUMENTS

Use the connected GitHub MCP tools (GitHub's remote server, scoped to the pull-request toolset) to create the PR, and git via Bash for local operations. Tool names are GitHub's documented ones (e.g. `create_pull_request`) — if a connected tool's real name differs, use the closest match by description.

## Steps

1. **Resolve branches.** Current branch: `git branch --show-current`. Base branch: whatever's named in `$ARGUMENTS`, otherwise the repository's default branch.
   - Already on a branch other than the default → use it as-is (this is the normal case if `/work-on-story` already created one).
   - Still on the default branch (main/master), with uncommitted or committed changes to work with → create and check out a new branch before continuing, so nothing lands on the default branch. Name it `<ISSUE-KEY>-<short-slug>` if this session worked on a Jira issue (via `/work-on-story`) but somehow didn't already branch, otherwise a short slug of the change.
   - On the default branch with nothing to work with (clean tree, no ahead commits) → stop, there's nothing to open a PR from.

2. **Confirm there's something to PR.** Check the current branch has commits ahead of the base (`git log <base>..HEAD --oneline`). None, but there are uncommitted changes → point that out and stop; this skill opens PRs, it doesn't commit for you. Nothing at all → stop and report there's nothing to open a PR for.

3. **Push the branch.** If it isn't pushed yet, or is behind its remote counterpart, push it (`git push -u origin <branch>` or equivalent) — a normal git operation, subject to your usual permission prompts.

4. **Draft the PR.** Title: a concise summary of the change — read the commit subjects, don't just restate the branch name. Body: a short bullet summary of what changed, drawn from the commits and this conversation's context. If this session worked on a Jira issue (e.g. via `/work-on-story`), include a reference line such as "Refs ENG-123" — don't invent one if no issue was involved.

5. **Confirm, then create.** Show the drafted title, body, base branch, and head branch, and ask (`AskUserQuestion`): Create as-is / Let me revise / Cancel. "Revise" → apply the requested edit and create that version, no second confirmation round. "Cancel" → stop, nothing created.

6. **Create and report.** Call the GitHub pull-request creation tool with the confirmed title/body/base/head. Report the PR URL. If it fails (e.g. a PR already exists for this branch), report the error verbatim rather than guessing a fix.

## Rules

- Never create a PR without showing the draft and getting a yes first.
- Never push to the base branch directly, and never merge — this skill only opens the PR.
- If it's unclear which repository or remote to target (e.g. multiple remotes configured), ask rather than guessing.
