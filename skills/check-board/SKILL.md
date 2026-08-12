---
name: check-board
description: List Jira issues (e.g. open/in-progress issues, or issues assigned to you) so you can pick one to work on. Read-only — never transitions or comments on anything. Use when asked what's on the board, what's ready, what's next, or to find an issue's exact key before running /work-on-story.
argument-hint: "[optional filter, e.g. a project key, sprint, or 'assigned to me']"
---

Filter/request: $ARGUMENTS

Use the connected Jira MCP tools (Atlassian's remote server) to search for issues matching the filter above. If no filter was given, default to issues assigned to the current user across accessible projects, or the most recently updated open issues if that isn't resolvable.

Present the results as a table: key, summary, status, assignee — so an exact key can be copied into `/work-on-story <key>`.

This skill only ever reads. Do not transition any issue, add any comment, or delegate to `architect` — that's `/work-on-story`'s job, not this one.
