# Settings review proposal: Ka0s Bank Ledger, 2026-12-30

## Target panel

General keeps its eight tabs in the same order, and no stored path moves.

| Tab | Section | Rows | Change |
|---|---|---|---|
| Master controls | none | the nine composed rows, then the reset pair | none (options-ui-§15) |
| Capture | Items and gold | Record items, Minimum quality, Record gold | re-worded, one row grayed by its parent (D-1) |
| Capture | Banks to record | one box per bank | tooltips added (D-1) |
| Filters | none | Blacklist and Whitelist | none |
| Interface | Ledger and session windows, was Windows | Show session window, the two opacities, the two companions; **new** Row height (px), Date format, Time format | renamed and re-worded (D-2), new rows (D-4, D-5) |
| Interface | Simulator | Simulation step delay (seconds) | re-worded (D-2) |
| History | none | Keep history for, the storage read-out, Purge history… | re-worded (D-3) |
| Window, Skin, Keybindings | the library's | the library's | none (options-ui-§24, §20) |

## Decisions

### D-1: Capture's words (`SETTINGS:words:General/Capture`)

Findings SR-1 to SR-4. Recommended: **fix**.

- *Record items*: "Record items moving between your bags and a bank. Default: on."
- *Minimum quality*: "Only record items at or above this quality. Gold is not affected. Items on General > Filters > Whitelist are always recorded. Default: Poor and above. Needs Record items." It is grayed while *Record items* is off.
- *Record gold*: "Record gold deposited to or withdrawn from the guild and warband banks. The character bank has no gold slot, so it is never counted. Default: on."
- Each bank box: "Record movements to and from this bank. Unticking it leaves the other banks alone. Default: on."

Consequence: *Minimum quality* can no longer be changed in the panel while items are not recorded. Its stored value is kept, and `/bl set` still reaches it.

### D-2: Interface's words (`SETTINGS:words:General/Interface`)

Findings SL-1 and SR-5 to SR-8. Recommended: **fix**.

- Section *Windows* becomes *Ledger and session windows*.
- *Show session window*: "Show the Current Banking Session window while you are at a bank, listing what you move. Turning it off never stops recording. Default: on."
- *Row stripe opacity*, read out in percent: "Opacity of the tint on every second row of the ledger and session tables. 0% turns it off. Untick Use the skin's stripe opacity to set it. Default: the skin's opacity."
- *Row hover opacity*, read out in percent: "Opacity of the highlight on the row under your cursor in the ledger and session tables. 0% turns it off. Untick Use the skin's hover opacity to set it. Default: the skin's opacity."
- Both companions gain "Default: on." and *Simulation step delay (seconds)* gains "Default: 1 second."

Consequence: the stored numbers stay as they are, so no player's rows change. The slash read-out keeps the stored form.

### D-3: History's words (`SETTINGS:words:General/History`)

Finding SR-9. Recommended: **fix**.

- *Keep history for*: "Account-wide: shared by every profile. Movements older than this are deleted automatically. Always keeps everything. Default: 90 days."

### D-4: a date and time format (`SETTINGS:gap:core/Util.lua:date-and-time-format`)

Finding SC-1. Recommended: **build**. Every ledger row shows both, and a player used to a 12-hour clock or a month-first date has no way to get it.

| Field | |
|---|---|
| Element | The date and time in the ledger table and the Insights range, core/Util.lua:22 and :27 |
| Kind | row, two of them |
| Control | two dropdowns |
| Label and tooltip | *Date format*: "How dates are written in the ledger window. The export keeps its own form. Default: 11-Jul-2026." *Time format*: "How times are written in the ledger window. The export keeps its own form. Default: 24-hour." |
| Default | today's: `%d-%b-%Y` and `%H:%M` |
| Range and units | dates: 11-Jul-2026, 2026-07-11, 11/07/2026 (day first), 07/11/2026 (month first); times: 24-hour, 12-hour |
| Scope | profile |
| Placement | General > Interface > Ledger and session windows |
| Hot path | hot: the format string is resolved once into a local and refreshed on the setting, a profile change and a reset; the memoized day label is dropped with it. Perf: `scrollBind`, `groupByDay` |
| Apply | live |
| Stored key | new, `settings.dateFormat` and `settings.timeFormat` |
| Test | the defaults give today's two strings; each entry reaches the cell and the day header; the export string does not move |
| Smoke | change each one with the ledger open: cells and day headers change at once, and the export does not |
| Clients | both |
| Follow-ups | the time column widens from 40 px for the 12-hour clock |

