Status: closed
Lenses: coverage, layout, words

# Settings review plan: Ka0s Bank Ledger, 2026-12-31

## Rulings

| Decision | Question id | Recommended | Ruling |
|---|---|---|---|
| D-1 | `SETTINGS:gap:modules/InsightsWidgets.lua:chart-dates` | build | build, as recommended (2026-12-31) |
| carried | `SETTINGS:gap:modules/LedgerTable.lua:columns` | later | later (2026-12-31), carried from 2026-12-30 |

## Final layout

As `docs/settings/2026-12-30/04_PLAN.md` left it: D-1 adds no row and moves none.

## Claude's calls

- SC-1 is one question and not three, because the axis, the hover texts and the card are one surface to a player.
- The hour strip's own axis and the heatmap's read 6 PM on the 12-hour clock, like their hover texts, and stay 18 on the 24-hour one.
- The hour helpers and the day helpers sit in core/Util.lua beside the two resolved forms, so one resolve refreshes the tables and the charts.
- The Insights export keeps 2026-07-11 and 18:00, as the export's register row says.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SC-1 | build | core/Constants.lua, core/Util.lua, modules/Insights.lua, modules/InsightsWidgets.lua, settings/Schema.lua | test_table_settings.lua, the four "Insights" and "chart forms" cases | INS-27 | done | SC-1 |
