# Scripts

## Install

Run the installer from the repo root:

```bash
./scripts/install.sh --dry-run    # print actions without changing files
./scripts/install.sh
./scripts/install.sh --help       # every flag
```

| Flag | Effect |
| --- | --- |
| `--skip-<agent>` | Skip one agent: `claude`, `codex`, `pi`, `opencode`, `kilo`, `grok`, `cursor`, `agy` or `dsh` |
| `--skip-apimanac` | Skip the APImanac skill, config and MCP server |
| `--skip-prompts` | Skip the live prompts |
| `--skip-telemetry` | Skip the `harness-telemetry` CLI |
| `--skip-agentdoc` | Skip cloning stanfish06/AgentDoc and installing its CLI |
| `--skip-config` | Skip everything; the installer exits without changes |
| `--force` | Delete existing files at target paths instead of backing them up |

Set `APIMANAC_SKILL_URL` to fetch the APImanac skill from another URL. Set `DSH_HOME` if DeepSeek Harness does not live in `~/.dsh`. Set `AGENTDOC_REPO` to clone another AgentDoc remote, and `AGENTDOC_DIR` to use another checkout path.

[docs/architecture.md](../docs/architecture.md) lists what is installed where. Skills are not installed by this script; run `./skillquarium install` in `~/.agents`.

## Other scripts

- `test-install.sh`: installer tests, run with `make installer`
- `test-amux-hooks.sh`: amux hook tests, called by `test-install.sh`
- `kitesurf.sh`: adds the Kitesurf browser MCP server to Claude Code; needs `CF_API_TOKEN`
- `statechart.sh`: installs the `statechart` skill from `cursor/plugins`
