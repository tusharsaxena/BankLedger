# Test and sim mode re-look 2026-12-31: inventory

`/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.1.1), the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `029ccd7`. The last re-look is
`docs/test-sim/2026-12-30/`, a day old. This one reads the 24 commits since it and re-checks what they touch.

- **Standard:** Ka0s WoW Addon Standard **v2.153.1 (2026-12-30)**, from the sibling checkout, clean, HEAD
  `2a41941` equal to its remote. It is the version the last bundle was checked against.
- **Library:** LibKa0s **v1.151.1**. No Sim or test-strip file changed; the new files draw settings save boxes.
- **Clients:** `retail+forever`. **Interface:** 120107, 16001.
- **Owner's answers (2026-12-31):** the day strip (`SIM:2026-12-30:TS-2`) yes, and built; the large sample, the
  keyring steps and the store-to-store steps `leave`.

## What changed since 2026-12-30

| Commit | Change | Test or sim impact |
|---|---|---|
| `9f47a0e` | The per-day strip walks local day numbers (`modules/InsightsWidgets.lua:212`) | **Closes 2026-12-30 TS-2** |
| `c30f305` | The mode strips moved to `modules/Browser_Strips.lua` | A move; text, tooltip, placement and the fold marker are the same |
| `56bc286` | **Row height (px)**, 14 to 28 | Both tables; drawn by test mode and the session preview |
| `1241f8e` | **Date format** (four forms) and **Time format** (two); the 12-hour clock widens the Time column | Ledger table, Day headings and the Insights date range; the export stays fixed |
| `38ecf5b` | Row opacities read in percent | Settings page only; the bands draw as before |
| `c241974` | A held change's log lines name the items and gold; one line for each guild bank close | The `onesided` and `guild` scenarios write them |
| `7a20c6d` | The report's view line; the skin picker's log lines | The picker turns test mode on |
| `0dd457e` | `Host.RepaintMarkers`, an unread export, removed | None: the local still repaints both windows |
| `bb16d07` | LibKa0s v1.151.1 | None |

No data set, sample item, scenario, step, driver or simulated world changed.

## 1.1 What the addon draws

The surfaces and states of the five earlier bundles, plus the rows Z1 to Z11 of `02_COVERAGE.md`. No
event-driven feature was added.

## 1.2 Test and sim data

- **A. Test mode.** One switch, `LT:SetTestMode`, one seeded, session-only data set: 275 rows on Retail, 273 on
  WoW Forever. Unchanged.
- **B. Unlock preview.** n/a: test mode is the preview.
- **C. Simulator.** `bank`, `warband` (Retail), `guild`, `onesided`. Unchanged.
- **D. One-shot previews.** `/bl session`'s sample visit, 16 rows. It overflows the window at the default 320 px
  height and 18 px rows. At 28 px it scrolls further; at 14 px it can fit whole, which is what the setting is for.
- **E. Sample people.** All from the library's sample set and crowd. Unchanged.
- **F. Suites.** `test_table_settings` draws the ledger's sample and the session preview at 14, 18 and 26 px, and
  the sample's Day headings in two date forms. `test_sim_e2e` plays every scenario to its end.
- **G. Smoke rows.** PANEL-41 and PANEL-42 cover the new settings, DIAG-37 to DIAG-39 the new log lines, INS-26 the
  day strip. All are blank, as are INS-23, INS-25 and PANEL-40.
- **H. Docs.** They still describe the switch and the four scenarios correctly.

## 1.4 The client split and currency

- The newest live builds are still Retail `12.1.7.71586` and WoW Forever `1.60.1.71619` (wago.tools, read
  2026-12-31), the ones every sample id was read at on 2026-12-30. The tables have not changed, so they were not
  read again.
- `onesided` drops a different change on each client: the warband deposit on Retail, the repair's gold on WoW
  Forever. The log now says which.

## 1.5 Secret values and combat

Unchanged. Row height and the two forms read the addon's own settings and stored rows, never a client value.

## 1.7 Baseline

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua` | 2082 passed, 0 failed, 4 skipped | 2060 passed, 0 failed, 26 skipped |
| `luacheck .` | 0 warnings, 0 errors in 147 files | (one run) |
