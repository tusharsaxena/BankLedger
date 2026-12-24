# Summary: LibKa0s v1.140.1 -> v1.141.0

- **Tag:** v1.140.1 -> v1.141.0, base from the CLAUDE.md provenance line; kit revision 81 unchanged. Moved upstream:
  ForeverDB 10 -> 11 (`IsToy`) and the new ForeverDBSpots 1, both Forever-only. No file Bank Ledger loads moved. No
  cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept. The prune removed 362 sound files and the 8
  Forever-only files (ForeverDB.lua, ForeverDBCreatures.lua, ForeverDBLoad.lua, ForeverDBSpots.lua, GatherNodes.lua,
  LibKa0sForever.xml, Recipes.lua, RecipesForever.lua) plus the undeclared icons, all of which the copy had brought back.
  TOC unchanged. No README credit change, no dead stub mirror, no provenance split, no refresh file.
- **Delivered free (class A):** nothing; the payload is byte-identical to v1.140.1's after the prunes.
- **Blockers:** none. **Adopted / declined:** none; no issue filed.
- **Gate:** `lua tests/run.lua` 2020 passed / 0 failed / 4 skipped (2024) on Retail and 1998 / 0 / 26 (2024) with
  `KA0S_KIT_CLIENT=forever`, the same with `--jobs auto` (16 shards); `luacheck .` 0 warnings / 0 errors in 143 files;
  `lua tests/perf.lua` exit 0 on both clients; largest non-vendored file 1,345 lines (all through `ka0s-bounded`). Test
  count unchanged, so `docs/test-cases.md` and the README badge stay in step.