### D-5: row height (`SETTINGS:gap:modules/LedgerTable.lua:row-height`)

Finding SC-2. Recommended: **build**. Loot History already offers it, and the two tables look alike.

| Field | |
|---|---|
| Element | Height of a row in the ledger and session tables, modules/LedgerTable.lua:11 and modules/SessionWindow.lua:26 |
| Kind | row |
| Control | slider |
| Label and tooltip | *Row height (px)*: "Height of one row in the ledger and session tables, in pixels. Lower fits more on screen. Default: 18 px." |
| Default | 18 |
| Range and units | 14 to 28, step 1, pixels |
| Scope | profile |
| Placement | General > Interface > Ledger and session windows |
| Hot path | hot: resolved once per refresh into a local, clamped on read. Perf: `scrollBind`, `sessionFirstOpen` |
| Apply | live |
| Stored key | new, `settings.rowHeight` |
| Test | 18 by default; `/bl set settings.rowHeight 99` clamps to 28; both tables place their rows by the value |
| Smoke | drag it with both windows open: the rows grow and shrink and the last row is never cut |
| Clients | both |
| Follow-ups | none; Loot History has the same setting with the same range |

### D-6: a choice of columns (`SETTINGS:gap:modules/LedgerTable.lua:columns`)

Finding SC-3. Recommended: **later**. Sorting, grouping, saved views and the smallest window width all depend on the full column list, so it needs a design of its own and should not ride along in a release pass. If it is built, the fields below hold.

| Field | |
|---|---|
| Element | Which columns each table shows, modules/LedgerTable.lua:70 and modules/SessionWindow.lua:39 |
| Kind | row, one per table |
| Control | a grid of check boxes, as *Banks to record* is drawn |
| Label and tooltip | *Ledger columns* and *Session columns*: "Show these columns in the ledger table. Default: all." |
| Default | all shown |
| Range and units | the ten and seven columns; Item always stays |
| Scope | profile |
| Placement | General > Interface, a new section *Columns* |
| Hot path | hot: the visible list is resolved once per change. Perf: `scrollBind`, `ledgerFirstOpen` |
| Apply | live |
| Stored key | new, `settings.hiddenColumns` and `settings.hiddenSessionColumns` |
| Test | the default list is today's; a hidden column leaves the header, the row and the minimum width |
| Smoke | untick a column with the window open, then sort and group by it |
| Clients | both |
| Follow-ups | needs a rule for a view saved with a hidden column as its sort or group |

### D-7: the fixed-by-design register (`SETTINGS:gap:docs/settings-panel.md:fixed-by-design`)

Findings SC-4 to SC-8. Recommended: **fixed**: add the 14 rows of the draft below to `docs/settings-panel.md` under `## Fixed by design`. Documents only. The owner may pull any single row out and ask for a setting instead.

## Standards check

- Tab count stays at eight, the ceiling of options-ui-§13. *Interface* would have two sections, the first with eight rows, inside options-ui-§34.
- *Master controls* first, then *Window*, *Skin* and *Keybindings* last: unchanged (options-ui-§15, §24, §20).
- No section repeats its tab's name (options-ui-§7).
- New rows default to today's values (options-ui-§26) and are cached for the row paint (options-ui-§29).
- No page is added. The General page's Defaults button would also reset the three new rows.
- No deviation is needed.

## Trade-offs

