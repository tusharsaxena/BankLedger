# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0`, the tag's `CHANGELOG.md` v1.133.0 block (*What a consumer owes*), and `docs/api/DebugLog/version-24.17.2.6-docs.md`.

## A. Reached the addon on the re-vendor alone (delivered, not offered)

- **DebugLogWindow 6** (LK-139, LibKa0s#139, ruling D9 of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`): the debug console carries the stock minimize mark and folds to its title bar; session-only state, no host wiring. Arrives with the copy; the host owes only the icon declaration and the offset re-pin (01_DELTA 3g).

## B. Host change required

None from this tag. The window adoption of the stock mark and `W.Fold` (WidgetsHeader 5, which arrived with v1.132.0 and was declined there for want of a minimize control) is now owed by WowAddonStandards v2.132.0's *The minimize mark* and is run as its own item, MIN-BL, on the same branch.
