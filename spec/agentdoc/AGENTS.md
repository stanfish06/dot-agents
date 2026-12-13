# agentdoc

The CLI that creates and checks the doc layout used in this repo. It never calls a model. Read record D7 in `docs/design.md`, and `spec/agentdoc/README.md` (Use, Config, Develop).

## Layout

- `src/cli.ts`: commands and flags
- `src/scaffold.ts`: commands that write files
- `src/check.ts`, `src/refs.ts`, `src/walk.ts`: rules, citation parsing and the route budget
- `templates/`, `skill/`: files that `init` writes; they are compiled into the binary
- `test/`: unit, golden and mutation tests

## Rules

- `init` never overwrites a file.
- After a template change, run `UPDATE_GOLDEN=1 bun test` and review the diff in `test/golden/`.
- Rebuild with `spec/agentdoc/scripts/install.sh`; the linked binary does not follow source edits.
- Record anything taken from another project in `EVIDENCE.md`.
- Run `make agentdoc` after every change.
