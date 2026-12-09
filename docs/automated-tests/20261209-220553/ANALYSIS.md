# Analysis — 20261209-220553

- **Addon:** BankLedger 1.3.0
- **Verdict:** green
- **Commit:** `f01b5dc` (feat/2026-12-09-addon-polish)
- **Previous run:** `20261209-190111` (`52141a3`, 2 commits behind this run's HEAD)

## Headline

All four suites are where the release gate needs them: lint 0/0 over 138 files, tests 1922 passed, 4 skipped, 0 failed of 1926 on Retail (1900 passed, 26 skipped, 0 failed of 1926 on WoW Forever), complexity `pass` with 0 functions above CCN 15 and 0 blind files, and perf skipped under the ratified performance-§12 exemption, which is the one sanctioned perf skip at the release gate (automated-tests-§3, *The release gate*). The three blockers the previous run named are cleared by `f01b5dc`. This run is labelled `release-gate` and is **not** a `--release` record: it stamps no version, because no version bump is part of this change.

## Suites

| Suite | Status | Result | Artifact | Moved since `20261209-190111` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 138 files | [`lint.txt`](lint.txt) | Unchanged: 138 files, 0/0 |
| tests | pass | 1922 passed, 4 skipped, 0 failed, 1926 total (Retail). WoW Forever profile, unbundled: 1900 passed, 26 skipped, 0 failed, 1926 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | Total 1925 → 1926 (+1); skipped 4 → 4 |
| perf | skip | 0 scenarios. Ratified performance-§12 no-combat-path exemption | none (skipped) | Unchanged: the same permanent skip |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | fail → pass: warnings 2 → 0, blind files 1 → 0 |

The WoW Forever figures come from `KA0S_KIT_CLIENT=forever tests/_kit/run-automated-tests.sh --suite tests --no-bundle`, run (bounded) on the same commit straight after the bundle. That run writes no bundle (clients-§6), so this line is its only record. The 26 Forever skips are the Retail-only cases skipped on WoW Forever. The 4 Retail skips are named in [`tests.txt`](tests.txt) (lines 125, 1493, 1498, 1812): three Forever-only cases and one diagnostics opt-out case this addon does not take.

**Complexity is reported in full** (all values from [`manifest.json`](manifest.json) `suites.complexity`, footer in [`complexity.txt`](complexity.txt)):

| Metric | Value |
|---|---|
| Total NLOC | 35986 |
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

**Complexity is sighted again.** `tests/test_confirm_combat.lua`, blind at the previous run (33 of 40 functions listed), is fully listed: the function literals that sat inside `for ... in ipairs(popups(function() ... end))` headers are now arguments to a local `collect(into, fn)`, so the `for` headers carry no literal. The file's function count is now 41 (the helper is one more).

**The two warned functions are under 15.** `Util.VisibilityAllows` (`core/Util.lua`) went 16 → 11: the `inCombat` resolution moved into a local `resolveCombat` helper (CCN 5). `idChanged` (`modules/Ledger.lua`) went 18 → 8: the `(x or {})[id] or 0` defaulting moved into local `countIn` and `storeMap` readers. Neither change alters an answer. `Util.VisibilityAllows` was already pinned by `tests/test_util.lua`'s four-mode and edge-state cases; `idChanged` had no direct case, so a characterization case for `Ledger.HeldBaseline` (store-only, absent-store and absent-versus-zero paths) was added in `tests/test_ledger_settling.lua` and run green against the old code before the refactor. That case is the +1 in the test count.

**perf** is a standing skip, not a tooling gap. The addon holds the ratified performance-§12 no-combat-path exemption in `docs/ARCHITECTURE.md` → `## Documented deviations`, and the sweep behind it is in `docs/performance.md`. This run says nothing about runtime cost by design. At a release, the notes must name that exemption (automated-tests-§3, *The release gate*).

## What moved

- **lint:** still 0/0 over 138 files. `.luacheckrc` excludes the same five paths: `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/`.
- **tests:** 1925 → 1926 cases (+1, the `Ledger.HeldBaseline` characterization case). Passed 1921 → 1922, skipped 4 → 4, failed still 0. The WoW Forever profile moved 1899 → 1900 passed, 26 skipped, 0 failed.
- **perf:** unchanged permanent skip, same reason.
- **complexity:** NLOC 35965 → 35986 (+21) and functions 5688 → 5700 (+12): four new helpers (`resolveCombat`, `countIn`, `storeMap`, `collect`), the new test case's function, and the seven functions in `tests/test_confirm_combat.lua` that lizard now lists (33 → 41 rows in [`complexity.txt`](complexity.txt), the helper included). Avg NLOC 6.2 → 6.2, avg CCN 2.1 → 2.1, avg tokens 51.8 → 51.7. Max CCN 18 → 15, warnings 2 → 0, blind files 1 → 0, crashed files still 0. The 1000–1500 band holds the same 9 files; `modules/Ledger.lua` moved 1179 → 1187. Over-cap files are still 0.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Browser.lua` | 1240 | Accepted — already tracked as `BL-24` (carried forward) |
| 1000–1500 (on notice) | `modules/Ledger.lua` | 1187 | Accepted, second run in the band; +8 is the `idChanged` readers; peel seam is the snapshot diff helpers (`:577` on); re-check at 1300 |
| 1000–1500 (on notice) | `modules/LedgerTable.lua` | 1067 | Accepted (carried forward); peel seam is the row menu |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1115 | Accepted — data table (carried forward) |
| 1000–1500 (on notice) | `tests/test_browser.lua` | 1112 | Accepted — case count (carried forward); re-check at 1300 |
| 1000–1500 (on notice) | `tests/test_ledger.lua` | 1045 | Accepted — case count (carried forward) |
| 1000–1500 (on notice) | `tests/test_panel_filters.lua` | 1030 | Accepted — case count (carried forward) |
| 1000–1500 (on notice) | `tests/test_profiles.lua` | 1098 | Accepted (carried forward); re-check at 1200 or a v6 migration |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1082 | Accepted, case count, second run in the band; re-check at 1300 |

The full disposition text is in [`../RESULTS.md`](../RESULTS.md). **Shelf life:** no release run has been recorded since the previous run's reading (`20260910-234511` 1.1.0, `20260927-030326` 1.2.0, `20261009-191733` 1.3.0), so no Accepted entry gained a release run here, and none untracked has reached three consecutive release runs.

## Actions

None for the release gate: lint, tests and complexity pass, perf is the sanctioned performance-§12 skip, and `suites.complexity.warnings` is 0. The tag itself still needs a `--release X.Y.Z` run from `/dev-copilot:bump-version`, with this file's `## Preview and simulation data` section, when the owner bumps the version.
