# Personal Codex Workflow

This repository is the version-controlled source of truth for a personal Codex Desktop development workflow. It keeps global policy small, loads domain guidance only when relevant, and relies on maintained external packages where they are stronger than local instructions.

## Architecture

The tracked global instruction source is [`config/codex-global-instructions.md`](./config/codex-global-instructions.md).

The sync script links it to:

```text
config/codex-global-instructions.md
        ↓
~/.codex/AGENTS.md
```

There is intentionally no repository-root `AGENTS.md`. A root file would be loaded again as project instructions while working in this repository, duplicating the global context.

Responsibilities are separated deliberately:

- global instructions contain stable policy and lightweight routing;
- local skills contain focused domain procedures;
- local agents describe bounded autonomous roles;
- this README owns setup and maintenance;
- the cheatsheet owns short task-to-tool reminders.

## Local Skills

The local skill pool is intentionally narrow:

- [`architecture-review`](./skills/architecture-review/SKILL.md) — boundaries, ownership, coupling, and architecture trade-offs;
- [`code-health-tools`](./skills/code-health-tools/SKILL.md) — Knip, jscpd, dead code, unused dependencies, and duplication evidence;
- [`code-review`](./skills/code-review/SKILL.md) — the local correctness-first review bar and findings format;
- [`cto-advisor`](./skills/cto-advisor/SKILL.md) — engineering strategy, technical debt, scaling, and leadership decisions;
- [`debugging-quality`](./skills/debugging-quality/SKILL.md) — root-cause discipline for ordinary bug work;
- [`js-ts-quality`](./skills/js-ts-quality/SKILL.md) — clear, maintainable JavaScript and TypeScript;
- [`repo-context`](./skills/repo-context/SKILL.md) — lightweight context for React, Vite, Expo, and React Native repositories;
- [`state-data-quality`](./skills/state-data-quality/SKILL.md) — explicit ownership of server, client, form, derived, navigation, and persistent state;
- [`verification-profile`](./skills/verification-profile/SKILL.md) — risk-matched completion checks.

Detailed procedures belong inside these skills, not in the global instruction file.

## Local Agents

Local agents are used only for explicitly requested or independently bounded work:

- [`code-reviewer`](./agents/code-reviewer.md)
- [`architect-review`](./agents/architect-review.md)
- [`documentation-expert`](./agents/documentation-expert.md)
- [`api-documenter`](./agents/api-documenter.md)

They are execution roles, not default orchestration layers. Routine work stays inline.

## External Skill Packages

This workflow deliberately reuses maintained external capabilities:

- **Superpowers** for brainstorming, planning, systematic debugging, review process, and execution workflows when the task genuinely needs them;
- **Vercel skills** for React, Next.js, composition, transitions, React Native, and UI guidance;
- **TanStack skills** for Query, Router, Start, and their integrations;
- **Codex Security** for explicit security scans, validation, remediation, tracking, and vulnerability write-ups.

Use one process skill and one domain skill by default. Add another only when the task crosses a distinct concern. In particular:

- brainstorming is for materially open behavior or design decisions;
- writing plans is for multi-step work where a plan reduces risk;
- systematic debugging is for complex or initially unexplained failures;
- `verification-profile` owns normal verification selection.

The frontend packages can be installed or refreshed with the package commands appropriate to the local Codex setup. This repository does not vendor them.

## Development Tool Policy

| Layer | Default use |
| --- | --- |
| Local shell and Codex app tools | Core repository work |
| CodeGraph | Structural discovery in already indexed repositories |
| Context7 | Current external-library docs when installed skills are insufficient |
| Browser tooling | Official web docs and UI inspection |
| Todoist, Canva, Sites, office artifacts | Only when explicitly requested |
| Deployment tools | Only for explicit deployment or project-management work |
| Full security scans | Only for an explicit security task or high-risk review scope |

Secrets and personal connection settings stay in the live Codex configuration, never in this repository. Prefer OAuth or secret environment variables over command arguments when an MCP server supports them.

## CodeGraph

[CodeGraph](https://github.com/colbymchenry/codegraph) provides a local code knowledge graph and a focused MCP exploration tool.

### Install and connect to Codex

Install the CLI using one of the official methods:

```bash
npm install -g @colbymchenry/codegraph
```

Then connect it to Codex:

```bash
codegraph install
```

The installer may replace `~/.codex/AGENTS.md` with a regular file. Run this repository's sync afterward to restore the tracked symlink:

```bash
bash ./scripts/sync-codex-links.sh
```

### Initialize code projects

Index each code repository explicitly:

```bash
cd /path/to/project
codegraph init
```

This creates a local `.codegraph/` index. CodeGraph watches source changes and incrementally updates the index while its MCP server is active; routine manual syncing is unnecessary.

Useful maintenance commands:

```bash
codegraph status
codegraph upgrade --check
codegraph upgrade
```

### Discovery rule

When `.codegraph/` exists:

- use CodeGraph for architecture, call flows, ownership, symbol relationships, and impact analysis;
- use `rg` for exact strings, config keys, documentation, filenames, and small local lookups;
- do not repeat CodeGraph results with grep or file reads unless the result is stale or visibly incomplete.

When `.codegraph/` is absent, use normal repository discovery. Indexing remains an explicit user decision.

## Syncing Into Codex

Preview changes:

```bash
bash ./scripts/sync-codex-links.sh --dry-run
```

Apply repository-managed links:

```bash
bash ./scripts/sync-codex-links.sh
```

Check for drift without changing anything:

```bash
bash ./scripts/sync-codex-links.sh --check
```

The script manages:

- `config/codex-global-instructions.md` → `~/.codex/AGENTS.md`;
- each local skill → `~/.codex/skills/<name>`;
- each local agent → `~/.codex/agents/<name>.md`.

Conflicting live paths are backed up under `~/.codex/backups/`. Stale symlinks previously managed by this repository are removed during normal sync and reported by `--check`.

Restart Codex or open a new task after applying changes.

## Repository Layout

```text
.
├── config/
│   └── codex-global-instructions.md
├── agents/
│   ├── api-documenter.md
│   ├── architect-review.md
│   ├── code-reviewer.md
│   └── documentation-expert.md
├── docs/
│   ├── codex-skill-cheatsheet.md
│   └── superpowers/
│       ├── plans/
│       └── specs/
├── scripts/
│   └── sync-codex-links.sh
└── skills/
    ├── architecture-review/
    ├── code-health-tools/
    ├── code-review/
    ├── cto-advisor/
    ├── debugging-quality/
    ├── js-ts-quality/
    ├── repo-context/
    ├── state-data-quality/
    └── verification-profile/
```

## Maintenance Rules

- Keep global routing concise and stable.
- Put detailed execution guidance in the owning skill.
- Prefer maintained external packages over local duplicates.
- Prefer direct code, pure functions, and explicit boundaries; introduce factories or layers only when they own real construction or policy.
- Keep skill descriptions short because discovery metadata is loaded more often than skill bodies.
- Do not add a root `AGENTS.md` to this repository.
- Run skill validation, shell syntax checks, stale-reference scans, and `git diff --check` after workflow changes.
- Do not commit secrets, MCP credentials, `.codegraph/`, or personal live configuration.
