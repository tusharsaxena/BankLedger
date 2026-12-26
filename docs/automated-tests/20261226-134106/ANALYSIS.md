# Analysis — 20261226-134106

- **Addon:** BankLedger 2.1.1 → 2.2.0 (release run, `--release 2.2.0`)
- **Verdict:** green
- **Commit:** c121bff (master)
- **Previous run:** 20261226-115422 (the 2.1.1 release run, earlier the same day)

## Headline

This is the 2.2.0 release run. The owner ruled on 2026-12-26 that every addon ships as 2.2.0, a minor
increase, so the tree released as 2.1.1 this morning is re-versioned to 2.2.0. The only commit since
the 2.1.1 run's 157caf0 is the bump itself (89677ba) and the pre-release record (c121bff), none of
which touch code. All four suites pass on a clean tree under the Retail profile, no function is above
CCN 15, and there are no blind or crashed files ([`manifest.json`](manifest.json)), so all six
release-gate conditions hold. The headless suite also passes under the Forever profile: 1998 passed,
26 skipped, 0 failed, 2024 total (console of `KA0S_KIT_CLIENT=forever lua tests/run.lua`, which writes
no bundle). Every figure matches the 2.1.1 run. The band findings carry across unchanged: five files on
their third release run Accepted and two on their fourth, each owed a peel or a tracked deviation ID.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-115422 |
|---|---|---|---|---|
| lint | pass (gates the run and the commit) | 0 warnings / 0 errors in 143 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass (gates the run and the commit) | 2020 passed, 4 skipped, 0 failed, 2024 total (Retail). Forever: 1998 passed, 26 skipped, 0 failed, 2024 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged at 2024 cases |
| perf | pass (recorded; gates the tag, not the commit) | 0 scenarios, budgets 38/38 | [`perf.txt`](perf.txt) | unchanged; every deterministic ceiling identical, ms within host noise |
| complexity | pass (recorded; gates the tag, not the commit) | see below | [`complexity.txt`](complexity.txt) | unchanged: NLOC 38815, functions 6194 |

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

Every suite is a clean pass. The perf suite runs no timed scenario table; it is budget checks only
(performance-§13), so the `scenarios` figure is 0 by design.

## What moved

- **lint:** nothing; 0/0 over the same 143 files.
- **tests:** nothing; the same 2024 cases ([`test-cases.md`](test-cases.md)).
- **perf:** nothing structural. All 38 frame-budget checks within, every bytes, API, row, frame and
  query figure identical to the 2.1.1 run. The closest to its budget is still `bankingRepaint`, 20.0 of
  32 ms (18.9 at 2.1.1), then `insightsStatsStepped`, 4.3 of 10 ms (4.6); headless ms vary with the
  host, so read them as unchanged.
- **complexity:** nothing; max CCN 15 held, averages unchanged.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

The ten rows and their dispositions are in [`RESULTS.md`](../RESULTS.md)'s watch list, each carried
from 2.1.1 with a 2.2.0 note. No LOC moved. In short:

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Browser.lua` | 1345 | Tracked as BL-24; past its 1300 re-check trigger, the mode-strip peel is due |
| 1000–1500 (on notice) | `tests/test_browser.lua`, `tests/test_profiles.lua` | 1211, 1098 | Fourth release run (2.2.0 re-versions 2.1.1's tree); fix or deviation ID owed since 2.1.0 |
| 1000–1500 (on notice) | `modules/Ledger.lua`, `modules/LedgerTable.lua`, `settings/Schema.lua`, `tests/test_ledger.lua`, `tests/test_panel_filters.lua`, `tests/test_schema.lua` | 1030–1187 | Third release run Accepted: peel or deviation ID owed |
| 1000–1500 (on notice) | `tests/test_disabled.lua` | 1010 | Second release run, Accepted |

## Preview and simulation data

- **Answer:** Release anyway (Deferred), carried from the 2.1.1 release run
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` for 2.1.1 (the owner delegated the answer to
  the run lead); this 2.2.0 run re-versions the same tree, so the answer stands
- **Files reviewed:** test-mode data: `modules/LedgerTable_TestMode.lua`, `modules/SampleItems.lua`, `modules/SessionWindow.lua`; simulator: `core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimWorld.lua`; suites: `tests/sim_support.lua`, `tests/test_sample_characters.lua`, `tests/test_sessionwindow.lua`, `tests/test_sim_checkbox.lua`, `tests/test_sim_drivers.lua`, `tests/test_sim_e2e.lua`, `tests/test_sim_panel.lua`, `tests/test_sim_scenario.lua`, `tests/test_sim_seam.lua`, `tests/test_sim_session.lua`, `tests/test_sim_world.lua`, `tests/test_skin_picker_preview.lua`, `tests/test_testmode_client.lua`.
- **Commits since the 2.1.1 release run touching them:** 0
- **Note:** The re-look of 2026-12-26 (`docs/test-sim/2026-12-26/`) found everything current but the
  export dialog's test/sim marker, which waits on the library (LibKa0s#171, an ExportWindow marker);
  the held large sample is deferred with it. The lead ruled the release goes ahead.

## Showcase

Showcase: captured at 9136e7d (2026-12-12), 30 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `modules/Browser.lua`: the BL-24 peel (the mode strips) is due, at 1345 LOC past its 1300 trigger.
   Carried from 2.1.1.
2. The six files on their third release run Accepted and the two on their fourth: each owes a peel or a
   tracked deviation ID (anti-pattern #53). Carried from 2.1.1, no existing tracking.
3. LibKa0s#171: the export window's test/sim marker, then a BankLedger follow-up. Carried from 2.1.1.
