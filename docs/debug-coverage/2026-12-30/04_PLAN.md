# Bank Ledger: debug coverage, plan, 2026-12-30

Status: awaiting rulings

The eight questions are saved in `docs/pre-release-checklist/attempt.json` under the debug step.

## Ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Ledger.lua:OpenContext` | | | | |
| DC-2 | `DEBUG:missing:modules/Ledger.lua:settleBaseline` | | | | |
| DC-3 | `DEBUG:noise:modules/Ledger.lua:CloseContext` | | | | |
| DC-4 | `DEBUG:missing:settings/Schema.lua:SchemaRuntime:settings.excludedStores` | | | | |
| DC-5 | `DEBUG:missing:modules/Filters.lua:_notify` | | | | |
| DC-6 | `DEBUG:missing:diagnostics:view` | | | | |
| DC-7 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | | | | |
| DC-8 | `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` | | | | |

## Counts

| | Before (Retail, Forever) | After |
|---|---|---|
| Lines in a normal session | 92, 80 | |
| Lines in a steady state of 100 passes | 2, 1 | |
| Lines in the diagnostics report | 128, 133 | |
