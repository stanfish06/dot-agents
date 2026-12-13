# harnesses

Config for each agent, one folder per agent, installed by `scripts/install.sh`. Read `docs/architecture.md` (Install targets, APImanac, Security and permissions) and records D1, D2 and D4 in `docs/design.md`.

## Layout

- `claude/`: settings, output styles, slash commands, the `graphify` skill and the `claude-local` launcher. For the launcher, read `docs/harnesses-local-model.md` (Modes, Settings).
- `codex/`: config, hooks, rules, notify dispatcher and the `hatch-pet` skill
- `agy/`: Antigravity
- `dsh/`: DeepSeek Harness
- `cursor/`, `kilo/`, `opencode/`, `pi-agent/`: one or two config files each

## Rules

- Do not add an instructions file for one agent; edit `prompts/AGENTS.md` (D1).
- Agents write to symlinked config. Review the diff and leave out runtime state before committing (D2).
- Do not copy the live `~/.cursor/cli-config.json` here; it holds auth and caches (D2).
- Read API keys from the environment. Never write one in a config file.
- A new file or agent needs an install step in `scripts/install.sh` and a row in `docs/architecture.md` (Install targets).
