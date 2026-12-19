# scripts

The installer and its tests. Read `docs/architecture.md` (Global instructions, Install targets, APImanac, Agentdoc, Failure handling) and records D1 to D4 and D6 in `docs/design.md`.

## Layout

- `install.sh`: one `install_<agent>` function per agent, plus APImanac, telemetry, and AgentDoc steps
- `test-install.sh`: installer tests; also runs `test-amux-hooks.sh`
- `kitesurf.sh`, `statechart.sh`: one-off setup helpers that the installer does not call

## Rules

- Use `install_link` unless the agent rewrites the file (D2).
- Print actions instead of running them under `--dry-run`: wrap commands in `run`.
- Move an existing file to a backup unless `--force` is set.
- Do not install skills from here (D3).
- Give each agent a `--skip-<agent>` option, and add assertions to `test-install.sh`.
- Run `make installer` after every change.
