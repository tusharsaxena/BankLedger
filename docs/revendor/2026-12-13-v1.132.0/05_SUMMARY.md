# 05 Summary: LibKa0s v1.131.1 -> v1.132.0

- **Tag:** v1.131.1 -> v1.132.0 (local tag, commit 0c70eaf4), base from the provenance line (CLAUDE.md:49), agreeing with the last payload commit `c276c17`. Per-file minors: SkinEUI 4->5, WidgetsHeader 4->5, WidgetsFramePick new at 1, OptionsTabs 18->19, OptionsComposeMaster 2->3, Perf 18->19, Sim 8->9; kit revision 74->75.
- **Span bundle:** `../2026-12-13-v1.131.1-v1.131.1/`, one tag (v1.131.1, vendored by `c276c17` with no bundle). No base correction owed (Step 0 `ok`).
- **Free (class A):** Perf 19's client line (no Perf host here), SkinEUI 5, OptionsComposeMaster 3's sentence (no Lock frame row here), kit revision 75's real-name check.
- **Blockers:** none.
- **Icons:** the 19-name `LibKa0s icons:` line kept; the prune removed every undeclared icon and every voice pack again, leaving `libs/LibKa0s/media/` as it was. No provenance split, no README credit change, no dead stub mirror.
- **Adopted:** Sim 9's sample "you" with kit revision 75's `T.assertNoRealName` (LibKa0s#138): the simulator's main character and the `/bl session` preview draw `Sim.SampleYouAs(NS.SAMPLE_CLIENT, <real classFile>)` in place of the player's name and realm. No spec is passed (this addon draws none). Five guarded or re-pinned cases. LibKa0s#135 row BL-LG-1 (`docs/windows.md` step panel title) fixed in the same commit.
- **Declined (bundle lines, no issues in this run):** WidgetsHeader 5's fold and minimize mark, WidgetsFramePick 1, OptionsTabs 19's muted tab; none has a surface here. Perf stays the settled `performance-§12` decline.
- **For the owner:** the simulated guild and the preview's guild column still show the player's real guild name when they have one (outside #138's name-and-realm scope). Smoke SESS-21 and SIM-19 are owed.
- **Gates:** before the copy, Retail 1922 passed / 0 failed / 4 skipped, Forever 1900 / 0 / 26, luacheck 0/0 in 138 files. After the copy, the same. After the adoption, Retail 1927 / 0 / 4, Forever 1905 / 0 / 26, luacheck 0/0 in 138 files.
