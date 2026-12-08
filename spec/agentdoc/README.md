# agentdoc

CLI that sets up and checks agent-ready docs for a formal software project: a short root `AGENTS.md`, one `AGENTS.md` per module that cites the exact architecture sections and decision records to read, `docs/architecture.md`, numbered decision records in `docs/design.md`, and `docs/testing.md`. The layout comes from curling-dev; the routing rules come from ICM. Where each piece comes from: [EVIDENCE.md](EVIDENCE.md).

The CLI writes structure and checks it. It never calls a model: content is written by you or your agent, guided by `TODO(fill)` markers that `check` reports until they are gone.

## Install

```bash
spec/agentdoc/scripts/install.sh    # bun install, build dist/agentdoc, link it into ~/.local/bin
```

`BIN_DIR=/some/dir` links it elsewhere. Re-run after pulling changes; the link keeps pointing at the rebuilt binary.

## Use

```bash
agentdoc init --name shop --summary "An online shop." --module api=Go --module web=React   # prompts for what is missing; installs the project skill
agentdoc skill install              # existing project: write .agents/skills/agentdoc/SKILL.md, link .claude/skills/agentdoc to it
agentdoc add module worker --stack Go
agentdoc add decision "PostgreSQL" --instead-of "MySQL"
agentdoc add doc web-accessibility
agentdoc intake docs/prd.pdf        # starts docs/design-conflicts.md for a new spec
agentdoc index                      # rebuild the decision table from the records
agentdoc check --walk               # exit 1 on any error or a module route over budget
```

`init` never overwrites a file; it lists what it left alone. The project skill goes to `.agents/skills/agentdoc/` (read by Codex and Gemini CLI) with a `.claude/skills/agentdoc` symlink for Claude Code; `agentdoc skill install` refreshes it after an agentdoc update, and `agentdoc skill` prints it. `--lang en,zh` adds a `name.zh.md` mirror for every doc and turns on the pair checks.

## What `check` enforces

| Rule | Error when |
| --- | --- |
| `link`, `anchor` | a relative markdown link or its `#anchor` does not resolve |
| `path` | a backticked path in an `AGENTS.md` does not exist and is not gitignored (a warning in `docs/`, which may name external files; skills are not checked) |
| `make` | a backticked `make <target>` has no Makefile target |
| `section-ref` | `path.md` (A, B and C) names a heading that path.md lacks |
| `decision-ref` | a D ID cited outside code has no record (a warning outside `AGENTS.md` and `docs/`) |
| `decision-index` | the table and the records disagree on IDs (title drift is a warning) |
| `lang-pair` | a mirror is missing or differs in headings, decision records or mermaid diagrams |
| `entry-size` | an `AGENTS.md` is over `entryMaxLines` (60) |
| `entry-pointer` | `CLAUDE.md` beside an `AGENTS.md` is missing or is not a symlink or `@AGENTS.md` |
| `module-entry` | a module has no `AGENTS.md` |
| `date-line` | a doc carries a "Last updated" or "Draft, <date>" line |
| `todo` | a `TODO(fill)` marker is left outside inline code |

`--walk` adds the walk test: for each module `AGENTS.md` it counts the tokens an agent loads (root entry, module entry, cited sections and records, any whole file cited) and fails a route over `walkMaxTokens` (8000).

## Config

`agentdoc.json` at the project root; every field is optional, so `check` also runs on projects agentdoc did not create (modules are then the folders holding an `AGENTS.md`).

| Field | Default |
| --- | --- |
| `langs` | `["en"]`, primary first |
| `docsDir`, `designDoc` | `docs`, `docs/design.md` |
| `entryMaxLines`, `walkMaxTokens` | 60, 8000 |
| `modules` | inferred |
| `skip` | `node_modules`, `vendor(s)`, `third_party`, `dist`, `build`, `target`, `.git`, `.venv` |
| `pointers` | `["CLAUDE.md"]` |

## Develop

```bash
bun test                    # unit, golden and mutation tests
UPDATE_GOLDEN=1 bun test    # rewrite test/golden/ after a template change; review the diff
bun run verify:curling      # clone or update curling-dev in ~/.cache/agentdoc, check it, run the mutation tests on it
bun run typecheck && bun run lint && bun run fmt:check
```

Not built yet: `adopt` (inventory an existing repo into a reviewable migration plan, then apply the mechanical moves).
