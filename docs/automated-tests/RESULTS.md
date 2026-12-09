# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20261209-190111`](20261209-190111/) | `52141a3` | clean | 1.3.0 | 0/0 | 138 | 1921/4/1925 | skip | 35965 | 5688 | 6.2 | 2.1 | 18 | 2 | **amber** |
| [`20261104-042200`](20261104-042200/) | `43d690d` | clean | 1.3.0 | 0/0 | 121 | 1653/1/1654 | skip | 30413 | 4894 | 6.1 | 2.0 | 15 | 0 | **green** |
| [`20261102-004240`](20261102-004240/) | `65cd70a` | clean | 1.3.0 | 0/0 | 118 | 1630/1/1631 | skip | 29880 | 4793 | 6.2 | 2.0 | 15 | 0 | **green** |
| [`20261101-202157`](20261101-202157/) | `5895958` | clean | 1.3.0 | 0/0 | 118 | 1629/1/1630 | skip | 29858 | 4789 | 6.2 | 2.0 | 15 | 0 | **green** |
| [`20261101-143115`](20261101-143115/) | `71d50d9` | clean | 1.3.0 | 0/0 | 118 | 1543/1/1544 | skip | 29675 | 4721 | 6.2 | 2.1 | 15 | 0 | **green** |
| [`20261101-025240`](20261101-025240/) | `cc21f2a` | clean | 1.3.0 | 0/0 | 117 | 1534/1/1535 | skip | 29490 | 4700 | 6.2 | 2.1 | 15 | 0 | **green** |
| [`20261101-000956`](20261101-000956/) | `1d7e07d` | clean | 1.3.0 | 0/0 | 117 | 1534/1/1535 | skip | 29490 | 4700 | 6.2 | 2.1 | 15 | 0 | **green** |
| [`20261031-211759`](20261031-211759/) | `40ab78d` | clean | 1.3.0 | 0/0 | 117 | 1534/1/1535 | skip | 29489 | 4699 | 6.2 | 2.1 | 15 | 0 | **green** |
| [`20261031-202022`](20261031-202022/) | `ac7a3e8` | clean | 1.3.0 | 0/0 | 114 | 1534/1/1535 | skip | 29456 | 4698 | 6.2 | 2.1 | 15 | 0 | **green** |
| [`20261009-191733`](20261009-191733/) | `6aedd39` | clean | 1.2.0 → 1.3.0 | 0/0 | 88 | 1265/1/1266 | skip | 22780 | 3657 | 6.2 | 2.0 | 15 | 0 | **green** |
| [`20260927-031851`](20260927-031851/) | `b97fd24` | clean | 1.2.0 | 0/0 | 78 | 1104/0/1104 | skip | 19210 | 2920 | 5.9 | 2.0 | 15 | 0 | **green** |
| [`20260927-030326`](20260927-030326/) | `e9c5cae` | clean | 1.1.0 → 1.2.0 | 0/0 | 76 | 1104/0/1104 | skip | 19199 | 2921 | 6.0 | 2.0 | 15 | 0 | **green** |
| [`20260926-193102`](20260926-193102/) | `d67564c` | clean | 1.1.0 | 0/0 | 76 | 1104/0/1104 | skip | 19199 | 2921 | 6.0 | 2.0 | 15 | 0 | **green** |
| [`20260926-160240`](20260926-160240/) | `0851298` | clean | 1.1.0 | 0/0 | 75 | 1104/0/1104 | skip | 19172 | 2918 | 6.0 | 2.0 | 15 | 0 | **green** |
| [`20260924-105040`](20260924-105040/) | `fff9780` | clean | 1.1.0 | 0/0 | 72 | 1061/0/1061 | skip | 18306 | 2765 | 6.0 | 2.0 | 15 | 0 | **green** |
| [`20260916-184426`](20260916-184426/) | unknown | unknown | 1.1.0 | 0/0 | 67 | 943/0/943 | skip | 16380 | 2498 | 5.9 | 2.0 | 15 | 0 | **green** |
| [`20260916-094506`](20260916-094506/) | unknown | unknown | 1.1.0 | 0/0 | 61 | 913/0/913 | skip | 15821 | 2401 | 5.9 | 2.0 | 17 | 1 | **green** |
| [`20260910-234511`](20260910-234511/) | unknown | unknown | 1.0.0 → 1.1.0 | 0/0 | 61 | 849/0/849 | skip | 14669 | 2188 | 6.0 | 2.0 | 15 | 0 | **green** |
| [`20260908-181253`](20260908-181253/) | unknown | unknown | 1.0.0 | 0/0 | 59 | 844/0/844 | skip | 14455 | 2181 | 6.0 | 2.0 | 15 | 0 | **green** |
| [`20260825-103400`](20260825-103400/) | unknown | unknown | 1.0.0 | 0/0 | 28 | 791/791 | skip | 13409 | 2043 | 6.0 | 2.0 | 15 | 0 | **green** |
| [`20260807-115101`](20260807-115101/) | unknown | unknown | 1.0.0 | 0/0 | 24 | 727/727 | skip | 12735 | 1942 | 6.0 | 2.0 | 15 | 0 | **green** |
| [`20260807-110442`](20260807-110442/) | unknown | unknown | 1.0.0 | 0/0 | 24 | 727/727 | skip | 12735 | 1942 | 6.0 | 2.0 | 15 | 0 | **green** |
| [`20260807-023005`](20260807-023005/) | unknown | unknown | 1.0.0 | 0/0 | 24 | 727/727 | skip | 12735 | 1942 | 6.0 | 2.0 | 15 | 0 | **green** |
| [`20260804-233144`](20260804-233144/) | unknown | unknown | 1.0.0 | 0/0 | 24 | 726/726 | skip | 12788 | 1946 | 6.0 | 2.1 | 15 | 0 | **green** |
| [`20260804-214843`](20260804-214843/) | unknown | unknown | 1.0.0 | 0/0 | 24 | 726/726 | skip | 12788 | 1946 | 6.0 | 2.1 | 0 | 0 | **green** |
| [`20260804-182039`](20260804-182039/) | unknown | unknown | 1.0.0 | 0/0 | 24 | 689/689 | skip | 12085 | 1773 | 6.2 | 2.2 | 33 | 15 | **green** |

