// Runs against a real project when CURLING_DEV points at a curling-dev checkout (scripts/verify-curling.sh sets it).
import { describe, expect, test } from "bun:test";
import { existsSync } from "node:fs";
import { type Finding } from "../src/check.ts";
import { copyTree, replaceIn, run } from "./helpers.ts";

const SRC = process.env.CURLING_DEV ?? "";
const key = (f: Finding) => `${f.file}:${f.rule}:${f.message}`;

describe.skipIf(!SRC || !existsSync(SRC))("curling-dev", () => {
  // the copy has no .git, so compare each mutation against the copy's own baseline
  const added = (mutate: (dir: string) => void) => {
    const dir = copyTree(SRC);
    const before = new Set(run(dir, { langs: ["en", "zh"] }).map(key));
    mutate(dir);
    return run(dir, { langs: ["en", "zh"] }).filter((f) => !before.has(key(f)));
  };

  test("deleting record D5 breaks every module that cites it", () => {
    const found = added((d) => replaceIn(d, "docs/design.md", "## D5. ", "## X5. "));
    const files = new Set(found.filter((f) => f.rule === "decision-ref").map((f) => f.file));
    expect(files).toContain("backend/AGENTS.md");
    expect(files).toContain("ml/AGENTS.md");
    expect(found.some((f) => f.rule === "decision-index")).toBe(true);
  });

  test("renaming a cited architecture section breaks backend/AGENTS.md", () => {
    const found = added((d) =>
      replaceIn(d, "docs/architecture.md", "## Storage\n", "## Data stores\n"),
    );
    expect(found.map((f) => [f.file, f.rule])).toContainEqual(["backend/AGENTS.md", "section-ref"]);
  });

  test("dropping a section from a zh mirror is caught", () => {
    const found = added((d) => replaceIn(d, "docs/testing.zh.md", /\n## [^\n]+\n/, "\n"));
    expect(found.map((f) => [f.file, f.rule])).toContainEqual(["docs/testing.zh.md", "lang-pair"]);
  });
});
