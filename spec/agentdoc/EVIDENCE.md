# Evidence

Where each part of agentdoc comes from and what changed on the way. Sources, read from code and files:

- curling-dev: `stanfish06/curling-dev` at `c4f1bf5`
- icm-architect: `RinDig/icm-architect` at `8bc2f56` (MIT)

## From curling-dev

| curling-dev | agentdoc | Adaptation |
| --- | --- | --- |
| `AGENTS.md` (15 lines: product, doc routes, modules, Makefile) | `templates/root-agents.md` | Modules become a bullet list under `## Modules` so `add module` can append; the no-AI-attribution commit and PR rule kept as its own section; the PR body format rule dropped |
| `backend/AGENTS.md` etc.: purpose, "Read `docs/architecture.md` (Sections) and records D2 to D6", Layout, Rules | `templates/module-agents.md`; `section-ref`, `decision-ref` rules; walk test | The reading-list form became the citation syntax that `check` parses and `--walk` counts |
| `CLAUDE.md -> AGENTS.md` symlinks in every folder | `init`/`add module` symlinks; `entry-pointer` rule | Also accepts a file holding `@AGENTS.md` (ICM's form) |
| `docs/AGENTS.md` documentation standard | `templates/docs-agents.md`; `lang-pair`, `date-line` rules | English only by default; the en/zh rule is written only with `--lang` |
| `docs/design.md`: index table (ID, decision, instead of) + records with Context, Decision, Alternatives, Consequences | `templates/design.md`, `templates/decision.md`; `add decision`, `index`, `decision-index` | The table is generated from record headings; "instead of" cells are kept across rebuilds |
| `docs/architecture.md` sections | `templates/architecture.md` | Kept the sections any service has (Scope, Deployment, Modules, Contracts, Storage, Flows, Failure handling, Performance, Open questions) plus Security and Observability; dropped curling-only ones (Notices and consent, venue flows) |
| `docs/testing.md`: workflow mermaid, layers table with commands, e2e flows, rules | `templates/testing.md` | Rules kept nearly verbatim minus PRD references; tables left as placeholders |
| `docs/design-conflicts.md`: C (conflict) and G (gap) items staged from a new spec, removed once applied | `templates/design-conflicts.md`; `intake` | Same sections; spec name and path filled in |
| Module-prefixed doc names (`frontend-ui-accessibility`) | `add doc` prefix check | Prefix must be a module name or a system doc name |
| `Makefile` `help` target, `make check` before commit | `templates/Makefile`; `make` rule | Adds a `docs` target running `agentdoc check` that `check` depends on |
| `.agents/skills/` project skills | `init` and `agentdoc skill install` write `.agents/skills/agentdoc/SKILL.md` | Not installed globally; a `.claude/skills/agentdoc` symlink added because Claude Code reads project skills only from `.claude/skills/` |

## From icm-architect

| icm-architect | agentdoc | Adaptation |
| --- | --- | --- |
| Invariant 2: small entry file that only routes, under about 60 lines (`SKILL.md`) | `entry-size` rule, `entryMaxLines` = 60 | Applied to every `AGENTS.md`, not only the root |
| Five-layer hierarchy; L2 contract lists exact inputs (`references/core.md`) | module `AGENTS.md` reading list cites sections and record IDs | Inputs are cited by section instead of by stage folder path |
| "Load only what the step needs", about 8,000 tokens per step (`SKILL.md` invariant 7, `core.md` Keeping steps small) | `--walk`, `walkMaxTokens` = 8000 | The unit is a module route instead of a pipeline step; token estimate is chars/4 plus one per CJK character |
| `scripts/links.py`: relative links and backticked Inputs paths must resolve | `link`, `anchor`, `path` rules | Rewritten in TypeScript; paths resolve against the doc's folder, the root and module roots; gitignored (generated) paths pass; adds anchor checks |
| Invariant 9 and Library rules: generated indexes are never hand-edited (`scripts/index.py`) | `agentdoc index` for the decision table | Built from `## Dn.` headings instead of frontmatter |
| Naming: `CLAUDE.md` holds `@AGENTS.md` | `entry-pointer` accepts it | Symlink stays the default, as in curling-dev |
| Invariant 10: new work is a copy of a template | `add module|decision|doc`, `intake` | Templates ship inside the binary |
| Walk test | `--walk` report | Only the token and routing parts; the "can a cold agent orient" judgement stays with a person |
| Restructure mode (inventory, classify, find referrers, propose, copy-verify-remove) | planned `adopt` | Not built yet |

Not taken: numbered stage folders with `output/` and `check.md` (CI and git play that role in a codebase), Knowledge bundle and Context map forms, System map cards (they would duplicate `architecture.md`), `_shared/`/`_templates/`/`_tools/` folders in the target repo.
