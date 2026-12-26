# BankLedger: version proposal, 2026-12-26

- Base: 2.1.0 (TOC `## Version:` at 2.1.0-release)
- Proposed: **2.2.0** (minor), the version the bump a544f87 "Release 2.2.0" wrote, on the owner's ruling below. The owner confirmed it.
- Helper's proposal: minor 2.2.0, set by 15a605b "README: Usage in feature sub-sections (documentation-§1 item 5)"
- Flags (default keys removed): none

## The owner's ruling

The owner ruled 2.2.0 for every addon on 2026-12-26, after the first bumps were pushed and synced: "for all of the addons, make them a minor version increase - so they should all be on 2.2.0 now" (Ka0sAddonsCommonTasks/docs/2026-12-26-RELEASE/00_PLAN.md, *Later rulings*). BankLedger had been bumped to 2.1.1 (89677ba) and was re-versioned to 2.2.0 (a544f87: the TOC, `NS.version`, the sample line in a core/Database.lua comment, and the same Version History row retitled). No `2.1.1-release` tag was ever created.

## releasing-§3 read from the diffs

Read from the diffs alone, the level is patch (2.1.1):

- 6dd32ff "WT-BL: window titles read "Bank Ledger", without the Ka0s brand": patch (wording)
- 1552630 "IR-R-BankLedger: #159: export onto the library ExportWindow and stepped job": patch (refactor/perf; chat and memory options not opted in)
- 0ecf632 "PL-R-BankLedger: COMBAT (item 9): the login retention pass waits for combat to end": patch (fix)
- 98fe41c "PRR2-LK: re-vendor LibKa0s v1.142.0": patch (re-vendor)
- 634626b (README wording, patch); 834b3cb, 71460a1, 157caf0, c121bff (docs only, none); 89677ba and a544f87 (the bumps: version strings, the row, the release bundles: none)
- The helper's minor comes from 15a605b "README: Usage in feature sub-sections", which adds no player surface. No settings row or slash verb added (settings/ diffs are the kept-tab stub members); modules/Export.lua does not opt into ExportWindow's new `chat`/`memory` options.

The release takes the owner's 2.2.0, the level the helper's own heuristic also proposes.

## Every commit since 2.1.0-release, as the helper ranked it

