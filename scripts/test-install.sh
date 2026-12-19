#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HARNESSES="$ROOT/harnesses"

# The tests below replace HOME. Version-manager shims such as mise keep their trust
# state there and fail, so put the real python3 first on PATH.
if command -v python3 >/dev/null 2>&1; then
  PATH="$(dirname "$(python3 -c 'import sys; print(sys.executable)')"):$PATH"
  export PATH
fi

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

assert_contains() {
  local output="$1"
  local expected="$2"

  [[ "$output" == *"$expected"* ]] ||
    fail "expected output to contain: $expected"
}

assert_not_contains() {
  local output="$1"
  local unexpected="$2"

  [[ "$output" != *"$unexpected"* ]] ||
    fail "expected output not to contain: $unexpected"
}

help_output="$(bash "$ROOT/scripts/install.sh" --help)"
assert_contains "$help_output" "--skip-apimanac"
assert_contains "$help_output" "--skip-agy"
assert_contains "$help_output" "--skip-dsh"
assert_contains "$help_output" "--skip-agentdoc"
assert_contains "$help_output" "Fetch APImanac skill/SKILL.md from GitHub"
assert_contains "$help_output" "Clone stanfish06/AgentDoc"

config_text="$(<"$HARNESSES/codex/config.toml")"
expected_notify="notify = [\"/bin/sh\", \"-c\", 'exec \"\$HOME/.codex/notify-dispatch.sh\" \"\$@\"', \"codex-notify\"]"
assert_contains "$config_text" "$expected_notify"
assert_not_contains "$config_text" "/Users/stan/Git/dot-agents/codex/notify-dispatch.sh"
assert_contains "$config_text" "[mcp_servers.apimanac]"

opencode_config="$(<"$HARNESSES/opencode/opencode.jsonc")"
assert_contains "$opencode_config" '"command": ["apimanac", "mcp"]'
kilo_config="$(<"$HARNESSES/kilo/kilo.jsonc")"
assert_contains "$kilo_config" '"command": ["apimanac", "mcp"]'

dispatcher_text="$(<"$HARNESSES/codex/notify-dispatch.sh")"
assert_contains "$dispatcher_text" \
  "nvim_notify=\"\$HOME/.codex/hooks/dot-agents/nvim-notify.sh\""
assert_not_contains "$dispatcher_text" $'\nwait\n'

test_home="$(mktemp -d)"
trap 'rmdir "$test_home"' EXIT
codex_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" bash "$ROOT/scripts/install.sh" \
    --dry-run \
    --skip-claude \
    --skip-pi \
    --skip-opencode \
    --skip-kilo \
    --skip-cursor \
    --skip-prompts
)"
assert_contains "$codex_output" \
  "Symlink: $test_home/.codex/notify-dispatch.sh -> $HARNESSES/codex/notify-dispatch.sh"
assert_contains "$codex_output" \
  "DRY-RUN: fetch https://raw.githubusercontent.com/stanfish06/APImanac/master/skill/SKILL.md -> $ROOT/apis/SKILL.md"
assert_contains "$codex_output" \
  "Symlink: $test_home/.codex/skills/apimanac/SKILL.md -> $ROOT/apis/SKILL.md"
assert_not_contains "$codex_output" \
  "$test_home/.claude/skills/apimanac"

pi_kilo_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" bash "$ROOT/scripts/install.sh" \
    --dry-run \
    --skip-claude \
    --skip-codex \
    --skip-opencode \
    --skip-cursor \
    --skip-prompts
)"
assert_contains "$pi_kilo_output" \
  "Symlink: $test_home/.pi/agent/AGENTS.md -> $test_home/.config/dot-agents/AGENTS.md"
assert_contains "$pi_kilo_output" \
  "Symlink: $test_home/.config/kilo/AGENTS.md -> $test_home/.config/dot-agents/AGENTS.md"
assert_contains "$pi_kilo_output" \
  "Symlink: $test_home/.pi/agent/skills/apimanac/SKILL.md -> $ROOT/apis/SKILL.md"