## Test suite

**1925 cases** — 1921 passed, 0 failed, 4 skipped. The generated inventory
[`20261209-190111/test-cases.md`](20261209-190111/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **1654 → 1925** since the previous run.

**4 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 138 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 5 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**This repo holds a ratified `performance-§12` no-combat-path exemption, so `perf` is a
permanent `skip`** — the second of `automated-tests-§3`'s two sanctioned reasons, read by
this runner from the `## Documented deviations` register in `docs/ARCHITECTURE.md`. The exemption, and the sweep behind it, are in
`docs/performance.md`: this record carries no scenario table because the addon has no
combat path for one to measure, not because the question was never asked.

## Complexity watch list

Current as of [`20261209-190111`](20261209-190111/) — **this run's measurement, not its diff.** Max CCN **18** across 5688
functions, **2** of them warned on; 9 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

**Not sighted — complexity did not pass** (`automated-tests-§3`): lizard blind in 1 file(s): `tests/test_confirm_combat.lua` (33 of 40 functions listed). Those files'
functions went unmeasured, so the figures below undercount them.

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|
| `Util.VisibilityAllows` | 16 | `core/Util.lua` | **Newly crossed — Peel next.** Guarding, not tangle: a ladder of early-return guards (stand-down, mode `never`/`always`) plus the `or`-defaulted settings read and the combat-edge fallback BLS-2 added (`b2bcfcf`). Peel: lift the `inCombat` resolution (the two `if inCombat == nil` lines) into a local helper, which takes it back under 15 with no behavior change. |
| `idChanged` | 18 | `modules/Ledger.lua` | **Newly crossed — Peel next.** Defaulting, not tangle: every `(x or {})[id] or 0` read scores twice, and the function has two loops and one comparison of substance. Added by BLS-1 (`33f19a9`). Peel: a local `count(map, id)` reader for the `or {}`/`or 0` chains. |

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Browser.lua` | 1240 | **Accepted — already tracked as `BL-24`** (`docs/audits/2026-08-04/02_DEVIATIONS.md`). 1221 at the 1.2.0 release record; it grew to 1450 with the per-tab view state and the search suggestions (BL-R-02 in the 2026-10-07 review), and BL-03 cut that seam, moving the view machinery whole into `modules/Browser_Views.lua` (303). 1179 at the 1.3.0 release run, then 1323 at `20261031-202022`: the re-check fired, so FX-BL-SIZE took the named seam, moving the skin and close-button factory and the geometry persistence whole into `modules/Browser_Chrome.lua` (140), which leaves this file at 1195. The next seam is the mode strips (`STRIP_GAP` to `buildModeStrip`), which lift out if the file climbs back past 1300. Tracked, so the three-consecutive-releases rule is already discharged. |
| 1000–1500 (on notice) | `modules/Ledger.lua` | 1179 | **Newly crossed.** **Accepted**: one capture engine (snapshot, diff, settle), grown by the per-container bank readiness guard (BL-07), the Compat container read (K101-BL-02) and the held-baseline settle (BLS-1). First run in the band. Peel seam: the snapshot diff helpers around `idChanged` and `mergeHeld` (`:577` on) lift into a sibling module. Re-check trigger: 1300 LOC. |
| 1000–1500 (on notice) | `modules/LedgerTable.lua` | 1067 | **Newly crossed**, back in the band after its 1.2.0-era split took it out. Growth is the skin paint and the row menu's move to a toplevel window. **Accepted**: one cohesive pooled-row table (filter, sort, group, slice, bind), first release cycle back in the band. Peel seam: the row menu (`EnsureRowMenu` to `LT:ShowRowMenu`, `:916`–`:1035`). `LT.GroupEntries` and `LT.UpdateHeaderArrows` sit at CCN 15. |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1115 | **Newly crossed.** **Accepted**: data table, not tangle. Most of the file is declarative row tables (`S.Schema`, `:38`–`:237`, and the bespoke rows after it), and it grew by the sim and skin rows that `architecture-§5` says belong here. Peel seam: the runtime seam from `:618`. |
| 1000–1500 (on notice) | `tests/test_browser.lua` | 1112 | **Peeled (FX-BL-SIZE).** The 1300 re-check fired at 1442, so the saved-view and per-tab view cases moved whole into `tests/test_browser_views.lua` (455), mirroring the `modules/Browser_Views.lua` split, which leaves this file at 1006. **Accepted** there: case count, flat banner sections, first release cycle at this size. Next seam: the mode-strip block, or the search-box block. Re-check trigger: 1300 LOC, or the next Browser feature that adds a suite block here. |
| 1000–1500 (on notice) | `tests/test_ledger.lua` | 1045 | **Newly crossed**, back in the band after the guild-bank split. **Accepted**: case count, not tangle; flat banner sections over the capture engine, grown by the simulator's and dispatch's cases. Peel seam: the capture-gate section or the bonus-link section, each a whole block. |
| 1000–1500 (on notice) | `tests/test_panel_filters.lua` | 1030 | **Newly crossed.** **Accepted**: case count; one cohesive suite for the settings panel's Filters tab, itself already peeled out of `tests/test_panel.lua`. Peel seam: the suggestions block (`:382` on). |
| 1000–1500 (on notice) | `tests/test_profiles.lua` | 1098 | **Newly crossed** (the file is new since `20260927-031851`, added by SP-BL-01 and grown by the v4 and v5 migration steps and the `/bl profile` verb). **Accepted** for this release, first release run in the band. Peel seam: the three migration steps (v3 lift `:132`, v4 retention `:239`, v5 per-tab views `:359`) lift into `tests/test_profiles_migrations.lua`, leaving the adopt path, the Profiles page, the reset veto and the verb. Re-check trigger: 1200 LOC, or a v6 migration step. |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1082 | **Newly crossed.** **Accepted**: case count, not tangle; flat schema-row assertions grown by the settings rework, the Test-mode default and the ForeverDB price rows. First run in the band. Peel seam: split by settings page, one suite file per page. Re-check trigger: 1300 LOC. |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

