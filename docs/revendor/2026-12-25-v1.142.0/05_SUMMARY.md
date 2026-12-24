# Summary: LibKa0s v1.141.0 -> v1.142.0

- **Tag:** v1.141.0 -> v1.142.0, base from the CLAUDE.md provenance line; kit revision 81 unchanged. Moved upstream:
  Toast 5 -> 6, Feed 5 -> 6 (FeedModel 10, FeedInput 4), Callout 8 -> 9 (CalloutSettings 8), WaypointArrow 5 -> 6
  (WaypointArrowSettings 4). None is consumed by Bank Ledger. No cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept. The prune removed 362 sound files, the 8
  Forever-only files (ForeverDB.lua, ForeverDBCreatures.lua, ForeverDBLoad.lua, ForeverDBSpots.lua, GatherNodes.lua,
  LibKa0sForever.xml, Recipes.lua, RecipesForever.lua) and the undeclared icons, all of which the copy had brought back.
  TOC unchanged. No README credit change (icon set unchanged), no dead stub mirror, no provenance split, no refresh file.
- **Delivered free (class A):** nothing visible.
- **Blockers:** none. **Adopted:** none. **Deferred:** the call-out, waypoint arrow, toast and feed settings, to the
  next settings coverage pass. No issue filed.
- **Gate:** `lua tests/run.lua` 2020 passed / 0 failed / 4 skipped (2024) on Retail and 1998 / 0 / 26 (2024) with
  `KA0S_KIT_CLIENT=forever`, the same with `--jobs auto` (16 shards); `luacheck .` 0 warnings / 0 errors in 143 files;
  `lua tests/perf.lua` exit 0 on both clients (all through `ka0s-bounded`). Test count unchanged, so
  `docs/test-cases.md` and the README badge stay in step.
