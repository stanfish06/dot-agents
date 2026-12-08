#!/usr/bin/env bash
# Build agentdoc and link the binary into BIN_DIR (default ~/.local/bin).
set -euo pipefail
cd "$(dirname "$0")/.."

bin_dir="${BIN_DIR:-$HOME/.local/bin}"

command -v bun >/dev/null || { echo "bun not found; install it first (https://bun.com)" >&2; exit 1; }
bun install --frozen-lockfile
bun run build
mkdir -p "$bin_dir"
ln -sfn "$PWD/dist/agentdoc" "$bin_dir/agentdoc"
echo "linked $bin_dir/agentdoc -> $PWD/dist/agentdoc ($("$bin_dir/agentdoc" --version))"
case ":$PATH:" in *":$bin_dir:"*) ;; *) echo "note: $bin_dir is not on PATH" ;; esac