- **A row against the register.** The session window's closing and the Insights limits could be settings. Each has a fuller view one click away on History, so the register fits, with a trigger that brings them back.
- **One height or two.** One *Row height (px)* for both tables keeps them reading alike, as the row tints already do.
- **An *Advanced* tab.** The strip is at its ceiling and nothing proposed is a fine knob, so none is added.
- **Test churn.** The rename moves two assertions in `tests/test_schema.lua` and the smoke rows PANEL-7, PANEL-32 and SIM's step delay row, which would owe a new sign-off.

## Mockups

Interface as it would draw with D-2, D-4 and D-5:

```
Ledger and session windows
  [x] Show session window
  Row stripe opacity  [ 8% ]          Row hover opacity  [ 16% ]
  [x] Use the skin's stripe opacity   [x] Use the skin's hover opacity
  Row height (px)  [ 18 ]   (new)
  Date format  [ 11-Jul-2026 ] (new)  Time format  [ 24-hour ] (new)
Simulator
  Simulation step delay (seconds)  [ 1.0 ]
```

Row height in a table area 360 px tall: 14 px shows 25 rows, 18 px (today) 20 and 28 px 12.

## Fixed-by-design draft

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Column widths, the gap between columns, header height | modules/LedgerTable.lua:12 to 14, modules/SessionWindow.lua:27 to 32 | 8 px gap, 20 px header, 150 px item column | Geometry inside a complex window; the item column takes the spare width. | A player reports a cut-off cell that widening the window does not cure. | `pending` |
| Toolbar, tab and title bar sizes | modules/Browser.lua:46 to 55, modules/Browser_Chrome.lua:55 | fixed layout | Geometry inside a complex window. | The toolbar gains a control that does not fit. | `pending` |
| Smallest window sizes | modules/Browser.lua:27, modules/SessionWindow.lua:43 | 440 px and 200 px high | Below these the toolbar and columns overlap. The player sets any larger size by dragging. | The windows gain a compact mode. | `pending` |
| Insights card and chart layout | modules/Insights.lua:22, modules/InsightsWidgets.lua:42 | four cards across | Geometry inside a complex window. | A card or chart is added that does not fit the grid. | `pending` |
| How much Insights draws | modules/Insights.lua:20, :21; modules/InsightsWidgets.lua:46, :48 | 12 bars, 10 list rows, 60 days, 9 segments | Each cap keeps its chart inside its section; the History tab holds every row. | A player asks to see past the last bar. | `pending` |
| Session window closes with the bank | modules/SessionWindow.lua:148 | closes and forgets its list | The list is one bank visit by definition; the same movements stay on the History tab. | A player asks to read a visit after leaving the bank. | `pending` |
| Tab the ledger opens on after a login | modules/Browser.lua:74 | History, then the last one used | A start tab would override the last tab used, which the window already remembers for the session. | The window gains a third tab. | `pending` |
| Row tooltip and its hint line | modules/LedgerTable.lua:700 | item tooltip, then one hint line | The hint is the only place the table names its right-click menu. | The menu gets a visible button. | `pending` |
| Row menu size | modules/LedgerTable.lua:1099 | 18 px rows, 160 px wide | Geometry sized to its own labels. | A label no longer fits. | `pending` |
| Search suggestions | modules/Browser.lua:539 | 8 | Geometry: the list hangs over the table and has no scroll bar. | The suggestion list gains a scroll bar. | `pending` |
| Export columns and date form | modules/Export.lua:32 | fixed | A spreadsheet built on one export has to read the next. | The export gains a format choice. | `pending` |
| Window layer | core/Constants.lua:192 | high | A lower layer would put the ledger under the bags and the bank window it is read beside. | The game moves its bank window to another layer. | `pending` |
| Login timings | core/BankLedger.lua:353, :389; core/Constants.lua:217, :218 | clean-up 5 s (1 s after combat), skin picker 2 s, 40 item names in 10 s | No player meaning: they keep work out of the login and combat frames. | Login work shows up in a performance report. | `pending` |
| Bank read timings | modules/Ledger.lua:474, :476, :713, :863 | 6 s, 0.5 s, 6 s, 0.35 s | A shorter wait would lose or invent movements when the server answers late. | The game reports when a bank has finished loading. | `pending` |
