# 03 Decisions

No interview held: no owner is present. The run lead's adoption rule decides (Ka0sAddonsCommonTasks `docs/2026-12-10-V1131_REVENDOR/`, item RV-BL): adopt a candidate when the changelog names this addon as an adopter, or when it is a MUST / *what a consumer owes* obligation; otherwise decline, recorded here with its reason. Declines are bundle lines only, never GitHub issues, in this run.

| # | Candidate | Decision | Reason | Source | Commit |
|---|---|---|---|---|---|
| 1 | TooltipBlock `spec.perfParent` (TooltipBlock 3) | decline (never, while the premise holds) | Not named as an adopter (CHANGELOG.md:29 names Item Search, Loot History, Trade Craft); no obligation: this addon builds no tooltip block, pins no `MODULES.TooltipBlock`, and is not a Perf host (settled `performance-§12` decline). | lead rule | none |

Owed obligations checked and found empty: no suite pins Perf 17, TooltipBlock 2, OptionsSkinPicker 12 or OptionsSkinPickerQueue 2 (`grep -rnE 'MODULES|KIT_VERSION|Kit.VERSION' tests/*.lua`); no empty-capture report line count is pinned (no Perf host); the kit stays at revision 74, so no `KIT_VERSION` re-pin. The OptionsFlow minor 4 report (v1.130.0) moved no minor here; its guard, `tests/test_panel.lua:943` ("no settings row draws unheaded after a subsection"), opens every settings page headless and stays green on both clients after the copy.

No `04_EXECUTION_PLAN.md`: nothing adopted, so nothing to plan. No `docs/declines.md` row: that page records the addon's standing declines with their issues, and this run files none.
