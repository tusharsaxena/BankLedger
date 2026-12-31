# Bank Ledger: debug coverage, plan, 2026-12-31

Status: closed

The owner answered on 2026-12-31: leave it for a later release. Nothing was built.

## Ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker:queued` | leave, 2026-12-31 | none | none | none |
| DC-2 | `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` | yes, 2026-12-31 (2026-12-30's DC-8) | the library's | none | LibKa0s#184 |

## Counts

| | Before (Retail, Forever) | After (Retail, Forever) |
|---|---|---|
| Lines in a normal session | 90, 78 | 90, 78 |
| Lines in a steady state of 100 passes | 2, 1 | 2, 1 |
| Lines in the diagnostics report | 131, 136 | 131, 136 |
