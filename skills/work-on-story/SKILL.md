---
name: work-on-story
description: Implement a specific Jira story end-to-end — read it, move it to In Progress, implement it via the architect pipeline, run tests, and move it to review (or report it's ready) when done. Use when asked to work on, implement, start, or pick up a specific Jira issue/ticket, given its key (e.g. "ENG-123") or a clear enough description to find it.
argument-hint: "[issue key, e.g. ENG-123, or a description of the story]"
---

Issue to work on: $ARGUMENTS

Use the connected Jira MCP tools (Atlassian's remote server) directly, and the `Agent` tool to delegate implementation. The tool names below are Atlassian's documented ones — if a connected tool's real name or shape differs, use the closest match by description rather than failing outright.

## Steps

1. **Identify the issue.** A key matching a `PROJECT-123` shape in `$ARGUMENTS` → fetch it directly (`getJiraIssue` or equivalent). A vague description instead → search for it first; exactly one strong match → use it, zero or multiple plausible matches → stop, list the candidates (or say none were found), and ask which key to use. Nothing usable in `$ARGUMENTS` at all → check this conversation for a recently-mentioned issue, then the current git branch name (`git branch --show-current`) for a `PROJECT-123`-shaped token, before asking which ticket. Never guess a key.

2. **Read and summarize.** Fetch the full description, acceptance criteria, issue type, and current status. If the description or comments link to a draw.io/diagrams.net diagram or reference a `.drawio` file, fetch and interpret it the same way the `read-diagram` skill does, and fold its structure into the requirement. Turn all of this into a clear, self-contained requirement in plain language (not Jira's raw markup) — this is what you'll hand to `architect`. Keep the issue key and title for traceability.

3. **Create a branch.** If the current branch is the repo's default branch (or clearly unrelated to this issue), create and check out a new branch before any implementation happens, named `<ISSUE-KEY>-<short-slug-of-the-title>` (e.g. `ENG-123-add-favorites-feature`) — match the repo's existing branch naming convention if one is evident from recent branches, otherwise use that pattern. Already on a branch that references this issue key → stay on it, don't create another.

4. **Move to "In Progress".** Call the "list transitions" tool (`getTransitionsForJiraIssue` or equivalent) for the issue's *current* status first, always — transition IDs are workflow/project-specific and only valid from the current state, never hardcode or guess one. Find a transition whose name case-insensitively matches "in progress" (or a close equivalent, e.g. "start progress") and call the transition tool with its ID. Already in an in-progress-like status → skip. No matching transition exists → proceed anyway and note it in your final report.

5. **Delegate implementation.** Use the `Agent` tool to delegate to `architect` with the requirement from step 2 (include the issue key/title for context). Let it design the approach, delegate to the backend/frontend specialists, verify the contract, and confirm tests pass. Don't implement anything yourself; don't second-guess its approach.

6. **Evaluate the result.**
   - Incomplete, blocked, or failing tests → add a Jira comment explaining the blocker plainly, and report the same back. Stop here — the issue stays where it is (typically "In Progress").
   - Success → continue.

7. **Move to review, if possible.** Call "list transitions" again — fresh call, since the valid set may have changed since step 4. Look for a transition whose name case-insensitively contains "review" (e.g. "In Review", "Ready for Review", "Code Review"). Found → transition to it. Not found → leave the issue at its current status. **Never transition to a Done/Closed/Resolved-like status, under any circumstance** — that's always a human decision, not something this skill does automatically.

8. **Draft the comment.** Summarize what was implemented (files touched, contract, test status — from `architect`'s report) and the outcome: moved to review / complete but staying "In Progress" because no review transition exists / blocked (with the reason). Write it the way a developer would — factual, brief, no AI preamble or meta-commentary.

9. **Confirm, then post.** Show the drafted comment and ask (`AskUserQuestion`): Post as-is / Let me revise / Skip the comment. "Revise" → apply the requested edit and post that version, no second confirmation round. "Skip" → don't post; note in the report that the comment was skipped. Otherwise post via the Jira comment tool.

10. **Report.** Relay the full summary back in this conversation — issue key/title, the branch created (if any), `architect`'s full report including any assumptions it flagged, every transition performed or explicitly not performed and why, and whether/what was posted as a comment. Don't re-summarize `architect`'s report away.
