# Test and sim mode re-look 2026-12-31, second pass: inventory

`/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.2.0), the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `153152c`. The last re-look is
`docs/test-sim/2026-12-31/` (`1313cde`), from earlier today. This one reads what changed since it.

- **Standard:** Ka0s WoW Addon Standard **v2.154.0 (2026-12-31)**, from the sibling checkout, clean, HEAD
  `e0d5927` equal to its remote. Its `preview-mode` section is the same as in v2.153.1, which the last bundle used.
- **Library:** LibKa0s **v1.152.0**. Only the settings save box moved; no Sim, test-strip or sample-people file did.
- **Clients:** `retail+forever`. **Interface:** 120107, 16001.
- **Owner's answers:** the three `leave` answers of 2026-12-31 stand. None is waiting to be applied.

## What changed since the last bundle

| Commit | Change | Test or sim impact |
|---|---|---|
| `07b584e` | The Insights day and hour axes, their hover texts, the heatmap and the *busiest day* card follow **Date format** and **Time format** (`core/Util.lua:93`, `modules/Insights.lua:606`) | Test mode draws all of them |
| `ddf9cef` | LibKa0s v1.152.0; the save box leaves the settings pages | None |
| `81750f4`, `b0339b7`, `01f8c50`, `02acabc`, `77ed11f`, `153152c` | Docs, stamps and review bundles | None |

No data set, sample item, scenario, step, driver or simulated world changed.

## 1.1 What the addon draws

The surfaces and states of the six earlier bundles, plus rows W1 to W5 of `02_COVERAGE.md`. No event-driven
feature was added.

## 1.2 Test and sim data

- **A. Test mode.** One switch, `LT:SetTestMode`, one seeded, session-only data set: 275 rows on Retail, 273 on
  WoW Forever. Drawn on Insights in all eight pairs of formats, by a throwaway case in a scratch copy: 21 day bars
  on both day strips, with days past the 12th (so day first and month first cannot be confused) and a change of
  month, and all 24 hours in use, midnight and noon included. The same on both clients.
- **B to E.** Unlock preview, simulator, the session preview and the sample people: unchanged.
- **F. Suites.** `test_table_settings` gained four cases for the chart forms, on rows of its own rather than the
  sample. The charts have one render path for both.
- **G. Smoke rows.** INS-27 checks the charts in test mode on both clients. It is blank.
- **H. Docs.** They still describe the switch and the four scenarios correctly.

## 1.4 The client split and currency

- The chart forms are the same code on both clients.
- The newest live builds are still Retail `12.1.7.71586` and WoW Forever `1.60.1.71619` (wago.tools, read again
  for this pass), the ones every sample id was read at on 2026-12-30.

## 1.5 Secret values and combat

Unchanged. The new labels are built from stored days and hours, never from a client value.

## 1.7 Baseline

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua --jobs 4` | 2085 passed, 0 failed, 4 skipped | 2063 passed, 0 failed, 26 skipped |
| `luacheck .` | 0 warnings, 0 errors in 147 files | (one run) |
