# Analysis — 20261226-115422

- **Addon:** BankLedger 2.1.0 → 2.1.1 (release run)
- **Verdict:** green
- **Commit:** 157caf0 (master)
- **Previous run:** 20261217-223434 (the 2.1.0 release run)

## Headline

This is the 2.1.1 release run. All four suites pass on a clean tree under the Retail profile, no function is above CCN 15, and there are no blind or crashed files ([`manifest.json`](manifest.json)), so all six release-gate conditions hold. The headless suite also passes under the Forever profile: 1998 passed, 26 skipped, 0 failed, 2024 total (console of `KA0S_KIT_CLIENT=forever lua tests/run.lua`, which writes no bundle). Perf is measured for the first time: the addon now ships `tests/perf.lua` with 38 frame-budget checks over its windows, all within, where earlier runs skipped perf under the performance-§12 exemption. Five files in the 1000–1500 band reach their third release run Accepted and two their fourth; each is owed a peel or a tracked deviation ID.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261217-223434 |
|---|---|---|---|---|
| lint | pass (gates the run and the commit) | 0 warnings / 0 errors in 143 files | [`lint.txt`](lint.txt) | 141 → 143 files |
| tests | pass (gates the run and the commit) | 2020 passed, 4 skipped, 0 failed, 2024 total (Retail). Forever: 1998 passed, 26 skipped, 0 failed, 2024 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 1980 → 2024 cases |
| perf | pass (recorded; gates the tag, not the commit) | 0 scenarios, budgets 38/38 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | skip (performance-§12 exemption) → pass on frame budgets |
| complexity | pass (recorded; gates the tag, not the commit) | see below | [`complexity.txt`](complexity.txt) | NLOC 37250 → 38815, functions 5888 → 6194; avg CCN 2.1 held, max 15 held |

| Metric | Value |
|---|---|
| Total NLOC | 38815 |
| Functions | 6194 |
| Avg NLOC / function | 6.2 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 51.3 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 10 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass. The perf suite runs no timed scenario table; it is budget checks only (performance-§13), so the `scenarios` figure is 0 by design.

## What moved

- **lint:** still 0/0; two more files in scope (141 → 143), the new `tests/perf.lua` and `tests/test_browser_costs.lua`.
- **tests:** 1980 → 2024 cases ([`test-cases.md`](test-cases.md)): the kept views under a ledger revision, the stepped Stats and CSV jobs, the login prune held through combat, the suggestion cache, the search box's clear mark and the export window on the library.
- **perf:** new. 38 frame-budget checks over the ledger window (first open, reopen, filters, search, sort, groups, fold, scroll), Insights (first, filter, the stepped Stats pass), Export and the session window; all within, each holding deterministic bytes, API, row, frame, query and step ceilings as well as ms. The closest to its budget is `bankingRepaint`, 18.9 of 32 ms, then `insightsStatsStepped`, 4.6 of 10 ms ([`perf.txt`](perf.txt)); headless ms understate the client's frame cost, so the ceilings are what these checks protect.
- **complexity:** max CCN 15 held (seven functions at 15, none over); averages unchanged.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

The ten rows and their dispositions are in [`RESULTS.md`](../RESULTS.md)'s watch list. In short:

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Browser.lua` | 1345 | Tracked as BL-24; past its 1300 re-check trigger, the mode-strip peel is due |
| 1000–1500 (on notice) | `tests/test_browser.lua`, `tests/test_profiles.lua` | 1211, 1098 | Fourth release run; fix or deviation ID owed since 2.1.0 |
| 1000–1500 (on notice) | `modules/Ledger.lua`, `modules/LedgerTable.lua`, `settings/Schema.lua`, `tests/test_ledger.lua`, `tests/test_panel_filters.lua`, `tests/test_schema.lua` | 1030–1187 | Third release run Accepted: peel or deviation ID now owed |
| 1000–1500 (on notice) | `tests/test_disabled.lua` | 1010 | Second release run, Accepted |

## Preview and simulation data

- **Answer:** Release anyway (Deferred)
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (the owner delegated the answer to the run lead)
- **Files reviewed:** test-mode data: `modules/LedgerTable_TestMode.lua`, `modules/SampleItems.lua`, `modules/SessionWindow.lua`; simulator: `core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimWorld.lua`; suites: `tests/sim_support.lua`, `tests/test_sample_characters.lua`, `tests/test_sessionwindow.lua`, `tests/test_sim_checkbox.lua`, `tests/test_sim_drivers.lua`, `tests/test_sim_e2e.lua`, `tests/test_sim_panel.lua`, `tests/test_sim_scenario.lua`, `tests/test_sim_seam.lua`, `tests/test_sim_session.lua`, `tests/test_sim_world.lua`, `tests/test_skin_picker_preview.lua`, `tests/test_testmode_client.lua`. Discovery also matched `tests/run.lua` and `tests/test_surface_parity.lua` (they name the Sim library, they hold no data) and dropped them.
- **Commits since the previous release touching them:** 2 (`c38b2bf`, timing lines; `6dd32ff`, window titles), against 19 that touched `core/`, `modules/` or `settings/`
- **Note:** The re-look of 2026-12-26 (`docs/test-sim/2026-12-26/`) found everything current but the export dialog's test/sim marker, which waits on the library (LibKa0s#171, an ExportWindow marker); the held large sample is deferred with it. The lead ruled the release goes ahead.

## Showcase

Showcase: captured at 9136e7d (2026-12-12), 30 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `modules/Browser.lua`: the BL-24 peel (the mode strips) is due, at 1345 LOC past its 1300 trigger.
2. The six files on their third release run Accepted and the two on their fourth: each owes a peel or a tracked deviation ID (anti-pattern #53). New here, no existing tracking.
3. LibKa0s#171: the export window's test/sim marker, then a BankLedger follow-up.
