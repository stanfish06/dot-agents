# Source notes

Where imported content came from and what was left out. For install targets, read `docs/architecture.md` (Install targets).

Reference repos were inspected with `opensrc` on 2026-06-12.

## Reference layouts

`addyosmani/agent-skills` keeps portable skills in a `skills` directory, Claude slash
commands in .claude/commands, plugin metadata in `.claude-plugin`, reusable
personas in `agents/`, future automation in `hooks/`, validation in `scripts/`,
and setup docs in `docs/`.

`obra/superpowers` uses a similar split but is more explicitly multi-harness:
root `AGENTS.md`/`CLAUDE.md` instructions, `.claude-plugin`, `.codex-plugin`,
`.cursor-plugin`, `.opencode`, a `skills` directory, `hooks/`, `scripts/`, `docs/`, and
`tests`. Its Codex plugin manifest points Codex at that skills directory while UI metadata
lives beside it.

The useful shared pattern is separation by responsibility:

- portable skill content
- agent-specific metadata and instructions
- lifecycle hooks
- install/sync scripts
- tests and docs

## Local import

Imported from Claude:

- `~/.claude/CLAUDE.md`
- `~/.claude/settings.json`
- `~/.claude/settings.local.json`
- `~/.claude/skills/graphify`

Imported from Codex:

- `~/.codex/AGENTS.md`
- `~/.codex/config.toml`
- `~/.codex/rules/default.rules`
- `~/.codex/skills/hatch-pet`

Imported from `addyosmani/agent-skills`:

- 23 production engineering skills, into the skillquarium vault (D3). The duplicate
  `test-driven-development` skill was skipped in favor of the vault's existing
  Superpowers version.
- Claude slash commands under `harnesses/claude/commands/agent-skills/`.
- Specialist personas under `agents/`.
- Claude hook scripts and docs under `hooks/`.

Imported from `obra/superpowers`:

- Session-start hook bootstrap and cross-platform hook runner under `hooks/`.
- Hook JSON examples for Claude and Cursor under `hooks/`.

Imported from `bytedance/deer-flow` 2.0 (MIT):

- Prompt templates under `prompts/system-prompts/deer-flow/`. Its `skills/public`
  set belongs in the `stanfish06/skillquarium` vault, not here.

Imported from `stanfish06/my-configs`:

- Claude notification and stop-summary hook behavior from
  `claude/settings.json` and claude/stop-summary.sh.
- Codex stop-summary hook behavior from `codex/hooks.json` and
  codex/stop-summary-claude.sh.
- Pi agent theme, `harnesses/pi-agent/themes/mypi.json`. The opencode theme is the
  same theme in opencode's format.

Imported from Kilo Code docs (https://kilocode.ai/docs):

- `harnesses/kilo/kilo.jsonc`: global Kilo Code config wired for the OpenRouter
  provider (BYOK). The provider is enabled via `enabled_providers`, the API key is
  read from the `OPENROUTER_API_KEY` env var (never committed), and per-model
  `options` are forwarded to OpenRouter as `providerOptions.openrouter`
  (transforms and provider routing).

Added for Cursor:

- `harnesses/cursor/cli-config.json`: durable CLI settings imported from
  `~/.cursor/cli-config.json`, with auth, privacy and server caches stripped.
- Cursor docs do not load `~/.cursor/AGENTS.md`; Help lists `~/.cursor/rules` as
  the machine-local user-rule path. Account User Rules in Customize → Rules are
  not files and are not installed.

Added for Antigravity (agy):

- `harnesses/agy/settings.json`: durable CLI settings imported from
  `~/.gemini/antigravity-cli/settings.json`. Other values for `toolPermission` are
  `request-review`, `strict` and `proceed-in-sandbox`.
- `harnesses/agy/keybindings.json`: keyboard shortcuts imported from
  `~/.gemini/antigravity-cli/keybindings.json`.
- `harnesses/agy/skills.json`: points skill discovery at `~/.agents/skills`.

Intentionally excluded:

- `~/.claude.json`, because it is app state with account/cache/project metadata.
- `~/.codex/auth.json`, OAuth/auth files, and credential-like state.
- `~/.pi/agent/auth.json`, Pi sessions, and Pi-installed skills.
- `~/.config/kilo/` credentials, Kilo account/session state, and any
  `provider.*.options.apiKey` values. The OpenRouter key lives in the
  `OPENROUTER_API_KEY` env var.
- Live `~/.cursor/cli-config.json` auth/cache fields (`authInfo`,
  `privacyCache`, `autoReviewAvailabilityCache`, `serverConfigCache`,
  `modelSelectionHistory`), plus chats, project caches, `skills-cursor`,
  and other Cursor runtime state.
- `~/.gemini/` credentials (`gemini-credentials.json`, `oauth_creds.json`,
  `google_accounts.json`), Antigravity installation IDs, machine-local
  `trustedWorkspaces`, conversation summaries (`conversation_summaries.db`),
  brain histories/transcripts, jetski state, and logs.
- histories, sessions, logs, shell snapshots, browser/computer-use state,
  generated images, plugin caches, SQLite databases, and temp folders.

## AgentDoc

The doc-layout CLI is not in this repo. `scripts/install.sh` installs the npm
package `@stanfish06/agentdoc`, published from
[stanfish06/AgentDoc](https://github.com/stanfish06/AgentDoc). A previous copy
in this repo was removed when the CLI moved to its own repository.
