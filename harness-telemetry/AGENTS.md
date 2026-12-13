# harness-telemetry

A CLI that loads agent session logs into DuckDB and reports tool calls, skill use and tokens. Read record D5 in `docs/design.md`, and `harness-telemetry/README.md` (Stores, Tables, Parsers).

## Layout

- `src/harness_telemetry/parsers.py`: one parser per agent, and the default log locations
- `src/harness_telemetry/store.py`: DuckDB schema and incremental ingest
- `src/harness_telemetry/models.py`: pydantic types
- `src/harness_telemetry/cli.py`: `ingest`, `report`, `sql` and `paths` commands

## Rules

- Open agent stores read-only.
- Store no prompt text.
- Add a new agent as a parser on the existing tables, not as a new store (D5).
- Run `make telemetry` after every change.
