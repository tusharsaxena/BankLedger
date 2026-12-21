# 02 Candidates: LibKa0s v1.135.0 -> v1.137.0

Sources: the tag's `CHANGELOG.md` v1.136.0 and v1.137.0 blocks and the *To adopt* lines in them; the moved majors' `docs/api/` documents. The adoption decisions for this run are pre-decided by Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (04_EXECUTION_PLAN M4, 01_AUDIT section 5 BankLedger and section 6).

## A. Delivered on the copy
- Skin change paints only shown frames (Skin 20, FeedPreview 4): fewer paints on a skin switch.
- The search box's clear mark is on by default (WidgetsSearchBox 1, PL-LK-148), and its typing debounce (PL-LK-X2).
- The name searches keep the best rows only (PL-LK-X5); the icon browser searches through the debounced box (IconBrowser 6).
- A refresh flags a hidden settings page dirty and runs nothing of it (Options 42, stated, no code).
- Verdict keeps its scorer per snapshot (VerdictGear 4, VerdictScore 3); ForeverDB 8 and its scheduler, reached only through the library here.

## B. Host change required (candidates)
1. **Search box: drop the stacked debounce.** `modules/Browser.lua:479` `ScheduleApplyFilter` behind `onChange` (`:893-897`); the library's 0.15 s debounce now precedes it. Additive-to-removal: replaces host code. Recommend adopt.
2. **Search box clear mark replaces own clear controls.** Owner ruling: the "x" replaces the addon's own clear control; the bar's whole-view "Clear" (`modules/Browser.lua:871`) stays. Check no other own text-clear exists. Recommend adopt (verify).
3. **Stepper / LoadingState / OpenTimer** (PL-LK-149): step `Stats` and large refreshes behind an Insights loading state (audit items 4, 6), time opens and transitions, `WatchLongFrames`, `{ "timing", D.TimingSection }` in diagnostics. Replaces nothing the host owns as a module. Recommend adopt.
4. **VirtualList** (PL-LK-X6): a list that builds a frame per data row draws through it (audit X-6). Replaces host row code. Recommend adopt where the audit names it.
5. **stepReports** (PL-LK-X9): `stepReports = true`, `D:CancelReport()` in standDown. Additive. Recommend adopt.
6. **Kept tabs** (PL-LK-X1): `keep = true` on tabbed settings pages that redraw faithfully. Additive. Recommend adopt where faithful.
7. **fontPreload / skinPickerWarm = "idle"** (PL-LK-X7, X8), login work through `Stepper.WhenIdle` (audit item 9's login timer). Additive. Recommend adopt.
8. **perf_budget.lua** kit helpers and a `tests/perf.lua` (audit item 10). Additive. Recommend adopt.

## C. Whole-module adoption
- Stepper (new major), folded into B3. ForeverDB scheduler: not applicable, the host reads no ForeverDB.
- Perf: settled decline (the capture engine never runs in combat), unchanged by this release.
