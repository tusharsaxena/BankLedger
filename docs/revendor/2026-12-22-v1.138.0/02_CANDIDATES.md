# 02 Candidates: LibKa0s v1.137.0 -> v1.138.0

Sources: the tag's `CHANGELOG.md` v1.138.0 block and its *To adopt* lines; the moved majors' `docs/api/` documents. Adoption for this run is pre-decided by Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/` (04_EXECUTION_PLAN M3, the adoption matrix row for BankLedger, and the owner's R10/R11/R17/R18).

## A. Delivered on the copy
- Header titles bounded against their controls, ellipsis when they do not fit (#140, SkinPaintTitle 1, WidgetsHeader 8).
- The fold's mode word wears the title's font role (#143, SkinEUI 6).
- `S.IconBorder` and `W.IconText` crop at exactly 0.08 (IR-LK-ICON).
- Kept settings bodies survive rail, section, profile, skin and unit switches; a first visit draws above the fold first (#160, Options 43 and its secondaries): reaches every library-built page here with no host change.
- Mask textures in the paint recorder (kit 79), the Forever split's `vendor_sync` gate (kit 80), the diagnostics step contract (kit 81).

## B. Host change required (candidates)
1. **#159 ExportWindow + stepped export job.** Move `modules/Export.lua`'s own window (`BankLedgerExportWindow`, `:522`) onto `Export.Window`, deleting `E:CSVJob`, `E.STEP_ROWS` and its Preparing state. Replaces host code. Recommend adopt (the matrix row).
2. **Icon crop API** (`Core.CropIcon`/`Core.SetIcon`/`Core.IconFloor`, `W.IconText`). Move any hand-written crop of game icon art and its `|T` markup onto the library; floor a player zoom at 0.08. The host has no `SetTexCoord` site today; IR-R-BankLedger checks every icon draw. Recommend adopt (R18).
3. **#160 profile switch under `O.ViewSwitch`** and `O.KeepProbe` where a host tab is kept. Recommend adopt as the #160 check (every consumer, R17).
4. **#154 stepReports.** Not in BankLedger's matrix row; the host is not opted in.
5. **#161 ReorderPool / `IsDragging()`.** No `ReorderList` or `.dragging` site in this addon: nothing to move.
6. **#142 TooltipBlock roles, #141 waypoint provider, #162 VirtualBand, `S.Font` role.** No site in this addon.

## C. Whole-module adoption
- Export major (B1).
- ForeverDB / Recipes: not applicable, `LibKa0s forever: no.`
- Perf: settled decline (the capture engine never runs in combat), unchanged by this release.
