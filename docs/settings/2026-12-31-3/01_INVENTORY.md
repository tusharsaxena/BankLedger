# Settings review inventory: Ka0s Bank Ledger, 2026-12-31, third pass

- **Addon:** Ka0s Bank Ledger 2.2.0 at `a11278f`, branch `feat/2026-12-30-pre-release`
- **Standard:** v2.154.0
- **Vendored LibKa0s:** v1.152.0, test kit 84
- **Clients:** Retail (120107) and WoW Forever (16001). A row or element is the same on both unless it says otherwise.
- **Follows:** `docs/settings/2026-12-31-2/`, closed the same day with nothing to build.
- **Read again:** the Lua that changed since `07b584e`, which is the window titles of the session window, the Export dialog and its copy window (`modules/SessionWindow.lua`, `modules/Export.lua`, `modules/Browser.lua`), and every row whose words name one of those windows. No file under `settings/`, `core/`, `locales/` or `libs/` changed, so the rows are carried from the last inventory. Every line cited below was checked against today's files, and the ones that had drifted were corrected.
- **Read of the standard:** v2.154.0, the version the last pass read.

## Rows

One page, General, with a tab strip of eight. Profiles is the library's page.

| Page | Tab | Section | Path | Type | Label | Chars | Tooltip | Default | min/max/step | Flags | Composed by | Read by | Surface |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| General | Master controls |  | `settings.enabled` | bool | Enable Bank Ledger | 18 | Turn the addon off without unloading it. Default: on. | true |  |  | `O.MasterControls` | core/Util.lua, core/BankLedger.lua | whole addon |
| General | Master controls |  | `settings.visibility` | string | General visibility | 18 | When this addon's display is shown at all. Default: Always. | always |  |  | `O.MasterControls` | core/Util.lua, core/BankLedger.lua | whole addon |
| General | Master controls |  | `settings.windowScale` | number | Master scale | 12 | Scales the whole addon's display. Default: 1. | 1 | 0.5/2/0.05 |  | `O.MasterControls` | core/Util.lua, core/BankLedger.lua | whole addon |
| General | Master controls |  | `settings.alpha` | number | Master opacity | 14 | Opacity of the whole addon's display. Default: 100%. | 1 | 0.1/1/0.05 |  | `O.MasterControls` | core/Util.lua, core/BankLedger.lua | whole addon |
| General | Master controls |  | `settings.locked` | bool | Lock frame | 10 | Stop the frame being dragged or resized. Covers the ledger, session and export windows. Default: off. | false |  |  | `O.MasterControls` | core/Util.lua, core/BankLedger.lua | whole addon |
| General | Master controls |  | `state.debugConsole` | bool | Debug console | 13 | Show this session's developer log window. Default: off. | false |  | sess=true | `O.MasterControls` | core/Util.lua, core/BankLedger.lua | whole addon |
| General | Master controls |  | `minimap.shown` | bool | Minimap button | 14 | Show this addon's button on the minimap. Default: on. | true |  |  | `O.MasterControls` | core/Util.lua, core/BankLedger.lua | whole addon |
| General | Master controls |  | `state.testMode` | bool | Test mode | 9 | Show placeholder content, so the display can be seen and placed without waiting for the real thing. Here it opens the ledger window on a sample ledger, and your real ledger is untouched. Combat ends it. The same as /bl test. To place the session window, use /bl session. Default: off. | false |  | sess=true | `O.MasterControls` | core/Util.lua, core/BankLedger.lua | whole addon |
| General | Master controls |  | `state.sim` | bool | Sim mode | 8 | Run the addon's simulation, the same as its sim slash command, so the display plays scripted data. Untick it to stop the simulation. Session state: a reload ends it. The same as /bl sim: ticked while the sim panel is open or a simulation runs. Ticking opens the panel, where you start a scenario; unticking stops a running one and closes the panel. Combat and a real bank visit end a simulation, and test mode must be off to start one. Default: off. | false |  | sess=true | `O.MasterControls` | core/Util.lua, core/BankLedger.lua | whole addon |
| General | Capture | Items and gold | `settings.trackItems` | bool | Record items | 12 | Record items moving between your bags and a bank. Default: on. | true |  |  | host | modules/Ledger.lua:67 | what is recorded |
| General | Capture | Items and gold | `settings.qualityThreshold` | number | Minimum quality | 15 | Only record items at or above this quality. Gold is not affected. Items on General > Filters > Whitelist are always recorded. Default: Poor and above. Needs Record items. | 0 |  | dis=fn | host | modules/Ledger.lua:69 | what is recorded |
| General | Capture | Items and gold | `settings.trackMoney` | bool | Record gold | 11 | Record gold deposited to or withdrawn from the guild and warband banks. The character bank has no gold slot, so it is never counted. Default: on. (Forever names the guild bank alone.) | true |  |  | host | modules/Ledger.lua:68 | what is recorded |
| General | Capture | Banks to record | `settings.excludedStores` | table | Record movements to and from | 28 | Record movements to and from this bank. Unticking it leaves the other banks alone. Default: on. (Drawn on each bank box.) | {} |  | skip=true | host | modules/Ledger.lua:70 | what is recorded |
| General | Filters |  | none (renderer-only) | n/a | Filters | 7 | The item ids that are never recorded, and the ones that always are. | n/a |  | skip=true | host | modules/Filters.lua | what is recorded |
| General | Interface | Ledger and session windows | `settings.showSessionWindow` | bool | Show session window | 19 | Show the Current Banking Session window while you are at a bank, listing what you move. Turning it off never stops recording. Default: on. | true |  | solo=true | host | modules/SessionWindow.lua | session window |
| General | Interface | Ledger and session windows | `settings.rowStripeAlpha` | number | Row stripe opacity | 18 | Opacity of the tint on every second row of the ledger and session tables. 0% turns it off. Untick Use the skin's stripe opacity to set it. Default: the skin's opacity. | 0.08 (follows the skin) | 0/0.3/0.01 | pct=true, dis=settings.rowStripeAlphaFromSkin | host | core/Util.lua:291 (RowTintAlpha) | ledger and session tables |
| General | Interface | Ledger and session windows | `settings.rowHoverAlpha` | number | Row hover opacity | 17 | Opacity of the highlight on the row under your cursor in the ledger and session tables. 0% turns it off. Untick Use the skin's hover opacity to set it. Default: the skin's opacity. | 0.16 (follows the skin) | 0/0.4/0.01 | pct=true, dis=settings.rowHoverAlphaFromSkin | host | core/Util.lua:291 (RowTintAlpha) | ledger and session tables |
| General | Interface | Ledger and session windows | `settings.rowStripeAlphaFromSkin` | bool | Use the skin's stripe opacity | 29 | Band every second row as strongly as the skin does. Untick it to set Row stripe opacity yourself. Default: on. | true |  |  | host | core/Util.lua:291 (RowTintAlpha) | ledger and session tables |
| General | Interface | Ledger and session windows | `settings.rowHoverAlphaFromSkin` | bool | Use the skin's hover opacity | 28 | Highlight the row under your cursor as strongly as the skin does. Untick it to set Row hover opacity yourself. Default: on. | true |  |  | host | core/Util.lua:291 (RowTintAlpha) | ledger and session tables |
| General | Interface | Ledger and session windows | `settings.rowHeight` | number | Row height (px) | 15 | Height of one row in the ledger and session tables, in pixels. Lower fits more on screen. Default: 18 px. | 18 | 14/28/1 | solo=true | host | core/Util.lua:415 | ledger and session tables |
| General | Interface | Ledger and session windows | `settings.dateFormat` | string | Date format | 11 | How dates are written in the ledger window. The export keeps its own form. Default: 11-Jul-2026. | dd-mmm-yyyy | four choices |  | host | core/Util.lua:32 | ledger table, Insights dates |
| General | Interface | Ledger and session windows | `settings.timeFormat` | string | Time format | 11 | How times are written in the ledger window. The export keeps its own form. Default: 24-hour. | 24h | two choices |  | host | core/Util.lua:27 | ledger table, Insights hours |
| General | Interface | Simulator | `settings.sim.stepDelay` | number | Simulation step delay (seconds) | 31 | Paces /bl sim: how many seconds the simulator waits between steps as it plays. A step that needs the ledger to settle can wait longer. A change takes effect from the next step. Default: 1 second. | 1 | 0.5/10/0.5 |  | host | modules/Sim.lua (Host.StepDelay) | simulator |
| General | History |  | `settings.retentionDays` | number | Keep history for | 16 | Account-wide: shared by every profile. Movements older than this are deleted automatically. Always keeps everything. Default: 90 days. | 90 |  |  | host | core/Database.lua (PruneOld) | stored history |
| General | Window |  | `settings.fade` | bool | Fade windows and displays | 25 | Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once. Default: on. | true |  |  | `O.FadeRows` | core/Util.lua, LibKa0s Widgets | every window |
| General | Window |  | `settings.fadeIn` | number | Fade-in duration (s) | 20 | How long a window or display takes to fade in, in seconds. 0 shows it at once. Default: 0.2 seconds. | 0.2 | 0/1/0.05 | dis=fn | `O.FadeRows` | core/Util.lua, LibKa0s Widgets | every window |
| General | Window |  | `settings.fadeOut` | number | Fade-out duration (s) | 21 | How long a window or display takes to fade out, in seconds. 0 hides it at once. Default: 0.2 seconds. | 0.2 | 0/1/0.05 | dis=fn | `O.FadeRows` | core/Util.lua, LibKa0s Widgets | every window |
| General | Window |  | `settings.toolScale` | number | Tool window scale | 17 | Scales this addon's debug console, copy, export, simulator and skin picker windows. Separate from Master scale. Default: 1. | 1 | 0.5/2/0.05 |  | `O.FadeRows` | core/Util.lua, LibKa0s Widgets | every window |
| General | Skin (`Appearance`) |  | `settings.appearance.source` | string | Skin source | 11 | Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI. | ka0s |  | skip=true | host row, drawn by `O.AppearanceTab` | core/SkinSetup.lua | every surface |
| General | Skin (`Appearance`) |  | `settings.appearance.skin` | string | Skin | 4 | The Ka0s skin this addon wears. Changes every window and panel right away. | ka0s (Retail), forever (Forever) |  | skip=true | host row, drawn by `O.AppearanceTab` | core/SkinSetup.lua | every surface |
| General | Skin (`Appearance`) |  | `settings.appearance.ignorePanel` | bool | Ignore settings panel | 21 | Keep this addon's settings panel in the game's own look. Its windows still wear the skin. | true |  | skip=true | host row, drawn by `O.AppearanceTab` | core/SkinSetup.lua | every surface |
| General | Skin (`Appearance`) |  | `settings.appearance.ignoreFonts` | bool | Ignore fonts | 12 | Keep every font in this addon as the game draws it. The skin still colors the text. | false |  | skip=true | host row, drawn by `O.AppearanceTab` | core/SkinSetup.lua | every surface |
| General | Skin (`Appearance`) |  | `settings.appearance.font` | string | Font | 4 | The font this addon's text uses, over the skin's own. Empty keeps the skin's. | empty (the skin's) |  | skip=true | host row, drawn by `O.AppearanceTab` | core/SkinSetup.lua | every surface |
| General | Skin (`Appearance`) |  | `settings.appearance.texture` | string | Texture | 7 | The texture this addon's bars use, over the skin's own. Empty keeps the skin's. | empty (the skin's) |  | skip=true | host row, drawn by `O.AppearanceTab` | core/SkinSetup.lua | every surface |
| General | Skin (`Appearance`) |  | `settings.appearance.outline` | string | Font outline | 12 | Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere. | hud |  | skip=true | host row, drawn by `O.AppearanceTab` | core/SkinSetup.lua | every surface |
| General | Skin (`Appearance`) |  | `settings.appearance.pickerSeen` | bool | Skin picker seen | 16 | Whether the first-run skin picker was closed on this profile. | false |  | skip=true | host row, drawn by `O.AppearanceTab` | core/SkinSetup.lua | every surface |

