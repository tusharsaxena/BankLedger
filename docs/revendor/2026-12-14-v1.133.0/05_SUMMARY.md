# 05 Summary: LibKa0s v1.132.0 -> v1.133.0

- **Tag:** v1.132.0 -> v1.133.0 (local tag, commit 07813e50), base from the provenance line (CLAUDE.md:49), agreeing with the last payload commit `4f66ea0`. Per-file minors: DebugLogWindow 5->6; kit revision 75 unchanged.
- **Span bundle:** none owed. No base correction owed (Step 0 `ok`).
- **Free (class A):** the debug console's stock minimize mark and fold (LK-139, ruling D9).
- **Blockers (fixed in the re-vendor commit):** the console's `titleBarOffsets` pin (Clear -54 -> -78, Copy -78 -> -102) and the console mark's `minimise` / `expand` art, which the host draws from its own copy and now declares.
- **Icons:** the `LibKa0s icons:` line grows from 19 to 21 names (`expand`, `minimise`, both Open Iconic). README credits name the console's minimize and expand buttons. The prune removed every undeclared icon and every voice pack again. The catalog key's spelling is waived for CLAUDE.md and `tests/test_mediasetup.lua` in `tests/prose_waivers.lua`.
- **Adopted:** nothing from this tag. The window adoption is MIN-BL.
- **Gates:** before the copy, Retail 1927 passed / 0 failed / 4 skipped, Forever 1905 / 0 / 26, luacheck 0/0 in 138 files. After the copy and the fixes, the same figures.
