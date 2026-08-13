# java-nextjs-fullstack

A Claude Code plugin for developing full-stack apps with a **Spring Boot / Maven** backend and a **Next.js / npm** frontend. General-purpose — it detects project layout at runtime rather than assuming a fixed repo structure, so it works in a single Maven project, a single Next.js project, or a monorepo containing both.

## What's included

### Skills

| Skill | Type | Purpose |
|---|---|---|
| `backend-conventions` | reference (auto-loads) | Layering, DTOs, validation, error handling, testing conventions for the Spring Boot side |
| `frontend-conventions` | reference (auto-loads) | App Router structure, server/client components, API calls, testing conventions for the Next.js side |
| `/new-api-endpoint` | task | Scaffold a full REST endpoint: controller → service → repository → DTOs → tests |
| `/new-page` | task | Scaffold a Next.js page/route calling the backend, with loading/error states and a test |
| `/new-jpa-entity` | task | Scaffold a JPA entity + repository |
| `/full-stack-feature` | task | Thin entry point that hands the request to the `architect` agent |
| `/work-on-story` | task | Read a Jira issue, implement it via `architect`, and move it through the Jira workflow (In Progress → In Review if the workflow has that transition — never Done) |
| `/check-board` | task | Read-only — list Jira issues so you can find the exact key to pass to `/work-on-story` |
| `/open-pr` | task | Push the current branch and open a GitHub pull request — drafts title/description from the commits, confirms before creating |
| `/address-pr-feedback` | task | Read unresolved review comments on a PR, implement the fixes via `architect`, push to the same branch, then reply to and resolve the addressed comments (confirms before posting) |
| `/read-diagram` | task | Fetch a linked draw.io/diagrams.net (`.drawio`) flowchart or UML diagram — from a Jira attachment, GitHub, Google Drive, or a direct URL — decode it, and describe its structure. Also used automatically by `/work-on-story` when a story links a diagram |

### Agents

| Agent | Purpose |
|---|---|
| `architect` | Read-only planner. Designs the approach and API contract for a feature, then delegates implementation to the agents below and verifies the result. Doesn't write code itself |
| `java-backend-developer` | Implements Spring Boot/Maven backend code and tests |
| `nextjs-frontend-developer` | Implements Next.js/TypeScript frontend code and tests |
| `api-contract-reviewer` | Read-only — diffs the frontend's actual API calls/types against the backend's actual controllers/DTOs to catch drift |
| `test-engineer` | Writes/runs/diagnoses tests on either side |
| `browser-tester` | Drives a running dev server in a real browser via Playwright MCP to visually verify a flow |

### Hooks

| Hook | Event | What it does |
|---|---|---|
| `detect-project.sh` | `SessionStart` | Detects Maven/Gradle, Spring Boot, Next.js, and package manager (npm/pnpm/yarn/bun), including in a one-level-deep monorepo, and tells Claude at session start |
| `auto-format.sh` | `PostToolUse` (Write/Edit) | Best-effort formats the file you just touched — Spotless for Java if the project's `pom.xml` already has it configured, Prettier/ESLint `--fix` for JS/TS if already installed locally. Silent, non-blocking, does nothing if the tool isn't already set up |
| `guard-dangerous-bash.sh` | `PreToolUse` (Bash) | Forces an explicit confirmation (not a hard block) before `rm -rf /` / `~` / `$HOME` or a force-push to `main`/`master` |

### MCP servers

| Server | Type | Purpose |
|---|---|---|
| `atlassian` | `http` (remote) | Atlassian's official remote Jira MCP server — read issues, list/perform workflow transitions, add comments. Used directly by `/work-on-story` and `/check-board`. Requires one-time OAuth authorization (see "Jira setup" below); no credentials stored by the plugin |
| `github` | `http` (remote) | GitHub's official remote MCP server, scoped to the pull-request toolset only (`.../mcp/x/pull_requests`) — covers creating PRs plus reading/replying to/resolving review comments. Used directly by `/open-pr` and `/address-pr-feedback`. Authenticates with a personal access token via an environment variable (see "GitHub setup" below) — this server doesn't support Claude Code's automatic OAuth |

