---
name: read-diagram
description: Fetch and interpret a .drawio flowchart or UML diagram — from a Jira attachment, a GitHub-hosted file, a Google Drive link, or a direct URL — and describe its structure in plain language. Use when asked to read, check, or understand a draw.io/diagrams.net diagram, a linked flowchart, or a UML diagram, especially one referenced from a Jira story.
argument-hint: "[diagram URL, Jira attachment reference, or where to find it]"
---

Diagram reference: $ARGUMENTS

draw.io has no single cloud account or hosted MCP server — a diagram lives wherever it was saved. Fetch the raw `.drawio` file from the right place based on where the link points, then read it as XML directly; no diagram-specific tool is needed for that part.

## Steps

1. **Identify the source from the URL/reference.**
   - **Jira attachment** (a Jira URL, or "the diagram on this issue") → use the connected Jira MCP tools (`atlassian` server) to fetch the attachment's raw content.
   - **GitHub** (`github.com/.../blob/...` or `raw.githubusercontent.com/...`) → normalize to the raw file URL if needed and fetch with `WebFetch`. This only works for public repos — the `github` MCP server here is scoped to pull-request tools only, not repo contents. If the repo is private and this fails, say so plainly rather than guessing at the content; broadening the `github` server's toolset to include `repos` (see the "Customizing" section of the README) would fix it, but don't do that yourself without being asked.
   - **Google Drive** (`drive.google.com/...`) → use a connected Google Drive tool if one is available in this environment (e.g. `download_file_content` / `read_file_content`). None available → tell the user to connect a Google Drive connector (claude.ai Settings → Connectors) or share the file another way; don't fail silently.
   - **A direct/public URL** to a `.drawio` file → `WebFetch`.

2. **Decode the content.** A `.drawio` file's `<diagram>` element is compressed by default (URL-encoded, raw-deflated, then base64) — if what you fetched looks like base64 text rather than readable `<mxGraphModel>` XML, decode it with `${CLAUDE_PLUGIN_ROOT}/scripts/decode-drawio.py` (pipe the `<diagram>` element's inner text into it via stdin). If it's already plain XML (compression was off at export time), skip this step.

3. **Read the mxGraph XML.** Each `mxCell` is either a vertex (`vertex="1"`, a shape/node — read its `value` for the label, `style` for shape type) or an edge (`edge="1"`, a connection — read `source`/`target` for what it connects, `value` for any edge label). Multiple `<diagram>` elements mean multiple pages/tabs — note each one.

4. **Describe the diagram in plain language**: the shapes/nodes and their labels, how they connect and in what direction, any groupings/swimlanes/containers, and the overall flow (e.g. "a linear flow from Start through three decision points to two possible end states" or "a class diagram with four classes; Order has a one-to-many association with OrderLine"). This is a structural read of the underlying data, not a rendered image — say so if anything in the file looks malformed or unparseable rather than guessing at what it shows.

## Rules

- Don't widen the `github` MCP server's scope or add new MCP servers on your own initiative to make a fetch work — report the limitation instead and let the user decide.
- Don't invent diagram content you couldn't actually parse from the XML.
