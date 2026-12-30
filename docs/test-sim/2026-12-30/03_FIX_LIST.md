# Test and sim mode re-look 2026-12-30: fix list

There is no P1. The one P1 of 2026-12-26 (the export windows carried no marker) is fixed by `43de216`.

## Taken

| ID | Priority | Gap | Evidence | Fix | Test | Smoke | Clients |
|---|---|---|---|---|---|---|---|
| TS-1 | P2, data | The sample's hours of day were counted **back from now**, so the evening-heavy curve came out mirrored and moved with the time of the toggle. At 09:00 the busy hours read 10:00 to 16:00. By Hour Of Day and the new heatmap both draw it. | `modules/LedgerTable_TestMode.lua:196` at `c8dd511` (`now - dayOffset * TEST_DAY - secInto`), and the same in the gold and fixed rows | Times of day count from local midnight; a time still to come today moves to the day before | `tests/test_testmode_client.lua`: *the sample's hours lean to the evening whatever time it is turned on*. `-- red under:` a time counted back from now | INS-25 | both |

## Left for later

| ID | Question id | Priority | Gap | Why it is left |
|---|---|---|---|---|
| TS-2 | `SIM:2026-12-30:TS-2` | P2 | **The day strip loses today's bar after the clocks go back.** `W.DayKeys` (`modules/InsightsWidgets.lua:208`) steps 86,400 seconds from local midnight. Across the end of daylight saving every later step lands at 23:00 the day before: the changeover day is listed twice and the newest day not at all. Measured by running the function with a 21-day span ending 2026-11-10 in Los Angeles time: last key 2026-11-09, 2026-11-01 twice. Berlin time does the same around 2026-10-25; UTC is right. The walk starts at the oldest row, so the strip stays a day behind while the ledger holds a row from before the change: 90 days by default. | It changes what the addon draws |
| TS-3 | `SIM:2026-12-26:TS-3` | P3 | Three big-ledger states need a real ledger of more than 1,000 or 3,000 rows. A held `/bl test large` would show them. | It adds a command word, and a build of about 3,500 rows against test mode's start budget. Deferred 2026-12-26 |
| TS-4 | `SIM:2026-12-09:TS-8` | P2 | No scenario step for a WoW Forever keyring deposit, nor for a socketed bank bag. | Deferred with the owner's approval on 2026-12-09. The real move is recorded and FOREVER-6 passed in game |
| TS-5 | `SIM:2026-12-09:TS-9` | P3 | No step for a store-to-store move, nor for a second character on WoW Forever. | Deferred with the owner's approval on 2026-12-09. The first needs a new driver and records nothing by design; the second plays on Retail |

## Side findings

- `tests/test_insights.lua:201` (*DayKeys caps a long span to the most recent bars*) fails in Los Angeles
  time and passes here. It is TS-2 seen by the suite; it failed there before this run too.

## Upstream items

None.
