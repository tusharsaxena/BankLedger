# Decisions

Decided by Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/` (`03_SPEC.md` section 4), so nothing was asked again and
no decline is filed.

| Candidate | Decision |
|---|---|
| Scale tooltip | Adopted now |
| `debugEnabled` | Not used here: no verdict host |
| Charts `valueW` | Not used here: the run gives it to Loot History |
| ForeverDB reads | Not used here: `LibKa0s forever: no.` |

## The windows Tool window scale names

The library windows that take the scale are the ones that call `W.ApplyToolScale`. Which of them this addon opens:

| Key | Here | Evidence |
|---|---|---|
| `debugConsole` | yes | `core/DebugLogSetup.lua:193` builds it, `settings/Schema.lua:1134` toggles it (`/bl debug`) |
| `copy` | yes | The console's own Copy button (`libs/LibKa0s/DebugLog.lua`, `EnsureCopyWindow`), and the export's copy window (`modules/Export.lua:410`) |
| `export` | yes | `modules/Export.lua:407` builds it; `modules/Browser.lua:1027` opens it (the ledger window's Export) |
| `simulator` | yes | `modules/Sim.lua:386` holds the step panel's fields for `LibKa0s-Sim-1.0`; `settings/Schema.lua:1156` shows it (`/bl sim`) |
| `performance` | no | No `LibKa0s-Perf-1.0` in `core`, `modules` or `settings` |
| `icon` | no | No `LibKa0s-IconBrowser-1.0` in `core`, `modules` or `settings` |
| `skinPicker` | yes | `core/SkinSetup.lua:621` (`/bl skin`), and the first run (`:554`) |

`masterScale = true`: Master controls compose a row labelled "Master scale" (path `settings.windowScale`), read from the
running schema.
