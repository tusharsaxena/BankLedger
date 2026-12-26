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
| [`20261226-134106`](20261226-134106/) | `c121bff` | clean | 2.1.1 → 2.2.0 | 0/0 | 143 | 2020/4/2024 | pass (budgets 38/38) | 38815 | 6194 | 6.2 | 2.1 | 15 | 0 | **green** |
| [`20261226-115422`](20261226-115422/) | `157caf0` | clean | 2.1.0 → 2.1.1 | 0/0 | 143 | 2020/4/2024 | pass (budgets 38/38) | 38815 | 6194 | 6.2 | 2.1 | 15 | 0 | **green** |
| [`20261217-223434`](20261217-223434/) | `50510e3` | clean | 2.0.0 → 2.1.0 | 0/0 | 141 | 1976/4/1980 | skip | 37250 | 5888 | 6.2 | 2.1 | 15 | 0 | **green** |
| [`20261210-233338`](20261210-233338/) | `dd2858e` | clean | 1.3.0 → 2.0.0 | 0/0 | 138 | 1922/4/1926 | skip | 35987 | 5700 | 6.2 | 2.1 | 15 | 0 | **green** |
| [`20261209-220553`](20261209-220553/) | `f01b5dc` | clean | 1.3.0 | 0/0 | 138 | 1922/4/1926 | skip | 35986 | 5700 | 6.2 | 2.1 | 15 | 0 | **green** |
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

