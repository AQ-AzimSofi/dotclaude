# Claude Code Boilerplate

Personal template library for Claude Code configurations. Synced across devices via Google Drive.

New to Claude Code features? See [docs/capabilities.md](docs/capabilities.md) for what each feature does and when to use it.

## Quick Start

### First time on a new device

```bash
cd /path/to/this/repo
bash bootstrap.sh
```

This symlinks `global/`, `skills/`, and `commands/` into `~/.claude/` so they're available in every project. The script resolves its own location, so it works regardless of where the repo is mounted.

Re-run after adding new skills or commands.

### Setting up a new project

From the project directory:

```
/setup-project auto     # auto-detect stack and deploy templates
/setup-project          # interactive -- choose stack, task, permissions
/setup-project list     # show all available templates
```

This creates `.claude/` in your project with the right CLAUDE.md, rules, settings, and .claudeignore.

### Discovering infrastructure

From a project with deployed AWS resources:

```
/discover-infra                 # uses default AWS credentials
/discover-infra my-profile      # uses a specific AWS profile
```

Explores the infrastructure with read-only commands and writes `.claude/infra.md` so future sessions have context without needing credentials.

## Repository Structure

```
global/                     -> symlinked to ~/.claude/
  CLAUDE.md                    global instructions (all projects)
  rules/
    style.md                   no emojis, clean output, minimal comments
    conventions.md             early returns, immutability, max 3 params
    git.md                     conventional commits, no co-author

skills/                     -> symlinked to ~/.claude/skills/
  setup-project/SKILL.md      /setup-project -- deploy templates to any project
  discover-infra/SKILL.md     /discover-infra -- explore AWS and write context

commands/                   -> symlinked to ~/.claude/commands/
  code-reading.md              /code-reading -- interactive code review in Japanese
  codebase-to-flashcards.md   /codebase-to-flashcards -- generate Anki cards from code

templates/                  boilerplate library (deployed by /setup-project)
  base/                        always deployed
  stacks/                      language/framework-specific
  tasks/                       task-specific
  settings/                    permission presets
  claudeignore/                ignore file presets
```

## Templates

### Base (always deployed)

| File | What it does |
|------|-------------|
| `base/CLAUDE.md` | Project CLAUDE.md skeleton with placeholders to fill in |
| `base/rules/style.md` | Style rules -- no emojis, clean output, self-documenting code |
| `base/rules/git.md` | Conventional commits, small focused changes |
| `base/rules/conventions.md` | Early returns, immutability, no thin wrappers, with Bad/Good examples |
| `base/rules/infra-context.md` | Loads .claude/infra.md when touching infrastructure files |
| `base/infra.md` | Template for infrastructure context (used by /discover-infra) |

### Stacks (picked based on project language)

| Template | When to use | Scoped to |
|----------|------------|-----------|
| `stacks/typescript/` | TypeScript projects | `**/*.ts`, `**/*.tsx` |
| `stacks/python/` | Python projects | `**/*.py` |
| `stacks/react/` | React frontend projects | `**/*.tsx`, `**/*.jsx` |
| `stacks/cdk/` | AWS CDK infrastructure | `infra/**`, `cdk/**` |
| `stacks/terraform/` | Terraform infrastructure | `**/*.tf`, `**/*.tfvars` |
| `stacks/deployment/` | Projects with CI/CD pipelines | Dockerfiles, workflows, deploy scripts |

### Tasks (picked based on what you're doing)

| Template | When to use | Scoped to |
|----------|------------|-----------|
| `tasks/testing/` | Writing tests | `**/*.test.*`, `**/*.spec.*` |
| `tasks/testing/rules/testing-react.md` | React-specific testing | `**/*.test.tsx` |
| `tasks/api/` | Building APIs | routes, controllers, handlers |
| `tasks/debugging/` | Fixing bugs | Unconditional |
| `tasks/code-review/` | Reviewing code | Unconditional |

### Settings (picked based on trust level)

| Preset | When to use |
|--------|------------|
| `settings/permissive.json` | Solo dev, trusted project -- broad tool access, blocks rm -rf and force push |
| `settings/restrictive.json` | Unfamiliar codebase -- read-only by default, asks before editing |
| `settings/aws.json` | AWS work -- CLI/CDK/SAM permissions + MCP server references |
| `settings/python.json` | Python work -- python/pip/pytest/uv/ruff permissions |
| `settings/browser.json` | Browser automation -- all browsermcp tool permissions |

### Claudeignore (picked based on project type)

| Preset | Ignores |
|--------|---------|
| `claudeignore/node.claudeignore` | node_modules, dist, build, lockfiles, .env |
| `claudeignore/python.claudeignore` | .venv, __pycache__, .eggs, .mypy_cache, .env |
| `claudeignore/monorepo.claudeignore` | All of the above, across all subdirectories |

## Adding New Templates

### New stack rule

1. Create `templates/stacks/<name>/rules/<name>.md`
2. Add `paths:` frontmatter to scope it to the right file types
3. Add it to the catalog in `skills/setup-project/SKILL.md`

### New task rule

1. Create `templates/tasks/<name>/rules/<name>.md`
2. Add `paths:` frontmatter (or omit for unconditional rules)
3. Add it to the catalog in `skills/setup-project/SKILL.md`

### New settings preset

1. Create `templates/settings/<name>.json` with a `permissions` object
2. Add it to the catalog in `skills/setup-project/SKILL.md`

### New global rule

1. Create `global/rules/<name>.md`
2. Run `bootstrap.sh` to link it into `~/.claude/rules/`

## How It Works

Claude Code loads configuration from these locations:

| Location | Scope | When loaded |
|----------|-------|-------------|
| `~/.claude/CLAUDE.md` | All projects | Every session |
| `~/.claude/rules/*.md` | All projects | Unconditional rules: every session. Path-scoped: when matching files are read |
| `.claude/CLAUDE.md` | This project | Every session |
| `.claude/rules/*.md` | This project | Same as above |
| `.claude/settings.json` | This project | Every session (shared, git-tracked) |
| `.claude/settings.local.json` | This project | Every session (personal, gitignored) |
| `.claudeignore` | This project | Every session |
| `.claude/infra.md` | This project | When referenced by a rule |

The `bootstrap.sh` script symlinks `global/` and `skills/` from this repo into `~/.claude/`, so edits here propagate to all devices via Google Drive.

The `/setup-project` skill copies templates from this repo into a target project's `.claude/` directory, composing the right combination of base + stack + task + settings.
