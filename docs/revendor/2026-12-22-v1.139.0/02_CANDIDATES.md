# 02 Candidates: LibKa0s v1.138.0 -> v1.139.0

Sources: the tag's `CHANGELOG.md` v1.139.0 block and the moved majors' `docs/api/` documents. Adoption for this run is pre-decided by Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/03_SPEC.md` section 2, which names no BankLedger item beyond the re-vendor.

## A. Delivered on the copy
- VirtualBand never redraws inside its own pass (FU-LK-VB, WidgetsVirtualBand 2): reaches any library list that draws through the band.
- A tooltip's role fonts survive another addon's OnShow re-font (FU-LK-TIPFONT, TooltipBlock 5, TooltipBlockRoles 2): reaches the library-built tooltips here.
- Review fixes (FU-LK-REV) in the moved files.

## B. Host change required (candidates)
1. **ExportWindow 4 chat, whisper, host rows and memory** (FU-LK-163, ExportChat 1). BankLedger's export descriptor (`modules/Export.lua`) could offer Print to Chat and remembered choices. Additive. Not named for BankLedger; its `makeButton` ignores the `icon` argument (recon `export-or-is.md` A.3 item 7), which an opt-in would have to fix first.
2. **Pooled reorder list kinds, heights, host widgets, stepped build** (FU-LK-POOL, WidgetsReorder 9, WidgetsReorderPool 2). No reorder list in this addon: no site.
3. **Kept bodies with host-owned objects, deferred fills** (FU-LK-KEEP, `O.KeepOwn`, `O.KeepDefer`). No host tab here holds objects of its own across a kept body: no site found.

## C. Whole-module adoption
- ForeverDB / Recipes: not applicable, `LibKa0s forever: no.`
- Perf: settled decline (the capture engine never runs in combat), unchanged by this release.
