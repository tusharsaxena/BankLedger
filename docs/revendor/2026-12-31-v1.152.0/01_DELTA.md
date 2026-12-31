Delta: LibKa0s v1.151.1 -> v1.152.0

Item SB-SET, 2026-12-31. The payload comes from `git archive v1.152.0` (commit `91c9a84e`). The tag was local on this day,
not pushed yet.

## Base

`CLAUDE.md`'s provenance line named v1.151.1, as it did at the last commit that touched either payload (`bb16d07`). The
newest earlier bundle ends there, so no span bundle is owed.

## Payload

The file list is the one of v1.151.1 less `OptionsSaveBox.lua`. Nothing else left and nothing joined.

| File | v1.151.1 | v1.152.0 |
|---|---|---|
| `Options.lua` | 45 | 46 |
| `OptionsWidgets.lua` | 51 | 52 |
| `OptionsSaveBox.lua` | 2 | removed |
| `WidgetsSaveBox.lua` | 2 | 3 |

`LibKa0s.xml` no longer loads the removed file. The test kit is unchanged, at revision 84.

## Contract changes

`O.SaveBox`, `O.SaveBoxState`, `O.DropSaveDrafts`, `row.saveBox` and `row.draftKey` are gone. A settings text row is AceGUI's
own box again. `W.SaveBox` stays, for an addon's own windows.

## Taken out here

- `core/Database.lua`: `NS.OnProfileEvent` no longer drops unsaved text.
- `settings/OptionsSetup.lua`: the stub loses `SaveBox`, `SaveBoxState` and `DropSaveDrafts`.
- The profile case in `tests/test_profiles.lua` is gone, and `docs/profiles.md` gives the order without that step.
- No settings box changes: no row here is drawn as a text box.

## Declarations

The icons line and `LibKa0s forever: no.` are kept. The tag's `tools/prune-icons.lua` cut the copy back to them. No TOC line
and no README credit changed.
