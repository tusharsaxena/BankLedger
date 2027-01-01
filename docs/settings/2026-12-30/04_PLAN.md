Status: closed
Lenses: coverage, layout, words

# Settings review plan: Ka0s Bank Ledger, 2026-12-30

## Rulings

The owner answered the seven questions on 2026-12-31. The answers are in
`docs/pre-release-checklist/attempt.json` under the `settings` step.

| Decision | Question id | Recommended | Ruling |
|---|---|---|---|
| D-1 | `SETTINGS:words:General/Capture` | fix | fix, as recommended (2026-12-31) |
| D-2 | `SETTINGS:words:General/Interface` | fix | fix, as recommended (2026-12-31) |
| D-3 | `SETTINGS:words:General/History` | fix | fix, as recommended (2026-12-31) |
| D-4 | `SETTINGS:gap:core/Util.lua:date-and-time-format` | build | build, as recommended (2026-12-31) |
| D-5 | `SETTINGS:gap:modules/LedgerTable.lua:row-height` | build | build, as recommended (2026-12-31) |
| D-6 | `SETTINGS:gap:modules/LedgerTable.lua:columns` | later | later (2026-12-31): sorting, grouping, saved views and the smallest window width depend on the full list, so it needs its own design |
| D-7 | `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` | fixed | fixed, all 14 rows, as recommended (2026-12-31) |

## Final layout

General keeps its eight tabs in the same order. Only Interface gains rows, and no stored path moves.

| Tab | Section | Rows after the change |
|---|---|---|
| Capture | Items and gold (3) | Record items, Minimum quality, Record gold |
| Capture | Banks to record (1) | one box per bank |
| Interface | Ledger and session windows (8) | Show session window, Row stripe opacity, Row hover opacity, Use the skin's stripe opacity, Use the skin's hover opacity, Row height (px), Date format, Time format |
| Interface | Simulator (1) | Simulation step delay (seconds) |
| History | none (1) | Keep history for |

*Row height (px)* takes a line of its own, so *Date format* and *Time format* share the next one.
Interface has nine rows in two sections, inside the ceilings of 12 and 6 (options-ui-§34).

## Claude's calls

- The row menu's size, the timings and the geometry are one question with one register draft, because none of them is a choice a player would look for.
- The taste notes and side findings are recorded and not asked.
- The two format tooltips name what they reach (the ledger table and the Insights date range), because the Insights chart axes and their tips keep their own short forms and are not part of D-4.
- The Time column is 58 px wide under the 12-hour clock and 40 under the 24-hour one, so the smallest width of the ledger window grows by 18 px only for a player who picks 12-hour.
- Register rows name today's lines, which moved when the mode strips left modules/Browser.lua.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-2, the section name | SL-1 | fix | settings/Schema.lua | test_schema.lua, "heads each KIND of control" | PANEL-7 | done | SL-1 |
| D-5 | SC-2 | build | core/Util.lua, core/Constants.lua, core/Database.lua, defaults/Profile.lua, modules/LedgerTable.lua, modules/SessionWindow.lua, settings/Schema.lua | test_table_settings.lua, "Row height" | PANEL-41 | done | SC-2 |
| D-4 | SC-1 | build | core/Util.lua, core/Constants.lua, core/Database.lua, defaults/Profile.lua, modules/LedgerTable.lua, modules/Browser_Chrome.lua, modules/Export.lua, settings/Schema.lua | test_table_settings.lua, "Date format" and "Time format" | PANEL-42 | done | SC-1 |
| D-7 | SC-4 to SC-8 | fixed | docs/settings-panel.md | none, documents only | none | done | SC-4 |
| D-1 | SR-1 to SR-4 | fix | settings/Schema.lua, settings/Panel.lua | test_schema.lua, test_panel_filters.lua "Minimum quality is grayed", "every bank box" | PANEL-43 | done | SR-1 |
| D-2, the words | SR-5 to SR-8 | fix | settings/Schema.lua | test_schema.lua, "every Interface row says its default" | PANEL-44 | done | SR-5 |
| D-3 | SR-9 | fix | settings/Schema.lua | test_schema.lua, "Keep history for says" | PANEL-45 | done | SR-9 |
| D-6 | SC-3 | later | none | none | none | carried forward | |
