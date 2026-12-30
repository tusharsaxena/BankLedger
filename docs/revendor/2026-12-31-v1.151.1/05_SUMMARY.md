# Summary: LibKa0s v1.150.0 -> v1.151.1

- **Base:** v1.150.0, from the provenance line. No span bundle and no base correction owed. v1.151.0 was never vendored here.
- **What landed:** `WidgetsSaveBox.lua` 2 and `OptionsSaveBox.lua` 2 (both new), `Options.lua` 43 to 45, `OptionsWidgets.lua` 49
  to 51. The test kit stays at revision 84.
- **Done with the copy:** `NS.OnProfileEvent` drops the settings boxes' unsaved text first, on a switch, a copy and a reset, with
  a case that was red without it. The library-absent Options stub gains `SaveBox`, `SaveBoxState` and `DropSaveDrafts`, which
  the parity case asked for.
- **Delivered and not used yet:** save boxes on text rows. No row here is drawn as a text box, so nothing looks different in game.
- **Declarations:** icons line kept (21 icons; the save box's `confirm` is among them). `LibKa0s forever: no.` kept.
- **Pruned after the copy, by the tag's `tools/prune-icons.lua`:** 5819 icon files, 362 sound files and the ten Forever files
  (`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSources.lua`, `ForeverDBSpots.lua`,
  `ForeverDBStore.lua`, `GatherNodes.lua`, `Recipes.lua`, `RecipesForever.lua`, `LibKa0sForever.xml`). None was in the addon before.
- **TOC, README credits, stub mirrors:** no change needed.
- **Adopted beyond that:** nothing. **Declined:** nothing.
- **Owed in game:** nothing new.
- **Gate:** `lua tests/run.lua` 2049 passed, 0 failed, 4 skipped on Retail; 2027, 0, 26 on WoW Forever; the same sharded, with
  `--jobs 4` in place of `auto` because other suites shared the machine. `luacheck` 0/0 in 144 files. `docs/test-cases.md`
  regenerated.
