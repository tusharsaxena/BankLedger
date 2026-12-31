# Bank Ledger: debug coverage, plan, 2026-12-31

Status: awaiting rulings

The question is saved in `docs/pre-release-checklist/attempt.json` under the debug step.

## Ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker:queued` | | | | |
| DC-2 | `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` | yes, 2026-12-31 (2026-12-30's DC-8) | the library's | none | reported on LibKa0s by the main session |

## Counts

| | Before (Retail, Forever) | After |
|---|---|---|
| Lines in a normal session | 90, 78 | |
| Lines in a steady state of 100 passes | 2, 1 | |
| Lines in the diagnostics report | 131, 136 | |
