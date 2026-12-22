# Summary: LibKa0s v1.139.0 -> v1.139.1

- **Tag:** v1.139.0 -> v1.139.1 (local tag, commit `b3686ebf`), base from the CLAUDE.md provenance line; kit
  revision 81 unchanged. One file moved: WidgetsSearchBox 1 -> 2. No cross-major skew, no span bundle, no base
  correction.
- **Declarations:** `LibKa0s icons:` (21 names), no `LibKa0s sounds:` line, and `LibKa0s forever: no.` kept. The prune removed what the copy brought back (the voice-pack files and the seven Forever data files, undeclared
  icons). No README credit change, no dead stub mirror, no provenance split, no refresh file.
- **Delivered free (class A):** the search box's re-fire loop is gone (FU-LK-SBLOOP). For Bank Ledger: the item-name filter no longer re-arms its 0.15 s debounce every frame on Forever, so typing applies the filter without Enter, and the caret blinks. In-game smoke owed.
- **Blockers:** none.
- **Adopted / declined:** none; no issue filed.
- **Gate (clients: Retail · Forever):** `lua tests/run.lua` 2020 passed / 0 failed / 4 skipped (2024) on the default client, 1998 passed / 0 failed / 26 skipped (2024) with `KA0S_KIT_CLIENT=forever` (both as at v1.139.0); `luacheck .` 0 warnings / 0 errors in 143 files; `lua tests/perf.lua` exit 0 (38 checks, 0 over); largest non-vendored file 1,345 lines (all through `ka0s-bounded`).
