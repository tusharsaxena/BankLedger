# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0`, the tag's `CHANGELOG.md` v1.132.0 block (*What a consumer owes*), the `Since` markers of the moved majors' new API documents, and Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/plan-data/m1-adoption-notes.md`.

## A. Reached the addon on the re-vendor alone (delivered, not offered)

- **Perf 19** (LK-136): a capture names its client. This addon is no Perf host (settled `performance-§12` decline), so nothing changes here.
- **SkinEUI 5** (LK-EUI): an EllesmereUI-painted checkbox keeps its inset and hover, for any host that passes `borderInset`. Nothing to wire.
- **OptionsComposeMaster 3** (LK-135): the `lockIsPreview` Lock frame sentence. This addon composes no such row.
- **Kit revision 75**: `T.assertNoRealName` / `T.guardRealName` arrive with the copy; adopted below with #138.

## B. Host change required

1. **Sim 9, the sample "you" (LibKa0s#138).** `Sim.SampleYouAs(client, classFile, spec)` (`docs/api/Sim/version-9.3.13.7-docs.md:573-608`), plus kit revision 75's `Kit.assertNoRealName` (`docs/api/testkit/version-75-docs.md:38-93`). This addon draws the player's real name in two test or sim places:
   - the simulator's main character, `modules/SimWorld.lua` `buildChars` (`seam:Live(NS.Compat.PlayerName)`), which keys every simulated row of main and so the ledger window's and session window's Character column during a session;
   - the `/bl session` preview, `modules/SessionWindow.lua` `SW:BuildPreviewSession` (`char = NS.Util.PlayerKey()`), drawn under the amber sample strip.
   Test mode's sample ledger (`modules/LedgerTable_TestMode.lua`) names only library sample people. Files: `core/SimSetup.lua`, `modules/SimWorld.lua`, `modules/SessionWindow.lua`, tests. Additive at the display edge: no "is this me" key moves (the simulated world's own identity is internally consistent, and `Util.PlayerKey()` answers the sample through the seam only while a session runs). Recommendation: adopt (the batch's M2 obligation).
2. **WidgetsHeader 5's `W.Fold` and the stock minimize mark** (LK-137). This addon's windows have no minimize control. Recommendation: decline.
3. **WidgetsFramePick 1** (LK-FP). Nothing in this addon anchors to another frame by name. Recommendation: decline.
4. **OptionsTabs 19's muted tab** (LK-TABS). No settings tab here belongs to a switched-off section. Recommendation: decline.

## C. Whole-module adoption

- **Perf**: settled decline (`performance-§12`, `docs/ARCHITECTURE.md` deviation row; capture never runs in combat). The new release does not move that premise.
