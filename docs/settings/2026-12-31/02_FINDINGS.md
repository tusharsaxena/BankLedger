# Settings review findings: Ka0s Bank Ledger, 2026-12-31

This pass follows `docs/settings/2026-12-30/` and reads again only what changed since its inventory.

## Coverage now

43 elements and knobs: 25 with a control, 15 on the register, 3 with neither. Two of the three are the column sets the owner ruled *later*. The third is SC-1 below. The totals are the same on both clients.

## Missing (SC)

No P1 item.

| Id | Priority | Element | Where | Today | Rule | Decision |
|---|---|---|---|---|---|---|
| SC-1 | P3 | Dates and hours on the Insights charts: the axis labels, their hover texts and the *Busiest day* card | modules/InsightsWidgets.lua:225, modules/Insights.lua:606, :648 | 7/11 (month first), 2026-07-11 and 18:00, whatever *Date format* and *Time format* say | options-ui-§25, §27 | D-1 |

## Misplaced (SL)

None. Interface has nine rows in two sections, and each row sits where its section's name says.

## Badly worded (SR)

None. Every row this addon writes opens with what it does and ends with its default. The words of the rows the library composes have not changed since v1.150.0.

## Upstream items

None.

## Side findings

None beyond the ones the last bundle recorded.

## Taste notes

None new.

## For another part

None.

## Carried forward

- **SC-3 of 2026-12-30, ruled *later* on 2026-12-31** (`SETTINGS:gap:modules/LedgerTable.lua:columns`): which columns the ledger and session tables show. Sorting, grouping, the saved views and the smallest window width depend on the full list, so it needs its own design. It is not asked again in this release.
- The taste notes and side findings of 2026-12-30 stand and are not asked.
