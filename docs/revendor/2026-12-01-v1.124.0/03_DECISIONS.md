# 03 Decisions (BankLedger): LibKa0s v1.114.0 -> v1.124.0

Pre-decided by Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md` ("Owner rulings",
asked upfront on 2026-12-01, and the lead's detail rulings). No interview, and no issues are filed
(owner rulings of 2026-11-06 and 2026-12-01).

None of the owner's named themes (the DragHandle place spec, TooltipBlock, icon chooser rows, new icon
settings, header mark badges, Skin Tester samples) names BankLedger. Its candidates fall under the
"Clear-win adoptions" ruling: the lead adopts every candidate both discovery passes rated `adopt`.

| Candidate | Decision | Ruling | Item | Reason |
|---|---|---|---|---|
| followgrowth | **Adopted** | Clear-win adoptions | RV124A-BL | Both passes adopt. Re-verified on the v1.124.0 tree: the two item-link branches placed once after `Show` and never again. `Util.TipFollow` runs `FollowGrowth` after the placement; a test hooks a spy tooltip, fires `OnSizeChanged` and the next-frame timer, and sees it placed again beside the same window, and not re-placed once another owner has it. Feature-detected. |
| hidefor | **Adopted** | Clear-win adoptions | RV124A-BL | Both passes adopt. Re-verified: every leave hid `GameTooltip` unconditionally, and every site's owner is the element that gets the leave. `Util.TipHide` replaces the duplicated idiom at all 7 closures and `hideTooltip` (11 Insights sites). A test across one element of each site family shows a tooltip taken over by another owner survives the leave; without `HideFor` the old hide stays (tested). |
| placeor | **Adopted** | Clear-win adoptions | RV124A-BL | Both passes adopt. Placement is identical, so the existing placement cases pass unchanged; the host's `attachAbove` is retired into `PlaceOr`, and the hand chain survives only as the Tooltip 1 / no-library path. The fallback answers `"attached"` (the one assertion re-pinned). |
| headersetart | **Adopted** | Clear-win adoptions | RV124A-BL | Both passes adopt. Re-verified: `PaintLockMark` wrote the mark's texture by hand, so `GetArt` kept the build-time name. It now swaps through `btn:SetArt`; the hand-written texture is kept only for a mark without `SetArt` or one whose `SetArt` answers false, and `lockArt` keeps the `NS.Icon` literals the name scan reads. No new icon is drawn. |
| showlines | **Declined** | Clear-win adoptions (both passes rated it `skip`); `plan-data/declined.tsv` row `BankLedger showlines skip` | none | The degraded path would exist twice, the title would start wrapping, and the Insights tips colour from `W.TIP_*` rather than a skin owner. About 15 lines for an M effort. No issue filed. |

The surfaces in `02_CANDIDATES.md` -> *Checked and not applicable* are not candidates: nothing in
BankLedger to retire.