**2024 cases** — 2020 passed, 0 failed, 4 skipped. The generated inventory
[`20261226-134106/test-cases.md`](20261226-134106/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Unchanged from the previous run at 2024 cases.

**4 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 143 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 5 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**0 scenarios** from `tests/perf.lua`; the measurements are in
[`20261226-134106/perf.json`](20261226-134106/perf.json).

This run's `tests/perf.lua` printed no scenario table this generator could read, so the
names are in [`20261226-134106/perf.txt`](20261226-134106/perf.txt) rather than here.

**Frame budgets: 38 of 38 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `ledgerFirstOpen` | open | ok | `ms=22.149/100 bytes=2597282/2680800 api=728/744 rows=40/40 frames=83/85 queries=1/1 stats=0/0 storage=1/1 widgets=0/0` |
| `ledgerReopen` | open | ok | `ms=2.694/100 bytes=383287/401800 api=55/57 rows=20/20 frames=0/0 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `filterCharacter` | repaint | ok | `ms=9.636/32 bytes=623589/636100 api=42/43 rows=20/20 frames=0/0 queries=1/1 stats=0/0 storage=0/0 widgets=0/0` |
| `searchApply` | repaint | ok | `ms=12.290/32 bytes=651923/665300 api=44/45 rows=20/20 frames=0/0 queries=1/1 stats=0/0 storage=0/0 widgets=0/0` |
| `suggestNames` | frame | ok | `ms=7.780/32 bytes=466442/475100 api=1442/1471 rows=0/0 frames=0/0 queries=1/1 stats=0/0 storage=0/0 widgets=0/0` |
| `suggestTyping` | frame | ok | `ms=2.451/32 bytes=85114/86900 api=0/0 rows=0/0 frames=0/0 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `sortColumn` | repaint | ok | `ms=13.804/32 bytes=981482/1001200 api=42/43 rows=20/20 frames=0/0 queries=1/1 stats=0/0 storage=0/0 widgets=0/0` |
| `groupByTypeSub` | repaint | ok | `ms=5.721/32 bytes=489662/499500 api=40/41 rows=20/20 frames=0/0 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `groupByDay` | repaint | ok | `ms=5.172/32 bytes=629893/642500 api=284/290 rows=20/20 frames=0/0 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `groupFold` | transition | ok | `ms=1.870/32 bytes=362218/369500 api=40/41 rows=20/20 frames=0/0 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `scrollBind` | frame | ok | `ms=1.835/32 bytes=248384/253400 api=42/43 rows=20/20 frames=0/0 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `windowFold` | transition | ok | `ms=0.192/32 bytes=10053/10300 api=0/0 rows=0/0 frames=0/0 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `viewClear` | transition | ok | `ms=5.974/32 bytes=283550/289300 api=46/48 rows=20/20 frames=0/0 queries=1/1 stats=0/0 storage=0/0 widgets=0/0` |
| `insightsFirst` | transition | ok | `ms=1.790/32 bytes=584733/606200 api=108/111 rows=0/0 frames=47/47 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `insightsFirstLands` | step | ok | `ms=17.198/100 bytes=4915220/5009600 api=1840/1877 rows=0/0 steps=6/6 frames=358/358 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `insightsFilter` | repaint | ok | `ms=5.931/32 bytes=1134239/1157000 api=639/652 rows=0/0 frames=0/0 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `insightsFilterLands` | step | ok | `ms=6.326/32 bytes=1212603/1236900 api=576/588 rows=0/0 steps=6/6 frames=0/0 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `insightsStatsStepped` | step | ok | `ms=4.332/10 bytes=1253523/1278600 api=148/151 rows=0/0 steps=6/6 frames=0/0 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `historyReturn` | transition | ok | `ms=2.384/32 bytes=380767/398800 api=54/56 rows=20/20 frames=0/0 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `insightsAgain` | transition | ok | `ms=6.858/32 bytes=1151164/1184600 api=651/665 rows=0/0 frames=0/0 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `rowMenuFirstOpen` | open | ok | `ms=0.650/100 bytes=48186/49100 api=40/41 rows=0/0 frames=5/5 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `exportFirstOpen` | open | ok | `ms=1.157/100 bytes=221877/222000 api=39/44 rows=0/0 frames=12/12 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `exportClick` | transition | ok | `ms=3.806/32 bytes=148876/151600 api=4/5 rows=0/0 frames=0/0 queries=1/1 stats=0/0 storage=0/0 widgets=0/0` |
| `exportLands` | step | ok | `ms=13.140/32 bytes=13752255/14124700 api=10423/10451 rows=0/0 steps=21/21 frames=9/9 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `bankingRepaint` | transition | ok | `ms=19.963/32 bytes=636491/649300 api=58/60 rows=20/20 frames=0/0 queries=1/1 stats=0/0 storage=0/0 widgets=0/0` |
| `storageWalk` | frame | ok | `ms=3.859/32 bytes=0/0 api=0/0 rows=0/0 frames=0/0 queries=0/0 stats=0/0 storage=1/1 widgets=0/0` |
| `testModeStart` | transition | ok | `ms=10.000/32 bytes=2705050/2759200 api=116/119 rows=40/40 frames=0/0 queries=2/2 stats=0/0 storage=0/0 widgets=0/0` |
| `testModeEnd` | transition | ok | `ms=13.282/32 bytes=306682/312900 api=61/64 rows=20/20 frames=0/0 queries=1/1 stats=0/0 storage=0/0 widgets=0/0` |
| `sessionFirstOpen` | open | ok | `ms=3.677/100 bytes=800338/814000 api=271/280 rows=0/0 frames=35/35 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `simStart` | transition | ok | `ms=2.785/32 bytes=627075/640000 api=168/189 rows=0/0 frames=36/36 queries=1/1 stats=0/0 storage=0/0 widgets=0/0` |
| `settingsFirstOpen` | open | ok | `ms=1.623/100 bytes=479383/487400 api=13/14 rows=0/0 frames=10/10 queries=0/0 stats=0/0 storage=0/0 widgets=25/25` |
| `settingsTabCapture` | transition | ok | `ms=1.064/32 bytes=265913/268500 api=1/2 rows=0/0 frames=0/0 queries=0/0 stats=0/0 storage=0/0 widgets=18/18` |
| `settingsTabFilters` | transition | ok | `ms=2.815/32 bytes=362429/368400 api=603/616 rows=0/0 frames=2/2 queries=0/0 stats=0/0 storage=0/0 widgets=13/13` |
| `settingsTabHistory` | transition | ok | `ms=0.753/32 bytes=177682/178700 api=2/3 rows=0/0 frames=0/0 queries=0/0 stats=0/0 storage=0/0 widgets=9/9` |
| `settingsFiltersSub` | transition | ok | `ms=1.561/32 bytes=293216/297900 api=4/5 rows=0/0 frames=2/2 queries=0/0 stats=0/0 storage=0/0 widgets=13/13` |
| `reportDiagnostics` | frame | ok | `ms=9.257/32 bytes=432863/447300 api=1031/1061 rows=0/0 frames=18/18 lines=131/138 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `reportPanel` | frame | ok | `ms=0.380/32 bytes=4852/4900 api=2/3 rows=0/0 frames=0/0 lines=2/2 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |
| `reportScan` | frame | ok | `ms=0.931/32 bytes=33384/42000 api=885/909 rows=0/0 frames=0/0 lines=46/53 queries=0/0 stats=0/0 storage=0/0 widgets=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261226-134106`](20261226-134106/) — **this run's measurement, not its diff.** Max CCN **15** across 6194
functions, **0** of them warned on; 10 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Browser.lua` | 1345 | **Accepted — already tracked as `BL-24`** (`docs/audits/2026-08-04/02_DEVIATIONS.md`). In the band at every release run (1.1.0 1251, 1.2.0 1221, 1.3.0 1179, 2.0.0 1240, 2.1.0 1292); FX-BL-SIZE moved the chrome into `modules/Browser_Chrome.lua` after it reached 1323. Grew 52 lines since 2.0.0 with the fold (MIN-BL) and the fader routes (FF-2). Next seam: the mode strips (`STRIP_GAP` to `buildModeStrip`). Re-check trigger: 1300 LOC, now 8 lines off. Tracked, so the three-consecutive-releases rule is discharged. At the 2.1.1 release run ([`20261226-115422`](20261226-115422/)): 1345 LOC, past the 1300 re-check trigger, so the BL-24 peel (the mode strips) is due. At the 2.2.0 release run ([`20261226-134106`](20261226-134106/)): 1345 LOC, unchanged; the 2.1.1 tree re-versioned, so the 2.1.1 ruling stands. |
| 1000–1500 (on notice) | `modules/Ledger.lua` | 1187 | **Accepted**, second consecutive release run in the band (867 at 1.3.0, 1187 at 2.0.0, 1187 at 2.1.0, unchanged): one capture engine (snapshot, diff, settle). Owed a peel or a tracked id if it is still in the band at the next release. Peel seam: the snapshot diff helpers around `idChanged` and `mergeHeld` into a sibling module. Re-check trigger: 1300 LOC. At the 2.1.1 release run ([`20261226-115422`](20261226-115422/)): 1187 LOC, **third consecutive release run in the band**, so a peel or a tracked deviation ID is now owed (anti-pattern #53). At the 2.2.0 release run ([`20261226-134106`](20261226-134106/)): 1187 LOC, unchanged; the 2.1.1 tree re-versioned, so the 2.1.1 ruling stands. |
| 1000–1500 (on notice) | `modules/LedgerTable.lua` | 1162 | **Accepted**, second consecutive release run in the band (back in at 2.0.0 at 1067, 1067 at 2.1.0, unchanged): one pooled-row table (filter, sort, group, slice, bind). Owed a peel or a tracked id if it is still in the band at the next release. Peel seam: the row menu (`EnsureRowMenu` to `LT:ShowRowMenu`). At the 2.1.1 release run ([`20261226-115422`](20261226-115422/)): 1162 LOC, **third consecutive release run in the band**, so a peel or a tracked deviation ID is now owed (anti-pattern #53). At the 2.2.0 release run ([`20261226-134106`](20261226-134106/)): 1162 LOC, unchanged; the 2.1.1 tree re-versioned, so the 2.1.1 ruling stands. |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1146 | **Accepted**, second consecutive release run in the band (896 at 1.3.0, 1115 at 2.0.0, 1146 at 2.1.0): declarative row tables, grown by the Window tab's fade rows (FF-2). Owed a peel or a tracked id if it is still in the band at the next release. Peel seam: the runtime half, with `S:ComposeWindow` beside `S:ComposeMaster`. At the 2.1.1 release run ([`20261226-115422`](20261226-115422/)): 1146 LOC, **third consecutive release run in the band**, so a peel or a tracked deviation ID is now owed (anti-pattern #53). At the 2.2.0 release run ([`20261226-134106`](20261226-134106/)): 1146 LOC, unchanged; the 2.1.1 tree re-versioned, so the 2.1.1 ruling stands. |
| 1000–1500 (on notice) | `tests/test_browser.lua` | 1211 | **Accepted ×3 — owed a fix or a tracked deviation ID (anti-pattern #53).** Third consecutive release run in the band (1103 at 1.3.0, 1112 at 2.0.0, 1112 at 2.1.0, unchanged): case count, flat banner sections, after FX-BL-SIZE peeled the view cases into `tests/test_browser_views.lua`. Not peeled for 2.1.0. Next seam: the mode-strip or search-box block. Re-check trigger: 1300 LOC. At the 2.1.1 release run ([`20261226-115422`](20261226-115422/)): 1211 LOC, **fourth consecutive release run in the band**; the fix or tracked deviation ID owed since 2.1.0 is still owed. At the 2.2.0 release run ([`20261226-134106`](20261226-134106/)): 1211 LOC, unchanged; the 2.1.1 tree re-versioned, so the 2.1.1 ruling stands. |
| 1000–1500 (on notice) | `tests/test_disabled.lua` | 1010 | **Newly crossed** (981 at 2.0.0, 1010 at 2.1.0): **Accepted**, first release run in the band. The stand-down conformance suite (slash-commands-§7), pushed over by JOBS-1's inert LibDataBroker / LibDBIcon fakes for its three launcher cases. Peel seam: the launcher cases with their fakes, or the SavedVariables write survey, each a whole block. Re-check trigger: 1200 LOC. At the 2.1.1 release run ([`20261226-115422`](20261226-115422/)): 1010 LOC, second release run in the band. At the 2.2.0 release run ([`20261226-134106`](20261226-134106/)): 1010 LOC, unchanged; the 2.1.1 tree re-versioned, so the 2.1.1 ruling stands. |
| 1000–1500 (on notice) | `tests/test_ledger.lua` | 1045 | **Accepted**, second consecutive release run in the band (849 at 1.3.0, 1045 at 2.0.0, 1045 at 2.1.0, unchanged): case count over the capture engine. Owed a peel or a tracked id if it is still in the band at the next release. Peel seam: the capture-gate or bonus-link section, each a whole block. At the 2.1.1 release run ([`20261226-115422`](20261226-115422/)): 1045 LOC, **third consecutive release run in the band**, so a peel or a tracked deviation ID is now owed (anti-pattern #53). At the 2.2.0 release run ([`20261226-134106`](20261226-134106/)): 1045 LOC, unchanged; the 2.1.1 tree re-versioned, so the 2.1.1 ruling stands. |
| 1000–1500 (on notice) | `tests/test_panel_filters.lua` | 1030 | **Accepted**, second consecutive release run in the band (928 at 1.3.0, 1030 at 2.0.0, 1030 at 2.1.0, unchanged): one suite for the Filters tab, already peeled out of `tests/test_panel.lua`. Owed a peel or a tracked id if it is still in the band at the next release. Peel seam: the suggestions block (`:382` on). At the 2.1.1 release run ([`20261226-115422`](20261226-115422/)): 1030 LOC, **third consecutive release run in the band**, so a peel or a tracked deviation ID is now owed (anti-pattern #53). At the 2.2.0 release run ([`20261226-134106`](20261226-134106/)): 1030 LOC, unchanged; the 2.1.1 tree re-versioned, so the 2.1.1 ruling stands. |
| 1000–1500 (on notice) | `tests/test_profiles.lua` | 1098 | **Accepted ×3 — owed a fix or a tracked deviation ID (anti-pattern #53).** Third consecutive release run in the band (1010 at 1.3.0, 1098 at 2.0.0, 1098 at 2.1.0, unchanged): the adopt path, the Profiles page, the reset veto, the verb and the v3 to v5 migration steps. Not peeled for 2.1.0. Peel seam: the migration steps into `tests/test_profiles_migrations.lua`. Re-check trigger: 1200 LOC, or a new migration step. At the 2.1.1 release run ([`20261226-115422`](20261226-115422/)): 1098 LOC, **fourth consecutive release run in the band**; the fix or tracked deviation ID owed since 2.1.0 is still owed. At the 2.2.0 release run ([`20261226-134106`](20261226-134106/)): 1098 LOC, unchanged; the 2.1.1 tree re-versioned, so the 2.1.1 ruling stands. |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1089 | **Accepted**, second consecutive release run in the band (840 at 1.3.0, 1082 at 2.0.0, 1089 at 2.1.0): flat schema-row assertions, grown by the Window tab rows. Owed a peel or a tracked id if it is still in the band at the next release. Peel seam: one suite file per settings page. Re-check trigger: 1300 LOC. At the 2.1.1 release run ([`20261226-115422`](20261226-115422/)): 1089 LOC, **third consecutive release run in the band**, so a peel or a tracked deviation ID is now owed (anti-pattern #53). At the 2.2.0 release run ([`20261226-134106`](20261226-134106/)): 1089 LOC, unchanged; the 2.1.1 tree re-versioned, so the 2.1.1 ruling stands. |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

