# Testing

The checks for every module. Commands are `Makefile` targets run from the repo root.

## Workflow

`make check` runs every layer below. Nothing runs in CI, so run it before each commit.

## Layers

| Layer | Tool | Covers | Command |
| --- | --- | --- | --- |
| Docs | agentdoc | Links, cited sections, decision IDs, `AGENTS.md` size and route budget | `make docs` |
| Installer | bash | Installer output, config wiring, MCP merges, amux hook events | `make installer` |
| Hooks | bash, node | Hook payloads and the simplify-ignore filter | `make hooks` |
| Telemetry | ruff, ty | Format, lint and types of `harness-telemetry/` | `make telemetry` |
| agentdoc | bun, tsc, oxlint, oxfmt | Tests, types, lint and format of `spec/agentdoc/` | `make agentdoc` |

`harness-telemetry/` has no unit tests.

## Environment

- `agentdoc` must be on `PATH`: run `./spec/agentdoc/scripts/install.sh` once.
- `make hooks` reads the `using-agent-skills` skill from `~/.agents/skills`. Set `SKILLS_DIR` to use another folder.
- `make installer` installs into a temporary home folder. It replaces `apis/SKILL.md` while it runs and restores it on exit.

## Rules

- A bug fix comes with a test that fails before the fix.
- Assertions state what a requirement or contract requires, with inputs from fixtures. A test that copies the current output proves nothing.
- Tests that install files use a temporary `HOME`, never the real one.
- A new installer option or target gets an assertion in `scripts/test-install.sh`.
