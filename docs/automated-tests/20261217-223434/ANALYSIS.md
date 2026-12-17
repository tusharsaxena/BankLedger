# Analysis — 20261217-223434

- **Addon:** BankLedger 2.0.0 (release run for **2.1.0**; `manifest.json` `release: "2.1.0"`)
- **Verdict:** green
- **Commit:** `50510e3` (feat/2026-12-17-release-2.1.0)
- **Previous run:** `20261210-233338` (`dd2858e`, the 2.0.0 release run, 60 commits behind this run's HEAD)

## Headline

This is the release run for 2.1.0, and the release gate passes on all six conditions: lint 0/0 over 141 files, tests 1976 passed, 4 skipped, 0 failed of 1980 on Retail (1954 passed, 26 skipped, 0 failed of 1980 on WoW Forever), complexity `pass` with 0 functions above CCN 15, `blindFiles` 0 and `crashedFiles` 0. Perf is skipped: the addon ships no `tests/perf.lua` and holds the ratified performance-§12 no-combat-path exemption, which the release gate's narrow exception covers, and the 2.1.0 row of the README's `## Version History` says so. The addon grew with the window fold, the window fade and the locked grip (54 more cases, 1263 more NLOC, averages flat); one test file newly crossed into the 1000–1500 band, and two test files now carry Accepted across three consecutive release runs (see Actions).

This is the second gate run of 2026-12-17. The first, on the commit before `50510e3`, was refused: 2 functions over CCN 15 (`NS.MakeResizable` CCN 17, `core/CoreSetup.lua:149`; `B.PinTop` CCN 16, `modules/Browser_Chrome.lua:271`) and 1 blind file (`tests/test_fade.lua`). Its record is in Ka0sAddonsCommonTasks `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/BankLedger/`. `50510e3` REL-FIX (split CCN>15 functions and sight test_fade.lua for the 2.1.0 gate) cleared it, with no behaviour change.

## Suites

| Suite | Status | Result | Artifact | Moved since `20261210-233338` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 141 files | [`lint.txt`](lint.txt) | 138 → 141 files, still 0/0 |
| tests | pass | 1976 passed, 4 skipped, 0 failed, 1980 total (Retail). WoW Forever profile, unbundled: 1954 passed, 26 skipped, 0 failed, 1980 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 1926 → 1980 total; skips unchanged at 4 |
| perf | skip | 0 scenarios. No `tests/perf.lua`; ratified performance-§12 no-combat-path exemption | none (skipped) | Unchanged: the same permanent skip |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC 35987 → 37250, functions 5700 → 5888, averages flat |

The WoW Forever figures come from `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`, run on the same commit. That run writes no bundle (clients-§6), so this line is its only record. The 26 Forever skips are the Retail-only cases. The 4 Retail skips are named in [`tests.txt`](tests.txt) (lines 125, 1495, 1500, 1864): three WoW Forever-only cases and one diagnostics opt-out case this addon does not take.

**Complexity is reported in full** (all values from [`manifest.json`](manifest.json) `suites.complexity`, footer in [`complexity.txt`](complexity.txt)):

| Metric | Value |
|---|---|
| Total NLOC | 37250 |
| Functions | 5888 |
| Avg NLOC / function | 6.2 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 52.0 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 10 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**perf** is a standing skip, not a tooling gap. The addon ships no `tests/perf.lua` and holds the ratified performance-§12 no-combat-path exemption in `docs/ARCHITECTURE.md` → `## Documented deviations`; the sweep behind it is `docs/performance.md`. The run says nothing about runtime cost by design. The release gate's narrow exception covers this skip, and the one-sentence note automated-tests-§3 requires is the last line of the 2.1.0 row in the README's `## Version History`.

## What moved

- **lint:** still 0/0, over 141 files (138 before): `tests/test_minimize.lua`, `tests/test_fade.lua` and `tests/test_grip_lock.lua` are new. `.luacheckrc` excludes the same five paths: `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/`.
- **tests:** 1926 → 1980 cases (+54) on both profiles; Retail 1976 passed, 4 skipped, 0 failed; WoW Forever 1954 / 26 / 0. The new cases pin the window fold (MIN-BL, BL-M6REV, TS-1 to TS-7), the window fade (FF-2, TS2-1), the folded mode word (FF-3, R8-BL1), the locked grip (R8B-GRIP) and the sample "you" (RV-BL).
- **perf:** unchanged permanent skip, same reason.
- **complexity:** NLOC 35987 → 37250 (+1263), functions 5700 → 5888 (+188), avg tokens 51.7 → 52.0; avg NLOC 6.2, avg CCN 2.1 and max CCN 15 unchanged; warnings 0, blind files 0, crashed files 0. The growth is size, not density. The 1000–1500 band went from 9 files to 10: `tests/test_disabled.lua` (981 → 1010) newly crossed; `modules/Browser.lua` (1240 → 1292), `settings/Schema.lua` (1115 → 1146) and `tests/test_schema.lua` (1082 → 1089) grew inside the band. Over-cap files are still 0.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. A release run that passed the gate has no warned function by construction.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Browser.lua` | 1292 | Already tracked as `BL-24`; 8 lines under its 1300 re-check trigger |
| 1000–1500 (on notice) | `modules/Ledger.lua` | 1187 | Accepted, second consecutive release run |
| 1000–1500 (on notice) | `modules/LedgerTable.lua` | 1067 | Accepted, second consecutive release run |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1146 | Accepted, second consecutive release run |
| 1000–1500 (on notice) | `tests/test_browser.lua` | 1112 | **Accepted ×3**: owed a fix or a tracked deviation ID (anti-pattern #53) |
| 1000–1500 (on notice) | `tests/test_disabled.lua` | 1010 | **Newly crossed**; Accepted, first release run in the band |
| 1000–1500 (on notice) | `tests/test_ledger.lua` | 1045 | Accepted, second consecutive release run |
| 1000–1500 (on notice) | `tests/test_panel_filters.lua` | 1030 | Accepted, second consecutive release run |
| 1000–1500 (on notice) | `tests/test_profiles.lua` | 1098 | **Accepted ×3**: owed a fix or a tracked deviation ID (anti-pattern #53) |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1089 | Accepted, second consecutive release run |

The full disposition text is in [`../RESULTS.md`](../RESULTS.md). **Shelf life:** the release runs are `20260910-234511` (1.1.0), `20260927-030326` (1.2.0), `20261009-191733` (1.3.0), `20261210-233338` (2.0.0) and this one (2.1.0). Reading each file's line count at the release tags: `modules/Browser.lua` was in the band at all five and is tracked as `BL-24`. `tests/test_browser.lua` (1103, 1112, 1112) and `tests/test_profiles.lua` (1010, 1098, 1098) have now been in the band at three consecutive release runs, 1.3.0, 2.0.0 and 2.1.0, with no tracking id: both are owed a peel or a deviation ID. `modules/Ledger.lua`, `modules/LedgerTable.lua`, `settings/Schema.lua`, `tests/test_ledger.lua`, `tests/test_panel_filters.lua` and `tests/test_schema.lua` are at their second consecutive release run. `tests/test_disabled.lua` crossed this cycle, pushed over by JOBS-1's launcher fakes.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all 21 addons)
- **Files reviewed:** test-mode data: `modules/LedgerTable_TestMode.lua`, `modules/SampleItems.lua`, `modules/SessionWindow.lua`; simulator: `core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimWorld.lua`; suites: `tests/run.lua`, `tests/sim_support.lua`, `tests/test_sample_characters.lua`, `tests/test_sim_checkbox.lua`, `tests/test_sim_drivers.lua`, `tests/test_sim_e2e.lua`, `tests/test_sim_panel.lua`, `tests/test_sim_scenario.lua`, `tests/test_sim_seam.lua`, `tests/test_sim_session.lua`, `tests/test_sim_world.lua`, `tests/test_skin_picker_preview.lua`, `tests/test_surface_parity.lua`, `tests/test_testmode_client.lua`. `tests/run.lua`, `tests/test_sample_characters.lua` and `tests/test_surface_parity.lua` are carried from the 2.0.0 record; the heuristic's match on `media/screenshots/showcase/social-preview.png` is an image, not data, and was dropped.
- **Commits since `2.0.0-release` touching them:** 8 (non-merge; 9 non-merge commits touched `core/`, `modules/` or `settings/` in the same span)
- **Note:** refreshed by the 2026-12-16 pre-release test/sim pass, `docs/test-sim/2026-12-16/`, merged 2026-12-17. Its commits: `6e59683` TS2-0 (test/sim re-look before the release), `aa51f74` TS2-1 (pin test mode, the skin preview and a simulation through the window fader), `a938ab5` TS2-2 (smoke rows LEDG-82 and SIM-20 for a fade a mode starts) and `31cbd1a` TS2-3 (doc lines for the mode routes through the fader, test inventory regenerated). Before it, the 2026-12-14 pass (`docs/test-sim/2026-12-14/`, TS-0 to TS-8) ran every mode through the new fold.

## Showcase

Showcase: captured at 9136e7d (2026-12-12), 10 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `tests/test_browser.lua` and `tests/test_profiles.lua`: Accepted across three consecutive release runs (1.3.0, 2.0.0, 2.1.0). Peel on the named seams (`tests/test_profiles.lua`'s migration steps into `tests/test_profiles_migrations.lua`; `tests/test_browser.lua`'s mode-strip or search-box block) or record a tracked deviation ID (anti-pattern #53). New here; no tracking id yet.
2. `modules/Browser.lua` (1292) is 8 lines under `BL-24`'s 1300 re-check trigger. Peel the mode strips before the next feature lands in it.