- a544f87c55 Release 2.2.0 — helper: patch (player files changed, nothing new named)
- c121bff1eb REL: pre-release record after the bump and the CurseForge sync — helper: none (touches only paths .pkgmeta ignores)
- 89677ba65a Release 2.1.1 — helper: patch (player files changed, nothing new named)
- 157caf05a1 REL: doc drift (B13): Documentation map names the pre-release record — helper: none (touches only paths .pkgmeta ignores)
- 71460a151e TS3: test/sim re-look 2026-12-26 (bundle and rulings) — helper: none (touches only paths .pkgmeta ignores)
- 834b3cbc4c REL: quirks catalogs restamped to standard v2.142.0 (releasing-§2.B3, B6) — helper: none (touches only paths .pkgmeta ignores)
- 634626b17c REL: release blocker fixes (README names /bl config) — helper: patch (reads as a fix, re-vendor or wording change)
- 15a605b975 README: Usage in feature sub-sections (documentation-§1 item 5) — helper: minor (reads as something new a player can use)
- e8fb3e45e7 SD-FIN-10: review fixes (performance.md rewrap) — helper: none (touches only paths .pkgmeta ignores)
- 1cbe18e957 SD-FIN-10: held items applied (tab-count comments, export csv timing, icon roster) — helper: patch (player files changed, nothing new named)
- ce62815715 SD-FIN-10: README review (Master controls rows, EllesmereUI skin source, tighter window paragraph) — helper: patch (player files changed, nothing new named)
- f17c7e30f7 SD-FIN-10: sync docs with the code (export modal close, icon counts, [TIMING] lines, probe live verb, launcher menu) — helper: none (touches only paths .pkgmeta ignores)
- bed4cd833d SMR-06: quirks catalog stamp spelled v2.140.1 (one v) — helper: none (touches only paths .pkgmeta ignores)
- 95053b3f86 SMR-06: standard reference v2.140.1 (quirks catalogs refreshed) — helper: none (touches only paths .pkgmeta ignores)
- 304bb049dc PRR3-SMOKE: owner reported pass on the checks new since 2.1.0; the release load check (releasing-§2.B7) passed on Retail and WoW Forever — helper: none (touches only paths .pkgmeta ignores)
- 3afb79b7fc PRR3-STD: standard reference v2.139.0 (quirks catalog stamps) — helper: none (touches only paths .pkgmeta ignores)
- c0603861fe PRR2-DOC: vendored-tag citations to v1.142.0 (verify follow-up) — helper: none (touches only paths .pkgmeta ignores)
- 2173160ea2 PRR2-DOC: fix a dead anchor, re-measure the 212/self figure, scope the module map — helper: none (touches only paths .pkgmeta ignores)
- 98fe41cbd4 PRR2-LK: re-vendor LibKa0s v1.142.0 — helper: patch (reads as a fix, re-vendor or wording change)
- 28935bd677 PRR-DOC: sync docs after the re-vendors — helper: none (touches only paths .pkgmeta ignores)
- 4b0244f302 PRR-STD: standard reference v2.138.0 — helper: none (touches only paths .pkgmeta ignores)
- d870a2abfd PRR-LK: re-vendor LibKa0s v1.141.0 — helper: none (touches only paths .pkgmeta ignores)
- 22bef2d7f4 LN-RV2-BankLedger: re-vendor LibKa0s v1.140.1 — helper: patch (reads as a fix, re-vendor or wording change)
- 8bc218fe43 LN-RV-BankLedger: re-vendor LibKa0s v1.140.0 — helper: patch (reads as a fix, re-vendor or wording change)
- a78cc4d076 FU-RV2-BankLedger: re-vendor LibKa0s v1.139.1 — helper: patch (reads as a fix, re-vendor or wording change)
- d42a81323d FU-RV-BankLedger: re-vendor LibKa0s v1.139.0 — helper: patch (reads as a fix, re-vendor or wording change)
- e120ea78da IR-R-BankLedger: review fixes (2 confirmed of 3) — helper: patch (reads as a fix, re-vendor or wording change)
- ad0f902324 IR-R-BankLedger: docs and smoke rows — helper: patch (player files changed, nothing new named)
- 1552630874 IR-R-BankLedger: #159: export onto the library ExportWindow and stepped job — helper: patch (player files changed, nothing new named)
- 4da345d2ad IR-RV-BankLedger: standards reference v2.137.0 — helper: none (touches only paths .pkgmeta ignores)
- 054fd295d0 IR-RV-BankLedger: re-vendor LibKa0s v1.138.0 — helper: patch (reads as a fix, re-vendor or wording change)
- c15c12444a PL-R-BankLedger: review fixes (5 confirmed of 6) — helper: patch (reads as a fix, re-vendor or wording change)
- 632691d79d PL-R-BankLedger: docs and smoke rows — helper: patch (player files changed, nothing new named)
- 7144f502d9 PL-R-BankLedger: MEASURE: test mode start and end held to the transition budget — helper: none (touches only paths .pkgmeta ignores)
- c38b2bf457 PL-R-BankLedger: timing: [TIMING] lines on opens and tab switches, the timing section, the long-frame watch — helper: patch (player files changed, nothing new named)
- 0ecf632b75 PL-R-BankLedger: COMBAT (item 9): the login retention pass waits for combat to end — helper: patch (player files changed, nothing new named)
- 12ed9b4657 PL-R-BankLedger: GC (item 8): storage estimate with no table per row, kept as a running total — helper: patch (player files changed, nothing new named)
- f94b774893 PL-R-BankLedger: DEBOUNCE (item 7): suggestions rank the names kept for the slice — helper: patch (player files changed, nothing new named)
- 786b9c850f PL-R-BankLedger: STEP + PARTIAL (item 6): Export builds its CSV a step a frame — helper: patch (player files changed, nothing new named)
- 2a3389a3fc PL-R-BankLedger: GC + CACHE (item 5): sort and group with no table per row — helper: patch (player files changed, nothing new named)
- 24b796bfa1 PL-R-BankLedger: STEP + PARTIAL (item 4): Insights steps a large Stats pass — helper: patch (player files changed, nothing new named)
- 7c11173cd1 PL-R-BankLedger: CACHE (item 3): views kept under a ledger revision — helper: patch (player files changed, nothing new named)
- e6a6c1f2a0 PL-R-BankLedger: CACHE (item 2): one Stats pass per transition — helper: patch (player files changed, nothing new named)
- 1f23c1b126 PL-R-BankLedger: CACHE + GC (item 1): day clock for Stats and group by Day — helper: patch (player files changed, nothing new named)
- 97a4a7ecfa PL-R-BankLedger: frame-budget scenarios — helper: none (touches only paths .pkgmeta ignores)
- a833831395 PL-R-BankLedger: search boxes on the library's clear mark — helper: patch (player files changed, nothing new named)
- 1fff7e9e54 PL-RV-BankLedger: standards reference v2.136.0 — helper: none (touches only paths .pkgmeta ignores)
- f8509542a1 PL-RV-BankLedger: re-vendor LibKa0s v1.137.0 — helper: patch (reads as a fix, re-vendor or wording change)
- 560d0fb8ea SMOKE-WT: window titles smoke marked passed (owner, 2026-12-19) — helper: none (touches only paths .pkgmeta ignores)
- 6dd32ff153 WT-BL: window titles read "Bank Ledger", without the Ka0s brand — helper: patch (player files changed, nothing new named)
