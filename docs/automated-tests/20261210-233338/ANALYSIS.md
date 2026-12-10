# Analysis — 20261210-233338

- **Addon:** BankLedger 1.3.0 (release run for **2.0.0**; `manifest.json` `release: "2.0.0"`)
- **Verdict:** green
- **Commit:** `dd2858e` (feat/2026-12-10-release-2.0.0)
- **Previous run:** `20261209-220553` (`f01b5dc`, 11 commits behind this run's HEAD)

## Headline

This is the release run for 2.0.0, and the release gate passes on all six conditions: lint 0/0 over 138 files, tests 1922 passed, 4 skipped, 0 failed of 1926 on Retail (1900 passed, 26 skipped, 0 failed of 1926 on WoW Forever), complexity `pass` with 0 functions above CCN 15, `blindFiles` 0 and `crashedFiles` 0. Perf is skipped: the addon ships no `tests/perf.lua` and holds the ratified performance-§12 no-combat-path exemption, which the release gate's narrow exception covers, and the 2.0.0 row of the README's `## Version History` says so. Nothing moved since the previous run beyond one NLOC; there is nothing to act on before the tag.

## Suites

| Suite | Status | Result | Artifact | Moved since `20261209-220553` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 138 files | [`lint.txt`](lint.txt) | Unchanged: 138 files, 0/0 |
| tests | pass | 1922 passed, 4 skipped, 0 failed, 1926 total (Retail). WoW Forever profile, unbundled: 1900 passed, 26 skipped, 0 failed, 1926 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | Unchanged: 1926 total, 4 skipped |
| perf | skip | 0 scenarios. No `tests/perf.lua`; ratified performance-§12 no-combat-path exemption | none (skipped) | Unchanged: the same permanent skip |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC 35986 → 35987; everything else unchanged |

The WoW Forever figures come from `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`, run on the same commit straight after the bundle. That run writes no bundle (clients-§6), so this line is its only record. The 26 Forever skips are the Retail-only cases. The 4 Retail skips are named in [`tests.txt`](tests.txt) (lines 125, 1493, 1498, 1812): three WoW Forever-only cases and one diagnostics opt-out case this addon does not take.

**Complexity is reported in full** (all values from [`manifest.json`](manifest.json) `suites.complexity`, footer in [`complexity.txt`](complexity.txt)):

| Metric | Value |
|---|---|
| Total NLOC | 35987 |
| Functions | 5700 |
| Avg NLOC / function | 6.2 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 51.7 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 9 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**perf** is a standing skip, not a tooling gap. The addon ships no `tests/perf.lua` and holds the ratified performance-§12 no-combat-path exemption in `docs/ARCHITECTURE.md` → `## Documented deviations`; the sweep behind it is `docs/performance.md`. The run says nothing about runtime cost by design. The release gate's narrow exception covers this skip, and the one-sentence note automated-tests-§3 requires is the last line of the 2.0.0 row in the README's `## Version History`.

## What moved

- **lint:** still 0/0 over 138 files. `.luacheckrc` excludes the same five paths: `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/`.
- **tests:** 1926 cases on both runs; passed 1922, skipped 4, failed 0 on Retail, and 1900 / 26 / 0 on WoW Forever, all unchanged. The eleven commits since the previous run are the LibKa0s v1.130.1 and v1.131.0 re-vendors, the README title pass (CRT-05/06), the Interface 120107 bump and owner smoke records; none added or removed a case.
- **perf:** unchanged permanent skip, same reason.
- **complexity:** NLOC 35986 → 35987 (+1); functions 5700, avg NLOC 6.2, avg CCN 2.1, max CCN 15, avg tokens 51.7, warnings 0, blind files 0, crashed files 0, all unchanged. The 1000–1500 band holds the same 9 files at the same sizes; over-cap files are still 0.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. A release run that passed the gate has no warned function by construction.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Browser.lua` | 1240 | Already tracked as `BL-24` |
| 1000–1500 (on notice) | `modules/Ledger.lua` | 1187 | Accepted, first release run in the band |
| 1000–1500 (on notice) | `modules/LedgerTable.lua` | 1067 | Accepted, first release run back in the band |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1115 | Accepted, first release run in the band |
| 1000–1500 (on notice) | `tests/test_browser.lua` | 1112 | Accepted, second consecutive release run |
| 1000–1500 (on notice) | `tests/test_ledger.lua` | 1045 | Accepted, first release run back in the band |
| 1000–1500 (on notice) | `tests/test_panel_filters.lua` | 1030 | Accepted, first release run in the band |
| 1000–1500 (on notice) | `tests/test_profiles.lua` | 1098 | Accepted, second consecutive release run |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1082 | Accepted, first release run in the band |

The full disposition text is in [`../RESULTS.md`](../RESULTS.md). Nothing newly crossed since the previous run. **Shelf life:** the release runs are `20260910-234511` (1.1.0), `20260927-030326` (1.2.0), `20261009-191733` (1.3.0) and this one (2.0.0). Reading each file's line count at the release tags: `modules/Browser.lua` was in the band at all four and is tracked as `BL-24`. `tests/test_browser.lua` (1103) and `tests/test_profiles.lua` (1010) were in it at 1.3.0 and are again here, so both reach three consecutive release runs at the next release if they stay. `modules/LedgerTable.lua` and `tests/test_ledger.lua` were in at 1.1.0, out at 1.2.0 and 1.3.0, and are back. The other four were under 1000 at 1.3.0. No untracked Accepted entry has reached three consecutive release runs.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (owner answer given in conversation)
- **Files reviewed:** test-mode data: `modules/LedgerTable_TestMode.lua`, `modules/SampleItems.lua`, `modules/SessionWindow.lua`; simulator: `core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimWorld.lua`; suites: `tests/run.lua`, `tests/sim_support.lua`, `tests/test_sample_characters.lua`, `tests/test_sim_checkbox.lua`, `tests/test_sim_drivers.lua`, `tests/test_sim_e2e.lua`, `tests/test_sim_panel.lua`, `tests/test_sim_scenario.lua`, `tests/test_sim_seam.lua`, `tests/test_sim_session.lua`, `tests/test_sim_world.lua`, `tests/test_skin_picker_preview.lua`, `tests/test_surface_parity.lua`, `tests/test_testmode_client.lua`
- **Commits since the previous release touching them:** 86 (since `1.3.0-release`; 130 commits touched `core/`, `modules/` or `settings/` in the same span)
- **Note:** refreshed by the 2026-12-09 test-sim pass, `docs/test-sim/2026-12-09/` (all approved rows done, matrix gaps 9 → 0 on both clients). Its fix commits: `43c5c78` TS-4 (smoke rows and docs read what the code draws), `a34b4a0` TS-3 (the step panel is pinned for the whole session), `5b236fa` TS-2 (the simulator's instance and group waiver, later retired as a deviation by `4fc3a92` when preview-mode took the waiver), `c412fb8` TS-1, TS-6, TS-10 (real per-client items, two gold rows near the cap, every class), `c8bbb04` TS-5 (the session preview wears the amber test strip) and `1e7c71c` TS-7 (the session preview overflows the default height). TS-8 and TS-9 stay deferred and TS-12 stays K-only, for the reasons in that bundle's `04_PLAN.md`.

## Actions

1. `tests/test_browser.lua` and `tests/test_profiles.lua`: peel on the named seams, or record a tracked id, before the next release run, or they carry Accepted across three consecutive release runs (anti-pattern #53). New here; no tracking id yet.