Controls with no row: the Filters lists with **Clear all…**, the storage read-out and **Purge history…** on History, **Reset position** and **Reset all settings** on Master controls, and the whole of Keybindings.

## Elements

| Element | Where | Today | Control |
|---|---|---|---|
| Ledger window: open and close | modules/Browser.lua | launcher, `/bl show`, key binding | /: and `K` |
| Ledger window size and position | modules/Browser.lua:27 | 660 high, 440 minimum; dragged by the player, saved | `R:` *Reset position* |
| Windows: scale and opacity | core/Util.lua | 100%, 100% | `R:settings.windowScale`, `R:settings.alpha` |
| Windows: lock | core/Util.lua | off | `R:settings.locked` |
| Windows: when they may show | core/Util.lua:657 | Always | `R:settings.visibility` |
| Windows: fade | LibKa0s Widgets | on, 0.2 s, 0.2 s | `R:settings.fade*` |
| Tool windows: scale | LibKa0s Widgets | 1 | `R:settings.toolScale` |
| Windows: colors, borders, fonts, bar texture | core/SkinSetup.lua | the skin | `T:` tokens and `R:settings.appearance.*` |
| Store, quality and class colors | core/Constants.lua | fixed meanings | `K` |
| Session window: shown at a bank | modules/SessionWindow.lua | on | `R:settings.showSessionWindow` |
| Session window size and position | modules/SessionWindow.lua:42 | 320 high, 200 minimum; dragged by the player, saved | `R:` *Reset position* |
| Window titles: session window, Export dialog, copy window | modules/SessionWindow.lua:32, modules/Export.lua:289 | *Bank Ledger*, a middle dot, then the view | `K` |
| Row stripe and row hover opacity | core/Util.lua:291 | the skin's | `R:settings.row*Alpha` with a companion, `hot` |
| Date and time as written in the table and the Insights range | core/Util.lua:32, core/Util.lua:27 | 11-Jul-2026 and 18:30 | `R:settings.dateFormat`, `R:settings.timeFormat`, `hot` |
| Dates and hours on the Insights charts, in their hover texts and on the *Busiest day* card | core/Util.lua (DayText, ShortDay, HourText) | 7/11, 11-Jul-2026 and 18:00 | `R:settings.dateFormat`, `R:settings.timeFormat` |
| Ledger table columns | modules/LedgerTable.lua:69 | ten, all shown | `—`, `hot`, ruled *later* |
| Session table columns | modules/SessionWindow.lua:39 | seven, all shown | `—`, `hot`, ruled *later* |
| Table row height | core/Util.lua:415 | 18 px | `R:settings.rowHeight`, `hot` |
| Column widths, gaps, header height | modules/LedgerTable.lua:11 to 13 | 8 px gap, 20 px header, 150 px item column | `F:` |
| Row tooltip and its hint line | modules/LedgerTable.lua:704 | item tooltip and one hint line | `F:` |
| Row menu | modules/LedgerTable.lua:1105 | 18 px rows, 160 px wide, four actions | `F:` |
| Toolbar, tabs, title bar, close control | modules/Browser.lua:24 to 57 | fixed layout | `F:` |
| Insights: how many bars and list rows | modules/Insights.lua:20, :21; modules/InsightsWidgets.lua:46, :48 | 12 bars, 10 list rows, 60 days, 9 segments | `F:` |
| Insights: cards, sections and chart geometry | modules/Insights.lua:22, modules/InsightsWidgets.lua:49 | all sections, fixed layout | `F:` |
| Minimap button | core/LauncherSetup.lua | on | `R:minimap.shown` |
| Settings panel look | core/SkinSetup.lua | the game's own | `R:settings.appearance.ignorePanel` |