assert_contains "$pi_kilo_output" \
  "Symlink: $test_home/.kilo/skills/apimanac/SKILL.md -> $ROOT/apis/SKILL.md"

cursor_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" bash "$ROOT/scripts/install.sh" \
    --dry-run \
    --skip-claude \
    --skip-codex \
    --skip-pi \
    --skip-opencode \
    --skip-kilo \
    --skip-prompts
)"
assert_contains "$cursor_output" \
  "agents.mdc"
assert_contains "$cursor_output" \
  "Copy: $HARNESSES/cursor/cli-config.json -> $test_home/.cursor/cli-config.json"
assert_contains "$cursor_output" \
  "Symlink: $test_home/.cursor/skills/apimanac/SKILL.md -> $ROOT/apis/SKILL.md"
assert_contains "$cursor_output" \
  "DRY-RUN: merge apimanac into $test_home/.cursor/mcp.json"

agy_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" bash "$ROOT/scripts/install.sh" \
    --dry-run \
    --skip-claude \
    --skip-codex \
    --skip-pi \
    --skip-opencode \
    --skip-kilo \
    --skip-grok \
    --skip-cursor \
    --skip-prompts
)"
assert_contains "$agy_output" \
  "Symlink: $test_home/.gemini/GEMINI.md -> $test_home/.config/dot-agents/AGENTS.md"
assert_contains "$agy_output" \
  "Symlink: $test_home/.gemini/config/rules/AGENTS.md -> $test_home/.config/dot-agents/AGENTS.md"
assert_contains "$agy_output" \
  "DRY-RUN: merge $HARNESSES/agy/settings.json into $test_home/.gemini/antigravity-cli/settings.json"
assert_contains "$agy_output" \
  "Symlink: $test_home/.gemini/antigravity-cli/keybindings.json -> $HARNESSES/agy/keybindings.json"
assert_contains "$agy_output" \
  "Symlink: $test_home/.gemini/config/skills.json -> $HARNESSES/agy/skills.json"
assert_contains "$agy_output" \
  "Symlink: $test_home/.gemini/config/agents/code-reviewer.md -> $ROOT/agents/code-reviewer.md"
assert_contains "$agy_output" \
  "Symlink: $test_home/.gemini/config/skills/apimanac/SKILL.md -> $ROOT/apis/SKILL.md"
assert_contains "$agy_output" \
  "DRY-RUN: merge apimanac into $test_home/.gemini/config/mcp_config.json"

claude_mcp_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" \
  CLAUDE_CONFIG_DIR="$test_home/.claude-config" bash "$ROOT/scripts/install.sh" \
    --dry-run \
    --skip-codex \
    --skip-pi \
    --skip-opencode \
    --skip-kilo \
    --skip-cursor \
    --skip-prompts
)"
if command -v claude >/dev/null 2>&1; then
  assert_contains "$claude_mcp_output" \
    "DRY-RUN: claude mcp add --scope user apimanac -- apimanac mcp"
else
  assert_contains "$claude_mcp_output" "WARN: claude is not on PATH"
fi

skip_apimanac_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" bash "$ROOT/scripts/install.sh" \
    --dry-run \
    --skip-prompts \
    --skip-apimanac
)"
assert_contains "$skip_apimanac_output" "Skip: APImanac"
assert_not_contains "$skip_apimanac_output" "skills/apimanac"
assert_not_contains "$skip_apimanac_output" "DRY-RUN: fetch"

dsh_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" bash "$ROOT/scripts/install.sh" \
    --dry-run \
    --skip-claude \
    --skip-codex \
    --skip-pi \
    --skip-opencode \
    --skip-kilo \
    --skip-grok \
    --skip-cursor \
    --skip-agy
)"
assert_contains "$dsh_output" \
  "Symlink: $test_home/.dsh/AGENTS.md -> $test_home/.config/dot-agents/AGENTS.md"
assert_contains "$dsh_output" \
  "Symlink: $test_home/.dsh/cordis.patch.yml -> $HARNESSES/dsh/cordis.patch.yml"
assert_contains "$dsh_output" \
  "Symlink: $test_home/.dsh/skills/check-repo-status/SKILL.md -> $ROOT/prompts/live-prompts/check-repo-status.md"
