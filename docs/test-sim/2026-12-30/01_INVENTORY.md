# Test and sim mode re-look 2026-12-30: inventory

`/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.1.0), the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `c8dd511`. The last deep re-look is
`docs/test-sim/2026-12-26/`. This one reads what changed since then and re-checks the older data.

- **Standard:** Ka0s WoW Addon Standard **v2.153.1 (2026-12-30)**, from the sibling checkout, clean, HEAD
  `2a41941` equal to its remote. `preview-mode` was read whole. Its two changes since v2.142.0 are in
  *Kept current at every release* (the re-look runs before the bump, and through this command). For the
  neighbor sections, the list of changed files was read, not each text again.
- **Library:** LibKa0s **v1.150.0**. Sim minor 9, SimTimeline 3, SimPanel 14, SimPanelRender 9
  (`docs/api/Sim/version-9.3.14.9-docs.md`). The Sim change since v1.142.0 was read as its code diff: the
  step panel takes the player's Tool window scale.
- **Clients:** `retail+forever`. **Interface:** 120107, 16001.
- **Earlier answers:** 2026-12-26 TS-1 (the export windows had no marker) waited on LibKa0s#171; TS-2 was
  not taken; TS-3 deferred. 2026-12-09 TS-8 and TS-9 deferred and TS-12 left, all approved by the owner.

## What changed since 2026-12-26

| Commit | Change | Test or sim impact |
|---|---|---|
| `43de216` | Export's dialog and copy window take the library's marker (`modules/Export.lua:395`, `:422`, `:457`) | **Closes 2026-12-26 TS-1**, its only P1 |
| `3ee9fe0` | Insights draws **When The Bank Is Used**, a heatmap of weekday by hour (`modules/Insights.lua:597-638`, `core/ChartsSetup.lua`) | Test mode draws it; what it draws is TS-1 below |
| `ceb7fd7` | The Insights cards wear the figure-box look | Test mode draws all fourteen |
| `abf5de9` | No line under the ledger window's tabs | Test mode draws it |
| `4ca7550`, `87f5f7f` | **Tool window scale** (`settings.toolScale`) for the library's windows | Export opens from test mode, the step panel from a simulation |
| `c8a8a41` | History kept for 90 days by default, schema step 9 | Live data only; the 21-day sample is inside it |

No simulator file, session preview or sim suite changed.

## 1.1 What the addon draws

The surfaces and states of the 2026-12-09, 2026-12-14, 2026-12-16 and 2026-12-26 bundles, plus the rows
above. No event-driven feature was added.

## 1.2 Test and sim data

- **A. Test mode.** One switch, `LT:SetTestMode` (`modules/LedgerTable_TestMode.lua`), behind `/bl test`,
  the Master controls row, the launcher entry and the skin picker. One data set, `LT:BuildTestData()`:
  **275 rows on Retail and 273 on WoW Forever** over 21 days, seeded, session-only. The 2026-12-26 bundle
  said about 60 rows; that was wrong, and its conclusion (far below the 1,000 and 3,000 row thresholds)
  still holds.
- **B. Unlock preview.** n/a: test mode is the preview.
- **C. Simulator.** `core/SimSetup.lua`, `modules/Sim.lua`, `SimWorld.lua`, `SimDrivers.lua`,
  `SimScenario.lua`: `bank`, `warband` (Retail), `guild`, `onesided`. Unchanged.
- **D. One-shot previews.** `/bl session`'s sample visit. Unchanged.
- **E. Sample people.** All from `Sim.Sample`, `Sim.SampleYouAs` and `Sim.SampleCrowd`. A search of `core/`,
  `modules/`, `settings/`, `defaults/` and `locales/` finds no person literal in code.
- **F. Suites.** `test_testmode_client`, `test_ledgertable`, `test_sample_characters`, `test_sessionwindow`,
  `test_skin_picker_preview`, `test_sim_*`, and since the last bundle the marker cases in `test_export` and
  the heatmap cases in `test_insights`. No case read the sample's hours of day.
- **G. Smoke rows.** LEDG-91, LEDG-92 and INS-24 passed 2026-12-29. INS-23 (the cards) and PANEL-40 still
  have a blank Result.
- **H. Docs.** `docs/ARCHITECTURE.md`, `docs/slash-dispatch.md`, `docs/module-map.md`, `docs/windows.md`, the README's
  Usage. They still describe the four scenarios and the switch correctly.

## 1.4 The client split and currency

- All 36 item ids of each client's table were read again from `ItemSparse` on wago.tools, at Retail
  `12.1.7.71586` and WoW Forever `1.60.1.71619`, the newest live builds: every id, name and quality
  matches. Types and subtypes were not read again.
- All six zone ids of each client match `UiMap` at the same builds.
- Nothing new exists on one client only.

## 1.5 Secret values and combat

Unchanged. The ledger records out of combat, test mode ends when combat starts, and a simulation refuses
in combat. The heatmap reads the ledger's own counts, never a client value.

## 1.7 Baseline

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua` | 2047 passed, 0 failed, 4 skipped | 2025 passed, 0 failed, 26 skipped |
| `luacheck .` | 0 warnings, 0 errors in 144 files | (one run) |
