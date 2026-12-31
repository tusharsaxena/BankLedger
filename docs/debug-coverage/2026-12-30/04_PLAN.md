# Bank Ledger: debug coverage, plan, 2026-12-30

Status: closed

The owner answered all eight rows on 2026-12-31: yes, as recommended.

The eight questions are saved in `docs/pre-release-checklist/attempt.json` under the debug step.

## Ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Ledger.lua:OpenContext` | yes, 2026-12-31 | `test_debug_coverage.lua`: logging off, a bank visit and an export build no text | none, nothing to see | `DC-1 + DC-2 + DC-3` |
| DC-2 | `DEBUG:missing:modules/Ledger.lua:settleBaseline` | yes, 2026-12-31 | `test_debug_coverage.lua`: the item, the gold and its reason, the close, ten names | DIAG-37 | `DC-1 + DC-2 + DC-3` |
| DC-3 | `DEBUG:noise:modules/Ledger.lua:CloseContext` | yes, 2026-12-31 | `test_debug_coverage.lua`: one close and one end; a vanished window still disarms | DIAG-37 | `DC-1 + DC-2 + DC-3` |
| DC-4 | `DEBUG:missing:settings/Schema.lua:SchemaRuntime:settings.excludedStores` | yes, 2026-12-31 | `test_debug_coverage.lua`: both writes, and logging off | DIAG-38 | `DC-4 + DC-5 + DC-6 + DC-7` |
| DC-5 | `DEBUG:missing:modules/Filters.lua:_notify` | yes, 2026-12-31 | `test_debug_coverage.lua`: add, move, remove, clear, and logging off | DIAG-38 | `DC-4 + DC-5 + DC-6 + DC-7` |
| DC-6 | `DEBUG:missing:diagnostics:view` | yes, 2026-12-31 | `test_diagnostics.lua`: filters, none, saved views, stood down | DIAG-38 | `DC-4 + DC-5 + DC-6 + DC-7` |
| DC-7 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | yes, 2026-12-31 | `test_skin_picker.lua`: held, shown, closed, the verb, the notice | DIAG-39 | `DC-4 + DC-5 + DC-6 + DC-7` |
| DC-8 | `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` | yes, 2026-12-31 | the library's | none | reported on LibKa0s by the main session |

## Counts

| | Before (Retail, Forever) | After (Retail, Forever) |
|---|---|---|
| Lines in a normal session | 92, 80 | 90, 78 |
| Lines in a steady state of 100 passes | 2, 1 | 2, 1 |
| Lines in the diagnostics report | 128, 133 | 131, 136 |

The guild bank close is two lines shorter. The report's new lines are the view and the
saved views; it had already grown by one, to 129 and 134, before the fixes. The log can now say which item or how much gold a dropped change was about, and why. The same session was
played again in `docs/debug-coverage/2026-12-31/`.