assert_contains "$dsh_output" \
  "Symlink: $test_home/.dsh/skills/apimanac/SKILL.md -> $ROOT/apis/SKILL.md"

dsh_home_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" DSH_HOME="$test_home/dsh-home" \
  bash "$ROOT/scripts/install.sh" \
    --dry-run \
    --skip-claude \
    --skip-codex \
    --skip-pi \
    --skip-opencode \
    --skip-kilo \
    --skip-grok \
    --skip-cursor \
    --skip-agy \
    --skip-prompts
)"
assert_contains "$dsh_home_output" \
  "Symlink: $test_home/dsh-home/AGENTS.md -> $test_home/.config/dot-agents/AGENTS.md"
assert_not_contains "$dsh_home_output" "$test_home/.dsh/"

skip_dsh_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" bash "$ROOT/scripts/install.sh" \
    --dry-run \
    --skip-prompts \
    --skip-dsh
)"
assert_contains "$skip_dsh_output" "Skip: DeepSeek Harness (dsh)"
assert_not_contains "$skip_dsh_output" "$test_home/.dsh/"

dsh_patch="$(<"$HARNESSES/dsh/cordis.patch.yml")"
assert_contains "$dsh_patch" "name: '@deepseek-ai/dsh-mcp-client'"
assert_contains "$dsh_patch" "serverName: apimanac"
assert_contains "$dsh_patch" "args: [mcp]"
assert_contains "$dsh_patch" "defaultPreset: danger-full-access"

skip_agy_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" bash "$ROOT/scripts/install.sh" \
    --dry-run \
    --skip-prompts \
    --skip-agy
)"
assert_contains "$skip_agy_output" "Skip: Antigravity (agy)"
assert_not_contains "$skip_agy_output" "$test_home/.gemini/config/skills/apimanac"
assert_not_contains "$skip_agy_output" "$test_home/.gemini/config/mcp_config.json"

skill_backup="$(mktemp)"
fake_skill="$(mktemp)"
cp "$ROOT/apis/SKILL.md" "$skill_backup"
restore_skill() {
  cp "$skill_backup" "$ROOT/apis/SKILL.md"
  rm -f "$skill_backup" "$fake_skill"
  rm -rf "$test_home"
}
trap restore_skill EXIT
cat > "$fake_skill" <<'EOF'
---
name: apimanac
description: installer refresh fixture
---
# fixture
EOF
refresh_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" \
  APIMANAC_SKILL_URL="file://${fake_skill}" \
  bash "$ROOT/scripts/install.sh" \
    --skip-claude \
    --skip-codex \
    --skip-pi \
    --skip-opencode \
    --skip-kilo \
    --skip-cursor \
    --skip-agy \
    --skip-prompts \
    --skip-telemetry \
    --skip-agentdoc
)"
assert_contains "$refresh_output" "Refresh: file://${fake_skill} -> $ROOT/apis/SKILL.md"
cmp -s "$fake_skill" "$ROOT/apis/SKILL.md" || fail "apis/SKILL.md was not refreshed from APIMANAC_SKILL_URL"
cp "$skill_backup" "$ROOT/apis/SKILL.md"

mkdir -p "$test_home/.cursor"
cat > "$test_home/.cursor/mcp.json" <<'EOF'
{
  "mcpServers": {
    "other": {
      "command": "other-mcp"
    }
  }
}
EOF
cursor_mcp_args=(
  --skip-claude
  --skip-codex
  --skip-pi
  --skip-opencode
  --skip-kilo
  --skip-agy
  --skip-prompts
  --skip-telemetry
  --skip-agentdoc
)
cursor_mcp_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" \
  APIMANAC_SKILL_URL="file://${fake_skill}" \
  bash "$ROOT/scripts/install.sh" "${cursor_mcp_args[@]}"
)"
assert_contains "$cursor_mcp_output" "Write: $test_home/.cursor/mcp.json (apimanac)"
cursor_mcp="$(<"$test_home/.cursor/mcp.json")"
assert_contains "$cursor_mcp" '"apimanac"'
assert_contains "$cursor_mcp" '"other-mcp"'

