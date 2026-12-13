# hooks

Lifecycle hook scripts for Claude Code and Codex. The installer links this folder to `~/.claude/hooks/dot-agents` and `~/.codex/hooks/dot-agents`. Read `docs/architecture.md` (Install targets, Skills) and record D3 in `docs/design.md`.

## Layout

- In use, wired in `harnesses/claude/settings.json` and `harnesses/codex/hooks.json`: `amux-event.sh`, `nvim-notify.sh`, `claude-notify.sh`, the stop-summary scripts and the skill-check reminders
- Opt-in: both session-start bootstraps, `sdd-cache-pre.sh`, `sdd-cache-post.sh` and `simplify-ignore.sh`
- `*-test.sh`: tests, run with `make hooks`

`hooks/README.md` describes each script.

## Rules

- Exit 0 without output when an optional tool such as `amux` or the nvim notifier is missing.
- Do not enable both session-start bootstraps at once; each injects its own introduction into every session.
- Read skills from `~/.agents/skills`, not from this repo (D3).
- Edits are live in running agents at once, because the folder is a symlink.
