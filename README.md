# dot-agents

Configuration for the coding agents I use, kept in one repo. One script links shared instructions, prompts, hooks, and MCP servers into Claude Code, Codex, Pi, opencode, Kilo Code, Grok, Cursor, Antigravity, and DeepSeek Harness.

---

### Installation

Linux and macOS only. The installer is a bash script built on symlinks, and there is no Windows version.

You need git, curl, and python3. These are optional:

- [uv](https://docs.astral.sh/uv/), to install the `harness-telemetry` CLI
- [APImanac](https://github.com/stanfish06/APImanac), for the API catalog and its MCP server. Pass `--skip-apimanac` if you don't use it
- [AgentDoc](https://github.com/stanfish06/AgentDoc), for the doc-layout CLI. Needs [Bun](https://bun.sh) and lake (elan). Pass `--skip-agentdoc` to leave it out

Preview first, then install:

```bash
git clone https://github.com/stanfish06/dot-agents.git
cd dot-agents
./scripts/install.sh --dry-run
./scripts/install.sh
```

If a different file already exists at a target path, the installer renames it to `<name>.backup-<timestamp>`. With `--force` it deletes the file instead.

> [!WARNING]
> These are my own settings. Claude Code, Codex, Kilo Code, Cursor, Antigravity, and DeepSeek Harness are set to run commands without asking for approval. Read `harnesses/` before you install, or skip an agent with its flag, such as `--skip-cursor`.

Skills are installed separately from [skillquarium](https://github.com/stanfish06/skillquarium), which needs [Bun](https://bun.sh) and Node.js:

```bash
git clone https://github.com/stanfish06/skillquarium.git ~/.agents
cd ~/.agents
./skillquarium install
```

To add instructions for one machine only, copy `host.md.example` to `host.md`, edit it, and run the installer again. `./scripts/install.sh --help` lists every flag.

### Tools

- [harness-telemetry](./harness-telemetry/README.md) reports tool calls, skill use, and tokens from local agent session logs
- [agentdoc](https://github.com/stanfish06/AgentDoc) creates and checks the `AGENTS.md` and docs layout of a project. The installer clones it and runs its install script
- [claude-local](./docs/harnesses-local-model.md) runs Claude Code against a llama.cpp server

### Development

- [Architecture](./docs/architecture.md): what gets installed where
- [Design decisions](./docs/design.md)
- [Testing](./docs/testing.md)
- [Sources](./docs/sources.md): where imported content came from
