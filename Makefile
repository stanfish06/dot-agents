# Task entry point. `make help` lists targets.
SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help

.PHONY: help docs installer hooks telemetry agentdoc check

help: ## List targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-z-]+:.*## / {printf "  %-14s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

docs: ## Check doc structure, links, decision references and route budget
	agentdoc check --walk

installer: ## Test scripts/install.sh in a temporary home
	bash scripts/test-install.sh

hooks: ## Test the hook scripts
	bash hooks/session-start-test.sh
	bash hooks/codex-skill-check-reminder-test.sh
	bash hooks/simplify-ignore-test.sh

telemetry: ## Format, lint and type check harness-telemetry
	cd harness-telemetry && uv run ruff format --check . && uv run ruff check . && uv run ty check src/

agentdoc: ## Test, type check, lint and format check spec/agentdoc
	cd spec/agentdoc && bun test && bun run typecheck && bun run lint && bun run fmt:check

check: docs installer hooks telemetry agentdoc ## Run every check
