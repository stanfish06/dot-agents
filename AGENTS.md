# dot-agents

Personal configuration for coding agents, installed into each agent's home folder by one script. Treat it like dotfiles: worth versioning, easy to pollute with local state. Read `docs/architecture.md` for what gets installed where, `docs/design.md` for design decisions, `docs/testing.md` for the checks and `docs/AGENTS.md` for the documentation standard.

## Modules

Read a module's `AGENTS.md` before editing in it.

- `harnesses/`: config files per agent
- `scripts/`: bash installer and tests
- `hooks/`: bash hook scripts
- `apis/`: APImanac catalog, YAML
- `harness-telemetry/`: Python, uv, DuckDB
- `spec/agentdoc/`: TypeScript, bun

Other folders:

- `prompts/`: `prompts/AGENTS.md` is the global instructions file that gets installed for every agent, not a guide to this repo. See `prompts/README.md`.
- `agents/`: specialist personas. See `agents/README.md`.
- `spec/`: notes on spec-driven development. See `spec/README.md`.

## Before editing

- Check `git status --short` before and after edits.
- If a change depends on an external agent or config project, read its source with `opensrc` or from the real repository before copying patterns. Record imports in `docs/sources.md`.

## Rules

- Do not commit auth material, local histories, sessions, logs, caches, generated images, SQLite state, browser state or app telemetry.
- Put agent-specific configuration in that agent's folder under `harnesses/`, not at the root, unless the file guides this repository.
- Put skills in the skillquarium vault at `~/.agents`, not here (D3).
- Put hook experiments in `hooks/`, install and validation helpers in `scripts/`, and spec-driven development notes in `spec/`. Do not install third-party SDD products into every agent home by default.
- When the layout changes, update `docs/architecture.md`.

## Tasks

Run tasks through the `Makefile` from the repo root: `make help` lists the targets. Run `make check` before each commit.

Project skills are in `.agents/skills/`; prefer them over global skills.

## Office files

- For any task involving Word (`.docx`), Excel (`.xlsx`, `.csv`) or PowerPoint (`.pptx`) files, invoke the OfficeCLI skills before acting: `officecli-docx`, `officecli-xlsx` or `officecli-pptx` for one format, `officecli` for general or cross-format work.
- Load the matching specialized skill when one applies: `officecli-academic-paper`, `officecli-data-dashboard`, `officecli-financial-model`, `officecli-pitch-deck`, `officecli-word-form`, `morph-ppt` or `morph-ppt-3d`. Scene-layer skills inherit their base OfficeCLI skill, so read both when the specialized skill says to.
- Follow the selected skill's help-first and delivery or visual-validation rules. Run `officecli help` when command syntax or properties are uncertain.

## Commits and pull requests

Commits use Git's configured author and committer identities, with no `Co-authored-by:` trailers for AI agents or models. Pull request descriptions do not end with a `Generated with ...` line for AI agents or models.
