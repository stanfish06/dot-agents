# Untitled note
- Created: Tuesday, December 15, 2026 at 12:25 AM

## Summary
# Monorepo Migration Results

- The earlier move of 39 repositories into a single monorepo has significantly improved the agentic coding workflow.
- Previously, focusing on one app at a time (e.g., desktop or mobile) meant finding many stale module versions whenever switching to another app.
- Now, when a module is updated, the agent updates all other apps in the same change. The monorepo acts as a constraint that keeps every app current.
- The toolchain was aligned on common tools: **Oxlint instead of ESLint** and **Vitest instead of Jest**.
- Having everything in one place exposed outdated setups and odd mismatches between packages.

# Recurring Problems With Coding Agents

- Agents repeatedly added comments justifying their changes, which were boring and added no value.
- Agents often patched the wrong files just to reach the goal. They chose "local minimum" solutions instead of reasoning about the whole project structure.
- Writing more rules for agents did not fix these problems.

# Inspiration: Lauren Tan's Talk "All Code Is Slop Except Mine"

- Lauren Tan (aka "Potato") reported shipping 3,000 pull requests to production in a month.
- **Key point: the codebase is one of the largest inputs for agents and effectively acts as their memory.** If it contains bad patterns, the next agent replicates them because they look established.
- Code now arrives so fast that it grows organically. She calls this "organic architecture."
- Her recommendation: whenever you correct an agent, turn the correction into something deterministic, such as structure or lint rules, rather than adding another line to rules files or `AGENTS.md`.
- The speaker got six months of free Claude access through Anthropic's Claude for Open Source program, thanks to OSS activity. This removed worries about token allowance and made it a good time to try her principles.

# Directory Restructuring and Import Boundaries

- Directory structure is a form of context. Humans and agents both read a directory name as the scope or role of the code inside it.
- Group code by feature and layer. Catch-all categories like `utils` and `modules` are bad groupings.
- **Import boundaries enforced:**
  - The main process and renderer can no longer import each other, and lint reports violations.
  - Every IPC channel is typed against a shared contract.
  - Only the main process writes the config file.
- **Desktop app layout changed from grouping by kind to grouping by feature.** Each feature folder contains its components, hooks, actions, reducer, command handlers, and tests. The rest of the app imports it only through its public entry point.
- The same structure was applied to the mobile app and the web editor, so all three apps now share one shape.
- Restructuring uncovered many illegal cross-boundary imports, a bad pattern the speaker had created and has now fixed.
- Review is easier: with heavy IPC between main/renderer and between the React Native host and its WebView (passing notes, tags, etc.), feature folders show quickly where to look.

# Reflection: Working Like the Agents

- When starting Inkdrop, the speaker built on the open-source Atom editor's code. It was his first Electron app, so he blindly followed Atom's directory structure and coding patterns, assuming they were best practices.
- As the app grew, those patterns stopped fitting its architecture and feature set. One directory ended up with hundreds of flat files, many with a `-util` suffix that hid their scope and role.
- He realized he had done with Atom's code exactly what agents do with his: following existing patterns without asking whether they still fit.
- This explains agent behavior and prompted him to update his own principles for designing a codebase.

# Strict Lint Rules as Guardrails

- Strict lint rules prohibit bad patterns deterministically, which makes them crucial guardrails for agents.
- He adopted `@nkzw/oxlint-config` by Christoph Nakazawa (creator of Jest, Yarn, Metro; React Native contributor; working at VoidZero). It is aimed at preventing "slop," has strict rules, and cares about performance.
- Adoption is a large effort and is not finished. At the start there were **11,589 findings across 2,422 files**.
- **The rules-of-hooks rule alone found 18 real bugs**, such as hooks called after an early return or inside a loop.
- The rules force both the developer and agents to revisit current design and flow.

# Testing Strategy and Bugs Found

- Refactoring business logic with agents to satisfy new lint rules raised regression concerns, since agents can't yet be fully trusted.
- Previously, unit tests existed only for critical parts like the data store and authentication. Broader testing wasn't economically feasible for a solo developer.
- With agents writing code at high speed, it feels like managing a team. That scale requires thorough unit tests for every module, including UI components.
- Example: `react-hooks/exhaustive-deps` requires listing every `useEffect` dependency, and adding one changes when the effect runs. Before each fix, agents wrote component tests against the old code; none of these projects had component tests before.
- About 55 bugs have been fixed so far, each with a test that failed first.
- Example bug: the editor search bar subscribed on every effect run and never unsubscribed, so a single "find next" skipped several matches.
- 13 bugs on mobile are already pinned by tests and awaiting fixes.
- All of these bugs were hand-written by the speaker, not by agents.

# Challenges Encountered

- Automatic lint fixers are not always safe.
- Mass file moves conflict with open branches.
- Require cycles appeared on mobile.
- Verification lags behind code generation.
- There is no secret: the improvements came from a lot of hard work.

# Key Takeaways

- The new structure and boundaries made the codebase something he's happy for agents to copy.
- Structure plus strict lint rules became a bug finder because they forced tests into code that never had any.
- **Fix your codebase and lint rules before adding another rule for your agents.**
- The engineering focus is shifting from improving code by hand to building high trust with agents through tools and design.
- If agents keep making the same mistakes, look at the codebase first.

# Next Steps

- Finish adopting `@nkzw/oxlint-config` across the remaining findings.
- Fix the 13 mobile bugs already pinned by tests. More bugs are expected to surface as the work continues.
- Add more runtime verification to improve trust in agent-generated changes.