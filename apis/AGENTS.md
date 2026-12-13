# apis

The personal APImanac catalog. The `apimanac` CLI reads this folder as its `catalog_root`. Read `docs/architecture.md` (APImanac) and record D4 in `docs/design.md`.

## Layout

- `catalog/manifest.yaml`: catalog name, sources and vocabularies
- `catalog/meta/`: one file per API
- `catalog/execution/`: one folder per API, with one permission profile per file
- `SKILL.md`: fetched from the APImanac repo on each install

## Rules

- Do not edit `SKILL.md` here; the next install overwrites it. Change it in the APImanac repo.
- Commit a profile before using it. APImanac treats uncommitted profiles as non-executable.
- Keep grants and keys out of this folder.