## Install

This plugin has no marketplace — install it directly.

**Try it for one session** (from anywhere):

```bash
claude --plugin-dir "/mnt/Dev/projects/claude plugin"
```

**Make it available in every project, permanently** — symlink it into your personal skills directory so Claude Code loads it automatically as `java-nextjs-fullstack@skills-dir`:

```bash
ln -s "/mnt/Dev/projects/claude plugin" ~/.claude/skills/java-nextjs-fullstack
```

Then start a new Claude Code session anywhere. Check it loaded with `/plugin` or `claude plugin list`.

**Project-only**, shared via git: copy (not symlink) this directory's contents into a repo's `.claude/skills/java-nextjs-fullstack/` and commit it. Requires accepting the workspace trust dialog.

## Jira setup

`/work-on-story` and `/check-board` talk to Jira via Atlassian's official remote MCP server (declared in `.mcp.json`) — no API token or credentials are stored by the plugin itself.

One-time, per-user setup after installing the plugin:

1. Start (or restart) a Claude Code session with this plugin enabled.
2. Run `/mcp` and select the `atlassian` server (or run `claude mcp login atlassian`) to authorize via the browser-based OAuth flow — sign in to Atlassian and pick the Jira Cloud site to authorize.
3. Confirm it connected: `/mcp` should show `atlassian` as connected. While there, glance at its tool list — tool names/parameters are self-describing from the server and worth a quick check after any server update.

Requires a Jira Cloud site (works on the free tier, up to 10 users). Not usable with Jira Server/Data Center (self-hosted).

## GitHub setup

`/open-pr` and `/address-pr-feedback` talk to GitHub via GitHub's official remote MCP server (declared in `.mcp.json`, scoped to just the pull-request toolset). Unlike `atlassian`, this server **doesn't support Claude Code's automatic OAuth** (it fails with `Incompatible auth server: does not support dynamic client registration`) — GitHub's own docs point at a personal access token passed as a header instead, which is what's configured here. The token is never written into `.mcp.json` itself; it's read from an environment variable at connect time.

One-time, per-user setup after installing the plugin:

1. Generate a **fine-grained personal access token** at `https://github.com/settings/personal-access-tokens`, scoped to the repositories this plugin should open PRs on, with **Pull requests: Read and write** repository permission — nothing else is needed, matching the `pull_requests`-only toolset configured.
2. Set it as an environment variable named `JAVA_NEXTJS_FULLSTACK_GITHUB_PAT` in your shell profile (`~/.zshrc`, `~/.bashrc`, etc.), then open a new terminal so it's inherited.
3. Start (or restart) a Claude Code session with this plugin enabled, and confirm: `/mcp` should show `github` as `connected`. A `failed` status (usually a 401) means the token is missing, wrong, or lacks the PR permission — check the env var is set in the shell that launched Claude Code.

This is a token, not OAuth, so it doesn't auto-refresh: regenerate it before it expires and update the same environment variable — no plugin edits needed. Works with GitHub.com repositories the token has access to. For GitHub Enterprise Server (self-hosted), the endpoint differs — see GitHub's own MCP docs.

## Diagrams (draw.io / diagrams.net)

`/read-diagram` reads `.drawio` flowcharts and UML diagrams linked from a Jira story (or anywhere else) — deliberately **without** a dedicated draw.io MCP server. draw.io isn't a cloud service with an account of its own; a diagram lives wherever it was saved, and the MCP servers that exist for it all require a live editor session (a browser extension or local editor instance), which doesn't fit reading something linked asynchronously from a Jira issue. Instead, it fetches the raw file from wherever it actually is — a Jira attachment (via `atlassian`), a public GitHub URL (`WebFetch`), or a Google Drive link (via a Drive connector, if one is available in your environment) — decodes it with `scripts/decode-drawio.py` (draw.io compresses the XML by default: URL-encode → deflate → base64), and reads the resulting mxGraph XML directly to describe the diagram's structure. No setup needed beyond what Jira/GitHub setup above already covers; a private GitHub repo or an unconnected Google Drive are the two cases it can't reach on its own, and it'll say so rather than guessing.

