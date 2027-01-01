# Analysis — 20270101-031041

- **Addon:** BankLedger 2.2.0 → 2.3.0 (release run, `--release 2.3.0`)
- **Verdict:** green
- **Commit:** e3a0969 (feat/2026-12-30-pre-release)
- **Previous run:** 20261226-134106 (the 2.2.0 release run)

## Headline

The release gate for 2.3.0 passes. All four suites pass on a clean tree, no function is above CCN 15, and
there are no blind or crashed files ([`manifest.json`](manifest.json)). The headless suite also passes under
the WoW Forever profile. Since 2.2.0 the suite gained 67 cases and Insights gained a heatmap, which raised
its frame and byte figures inside re-measured ceilings. Nothing here needs work before the release.

## Release gate

| Gate | Result | Figure |
|---|---|---|
| Lint | PASS | 0 warnings, 0 errors in 147 files |
| Tests | PASS | 2087 passed, 0 failed, 4 skipped, 2091 total (Retail) |
| Perf | PASS | budgets 38/38 |
| Complexity | PASS | suite status `pass` |
| CCN | PASS | 0 functions above 15, max 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |
| Forever tests | PASS | 2065 passed, 0 failed, 26 skipped, 2091 total |

The Forever row is the console of `KA0S_KIT_CLIENT=forever lua tests/run.lua`, run on the same commit straight
after this bundle. That run writes no bundle.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-134106 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 147 files | [`lint.txt`](lint.txt) | 4 more files, still clean |
| tests | pass | 2087 passed, 4 skipped, 0 failed, 2091 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 67 more cases; skips unchanged at 4 |
| perf | pass | 0 scenarios, budgets 38/38 | [`perf.txt`](perf.txt) | still 38/38; Insights figures up |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | larger, no denser |

| Metric | Value |
|---|---|
| Total NLOC | 40382 |
| Functions | 6451 |
| Avg NLOC / function | 6.2 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 51.4 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 9 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass. The four skipped cases did not run under this profile
([`tests.txt`](tests.txt)). Three are WoW Forever cases, which the Forever pass is there to run. The fourth is
the diagnostics opt-out contract, which does not apply because this addon keeps the default.

Perf prints budget checks and no scenario table, so `scenarios` reads 0. Its milliseconds come from headless
mocks, which understate what a frame costs in the client. What the checks hold firmly are the counts: bytes,
API calls, rows, frames, widgets, queries and report lines.

## What moved

- **lint:** 143 files to 147, still 0/0.
- **tests:** 2024 cases to 2091 ([`test-cases.md`](test-cases.md)). Two suites are new. `test_table_settings`
  (17 cases) covers row height and the date and time formats. `test_profiles_migrations` (24) came out of
  `test_profiles`, which went from 50 to 31. The largest gains elsewhere are `test_debug_coverage` (18 to 29),
  `test_export` (55 to 64) and `test_insights` (79 to 86).
- **perf:** 38 of 38 within budget, as before ([`perf.txt`](perf.txt)).
  - The heatmap *When The Bank Is Used* (`3ee9fe0`) accounts for the large moves. The first Insights landing
    makes 548 frames, up from 358, and 6,500,903 bytes, up from 4,915,220. A filter change on Insights
    allocates 1,446,939 bytes, up from 1,134,239.
  - Some ceilings were raised since 2.2.0, each with its reason beside it in `tests/perf.lua`: the Insights
    checks (`3ee9fe0`), `exportClick` (`43de216`), `exportFirstOpen` and `reportPanel` (`4ca7550`), and the
    line count of `reportDiagnostics` (`7a20c6d`). No time budget changed.
  - `ledgerFirstOpen` makes 81 frames, down from 83.
  - Every time is lower than at 2.2.0. The host's load differs between runs, so that is not read as a speed-up.
    The closest to its budget is `insightsStatsStepped`, 3.467 of 10 ms, then `bankingRepaint`, 10.323 of 32 ms.
- **complexity:** NLOC 38815 to 40382 and functions 6194 to 6451. The averages held at 6.2 NLOC and 2.1 CCN per
  function, so the addon grew without getting denser. Max CCN is still 15.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

Nine files, down from ten: `tests/test_profiles.lua` left the band when its migration cases moved out. No file
newly crossed. The full dispositions are in [`RESULTS.md`](../RESULTS.md).

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Browser.lua` | 1212 | Tracked as `BL-24`; peeled from 1345 under `BL-62`; trigger 1300 |
| 1000–1500 (on notice) | `modules/Ledger.lua` | 1217 (was 1187) | Tracked as `BL-62`; trigger 1300 |
| 1000–1500 (on notice) | `modules/LedgerTable.lua` | 1168 (was 1162) | Tracked as `BL-62`; trigger 1300 |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1209 (was 1146) | Tracked as `BL-62`; trigger 1300 |
| 1000–1500 (on notice) | `tests/test_browser.lua` | 1211 | Tracked as `BL-62`; trigger 1300 |
| 1000–1500 (on notice) | `tests/test_disabled.lua` | 1010 | Tracked as `BL-62`; trigger 1200 |
| 1000–1500 (on notice) | `tests/test_ledger.lua` | 1045 | Tracked as `BL-62`; trigger 1200 |
| 1000–1500 (on notice) | `tests/test_panel_filters.lua` | 1062 (was 1030) | Tracked as `BL-62`; trigger 1200 |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1116 (was 1089) | Tracked as `BL-62`; trigger 1300 |

No trigger has fired. Every row names a tracked id, so the 2.2.0 run's action on files accepted for three
releases in a row is closed.

## Preview and simulation data

- **Answer:** Deferred
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The bundle is `docs/test-sim/2026-12-31-3/`, made for
  this release on 2026-12-31.
- **Files reviewed:** test-mode and preview data: `modules/LedgerTable_TestMode.lua`, `modules/SampleItems.lua`,
  `modules/SessionWindow.lua`; simulator: `core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimDrivers.lua`,
  `modules/SimScenario.lua`, `modules/SimWorld.lua`; suites: `tests/sim_support.lua`, the eight `tests/test_sim_*.lua`,
  `tests/test_testmode_client.lua`, `tests/test_ledgertable.lua`, `tests/test_sample_characters.lua`,
  `tests/test_sessionwindow.lua`, `tests/test_skin_picker_preview.lua`, `tests/test_table_settings.lua`,
  `tests/test_export.lua`, `tests/test_insights.lua`.
- **Commits since `2.2.0-release` touching them:** 12, of which 5 touch the addon files and the rest only the suites.
- **Note:** The newest look found nothing to fix, and no P1 is open. The answer is Deferred because one P2 stays
  for later by the owner's `leave` of 2026-12-31: `SIM:2026-12-09:TS-8`, keyring and socketed-bag steps on WoW
  Forever. The real keyring move is recorded, and FOREVER-6 passed in game. Two P3 rows are left the same way:
  `SIM:2026-12-26:TS-3` (a held large sample) and `SIM:2026-12-09:TS-9` (store-to-store and second-character
  steps). Earlier looks for this release did change data: `7b5ac7c` fixed the sample's hours of day, and `43de216`
  closed the P1 on the unmarked export windows.

## Actions

None.
