# Claude Code Capabilities

What Claude Code can do, when to use each feature, and how they connect.

---

## At a Glance

| Feature | What it does | When to use |
|---------|-------------|-------------|
| [CLAUDE.md](#claudemd) | Persistent instructions loaded every session | Project standards, team conventions |
| [Rules](#rules) | Path-scoped conditional instructions | Language/framework-specific guidance |
| [Skills](#skills) | Reusable prompt scripts with automation | Repeatable workflows, slash commands |
| [Subagents](#subagents) | Isolated AI workers with custom roles | Delegating focused tasks, preserving context |
| [Agent Teams](#agent-teams) | Multiple independent Claude instances | Large parallel work across files |
| [Memory](#memory) | Persistent learning across sessions | Claude remembering preferences, context |
| [Hooks](#hooks) | Deterministic automation on events | Enforcing rules Claude cannot skip |
| [MCP Servers](#mcp-servers) | External tool integration | Database, browser, Slack, GitHub access |
| [Permissions](#permissions) | Safety and oversight control | Controlling what Claude can do |
| [Worktrees](#worktrees) | Git-isolated parallel development | Multiple agents editing without conflicts |
| [Headless Mode](#headless-mode) | Non-interactive scripting | CI/CD pipelines, batch processing |
| [Scheduled Tasks](#scheduled-tasks) | Recurring automated work | PR reviews, dependency audits, monitoring |
| [Plugins](#plugins) | Packaged feature bundles | Distributing configs to a team |

---

## CLAUDE.md

**What:** Markdown instructions injected into Claude's system prompt every session.

**Use case:** Define project-wide standards that Claude must always follow -- coding conventions, architecture decisions, available commands, project structure.

**Key features:**
- `@path/to/file` imports other files inline (max 5 hops)
- Nested CLAUDE.md in subdirectories loads on-demand when Claude reads files there
- Keep under 200 lines for best adherence

**Hierarchy (all loaded, higher priority wins):**
1. Managed policy (org-wide, cannot override)
2. Project `.claude/CLAUDE.md` or `./CLAUDE.md`
3. User `~/.claude/CLAUDE.md`
4. Subdirectory CLAUDE.md files (lazy-loaded)

**When to use CLAUDE.md vs other features:**
- CLAUDE.md: what must always be true (standards, conventions, project structure)
- Rules: same but conditional on file paths
- Memory: what Claude discovers and learns over time
- Skills: repeatable workflows you invoke

---

## Rules

**What:** Individual markdown files that load conditionally based on file path patterns.

**Use case:** TypeScript rules that only load when working on `.ts` files. Testing rules that only load in test files. Framework rules that only apply in specific directories.

**How they work:**

```yaml
---
paths:
  - "src/**/*.ts"
  - "**/*.test.ts"
---

Rule content here.
```

Rules without `paths:` frontmatter load unconditionally (same as CLAUDE.md content).

**Locations:**
- `~/.claude/rules/` -- personal, all projects
- `.claude/rules/` -- project, shared with team

**Layering pattern:** Base rules (unconditional) + specific rules (path-scoped). Example: base testing strategy loads for all test files, React-specific testing rules load only for `.test.tsx`.

---

## Skills

**What:** Reusable prompt scripts you invoke with `/skill-name`. Think of them as Claude automation scripts -- they can inject shell output, restrict tools, override models, and run in isolated contexts.

**Use case:** Deployments, code reviews, PR summaries, flashcard generation, linting workflows -- any task you repeat.

**Key features:**

| Feature | What it does | Example |
|---------|-------------|---------|
| `$ARGUMENTS` | User input substitution | `/fix-issue 123` -> `$ARGUMENTS` = `123` |
| `` !`command` `` | Shell injection (runs before Claude sees it) | `` !`gh pr diff` `` injects the actual diff |
| `context: "fork"` | Runs in isolated subagent | Long research that would pollute main context |
| `model: "opus"` | Override model for this skill | Ensure complex tasks use strongest model |
| `allowed-tools` | Restrict available tools | Read-only skill that cannot edit files |
| `description` | Auto-invocation trigger | Claude suggests the skill when your prompt matches |
| `paths` | Conditional activation | Skill only available when matching files exist |

**Shell injection example (`` !`command` ``):**

```yaml
---
name: pr-summary
context: fork
---

PR context:
- Diff: !`gh pr diff`
- Comments: !`gh pr view --comments`

Summarize this PR.
```

The shell commands run first, their output replaces the placeholders, then Claude sees the full context. This is preprocessing, not Claude executing commands.

**Locations:**
- `~/.claude/skills/<name>/SKILL.md` -- personal, all projects
- `.claude/skills/<name>/SKILL.md` -- project, shared with team

**Built-in skills:**

| Skill | What it does |
|-------|-------------|
| `/batch` | Decomposes large tasks into 5-30 parallel units in isolated worktrees |
| `/simplify` | Reviews changed code with 3 parallel review agents |
| `/loop` | Runs a prompt repeatedly on an interval |

---

## Subagents

**What:** Isolated AI workers with their own context window, system prompt, tools, and optional persistent memory. Claude delegates tasks to them and gets results back.

**Use case:** Focused specialists that don't consume your main conversation's context. Code reviewer, researcher, debugger, database analyst.

**Key difference from skills:** Skills run inline in your conversation. Subagents get their own Claude instance with a separate context window.

**Definition:**

```yaml
---
name: reviewer
description: "Code review agent for pull requests"
tools: "Read, Grep, Glob, Bash(git diff *)"
model: "sonnet"
maxTurns: 15
permissionMode: "plan"
memory: "project"
isolation: "worktree"
---

You are a senior code reviewer. Focus on correctness, security, and edge cases.
```

**Key options:**

| Option | What it does |
|--------|-------------|
| `tools` / `disallowedTools` | Restrict what the agent can use |
| `model` | Pin to specific model (sonnet for speed, opus for quality) |
| `permissionMode` | `plan` for read-only, `acceptEdits` for autonomous work |
| `memory` | Persistent learning across sessions (user/project/local scope) |
| `isolation: "worktree"` | Agent works in isolated git checkout |
| `maxTurns` | Limit how long the agent can run |
| `skills` | Pre-load specific skills into the agent |
| `mcpServers` | Give the agent access to specific MCP tools |

**How Claude uses them:**
- Automatic: Claude reads descriptions and delegates matching tasks
- Explicit: "Use the reviewer agent to check this PR"
- @-mention: `@"reviewer (agent)" check the auth module`
- Session-wide: `claude --agent reviewer` (entire session uses this agent)

**Locations:**
- `~/.claude/agents/<name>/<name>.md` -- personal
- `.claude/agents/<name>/<name>.md` -- project

**Practical patterns:**

| Agent | Tools | Mode | Purpose |
|-------|-------|------|---------|
| Code reviewer | Read, Grep, Glob | plan (read-only) | Review without editing |
| Debugger | Read, Grep, Bash, Edit | acceptEdits | Investigate and fix |
| Researcher | Read, Grep, WebFetch | plan | Deep research, report back |
| DB analyst | Bash (with SQL validation hook) | plan | Query-only database access |

---

## Agent Teams

**What:** Multiple fully independent Claude instances working in parallel, communicating via messages and a shared task list. Unlike subagents (which report to the main agent), teammates are peers.

**Status:** Experimental. Enable with `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`.

**Use case:** Large tasks that benefit from true parallelism -- multiple reviewers checking different aspects of a PR, separate agents building frontend/backend/tests simultaneously.

**How it works:**
1. Lead (your session) spawns teammates with specific roles
2. Teammates claim tasks from a shared task list
3. Teammates can message each other directly
4. Each has its own context window (tokens scale linearly)

**Subagents vs Teams:**

| | Subagents | Agent Teams |
|---|-----------|-------------|
| Communication | Report back to main only | Peer-to-peer messaging |
| Independence | Controlled by main | Fully autonomous |
| Cost | Lower (results summarized) | Higher (full instances) |
| Best for | Quick focused tasks | Complex parallel work |

**"AI Company" pattern:**

```
Lead: Coordinates work, synthesizes results
  Architect: Designs system, writes specs
  Frontend dev: Builds UI components
  Backend dev: Implements API endpoints
  QA engineer: Writes tests, validates behavior
```

Each teammate works in their own worktree to avoid file conflicts. They claim tasks from a shared list and communicate findings to each other.

**Guidelines:**
- 3-5 teammates works well. More = more token cost and coordination overhead
- Each teammate should own separate files to avoid merge conflicts
- Teammates don't inherit the lead's conversation history -- include full context in spawn prompt
- Use worktrees so teammates don't step on each other

---

## Memory

**What:** Claude automatically saves and recalls context across sessions -- your preferences, corrections, project knowledge.

**Use case:** Claude remembering that you prefer Bun over npm, that the auth module was refactored last week, or that the staging environment uses a specific database.

**How it works:**
- `MEMORY.md` index (first 200 lines) loaded every session
- Individual topic files loaded on demand
- Claude writes memories when it learns something useful
- You can say "remember X" or "forget X" explicitly

**Memory types:**

| Type | Content | Example |
|------|---------|---------|
| `user` | Who you are, your role, preferences | "Senior engineer, prefers terse responses" |
| `feedback` | Corrections and confirmations | "Don't mock the database, use test containers" |
| `project` | Ongoing work context | "Auth rewrite driven by compliance, not tech debt" |
| `reference` | Pointers to external resources | "Bugs tracked in Linear project INGEST" |

**Storage:** `~/.claude/projects/<project>/memory/`

**When to use memory vs CLAUDE.md:**
- CLAUDE.md: hard rules that must always apply ("use conventional commits")
- Memory: learned context that helps Claude be more effective ("user prefers bundled PRs for refactors")

---

## Hooks

**What:** Shell commands, HTTP calls, or AI prompts that run deterministically on specific events. Unlike skills (which Claude decides to invoke), hooks ALWAYS fire when their conditions match.

**Use case:** Things Claude must never skip -- auto-formatting after edits, blocking edits to protected files, running linters, sending notifications.

**Key difference from rules/CLAUDE.md:** Rules are suggestions Claude should follow. Hooks are enforced automation that runs regardless of what Claude decides.

**Events:**

| Event | When it fires | Can block? | Use case |
|-------|--------------|------------|----------|
| `PreToolUse` | Before any tool runs | Yes | Block dangerous commands, validate SQL |
| `PostToolUse` | After a tool succeeds | No | Auto-format, auto-lint, log changes |
| `UserPromptSubmit` | When you send a message | Yes | Inject context, validate prompts |
| `SessionStart` | Session begins/resumes | No | Re-inject context after compaction |
| `FileChanged` | Watched file changes | No | Reload env vars, restart dev server |
| `Notification` | Claude needs attention | No | Desktop notification, Slack ping |
| `SubagentStart/Stop` | Agent lifecycle | No | Logging, resource management |
| `PermissionRequest` | Permission dialog | Yes | Auto-approve specific patterns |

**Hook types:**

| Type | What it does |
|------|-------------|
| `command` | Runs a shell command. Exit 0 = allow, exit 2 = block. |
| `http` | POSTs event data to an endpoint |
| `prompt` | Single-turn LLM evaluation for judgment calls |
| `agent` | Spawns a subagent for complex verification |

**Practical examples:**

Auto-format after edits:
```json
{"hooks": {"PostToolUse": [{"matcher": "Edit|Write", "hooks": [{"type": "command", "command": "npx prettier --write \"$FILE\""}]}]}}
```

Block edits to lockfiles:
```json
{"hooks": {"PreToolUse": [{"matcher": "Edit", "hooks": [{"type": "command", "command": "echo $TOOL_INPUT | jq -r .file_path | grep -q lock && echo 'Do not edit lockfiles' >&2 && exit 2 || exit 0"}]}]}}
```

Desktop notification when Claude needs attention:
```json
{"hooks": {"Notification": [{"hooks": [{"type": "command", "command": "notify-send 'Claude Code' 'Needs attention'"}]}]}}
```

---

## MCP Servers

**What:** External tools connected via Model Context Protocol. Give Claude access to databases, browsers, Slack, GitHub, cloud services, and more.

**Use case:** Claude querying your database, automating browser tests, posting to Slack, managing GitHub issues.

**Popular servers:**

| Category | Servers | What they enable |
|----------|---------|-----------------|
| Code | GitHub, GitLab, Sourcegraph | PR management, issue tracking, cross-repo search |
| Database | PostgreSQL, MySQL, SQLite, DynamoDB | Schema introspection, query execution |
| Browser | Playwright, Puppeteer | Screenshots, form filling, E2E testing |
| Communication | Slack, Email | Send messages, read channels |
| Cloud | AWS, GCP, Azure | Resource management, deployment |
| Monitoring | Sentry, Datadog | Error tracking, metrics |
| Productivity | Notion, Jira, Linear | Issue management, documentation |

**Scopes:**
- `~/.claude/.mcp.json` -- all projects (personal)
- `.claude/.mcp.json` -- this project (shared)
- Agent frontmatter `mcpServers:` -- specific agent only

**Subagent-scoped MCP:** Give an agent access to specific tools without exposing them to your main session. Example: browser agent gets Playwright, database agent gets PostgreSQL.

---

## Permissions

**What:** Six modes controlling what Claude can do without asking.

| Mode | Can read | Can edit | Can run commands | Best for |
|------|----------|----------|-----------------|----------|
| `default` | Yes | Ask | Ask | Careful, supervised work |
| `acceptEdits` | Yes | Yes | Ask | Active development |
| `plan` | Yes | No | Limited | Exploration and planning |
| `auto` | Yes | Yes | Classifier decides | Long autonomous tasks |
| `dontAsk` | Pre-approved only | Pre-approved only | Pre-approved only | CI/CD, locked environments |
| `bypassPermissions` | Yes | Yes | Yes | Isolated containers only |

**Auto mode:** A background classifier reviews each action against your rules and conversation context. Blocks hostile escalations and dangerous patterns. Falls back to prompting after repeated denials.

**Switching:** Press `Shift+Tab` during a session, or `--permission-mode` at startup.

---

## Worktrees

**What:** Git worktrees create separate checkouts of the same repo, each on their own branch. Multiple agents can edit files in parallel without conflicts.

**Use case:** Subagents or team members working on different features simultaneously. The `/batch` skill uses worktrees to parallelize large refactors.

**How to use:**
- `claude --worktree feature-name` -- start a session in a new worktree
- `isolation: "worktree"` in agent frontmatter -- agent gets its own worktree
- `/batch` -- auto-creates worktrees for parallel work units

**Cleanup:** Auto-removed if no changes made. Prompted to keep/discard if changes exist.

**`.worktreeinclude`:** Copy gitignored files (`.env`, secrets) into new worktrees:
```
.env
.env.local
config/secrets.json
```

---

## Headless Mode

**What:** Non-interactive mode for scripts and CI/CD. Claude runs a prompt and exits.

**Use case:** Automated code review in CI, batch processing files, piping data through Claude, generating reports.

**Usage:**

```bash
# Simple
claude -p "find security issues in src/"

# Pipe input
cat error.log | claude -p "diagnose the root cause"

# Structured output
claude -p "list all TODOs" --output-format json

# Streaming
claude -p "analyze this" --output-format stream-json

# With permissions
claude -p "fix and commit" --permission-mode acceptEdits

# Budget cap
claude -p "refactor auth" --max-budget-usd 5.00

# Turn limit
claude -p "investigate" --max-turns 10
```

**Output formats:**
- `text` -- plain text response
- `json` -- full JSON with metadata, cost, tokens
- `stream-json` -- real-time streaming, one JSON object per line

---

## Scheduled Tasks

**What:** Run Claude prompts on a recurring schedule.

**Three flavors:**

| Type | Where it runs | Min interval | Requires |
|------|--------------|-------------|----------|
| `/loop` | Current session | Any | Session open |
| Desktop | Local machine | 1 minute | Desktop app running |
| Cloud | Anthropic infrastructure | 1 hour | claude.ai account |

**`/loop` examples:**
```
/loop 5m check if deployment finished
/loop 1h review open PRs
/loop 30m /my-skill
```

**Cloud scheduled tasks:** Run even when your computer is off. Set up via `/schedule` or `claude trigger create`. Use cases: nightly dependency audits, daily PR reviews, weekly codebase analysis.

---

## Plugins

**What:** Packaged bundles of skills, agents, hooks, MCP servers, and settings that can be installed and shared.

**Use case:** Distributing a team's Claude Code setup as a single installable package. Example: a "frontend-tools" plugin with React skills, Playwright MCP, formatting hooks, and coding rules.

**Structure:**
```
my-plugin/
  plugin.json          # manifest
  skills/              # bundled skills
  agents/              # bundled agents
  hooks/               # bundled hooks
  .mcp.json            # bundled MCP servers
  settings.json        # bundled settings
```

**Installation:**
```bash
claude plugin install https://github.com/company/my-plugin
claude plugin install @company/my-plugin
```

**Marketplaces:** Host multiple plugins for team distribution via a marketplace JSON file.

---

## How Features Connect

```
You type a prompt
  |
  v
Hooks: UserPromptSubmit fires (can inject context or block)
  |
  v
Claude reads: CLAUDE.md + matching rules + memory
  |
  v
Claude decides: use a skill? delegate to subagent? use MCP tools?
  |
  v
Hooks: PreToolUse fires for each tool (can block)
  |
  v
Tool executes (in worktree if isolated)
  |
  v
Hooks: PostToolUse fires (can auto-format, lint)
  |
  v
Claude responds, optionally saves to memory
  |
  v
Hooks: Stop fires (can validate output)
```

**Layering example for a TypeScript API project:**

| Layer | Feature | Content |
|-------|---------|---------|
| Always loaded | CLAUDE.md | Project overview, commands, architecture |
| Always loaded | `rules/style.md` | No emojis, clean output |
| Always loaded | `rules/conventions.md` | Early returns, immutability |
| When editing .ts | `rules/typescript.md` | Strict mode, no any |
| When editing routes/ | `rules/api.md` | Validation, thin handlers |
| When editing tests | `rules/testing.md` | GWT, one assertion |
| When touching infra | `rules/infra-context.md` | Loads infra.md |
| On every edit | Hook: PostToolUse | Auto-format with Biome |
| On every bash | Hook: PreToolUse | Block destructive commands |
| Across sessions | Memory | Learned preferences |
| On demand | Skill: /deploy | Deployment workflow |
| Delegated | Agent: reviewer | Code review in plan mode |
