# Settings review proposal: Ka0s Bank Ledger, 2026-12-31

## Target panel

No change. General keeps its eight tabs, and Interface keeps the nine rows the last bundle built.

## Decisions

### D-1: dates and hours on the Insights charts (`SETTINGS:gap:modules/InsightsWidgets.lua:chart-dates`)

Finding SC-1. Recommended: **build**. *Date format* and *Time format* now exist, and a player who picks a day-first date still reads 7/11 on the charts, which means 11 July there and 7 November in the table beside it.

| Field | |
|---|---|
| Element | The day labels under the two per-day charts, their hover texts, the *Busiest day* card and the hour labels, modules/InsightsWidgets.lua:225, modules/Insights.lua:606 |
| Kind | no new row: the two existing rows reach further |
| Label and tooltip | *Date format*: "How dates are written in the ledger window. The export keeps its own form. Default: 11-Jul-2026." *Time format*: "How times are written in the ledger window. The export keeps its own form. Default: 24-hour." |
| Default | the axis and hour labels as they are today: 7/11 and 18:00 |
| What changes by choice | axis: 7/11 for the first and the month-first form, 11/7 for day first, 07-11 for 2026-07-11; hover texts and the *Busiest day* card: the chosen date form; hours: 6 PM on the 12-hour clock |
| Scope | profile, as the two rows are |
| Hot path | no: read once per Insights repaint |
| Apply | live, through the refresh both rows already do |
| Stored key | none new |
| Test | each choice reaches the axis, the hover text, the card and the hour labels; the default axis and hours do not move; the export does not move |
| Smoke | change each one with Insights open |
| Clients | both |

Consequence: with the default form, the hover texts and the *Busiest day* card change from 2026-07-11 to 11-Jul-2026, so they match the table. If the owner would rather keep the charts as they are, the answer is **fixed** and this row joins the register:

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Dates and hours on the Insights charts | modules/InsightsWidgets.lua:225, modules/Insights.lua:606 | 7/11, 2026-07-11 and 18:00 | The labels are cut to the width of one bar. | A player reports reading a chart's day wrong. | `pending` |
