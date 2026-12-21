# Architecture

How the parts of dot-agents fit together. The reasons behind each choice are records in `docs/design.md`; this file says what exists and how it connects.

## Scope

The repo holds global instructions, per-agent config, prompts, personas, hooks and an API catalog, plus the script that installs them for one user. It does not hold skills, credentials or anything an agent writes at runtime.

## Modules

| Module | Stack | Owns |
| --- | --- | --- |
| `harnesses/` | config files per agent | One folder of settings for each agent |
| `scripts/` | bash installer and tests | `install.sh` and the checks for it |
| `hooks/` | bash hook scripts | Notification, status and reminder hooks for Claude Code and Codex |
| `apis/` | APImanac catalog, YAML | API entries, execution profiles and a fetched `SKILL.md` |
| `harness-telemetry/` | Python, uv, DuckDB | CLI that reports tool and skill use from session logs |

`prompts/` holds the global instructions, live prompts and reference system prompts. `agents/` holds the personas.

## Global instructions

The installer joins `prompts/AGENTS.md` and the optional `host.md` into `$XDG_CONFIG_HOME/dot-agents/AGENTS.md` (default `~/.config/dot-agents/AGENTS.md`). Every agent except Cursor gets a symlink to that file. Cursor gets a copy with `alwaysApply: true` frontmatter, because it has no global `AGENTS.md`.

```mermaid
flowchart LR
    shared["prompts/AGENTS.md"] --> combined["~/.config/dot-agents/AGENTS.md"]
    host["host.md (optional, gitignored)"] --> combined
    combined -->|"symlink"| homes["8 agent homes"]
    shared -->|"copy with frontmatter"| cursor["~/.cursor/rules/agents.mdc"]
    host --> cursor
```

## Install targets

| Agent | Source | Global instructions | Other files |
| --- | --- | --- | --- |
| Claude Code | `harnesses/claude/` | `~/.claude/CLAUDE.md` | settings, output styles, commands, `graphify` skill, `claude-local`, hooks, personas |
| Codex | `harnesses/codex/` | `~/.codex/AGENTS.md` | config, rules, hooks, `hatch-pet` skill |
| Pi | `harnesses/pi-agent/` | `~/.pi/agent/AGENTS.md` | `mypi` theme |
| opencode | `harnesses/opencode/` | `~/.config/opencode/AGENTS.md` | config, `mypi` theme, personas |
| Kilo Code | `harnesses/kilo/` | `~/.config/kilo/AGENTS.md` | config |
| Grok | none | `~/.grok/AGENTS.md` | none |
| Cursor | `harnesses/cursor/` | `~/.cursor/rules/agents.mdc` | CLI config |
| Antigravity | `harnesses/agy/` | `~/.gemini/GEMINI.md`, `~/.gemini/config/rules/AGENTS.md` | settings, keybindings, skill path, personas |
| DeepSeek Harness | `harnesses/dsh/` | `$DSH_HOME/AGENTS.md` (default `~/.dsh`) | `cordis.patch.yml` |

Live prompts go to every agent except Kilo Code, Grok and Cursor. `prompts/README.md` lists where each one lands.

Most files are symlinks, so an edit takes effect without a reinstall. Run `./scripts/install.sh` again after changing a file that the installer generates, copies or merges:

| File | How it is installed |
| --- | --- |
| `prompts/AGENTS.md`, `host.md` | Joined into the combined file |
| `prompts/live-prompts/*.md` | Copied for Codex, which does not discover a symlinked `SKILL.md` |
| `harnesses/cursor/cli-config.json` | Copied; the CLI writes auth and cache fields into its own file |
| `harnesses/agy/settings.json` | Merged, so local keys such as `trustedWorkspaces` stay |

DeepSeek Harness applies `cordis.patch.yml` after each profile's own patch, so its rows reach every profile. It has no Markdown subagents, so the personas are not installed there.

## Skills

Skills come from [skillquarium](https://github.com/stanfish06/skillquarium), cloned to `~/.agents`. Its `./skillquarium install` command links them into each agent. This repo's installer does not touch them. Antigravity finds the vault through `harnesses/agy/skills.json`; opencode and DeepSeek Harness scan `~/.agents/skills/` themselves.

Three skills are kept here because they belong to one agent or one project: `graphify` in `harnesses/claude/`, `hatch-pet` in `harnesses/codex/` and `apis/SKILL.md`.

## APImanac

The installer does three things for [APImanac](https://github.com/stanfish06/APImanac):

1. Downloads `apis/SKILL.md` from the APImanac repo and links it into every agent except Grok.
2. Writes `catalog_root` to `$XDG_CONFIG_HOME/apimanac/config.yaml` as an absolute path to `apis/`.
3. Registers the `apimanac mcp` stdio server.

| Agent | How the server is registered |
| --- | --- |
| Codex, opencode, Kilo Code, DeepSeek Harness | Declared in their config under `harnesses/` |
| Claude Code | `claude mcp add --scope user` |
| Cursor | Merged into `~/.cursor/mcp.json` |
| Antigravity | Merged into `~/.gemini/config/mcp_config.json` |
| Pi | Not registered; Pi has no native MCP support |

## Agentdoc

The installer runs `npm install --global @stanfish06/agentdoc`, which installs the [agentdoc](https://www.npmjs.com/package/@stanfish06/agentdoc) CLI from npm, or updates it to the latest version. The package needs Node.js 22 or later. It does not include the Lean checker, so `agentdoc check` warns that claim fences are unchecked when a doc has one; this repo has none.

`AGENTDOC_PACKAGE` overrides the package spec, for example to pin `@stanfish06/agentdoc@0.3.1`. `--skip-agentdoc` skips the step. A missing `npm` skips it and prints a line saying so. After the install, the installer warns when the `agentdoc` found on `PATH` is not the npm one, as happens when a wrapper from the earlier clone-based install is still in `~/.local/bin`.

## Storage

| Store | Written by |
| --- | --- |
| `~/.config/dot-agents/AGENTS.md` | `scripts/install.sh` |
| `<target>.backup-<timestamp>` | `scripts/install.sh`, when a different file is in the way; never deleted by the script |
| `$XDG_DATA_HOME/dot-agents/telemetry.duckdb` | `harness-telemetry ingest` |
| APImanac grants | `apimanac`, outside this repo |

## Security and permissions

These agents are configured to run commands without asking:

| Agent | Setting |
| --- | --- |
| Claude Code | `defaultMode: bypassPermissions` |
| Codex | `approval_policy = "never"`, `sandbox_mode = "danger-full-access"` |
| Kilo Code | `permission.bash: allow` |
| Cursor | `approvalMode: unrestricted` |
| Antigravity | `toolPermission: always-proceed` |
| DeepSeek Harness | `defaultPreset: danger-full-access` |

Keys are never committed. Kilo Code reads `OPENROUTER_API_KEY` from the environment, and `.gitignore` excludes auth files, sessions and caches.

## Failure handling

- A different file at a target path is renamed to a backup. With `--force` it is deleted instead. A dangling symlink is removed.
- A missing `claude`, `python3`, `uv` or `npm` skips the step that needs it and prints a line saying so.
- A failed download of the APImanac skill stops the install. Agent config is already in place by then; the MCP and telemetry steps have not run.
- A failed `npm install` of agentdoc stops the install. Agent config, the MCP server, and telemetry are already in place by then.
- A Cursor or Antigravity JSON file that does not parse is renamed to a backup and written again.