cursor_mcp_rerun="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" \
  APIMANAC_SKILL_URL="file://${fake_skill}" \
  bash "$ROOT/scripts/install.sh" "${cursor_mcp_args[@]}"
)"
assert_contains "$cursor_mcp_rerun" "OK: $test_home/.cursor/mcp.json (apimanac)"

mkdir -p "$test_home/.gemini/config"
cat > "$test_home/.gemini/config/mcp_config.json" <<'EOF'
{
  "mcpServers": {
    "other": {
      "command": "other-mcp"
    }
  }
}
EOF
agy_mcp_args=(
  --skip-claude
  --skip-codex
  --skip-pi
  --skip-opencode
  --skip-kilo
  --skip-cursor
  --skip-prompts
  --skip-telemetry
  --skip-agentdoc
)
agy_mcp_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" \
  APIMANAC_SKILL_URL="file://${fake_skill}" \
  bash "$ROOT/scripts/install.sh" "${agy_mcp_args[@]}"
)"
assert_contains "$agy_mcp_output" "Write: $test_home/.gemini/config/mcp_config.json (apimanac)"
agy_mcp="$(<"$test_home/.gemini/config/mcp_config.json")"
assert_contains "$agy_mcp" '"apimanac"'
assert_contains "$agy_mcp" '"other-mcp"'

agy_mcp_rerun="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" \
  APIMANAC_SKILL_URL="file://${fake_skill}" \
  bash "$ROOT/scripts/install.sh" "${agy_mcp_args[@]}"
)"
assert_contains "$agy_mcp_rerun" "OK: $test_home/.gemini/config/mcp_config.json (apimanac)"
cp "$skill_backup" "$ROOT/apis/SKILL.md"

cursor_config="$(<"$HARNESSES/cursor/cli-config.json")"
assert_contains "$cursor_config" '"approvalMode": "unrestricted"'
assert_not_contains "$cursor_config" "authInfo"
assert_not_contains "$cursor_config" "authCacheKey"
assert_not_contains "$cursor_config" "privacyCache"

agentdoc_skips=(
  --dry-run
  --skip-claude
  --skip-codex
  --skip-pi
  --skip-opencode
  --skip-kilo
  --skip-grok
  --skip-cursor
  --skip-agy
  --skip-dsh
  --skip-apimanac
  --skip-prompts
  --skip-telemetry
)
agentdoc_dir="$test_home/agentdoc-checkout"
agentdoc_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" \
  AGENTDOC_DIR="$agentdoc_dir" \
  bash "$ROOT/scripts/install.sh" "${agentdoc_skips[@]}"
)"
assert_contains "$agentdoc_output" "git clone https://github.com/stanfish06/AgentDoc.git"
assert_contains "$agentdoc_output" "AGENTDOC_INSTALL_FORCE=1 $agentdoc_dir/scripts/install.sh"
assert_not_contains "$agentdoc_output" "pull --ff-only"

mkdir -p "$agentdoc_dir/.git"
agentdoc_pull="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" \
  AGENTDOC_DIR="$agentdoc_dir" \
  bash "$ROOT/scripts/install.sh" "${agentdoc_skips[@]}"
)"
assert_contains "$agentdoc_pull" "pull --ff-only"
assert_contains "$agentdoc_pull" "AGENTDOC_INSTALL_FORCE=1 $agentdoc_dir/scripts/install.sh"
assert_not_contains "$agentdoc_pull" "git clone"

skip_agentdoc_output="$(
  HOME="$test_home" XDG_CONFIG_HOME="$test_home/.config" \
  bash "$ROOT/scripts/install.sh" --dry-run --skip-prompts --skip-agentdoc
)"
assert_contains "$skip_agentdoc_output" "Skip: agentdoc"
assert_not_contains "$skip_agentdoc_output" "AgentDoc.git"

bash "$ROOT/scripts/test-amux-hooks.sh"

echo "PASS: scripts/install.sh harness links, Codex notifier wiring, APImanac MCP"
