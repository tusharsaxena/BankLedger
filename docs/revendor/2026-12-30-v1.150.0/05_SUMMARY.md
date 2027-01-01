# Summary: LibKa0s v1.149.0 -> v1.150.0

- **Base:** v1.149.0, from the provenance line. No span bundle and no base correction owed.
- **What landed:** test kit 83 to 84 (`framework.lua`, `degradation.lua`). `libs/LibKa0s/` is byte for byte what it was: the
  one library file that moved, `ForeverDBCreatures.lua` 5 to 6, is pruned here.
- **Blockers:** none.
- **Declarations:** icons line kept (21 icons). `LibKa0s forever: no.` kept.
- **Pruned after the copy, by the tag's `tools/prune-icons.lua`:** 5819 icon files, 362 sound files and the ten Forever files
  (`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSources.lua`, `ForeverDBSpots.lua`,
  `ForeverDBStore.lua`, `GatherNodes.lua`, `Recipes.lua`, `RecipesForever.lua`, `LibKa0sForever.xml`). None was in the addon before.
- **TOC, README credits, stub mirrors:** no change needed.
- **Adopted:** nothing. **Declined:** nothing.
- **Owed in game:** nothing new.
- **Gate:** `lua tests/run.lua` 2047 passed, 0 failed, 4 skipped on Retail; 2025, 0, 26 on WoW Forever; the same with
  `--jobs auto`. `luacheck` 0/0 in 144 files. `docs/test-cases.md` regenerated with no change.
