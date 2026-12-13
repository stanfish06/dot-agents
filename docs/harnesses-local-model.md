# Harnesses local model


`claude-local` runs Claude Code against the llama.cpp server on `stanfishdeb`, which
is reachable over Tailscale and serves the Anthropic-compatible `/v1/messages` API.
`scripts/install.sh` links the launcher to `~/.local/bin/claude-local`.

```bash
claude-local
claude-local -p "explain this repo"
CLAUDE_LOCAL_FULL=1 claude-local
```

## Modes

| Mode | Tools | Loads | Prompt size |
|---|---|---|---|
| Default (`--bare`) | Bash, Edit, Read | A short system prompt that tells the model to act through its tools | about 1.2k tokens |
| `CLAUDE_LOCAL_FULL=1` | 24 tools | The full system prompt, hooks, `CLAUDE.md`, and auto-memory | about 23k tokens |

Both modes pass `--strict-mcp-config`, so no MCP servers load.

## Settings

Edit the `env` block in `harnesses/claude/settings.local-llm.json`:

| Variable | Sets |
|---|---|
| `ANTHROPIC_BASE_URL` | Server URL |
| `ANTHROPIC_MODEL` | Model name, currently `qwen3-27b` |
| `CLAUDE_CODE_MAX_CONTEXT_TOKENS` | Context size, currently 65536 |

The `ANTHROPIC_DEFAULT_*_MODEL` and `ANTHROPIC_SMALL_FAST_MODEL` variables and the
`model` and `modelPicker` keys also hold the model name. Change them together.

## Server flags

- The server ignores the Anthropic `thinking` parameter, so Qwen3 reasons on every
  turn unless `llama-server` runs with `--reasoning-budget 0`.
- Claude Code sends no sampling parameters, so the server defaults apply
  (temperature 0.8, top-k 40). Qwen's published settings for tool use are
  `--temp 0.7 --top-p 0.8 --top-k 20 --min-p 0`. At 0.8, a 4B model sometimes prints
  a command as text instead of calling the tool.
