# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`, the tag's `CHANGELOG.md` v1.135.0 block and `docs/releasing.md` step 8's v1.135.0 paragraph, and Core minor 22's `MakeResizable` doc comment (`LibKa0s/Core.lua`, the `opts` table's `isLocked` row and `lib.SyncResizeGrips`).

## A. Reached the addon on the re-vendor alone (delivered, not offered)

- **Lock frame's tooltip** says the lock stops resizing too (OptionsComposeMaster 4).
- **Footer and Fold** (Widgets 33, WidgetsHeader 7) are ready for a lock-aware grip; inert until one is passed.

## B. Host change required

1. **A locked window hides its resize grip** (Core 22: `MakeResizable`'s `isLocked`, `grip:Sync()`). Touches `core/Util.lua` (the lock read and the sync in `Util.ApplyMasterFrame`, the one route every lock change takes), `modules/Browser.lua`, `modules/SessionWindow.lua` and the degraded grip in `core/CoreSetup.lua`. Recommendation: adopt (the owner's ruling of 2026-12-16; standard v2.134.0 makes it a rule).