## Knobs

| Element | Where | Today | Control |
|---|---|---|---|
| Addon on or off | core/BankLedger.lua | on | `R:settings.enabled` |
| Record items, record gold | modules/Ledger.lua:67 | on, on | `R:`, `hot` |
| Minimum quality | modules/Ledger.lua:69 | Poor | `R:`, `hot` |
| Banks recorded | modules/Ledger.lua:70 | all | `R:`, `hot` |
| Blacklist and whitelist | modules/Filters.lua | empty | `R:` id lists, `hot` |
| How long history is kept | core/Constants.lua:255 | 90 days | `R:settings.retentionDays` |
| Filter, group, sort, saved view | modules/Browser.lua | the player's, in the window | control in the window |
| Simulator pace | modules/Sim.lua | 1 s | `R:settings.sim.stepDelay` |
| Key bindings | core/LauncherSetup.lua, settings/Panel.lua | unbound | Keybindings tab |
| Tab the ledger opens on | modules/Browser.lua:75 | History after a login, then the last one used | `F:` |
| Session window closes with the bank | modules/SessionWindow.lua:149 | closes and forgets its list | `F:` |
| Search suggestions | modules/Browser.lua:539 | 8 | `F:` |
| Login clean-up delay | core/BankLedger.lua:353 | 5 s, or 1 s after combat | `F:` |
| Skin picker delay after login | core/BankLedger.lua:389 | 2 s | `F:` |
| Bank settle and ready limits | modules/Ledger.lua:474, :476, :739, :890 | 6 s, 0.5 s, 6 s, 0.35 s | `F:` |
| Login item-name backfill | core/Constants.lua:217, :218 | 40 items, 10 s | `F:` |
| Export columns and format | modules/Export.lua:32 | fixed columns, fixed date and time forms | `F:` |
| Window layer | core/Constants.lua:192 | high | `F:` |

