# Analysis — 20261209-190111

- **Addon:** BankLedger 1.3.0
- **Verdict:** amber
- **Commit:** `52141a3` (feat/2026-12-09-addon-polish)
- **Previous run:** `20261104-042200` (`43d690d`, 161 commits behind this run's HEAD)

## Headline

Lint and tests pass on both client profiles: 0/0 over 138 files, and 1921 passed, 4 skipped, 0 failed of 1925 on Retail (1899 passed, 26 skipped, 0 failed of 1925 on WoW Forever). The verdict is **amber** for one reason: complexity did not pass. `lizard` is blind in one test file, and two functions, `Util.VisibilityAllows` (16) and `idChanged` (18), newly crossed CCN 15 since the previous run. This is not a release run. Both warned functions and the blind file block the next **tag** (zero functions above CCN 15, complexity at `pass`), so they need fixing before the next version bump.

## Suites

| Suite | Status | Result | Artifact | Moved since `20261104-042200` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 138 files | [`lint.txt`](lint.txt) | Files 121 → 138; still 0/0 |
| tests | pass | 1921 passed, 4 skipped, 0 failed, 1925 total (Retail). WoW Forever profile, unbundled: 1899 passed, 26 skipped, 0 failed, 1925 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | Total 1654 → 1925 (+271); skipped 1 → 4 |
| perf | skip | 0 scenarios. Ratified performance-§12 no-combat-path exemption | none (skipped) | Unchanged: the same permanent skip |
| complexity | fail (blind) | see below | [`complexity.txt`](complexity.txt) | pass → fail: 2 warnings, 1 blind file |

The WoW Forever figures come from `KA0S_KIT_CLIENT=forever lua tests/run.lua`, run (bounded) on the same commit straight after the bundle. That run writes no bundle (clients-§6), so this line is its only record. The 26 Forever skips are the Retail-only cases skipped on WoW Forever. The 4 Retail skips are named in [`tests.txt`](tests.txt) (lines 125, 1492, 1497, 1811): three Forever-only cases and one diagnostics opt-out case this addon does not take.

**Complexity is reported in full** (all values from [`manifest.json`](manifest.json) `suites.complexity`, footer in [`complexity.txt`](complexity.txt)):

| Metric | Value |
|---|---|
| Total NLOC | 35965 |
| Functions | 5688 |
| Avg NLOC / function | 6.2 |
| Avg CCN | 2.1 |
| Max CCN | 18 |
| Avg tokens / function | 51.8 |
| Warnings (CCN > 15) | 2 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 9 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 1 |
| Crashed files (lizard raised) | 0 |

**Complexity did not pass: `blindFiles` = 1.** `lizard` listed 33 of the 40 functions in `tests/test_confirm_combat.lua`, so 7 functions there went unmeasured and the figures above undercount by that much. The likely trigger is the function literals passed inside `for ... in ipairs(popups(function() ... end))` headers (`tests/test_confirm_combat.lua:215`, `:221`, `:225`, `:228`, `:229`, `:243`). The usual fix is to hoist each literal into a named local before the loop. This is a **regression** since the previous run, which was sighted (`blindFiles` 0). The file's last change is `3677701` (LG: refuse settings-page confirmations in combat).

**Two functions newly crossed CCN 15.** Both arrived on this branch after the previous run. Neither is tangled control flow:

- `Util.VisibilityAllows` (16, `core/Util.lua:335`) is a ladder of guards. It returns early on stand-down, `never` and `always`, reads its settings with `or` defaults, and has the combat-edge fallback BLS-2 added (`b2bcfcf`).
- `idChanged` (18, `modules/Ledger.lua:577`) is dense defaulting. It makes `(x or {})[id] or 0` reads over two loops and was added by BLS-1 (`33f19a9`).

Both are **regressions** against the previous run's max CCN 15. Neither gates this run or a commit. Both gate the tag.

**perf** is a standing skip, not a tooling gap. The addon holds the ratified performance-§12 no-combat-path exemption in `docs/ARCHITECTURE.md` → `## Documented deviations`, and the sweep behind it is in `docs/performance.md`. This run says nothing about runtime cost by design.

## What moved

- **lint:** still 0/0. Files in scope rose 121 → 138 (+17). `.luacheckrc` excludes the same five paths: `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/`.
- **tests:** 1654 → 1925 cases (+271). Passed 1653 → 1921. Skipped 1 → 4: the three new skips are WoW Forever-only cases for test mode and the SimWorld bank, skipped on the Retail profile. Failed is still 0. The WoW Forever profile is green with 0 failed.
- **perf:** unchanged permanent skip, same reason.
- **complexity:** NLOC 30413 → 35965 (+18%) and functions 4894 → 5688 (+16%). The **averages barely moved**: avg NLOC 6.1 → 6.2, avg CCN 2.0 → 2.1, avg tokens 50.4 → 51.8. The addon grew without getting much denser. Max CCN 15 → 18, warnings 0 → 2, blind files 0 → 1, crashed files still 0. The 1000–1500 band went from 7 → 9 files: `modules/Ledger.lua` (1179) and `tests/test_schema.lua` (1082) newly crossed. Over-cap files are still 0.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|
| `Util.VisibilityAllows` | 16 | `core/Util.lua` | **Newly crossed — Peel next.** Guarding: lift the `inCombat` resolution into a local helper. |
| `idChanged` | 18 | `modules/Ledger.lua` | **Newly crossed — Peel next.** Defaulting: a local `count(map, id)` reader for the `or {}`/`or 0` chains. |

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Browser.lua` | 1240 | Accepted — already tracked as `BL-24` (carried forward) |
| 1000–1500 (on notice) | `modules/Ledger.lua` | 1179 | **Newly crossed.** Accepted, first run in the band; peel seam is the snapshot diff helpers (`:577` on); re-check at 1300 |
| 1000–1500 (on notice) | `modules/LedgerTable.lua` | 1067 | Accepted (carried forward); peel seam is the row menu |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1115 | Accepted — data table (carried forward) |
| 1000–1500 (on notice) | `tests/test_browser.lua` | 1112 | Accepted — case count (carried forward); re-check at 1300 |
| 1000–1500 (on notice) | `tests/test_ledger.lua` | 1045 | Accepted — case count (carried forward) |
| 1000–1500 (on notice) | `tests/test_panel_filters.lua` | 1030 | Accepted — case count (carried forward) |
| 1000–1500 (on notice) | `tests/test_profiles.lua` | 1098 | Accepted (carried forward); re-check at 1200 or a v6 migration |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1082 | **Newly crossed.** Accepted, case count, first run in the band; re-check at 1300 |

The full disposition text is in [`../RESULTS.md`](../RESULTS.md). **Shelf life:** the release runs in this record are `20260910-234511` (1.1.0), `20260927-030326` (1.2.0) and `20261009-191733` (1.3.0). Reading each file's line count at the commit that recorded those bundles: `modules/Browser.lua` was in the band at all three, and it is tracked as `BL-24`. `modules/LedgerTable.lua` and `tests/test_ledger.lua` were in the band at 1.1.0 and 1.2.0 and out of it at 1.3.0. `tests/test_browser.lua` and `tests/test_profiles.lua` were in it at 1.3.0 only, and `settings/Schema.lua` and `tests/test_panel_filters.lua` at none. No untracked Accepted entry has reached three consecutive release runs.

## Actions

1. **`core/Util.lua` `Util.VisibilityAllows`:** lift the `inCombat` resolution into a local helper to take CCN 16 under 15. No owner in the addon's own tracking yet: new here (it arrived with BLS-2).
2. **`modules/Ledger.lua` `idChanged`:** factor the `(x or {})[id] or 0` reads into a local reader to take CCN 18 under 15. New here (it arrived with BLS-1).
3. **`tests/test_confirm_combat.lua`:** hoist the function literals out of the `for ... in ipairs(popups(function() ... end))` headers (`:215`–`:243`) into named locals so `lizard` sees all 40 functions. New here.

All three block the next tag through the release gate (`automated-tests-§3`). None blocks a commit.
