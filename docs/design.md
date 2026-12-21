# Design decisions

Each record states the context, the decision, the alternatives considered and the consequences. `docs/architecture.md` shows how the pieces fit together. To change a decision, edit its record and say what replaced what. `agentdoc index` rebuilds the table below from the records.

| ID | Decision | Instead of |
| --- | --- | --- |
| D1 | One global instructions file for every agent | A copy per agent |
| D2 | Symlink config, and copy or merge only where the agent rewrites the file | Copying everything |
| D3 | Skills come from the skillquarium vault | A skills submodule in this repo |
| D4 | Register the APImanac MCP server through each agent's own mechanism | One shared MCP config file |
| D5 | Telemetry parses session logs already on disk | Live hooks or OpenTelemetry export |
| D6 | Machine-specific instructions in a gitignored host.md | Committing them to the shared file |
| D7 | Docs follow the agentdoc layout | One long README |

## D1. One global instructions file for every agent

Context: Nine agents each read global instructions from their own path. The repo used to hold seven separate copies.

Decision: `prompts/AGENTS.md` is the only source. The installer links it to each agent's path and renders a copy for Cursor, which needs rule frontmatter.

Alternatives:

- A copy per agent: seven copies had to be edited for every change.

Consequences: Do not add an instructions file for one agent. Cursor's copy is stale until the installer runs again.

## D2. Symlink config, and copy or merge only where the agent rewrites the file

Context: Some agents rewrite their own config at runtime, adding auth, caches or local keys.

Decision: Symlink by default. Copy `harnesses/cursor/cli-config.json`, merge `harnesses/agy/settings.json`, and copy live prompts for Codex, which does not discover a symlinked `SKILL.md`.

Alternatives:

- Copying everything: every edit would need a reinstall, and changes made in an agent would never reach git.

Consequences: An agent that edits a symlinked file edits this repo, so check `git status --short` before committing. `docs/architecture.md` (Install targets) lists the files that need a reinstall.

## D3. Skills come from the skillquarium vault

Context: Agents load skills from the skillquarium vault at `~/.agents`. This repo also pinned the vault as a submodule and ran its installer from there.

Decision: Skills are installed from `~/.agents` with `./skillquarium install`. The submodule, the installer's skill options and the workflow that advanced the pin are removed.

Alternatives:

- A skills submodule in this repo: the pin was not the copy in use, it needed its own update workflow, and the installer called a script that newer vault versions no longer have.

Consequences: A new machine needs two steps: install the vault, then run `scripts/install.sh`. The `--extras`, `--skip-skills` and `--allow-dirty-skills` options are gone; pass `--extras` to `./skillquarium install`.

## D4. Register the APImanac MCP server through each agent's own mechanism

Context: Agents store MCP servers in different places, and some of those files also hold state or servers this repo does not own.

Decision: Declare the server in config we already link. Use `claude mcp add` for Claude Code, and merge one key into the Cursor and Antigravity files.

Alternatives:

- One shared MCP config file: no single file is read by every agent, and Claude Code rewrites `~/.claude.json`, so it cannot be a symlink.

Consequences: Servers added by hand stay in place. A new agent needs its own registration step.

## D5. Telemetry parses session logs already on disk

Context: The goal was to see which tools and skills each agent uses. The agents already write session logs.

Decision: `harness-telemetry` reads those logs into DuckDB when asked.

Alternatives:

- Live hooks or OpenTelemetry export: hooks would need a plugin for opencode and an extension for Pi, and the data was already on disk.

Consequences: Nothing runs inside the agents. Codex and Pi have no skill tool, so their skill counts are reads of `SKILL.md`, not invocations. Cursor is not covered.

## D6. Machine-specific instructions in a gitignored host.md

Context: Some instructions apply to one machine only.

Decision: The installer appends a gitignored `host.md` from the repo root to the shared instructions.

Alternatives:

- Committing them to the shared file: every machine would load them, and they would be public.

Consequences: `host.md` is not backed up by git. Run the installer again after editing it.

## D7. Docs follow the agentdoc layout

Context: The README had grown to hold the layout, install targets and tool manuals, and the root `AGENTS.md` repeated much of it.

Decision: A short root `AGENTS.md`, one per module, and shared docs checked by `agentdoc check`. The README covers installation and links out. The CLI used to be vendored in this repo, and later `scripts/install.sh` cloned stanfish06/AgentDoc and built it with Bun and lake. The installer now installs the npm package `@stanfish06/agentdoc` instead, which needs only Node.js.

Alternatives:

- One long README: the same facts were kept in two places and had drifted apart.

Consequences: `prompts/` is not a module and is excluded from the check, because `prompts/AGENTS.md` is installed content rather than a guide to the folder.
