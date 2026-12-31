# Test and sim mode re-look 2026-12-31: plan and ledger

`release` is the approval (the owner's ruling of 2026-12-28), so nothing was asked before the fix.

## Claude's calls

- **TS-1 changes no addon code.** The addon already writes the right lines; only the check on them was loose.
- **SIM-5 keeps its pass.** Its steps are the same, and it still checks that no row appears and that the log says
  the held change was dropped. Only the quoted text follows the log.
- **No new smoke row.** DIAG-37 already checks the names and the single close line in game, and is still blank.
- **No new data for Row height, Date format or Time format.** The sample ledger and the session preview already
  show every value.
- **The open question about dates on the Insights charts** (`SETTINGS:gap:modules/InsightsWidgets.lua:chart-dates`)
  belongs to the settings step. A yes needs no new sample: test mode already draws those charts.

## Gate after the fix

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua`, `--jobs 1` and `--jobs 4` | 2082 passed, 0 failed, 4 skipped | 2060 passed, 0 failed, 26 skipped |
| `luacheck .` | 0 warnings, 0 errors in 147 files | (one run) |

`--jobs 4` stands in for the repo's `--jobs auto`, because other suites were running on this machine. In a
scratch copy with the dropped names removed and the second `ended` line put back, both changed cases failed.

## Ledger

| ID | Priority | What | Status | Commit |
|---|---|---|---|---|
| TS-1 | P3 | The sim suite reads the new log lines; SIM-5 quotes them | Done | the commit that adds this bundle |

Smoke owed: nothing new.
