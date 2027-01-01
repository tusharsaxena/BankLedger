# Bank Ledger: debug coverage, plan, 2026-12-31, second pass

Status: closed

Nothing to build, and no question for the owner.

## Ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker:queued` | leave, 2026-12-31 | none | none | none |
| DC-2 | `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` | yes, 2026-12-31 | the library's | none | LibKa0s#184 |

## Counts

| | Last bundle (Retail, Forever) | Now (Retail, Forever) |
|---|---|---|
| Lines in a normal session | 90, 78 | 90, 78 |
| Lines in a steady state of 100 passes | 2, 1 | 2, 1 |
| Lines in the diagnostics report | 131, 136 | 131, 136 |