## Usage

- Just describe what you want — the reference skills load automatically and Claude will reach for the right agent/task skill for backend-only, frontend-only, or full-stack work, including delegating to `architect` on its own for non-trivial requests.
- Or invoke directly: `/new-api-endpoint POST /api/v1/orders`, `/new-page product detail page at /products/[id]`, `/full-stack-feature add a "favorite items" feature`.
- `/check-board` to see what's open, then `/work-on-story ENG-123` to implement a specific issue end-to-end (reads it, moves it to In Progress, runs the `architect` pipeline, moves it to In Review or reports readiness).
- `/open-pr` once a branch is ready — pushes it and opens a GitHub PR, showing you the title/description before creating it.
- `/address-pr-feedback` once a reviewer's left comments — implements the requested changes, pushes to the same branch, and replies to/resolves what it addressed (after confirming the replies with you).
- `/read-diagram <link>` to see what's in a linked flowchart/UML diagram — or just link one in a Jira story you `/work-on-story`, it's picked up automatically.
- `@architect` to force planning + delegation explicitly for anything where you want the approach designed before code is written.
- `@java-backend-developer` / `@nextjs-frontend-developer` to force one side directly, skipping planning, for small well-defined changes.

## Customizing

- Edit `hooks/hooks.json` and the scripts in `scripts/` to change or remove the auto-format/guard behavior — e.g. delete the `PostToolUse` block if you don't want formatting on every edit.
- Edit `skills/backend-conventions/SKILL.md` and `skills/frontend-conventions/SKILL.md` to encode your team's actual conventions once you have real project code to point at (test framework choices, DTO style, styling approach, etc.).
- Edit `.mcp.json` to point at a different Jira/GitHub MCP endpoint (e.g. a broader GitHub toolset than just `pull_requests`, or the Jira API-token variant) or add more MCP servers.
- Add more agents/skills the same way as the existing ones — anything dropped into `agents/` or `skills/<name>/SKILL.md` is picked up automatically.

## Not included — optional extensions worth adding later

These weren't included by default because they need environment-specific setup or credentials the plugin can't assume, but are natural next additions:

- **More MCP servers**: a database MCP server (schema-aware queries against your actual Postgres/MySQL instance), or Trello/Notion as siblings to the Jira integration, or broader GitHub toolsets (issues, Actions, repo contents — `/open-pr` only requests `pull_requests`). Two wiring patterns already exist to copy: plugin-wide via `.mcp.json` at the plugin root (like `atlassian`/`github`) when a server should be broadly available, or agent-scoped inline in an agent's own frontmatter (like `browser-tester`'s Playwright server) when it should be lazy-started and tied to one agent only.
- **LSP servers**: install the official `typescript-lsp` plugin (`/plugin install typescript-lsp@...`) for live TypeScript diagnostics. There's no official Java language server plugin yet; `jdtls` (Eclipse JDT) can be wired up manually via a `.lsp.json` if you want live Java diagnostics, but the setup is JDK/path-specific enough that it's better done once you know the target machine.
- **Monitors**: a background monitor that tails `mvn spring-boot:run` / `npm run dev` output and surfaces errors as notifications — left out because the correct run command is very project-specific; once you've run `/run-skill-generator` (bundled in Claude Code) to record how this project actually launches, a monitor can reuse that recorded recipe.
- **More agents**: a `security-reviewer` (OWASP-focused pass over new endpoints/forms) follows the same pattern as the agents already here.
- **Output styles / themes**: cosmetic, add only if wanted.
