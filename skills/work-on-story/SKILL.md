---
name: work-on-story
description: Implement a specific Jira story end-to-end — read it, move it to In Progress, implement it via the architect pipeline, run tests, and move it to review (or report it's ready) when done. Use when asked to work on, implement, start, or pick up a specific Jira issue/ticket, given its key (e.g. "ENG-123") or a clear enough description to find it.
argument-hint: "[issue key, e.g. ENG-123, or a description of the story]"
---

Issue to work on: $ARGUMENTS

Use the connected Jira MCP tools (Atlassian's remote server) directly, and the `Agent` tool to delegate implementation. The tool names below are Atlassian's documented ones — if a connected tool's real name or shape differs, use the closest match by description rather than failing outright.

## Steps

1. **Identify the issue.** A key matching a `PROJECT-123` shape → fetch it directly (`getJiraIssue` or equivalent). A vague description instead → search for it first. Exactly one strong match → use it. Zero or multiple plausible matches → stop, list the candidates (or say none were found), and ask which key to use. Never guess a key.

2. **Read and summarize.** Fetch the full description, acceptance criteria, issue type, and current status. Turn it into a clear, self-contained requirement in plain language (not Jira's raw markup) — this is what you'll hand to `architect`. Keep the issue key and title for traceability.

3. **Move to "In Progress".** Call the "list transitions" tool (`getTransitionsForJiraIssue` or equivalent) for the issue's *current* status first, always — transition IDs are workflow/project-specific and only valid from the current state, never hardcode or guess one. Find a transition whose name case-insensitively matches "in progress" (or a close equivalent, e.g. "start progress") and call the transition tool with its ID. Already in an in-progress-like status → skip. No matching transition exists → proceed anyway and note it in your final report.

4. **Delegate implementation.** Use the `Agent` tool to delegate to `architect` with the requirement from step 2 (include the issue key/title for context). Let it design the approach, delegate to the backend/frontend specialists, verify the contract, and confirm tests pass. Don't implement anything yourself; don't second-guess its approach.

5. **Evaluate the result.**
   - Incomplete, blocked, or failing tests → add a Jira comment explaining the blocker plainly, and report the same back. Stop here — the issue stays where it is (typically "In Progress").
   - Success → continue.

6. **Move to review, if possible.** Call "list transitions" again — fresh call, since the valid set may have changed since step 3. Look for a transition whose name case-insensitively contains "review" (e.g. "In Review", "Ready for Review", "Code Review"). Found → transition to it. Not found → leave the issue at its current status. **Never transition to a Done/Closed/Resolved-like status, under any circumstance** — that's always a human decision, not something this skill does automatically.

7. **Comment and report.** Add a Jira comment summarizing what was implemented (files touched, contract, test status — from `architect`'s report) and the outcome: moved to review / complete but staying "In Progress" because no review transition exists / blocked (with the reason). Relay the same summary back in this conversation — issue key/title, `architect`'s full report including any assumptions it flagged, every transition performed or explicitly not performed and why, and the comment posted. Don't re-summarize `architect`'s report away.