`R:` is a settings row, `T:` a skin token, `K` a fixed meaning or a key binding, `/:` a slash command, `F:` a row of the register in `docs/settings-panel.md` and `—` no control. `hot` means the value is read for every row painted or every item moved.

## Density

| Tab | Rows | Sections |
|---|---|---|
| Master controls | 9 | 1 |
| Capture | 4 | Items and gold 3, Banks to record 1 (three boxes on Retail, two on Forever) |
| Filters | 1, renderer-only | 1 |
| Interface | 9 | Ledger and session windows 8, Simulator 1 |
| History | 1 | 1 |
| Window | 4 | 1 |
| Skin | 8, drawn by the library | the library's |
| Keybindings | the library's | 1 |

No section is near the ceiling of 12 rows, no tab near 6 sections. The longest label is 31 characters against a budget of 40.

## Renderer rules (LibKa0s v1.152.0)

- Tabs follow the order in which `group` first appears in `S:PageRows()`. A host tab with the same key takes that place.
- A section heading is drawn each time `subgroup` changes, so a section has to be one unbroken run of rows.
- A `skipRender` row still opens its heading. The `afterGroup` hook draws below the last row of the group.
- The library adds "Default: ..." to the rows its composers make. A host row says its own default or none.
- `disabledIf` takes a path or a function. A path grays the row while that setting is on.

## Baseline

| Check | Result |
|---|---|
| `luacheck` | 0 warnings, 0 errors, 147 files |
| Suite, Retail | 2087 passed, 0 failed, 4 skipped |
| Suite, Forever | 2065 passed, 0 failed, 26 skipped |
| `tests/perf.lua` | 38 checks, 0 over |
