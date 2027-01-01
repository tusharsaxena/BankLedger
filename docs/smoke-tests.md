# Smoke tests — Ka0s Bank Ledger

These are the in-client checks the headless suite cannot make: real frames, real bank UIs, real taint,
real SavedVariables files. Run them before a release, from a clean `/reload`, on a character with a
character bank, a warband bank and a guild bank. Turn logging on (`/bl debug on`) only where a step
says so. Each check says what to do and what must happen; anything that does not match is a bug, not a
tolerance. Record the outcome on the check's `Result:` line (pass, or what you saw instead). IDs are
`<THEME>-<n>` and stay stable: a new check takes the next free number in its theme, and a retired one
leaves its number unused.

Bank Ledger ships on Retail and WoW Forever. The checks outside the [WoW Forever](#wow-forever)
section were written and run on Retail; FOREVER-15 says how they run on Forever, and FOREVER-16 to
FOREVER-19 are the Retail regression checks for the port's two Retail changes (ruling R8).

## Index

| ID range | Theme | What it covers |
|---|---|---|
| INSTALL-1 – 10 | Install and load | Clean login, version, the minimap launcher and its menu, the migration ladder on a real store |
| SLASH-1 – 12 | Slash commands | Bare `/bl`, help, the panel/CLI round trip, verbs while disabled, the Show window key binding, its own Keybindings section and the General > Keybindings tab, `/bl skin`, the top-level `/bl probe` and its report |
| PANEL-1 – 45 | Settings panel | Landing page, General's tabs, the Window tab, Master controls, row tints, slash repaint, the full reset, the item 020 layout, the row tint opacities on the skin and a moved slider kept, each note's row gap, the windows Tool window scale's tooltip names, the tables' row height, the date and time forms |
| PROFILE-1 – 14 | Profiles | The Profiles page, the schema v3 lift, retention staying account-wide, the `/bl profile` verb |
| STATE-1 – 14 | Enable, stand-down, lock | Disabled means not running, re-enable, Lock frame, General visibility, the ledger window's lock mark, `/bl lock` and `/bl unlock`, the lock mark's face swapped through the library, the locked ledger and session windows hiding their resize grips |
| COMBAT-1 – 10 | Combat | The panel in combat, test mode and visibility on combat edges, diagnostics in combat, the visibility rule acting at the pull itself |
| CAPT-1 – 22 | Capture and retention | What becomes a ledger row at each store, gold, guild arming, the uncached refusal, the login backfill, retention, purge, the dispatch-table and idle-seam regressions |
| LEDG-1 – 92 | History window | Window, filter bar, saved views, row menu, test mode, export and copy window, marks, dropdown menus, the resize grip, search suggestions, per-tab views, the search box's focus line, the test-mode strip, one strip per mode and no badge beside it, which window is on top, the row menu's dismissal, the strip docked under the title bar, the library footer, the settings mark on the ledger window and the export dialog's close alone, where the row, header, filter-bar and strip tooltips open, the sample ledger's sample characters, the Character dropdown's selected color, a late-filling item tooltip kept on screen, a leave that hides only its own tooltip, the row menu kept on screen, the placeholders' real items, a gold amount too wide for its cell, the window folded to its title bar, the folded window's mode word through a simulation, test mode and combat, the window and the Export dialog fading in and out, the folded mode word as the fold's own, test mode and the skin preview opening it with a fade, the title bars reading the bare name, the search box's clear mark |
| INS-1 – 26 | Insights | Cards, charts, companions, the heatmap, Top Of The List, the GOLD block, live updates, every tip beside the window, the cards in the figure-box look |
| FILT-1 – 15 | Filter lists | Blacklist and whitelist, the add box and its dropdown, the two-column grid |
| SESS-1 – 25 | Session window | The Current Banking Session window at every store, its resize grip, the simulation strip, raising it over the ledger window, the strip docked under the title bar, its settings mark, where its tooltips open, the preview's sample strip, the preview overflowing the window, the preview's sample "you", the window folded to its title bar, the folded window opened by the preview or a simulation, the window fading in and out, the folded mode word as the fold's own |
| DIAG-1 – 39 | Debug and diagnostics | The console, its chrome, the addon's dumps, the diagnostics report, resizing the console and its copy windows, debug coverage, the Diagnostics link, diagnostics turning logging on, the library's own lines (slash refusals, Lifecycle edges), the identity header, a report's one chat pointer, the console folded to its title bar, the library's windows following the Window tab, the names in a held change's lines, the excluded stores and list changes by name with the view in the report, the skin picker's lines |
| SIM-1 – 20 | Simulator | `/bl sim`: the four scenarios, the start refusals, what stops it, the step panel, purge and test mode refused during it, the 12.1.5 warband event check, the step delay, auto-play, no stall on a refused item, the idle panel's real item names, the Master controls Sim mode box, the box following the step panel, every start showing the step panel, the panel pinned for the whole session, the sample "you", the windows fading in and out |
| SKIN-1 – 49 | Skins | Ka0s Default and what changed on it, the Skin tab, each skin live on every window, the close control, the row bands, game colors, the tool windows, the settings pages, fonts and the font and texture overrides, EllesmereUI on and off, the copy, profiles, combat, tooltips, the first-run skin picker, the Font outline, From skin flags, width parity, characters every face draws, the overrides reset on a skin change, the skin paints the media rows, the sort arrow, a stored pick of the deleted Friz, a picker list closing on a click outside it, Ka0s Default's gold title band, no line under any window's title, the library's HUD icon edge leaving the windows alone, round 5's darker band and the skin list closing on an outside press, each header on its band, the round 6 picker loading, the picker's test-mode preview, the Minimum quality labels on a skinned page |
| DEGRADED-1 – 18 | Library-absent install | `libs/LibKa0s` renamed aside: fallbacks, refusals, restore, the fallback resize grip, the TEST MODE badge as the only marker, the fallback grip over the rows, today's look without the skin engine, a report streamed to chat, the fallback grip following Lock frame |
| FOREVER-1 – 19 | WoW Forever | The WoW Forever port on the Forever client: the clean install, no Warband Bank in the settings, copy, simulator, test mode or session preview, the character bank, the keyring, no phantom rows while the bank loads, socketed bags ignored, two-word names, the default skin, the Forever Wowhead links, the simulator's bank, the guild bank, the probe verbs, running the rest of the file there; the R8 Retail regression checks: a normal visit, a warband-only banker, a second visit, gold in coins |
| LOC-1 – 5 | Non-English client | Localized type strings, the CSV contract, sort and search, quality names |

## Before you start

- Error display on: `/console scriptErrors 1`. Every check assumes it.
- A character with a character bank, the warband bank and a guild bank it can deposit to, some gold,
  and a few movements already recorded (so History, Insights and the session window have rows).
- A training dummy nearby for the COMBAT checks and the combat halves of others.
- A second Ka0s addon installed, for DIAG-11, DIAG-24 and PANEL-4 (Ka0s Loot History for PANEL-4,
  SKIN-15 and SKIN-26, since it uses skins too).
- EllesmereUI installed, for SKIN-12 to SKIN-14 (the rest of SKIN runs with it disabled or absent).
- Back up `WTF/` before INSTALL-8 and PROFILE-14: both edit or replace a real SavedVariables file.
- For DEGRADED, first run `/bl list` on the healthy install and keep the output for DEGRADED-11. Then
  quit the game and rename `Interface/AddOns/BankLedger/libs/LibKa0s` to `libs/LibKa0s.off`;
  DEGRADED-11 renames it back. A repo left in that state passes its own gate and ships broken.

## INSTALL

- **INSTALL-1. Clean login.** Enable the addon and log in → zero Lua errors. A nil-index in
  `core/Constants.lua` means `core\ItemSetup.lua` slipped below `core\Constants.lua` in the TOC. Result: pass (owner-marked 2026-10-10)
- **INSTALL-2. Version.** `/bl version` → one line, `[BL] v<version>` with the tag in cyan, the
  version the TOC's `## Version` line carries. Result: pass (owner-marked 2026-10-10)
- **INSTALL-3. The minimap button.** Look at the minimap and at the AddOns list → the button wears the
  addon's own logo, not a Blizzard bag icon (`launcher-§4`), and the same art sits beside Ka0s Bank
  Ledger in the AddOns list. Hover it → `Ka0s Bank Ledger  v<version>`, `Enabled: Yes`, `Locked: No`,
  `Test mode: Off`, the movement count, then `Left-click: Open settings` and
  `Right-click: Options menu`. Result: pass (owner-marked 2026-10-10)
- **INSTALL-4. Left-click.** Left-click the button → the settings panel opens on its landing page
  (`launcher-§2`); the ledger window does not toggle. Result: pass (owner-marked 2026-10-10)
- **INSTALL-5. The options menu.** Right-click the button → a menu titled Ka0s Bank Ledger with five
  checkboxes in this order: Enabled (ticked), Locked, Test mode, Sim mode, Show window; then two plain
  entries, Open settings and Open skin selector. Click Show window → the
  ledger opens exactly as `/bl toggle` opens it, and on the next right-click Show window is ticked.
  Click Show window again → the ledger closes. The menu closes after every click. Result: pass (the owner's word, 2027-01-01)
- **INSTALL-6. Menu entries echo their verbs.** In the menu click Test mode → chat prints
  `test mode on` and the ledger shows the sample. Click Locked → chat prints `settings.locked = true`,
  the ledger can no longer be dragged and Master controls' *Lock frame* is ticked. Click each again →
  both undo. Result: pass (owner-marked 2026-10-10)
- **INSTALL-7. Broker displays.** With Titan Panel, ElvUI data texts or Bazooka installed → Ka0s Bank
  Ledger is in its plugin list with the same icon, and its clicks do the same two things (one object
  registered twice). Result: pass (owner-marked 2026-10-10)
- **INSTALL-8. The migration ladder runs on a real store.** Copy
  `WTF/Account/<ACCOUNT>/SavedVariables/BankLedger.lua` somewhere safe. Edit the file: delete the
  `["schemaVersion"] = 9,` line under `["global"]` and add `["vendorPrice"] = 20,` to one ledger entry
  (note which). Log in → zero Lua errors, and `/bl debug diagnostics` → its `[State]` section reads
  `schema stored=9 code=9`. **Fail:** `stored=0`, the default showing through because the ladder did
  not run. Do not look for a `[Migrate]` line: the ladder runs in `addon:OnInitialize`, before any
  slash command can turn logging on, and logging is off at every login, so the line never reaches a
  client's console. The stamp alone cannot tell a walked store from one left alone; INSTALL-9 reads
  what the walk did from the file. Result:
- **INSTALL-9. The walk shows in the file, and the stamp survives a logout.** After INSTALL-8, exit to
  desktop (the strip runs on `PLAYER_LOGOUT`) and reopen the file → `["schemaVersion"] = 9,` is under
  `["global"]`, the planted `vendorPrice` key is gone from the entry you noted, and the settings still
  sit under `["profiles"]` (on a store already at v9 no profile holds a retention window or a
  single `savedView`, so the v3, v4 and v5 steps find nothing to move). One setting can change: if
  *Keep history for* was set to 30 days, it reads 90 now, because the v9 step cannot tell a 30 you
  picked from the old default. **Fail:** `vendorPrice` still there (the v2 step did not run),
  or the stamp missing again, meaning something declared a default equal to a real version
  (`savedvariables-§1`). Result:
- **INSTALL-10. A stamped store is left alone.** After INSTALL-9, log back in. `/bl debug on`, open the
  console. On the Profiles page create a profile (any name), then choose `Default` again → two
  `[Profile] switched to profile '…'` lines and no `[Migrate]` line. Every profile event re-runs the
  ladder (`NS.OnProfileEvent`), so this is the one place a client can watch it run with logging on,
  and on a stamped store it does nothing. Delete the extra profile, `/bl debug off`. Result: pass (owner-marked 2026-10-10)

## SLASH

- **SLASH-1. Bare `/bl`, config and help.** `/bl config` → the panel opens with the addon's entry
  already in the list. Close it, type `/bl` alone → the same landing page, not General, and nothing in
  chat. `/bl help` → the command list prints instead. Result: pass (owner-marked 2026-10-10)
- **SLASH-2. Panel and CLI read one value.** Toggle a checkbox on General, then `/bl list` → the value
  matches. `/bl set settings.trackMoney false`, reopen the panel → *Record gold* is unticked. Set it
  back. Rewritten 2026-10-24 (item 020). Result: pass (owner, 2026-10-24)
- **SLASH-3. Live verbs answer while disabled.** Disable the addon (`/bl disable`). `/bl` alone opens
  the panel. `/bl version`, `/bl list`, `/bl get settings.qualityThreshold`,
  `/bl set settings.qualityThreshold 3`, `/bl reset settings.qualityThreshold` all answer normally.
  `/bl help` prints the whole index with the refusal line under its header. `/bl wibble` answers
  `unknown command 'wibble'`, then that same index, refusal line included; never the refusal line
  alone. `/bl perf` answers the same way (reserved, but this addon registers no `perf` verb).
  Re-enable. Result: pass (owner-marked 2026-10-10)
- **SLASH-4. Feature verbs are refused once.** Disabled, run `/bl show`, `/bl toggle`, `/bl test`,
  `/bl purge` → each prints exactly one line, `Ka0s Bank Ledger is disabled — enable it with
  /bl enable` with the command in gold, and does nothing else; `/bl purge` raises no confirm dialog.
  Re-enable. Result: pass (owner-marked 2026-10-10)
- **SLASH-5. The Show window key binding.** Esc → Options → Key Bindings → AddOns → *Ka0s Bank
  Ledger* lists **Toggle the ledger window** with no key bound. Bind one, close the menu, then press
  it → the ledger window opens; press again → it closes. Each press toggles exactly once. Added
  2026-10-22 (`launcher-§6`, LibKa0s#58). Result: pass (owner-marked 2026-10-23). The path and the
  label moved on 2026-10-24 (item 015): SLASH-8 checks the new section.
- **SLASH-6. The key refuses while disabled.** `/bl disable`, then press the bound key → exactly one
  line, `Ka0s Bank Ledger is disabled — enable it with /bl enable` (the same line `/bl toggle` prints),
  and the window does not open. `/bl enable`, press it → the window opens again. Added 2026-10-22
  (`launcher-§6`). Result: pass (owner-marked 2026-10-23)
- **SLASH-7. The key works in combat.** Enter combat (a training dummy), press the bound key → the
  ledger window opens and a second press closes it, with no taint or blocked-action error. Added
  2026-10-22 (`launcher-§6`). Result: pass (owner-marked 2026-10-23)
- **SLASH-8. Its own Keybindings section** (SM-BL-KB1). Esc → Options → Keybindings → scroll past
  Blizzard's sections → a section titled **Ka0s Bank Ledger** holds **Toggle ledger window**, with no
  blank spacer row above it, and the AddOns section no longer lists it. A key bound before this
  change is still bound. Added 2026-10-24 (item 015, `launcher-§6` v2.88.0). Result: pass (owner, 2026-10-24)
- **SLASH-9. The General > Keybindings tab syncs both ways** (SM-BL-KB2, SM-BL-RV3). `/bl config` →
  General → the strip's last tab is **Keybindings**: the intro line, one row **Toggle ledger window**
  with one **key button** and **Clear** (no second key slot), and *Saved for: all characters*. Click
  the key button, press a key → it shows on the button, the outcome line reads *Key bound.*, and the
  key toggles the ledger window; open Options → Keybindings → Ka0s Bank Ledger → the same key. Change
  it there, come back to the tab → the new key. Set a second key there (the page's second column),
  come back → the button reads `<key> +1`, and hovering it shows a tooltip naming both keys. Tick
  **Character Specific Keybindings**, repeat both directions → the set line reads *Saved for: this
  character only* and the keys follow that set. Right-click the key button → the first key is
  removed (a second moves up); **Clear** → every key is removed. Added 2026-10-24 (item 015,
  `options-ui-§20`); rewritten 2026-10-24 for the one key button (owner follow-up to 015). Result: pass (owner, 2026-10-24)
- **SLASH-10. The tab's key works, Escape cancels, combat refuses** (SM-BL-KB3). The key bound on the
  tab toggles the ledger window. Click the key button, press Escape → the capture cancels, the button
  shows its old key and the Settings window stays open. Enter combat (a training dummy) with the tab
  open, click the key button or **Clear** → nothing changes and the outcome line reads *Key bindings
  can be changed after combat.*; a capture already listening when combat starts is canceled. Added
  2026-10-24 (item 015, `options-ui-§20`); rewritten 2026-10-24 for the one key button. Result: pass (owner, 2026-10-24)
- **SLASH-11. `/bl skin` (LibKa0s v1.82.0; BL-01 of the skin fonts run, ruling D-16).** On a profile
  that has already closed the first-run picker, type `/bl skin` → the **Choose a skin** window opens,
  the same one a new profile shows, **Ka0s Bank Ledger** under its title; a pick previews, **Apply**
  saves, the close mark puts the stored skin back. `/bl help` lists `skin` right after `config` as
  *Choose a skin: open the skin picker*. In combat (a training dummy) type it twice → nothing opens and
  each time one gray line says the skin picker cannot open during combat. `/bl disable`, then `/bl
  skin` → one line saying Ka0s Bank Ledger is disabled, naming `/bl enable`, and no window; `/bl
  enable`. **Fail:** an unknown-command answer, no window on a seen profile, a window in combat or
  while disabled, or a combat line only on the first try. Result: Owner reported pass, 2026-10-31
- **SLASH-12. The top-level probe verb and its report (BLS-6, slash-commands-§2).** `/bl help` →
  the index lists `probe`. `/bl probe start` → one chat line, `probe on: …`. Open the
  bank, wait five seconds, close it. `/bl probe status` → the debug console opens with a
  `/bl probe status` header, then the `probe on: …` line and one `[Probe]` line per entry (`1. start
  at …`, then the `bank` entries), and chat carries one pointer line (`probe status: N lines written
  to the debug console. Use Copy to share it.`). `/bl debug probe status` → the same report (the alias).
  `/bl probe stop`, then `/bl probe clear` → one chat line each. `/bl disable`, then `/bl probe
  status` → the report, not the disabled line; `/bl probe start` → `probe refused: the addon is
  disabled. /bl enable first.`; `/bl enable` after. `/bl probe` alone → `usage: /bl probe start |
  stop | status | clear`. **Fail:** `/bl probe` answering unknown command, the status landing in
  chat, the disabled line on `status`, or a Lua error. Run it on Retail and on WoW Forever and record
  the two results on two lines. Added 2026-12-08. Result:

## PANEL

- **PANEL-1. Landing page.** `/bl config` → the logo, the tagline and every slash command, `profile`
  included. The logo is present and crisp: blank is a real failure (a missing texture draws nothing
  and raises nothing), soft or jagged means the `.tga` was regenerated at a size that is not a power of
  two (media.md ▸ Logo art). Result: pass (owner-marked 2026-10-10)
- **PANEL-2. The settings tree.** Settings ▸ AddOns ▸ Ka0s Bank Ledger → General, then Profiles, and no
  Filters page (an entry there would open onto nothing). Result: pass (owner-marked 2026-10-10)
- **PANEL-3. General's header.** Open General → a breadcrumb header, a gold divider and a Defaults
  button that looks like every other button on the page. Blizzard's red stone button means it was built
  before a UI skin hooked AceGUI (`/bl debug panel` shows the region list; the bare 5-region `130828`
  form is the unskinned one). Result: pass (owner-marked 2026-10-10)
- **PANEL-4. The tab strip.** On General → a strip pinned under the header, above the scroll, reading
  Master controls · Capture · Filters · Interface · History · Skin · Keybindings, with Master controls
  selected on first open and no section heading repeating a tab's name (`options-ui-§13`). Open Ka0s
  Loot History's panel beside it → the same shared names in the same order (Filters third, Skin
  second to last), plus its AH price tab. Rewritten 2026-10-24 (item 020); rewritten again 2026-10-29
  (the skinning rollout, BL-01: the Skin tab). Result: pass (owner-marked 2026-10-30)
- **PANEL-5. Master controls rows.** Master controls → *Enable Bank Ledger · General visibility*, then
  *Master scale · Master alpha*, then *Lock frame · Debug console*, then *Minimap button · Test mode*,
  then *Sim mode* alone on its own line (R6-SIM), then Reset position and Reset all settings side by
  side. Nothing renamed, reordered or missing. Rewritten 2026-11-04 (R6-SIM: the Sim mode line).
  Result:
- **PANEL-6. Capture tab.** Capture → an **Items and gold** heading first, with nothing above it,
  over *Record items · Minimum quality* on the first line and *Record gold* alone on the second;
  then a **Banks to record** heading over the bank checkboxes, with no box or border around them.
  Each heading appears once. Open *Minimum quality* → six rows, each the quality's own name in its
  own color followed by " and above": Poor, Common, Uncommon, Rare, Epic, Legendary. A bare number or
  an uncolored row is the Item seam failing. Rewritten 2026-10-24 (item 020); rewritten again
  2026-12-09 (settings rework: the Items and gold heading), owes a new in-game sign-off.
  Result: pass (owner-marked 2026-12-10)
- **PANEL-7. Interface tab.** Interface → a **Ledger and session windows** heading over *Show session window* alone on
  its line, then *Row stripe opacity · Row hover opacity*, the two sliders side by side on the next
  line, *Use the skin's stripe opacity · Use the skin's hover opacity* under them, *Row height (px)* alone
  under those, *Date format · Time format* on the next line, then a
  **Simulator** heading over *Simulation step delay (seconds)*. Neither heading reads "Interface"
  (`options-ui-§7`), and there is no Table rows heading. Rewritten 2026-10-24 (item 020); the
  companions' line added 2026-11-20 (SD-SK-BL.1). Rewritten 2026-12-31 (the settings review:
  the heading's name, the new rows), owes a new in-game sign-off. Result: pass (the owner's word, 2027-01-01)
- **PANEL-8. History tab.** History → *Keep history for*, the storage read-out ("N movements recorded
  over N days." then "Database size: ~X", with no "(estimated)"), then **Purge history…** alone.
  Hover it → *Delete every recorded movement on this account. Your settings are left alone. Asks
  first.* No Reset all button here or on Interface or Capture: the only one is on Master controls. Rewritten 2026-10-24 (item 020).
  Re-opened 2026-10-30: the hedge is "~" now, not "≈" (BL-02 of the skin fonts run, ruling D-19). Result: Owner reported pass, 2026-10-31
- **PANEL-9. Filters tab.** Filters → a secondary strip inside the scroll (it scrolls with the content)
  reading Blacklist · Whitelist, opening on Blacklist. The selected list shows its own blurb, then its
  own add box and id list, then its own **Clear all…** on a line of its own below the list, and never
  both lists at once. Click Whitelist, go to Capture, come back → still on Whitelist. `/reload` → back
  on Blacklist (none of it is saved). Rewritten 2026-10-24 (item 020). Result: pass (owner, 2026-10-24)
- **PANEL-10. A second visit redraws.** Click each tab in turn, then back → the store grid, the storage
  read-out, the reset pair and both id lists are still there (they are drawn from the tab's
  `afterGroup` hook; anything drawn by the page body would survive one render). Result: pass (owner-marked 2026-10-10)
- **PANEL-11. The tab strip survives pooling.** On General, cycle every tab three times, ending on the
  first. Watch each pass → every label is that tab's own, the selected tab is the one you pressed, and
  the strip's band height never moves. **Fail:** a label carried over from the previous tab, a highlight
  on the wrong button, a body under the wrong tab, or a band that grows or shrinks (the pool handing
  back a frame it did not finish dressing). Result: pass (owner-marked 2026-10-10)
- **PANEL-12. Scrollbar.** Compare the landing page and General → the scrollbar is visible on both and
  grayed out on the one that fits, so the body width does not jump. Result: pass (owner-marked 2026-10-10)
- **PANEL-13. No marks in the panel.** Walk every page → no mark art anywhere; the panel's widgets are
  `LibKa0s-Options-1.0`'s. Result: pass (owner-marked 2026-10-10)
- **PANEL-14. No raw locale keys.** Walk the landing page and every tab of General (both Filters
  sub-tabs), toggle the debug console on and off, and run `/bl help`, `/bl list`,
  `/bl get settings.enabled`, `/bl reset settings.enabled` → nothing on screen or in chat is
  `SCREAMING_SNAKE_CASE`. One raw key means a library descriptor was handed `NS.L`, and then all of them
  are wrong. Result: pass (owner-marked 2026-10-10)
- **PANEL-15. Minimap button checkbox.** On Master controls untick *Minimap button* → the button leaves
  the minimap at once. Tick it → it returns at the angle you dragged it to. `/bl set minimap.shown
  false`, reopen the tab → the box is unticked; `/bl get minimap.shown` answers false;
  `/bl set minimap.shown true` brings it back; `/reload` keeps whichever state you left;
  `/bl get minimap.hide` answers `Setting not found` (`launcher-§3`). Result: pass (owner-marked 2026-10-10)
- **PANEL-16. Master scale reaches both windows.** With the ledger and the session window open
  (`/bl show`, `/bl session`) and General on screen, `/bl set settings.windowScale 1.25` → the Master
  scale slider moves at once and both windows rescale together. Drag the slider → both rescale again,
  no `/reload`. Result: pass (owner-marked 2026-10-10)
- **PANEL-17. Master scale clamps and resets.** `/bl set settings.windowScale 9` → the slider lands on
  its maximum, its box reading `2`, and chat echoes `settings.windowScale = 2.00x`.
  `/bl reset settings.windowScale` → the box reads `1` and chat echoes `settings.windowScale = 1.00x`.
  Result: pass (owner-marked 2026-10-10)
- **PANEL-18. Master alpha reaches every window.** `/bl show`, open a bank (the session window
  appears), open Export. Drag Master alpha to about a quarter → all three fade while you drag. Result: pass (owner-marked 2026-10-10)
- **PANEL-19. The alpha floor.** Drag Master alpha to its far left → its box stops at `10%` (0.10),
  and the windows fade to that and no further: faint, still findable and clickable. Put it back to
  `100%`. Result: pass (owner-marked 2026-10-10)
- **PANEL-20. Reset position.** Move the ledger and the session window well off center, then Reset
  position → both return to center at their default size; settings, filter lists and history are
  untouched. Result: pass (owner-marked 2026-10-10)
- **PANEL-21. Row tints at their defaults.** `/bl show` with rows under Ka0s Default → every second
  row carries a light band (the skin's 0.08) and a hovered row a gold wash (0.16), both a little
  stronger than before 2026-11-20 (SD-SK-BL.1). Rewritten 2026-11-20. Result: PASS (owner, 2026-11-24) on WoW Forever
  Result: PASS (owner, 2026-11-24) on Retail
- **PANEL-22. Row stripe slider.** Untick *Use the skin's stripe opacity* → the slider comes alive.
  With the ledger on screen, drag Row stripe opacity to its maximum → the banding darkens while you
  drag. Drag it to 0 → no banding at all. Rewritten 2026-11-20 (SD-SK-BL.1). Result: PASS (owner, 2026-11-24) on WoW Forever
  Result: PASS (owner, 2026-11-24) on Retail
- **PANEL-23. Row hover slider.** Untick *Use the skin's hover opacity*. Row hover opacity at maximum,
  hover a row → a strong gold wash. At 0 → no highlight. Rewritten 2026-11-20 (SD-SK-BL.1). Result: PASS (owner, 2026-11-24) on WoW Forever
  Result: PASS (owner, 2026-11-24) on Retail
- **PANEL-24. One tint, both tables.** Open a bank and move something → the session window's rows wear
  the same band and hover at the same strengths. Result: pass (owner-marked 2026-10-10)
- **PANEL-25. Tint values clamp.** `/bl set settings.rowStripeAlpha 5` → clamped to the slider's
  maximum, never an opaque white block. A negative value clamps to 0. Result: pass (owner-marked 2026-10-10)
- **PANEL-26. A slash write repaints the open panel.** With General on Master controls on screen,
  `/bl set settings.enabled false` → the Enable Bank Ledger box unticks at once (`options-ui-§11`).
  Set it back to `true`. Result: pass (owner-marked 2026-10-10)
- **PANEL-27. One reset, one popup.** Click Reset all settings on Master controls → a confirm popup
  saying it resets this profile and leaves your other profiles alone. `/bl resetall`, General's header
  Defaults and Blizzard's footer Defaults (the Settings window's own button, not the addon's) raise
  the same popup (`options-ui-§12`). No → nothing changes. On General change a setting, then footer
  Defaults ▸ Yes → the PANEL-28 reset runs (settings at stock, both lists empty, History keeps its
  row count), which proves the framework calls the addon. Result: pass (owner-marked 2026-10-10)
- **PANEL-28. What Yes resets.** Save a view on History AND a different one on Insights, blacklist
  and whitelist an item, change a few settings (row tints included), tick Test mode, open the
  console, hide the minimap button, move both windows. Reset all settings ▸ Yes → every setting at
  stock (tints back on the skin, both companions ticked, sliders at 8% and 16%), both lists empty, both saved views discarded (Clear on History
  and Clear on Insights each land on stock), test mode off, the console closed, both windows
  recentered, the minimap button still hidden. History keeps every row. Its tint line rewritten
  2026-11-20 (SD-SK-BL.1). Result: PASS (owner, 2026-11-24) on WoW Forever
  Result: PASS (owner, 2026-11-24) on Retail
- **PANEL-29. The open views keep the history.** `/bl show`, press Reset on the filter bar (the view
  back to stock) and note the footer's `Showing n of N`, then switch to Insights and leave it on
  screen. Open Settings ▸ AddOns ▸ Ka0s Bank Ledger ▸ General ▸ History beside it and note the
  read-out's movement count. `/bl resetall` ▸ Yes → the read-out keeps its count, every Insights card
  keeps its figure, and back on History the footer still reads `Showing n of N`. **Fail:** any
  history row goes. Result: pass (owner-marked 2026-10-10)
- **PANEL-30. Capture sees the reset without a reload.** Blacklist an item, Reset all settings ▸ Yes,
  then move that item at your bank → it is recorded, in History and the session window. **Fail:** the
  movement is dropped (or one that should drop is recorded) until you `/reload`. Result: pass (owner-marked 2026-10-10)
- **PANEL-31. The reset repaints once.** With General open, `/bl resetall` ▸ Yes → every widget
  repaints once, not per row. On Filters ▸ Blacklist add an id, then `/bl resetall` ▸ Yes → the list
  empties while you watch. Close the settings window, `/bl resetall` ▸ Yes → no errors, and reopening
  shows the reset values. Result: pass (owner-marked 2026-10-10)
- **PANEL-32. The item 020 layout reads as designed, and nothing stored moved** (SM-BL-LY). Before
  updating, run `/bl list` and keep the output. Then, on the new build, `/bl config` → General, and
  walk every tab:
  - **Master controls** → the same eight rows and two buttons as PANEL-5. Hover *Lock frame* → *Stop
    the frame being dragged. Covers the ledger, session and export windows.* Hover *Test mode* → the
    library's sentence, then *Here it opens the ledger window on a sample ledger, and your real
    ledger is untouched. Combat ends it. The same as /bl test. To place the session window, use
    /bl session.*
  - **Capture** → as PANEL-6. Its hover texts were reworded on 2026-12-31 and are PANEL-43's to check.
  - **Filters** → as PANEL-9. The Blacklist blurb reads *Never recorded. Applies to future movements
    only; rows already recorded stay. An item can be on one list only; adding it here takes it off the
    other.*; the Whitelist blurb opens *Always recorded, even below your Minimum quality (General >
    Capture).* and ends with the same two sentences. Click **Clear all…** → the confirm opens (cancel it).
  - **Interface** → as PANEL-7. The hover text of *Show session window* was reworded on 2026-12-31 and is
    PANEL-44's to check. Hover *Simulation step delay (seconds)* → it opens *Paces /bl sim:*, and the slider still reads
    `1.0 s`.
  - **History** → as PANEL-8. Hover *Keep history for* → it opens *Account-wide: shared by every
    profile.*
  - **Keybindings** → last, as SLASH-9.
  - Hover the header **Defaults** → exactly the *Reset all settings* button's tooltip, then *Key
    bindings are not changed.*
  - `/bl list` → the same rows in the same order with the same values as the output you kept. Change
    one value on each tab, `/reload`, reopen → each kept its value. Put them back.
  **Fail:** a setting missing, renamed in `/bl list`, holding a different value or default, a row on
  another tab than above, or a value lost on `/reload`. Added 2026-10-24 (item 020). Result: pass (owner, 2026-10-24)
- **PANEL-33. The row tint opacities follow the skin (SD-SK-BL.1).** On a profile that never moved a
  row slider, General → Interface → *Use the skin's stripe opacity* and *Use the skin's hover opacity*
  are ticked and both sliders are grayed, reading the skin's opacity (8% and 16% under Ka0s Default;
  the percent read-out is newer than the results below and is PANEL-44's to check).
  Switch the Skin tab to a skin with its own row alphas (EllesmereUI, or any other) → the band and
  the wash in both tables change strength with the skin, live, and the grayed sliders read the new
  values. Untick one box → its slider comes alive at its own value and the table draws that. Tick it
  again → back on the skin. **Fail:** a ticked box whose band keeps one strength under every skin, a
  live slider under a ticked box, or an unticked box that still draws the skin's alpha.
  Result: PASS (owner, 2026-11-24) on WoW Forever
  Result: PASS (owner, 2026-11-24) on Retail
- **PANEL-34. An upgrade keeps a moved row slider (SD-SK-BL.1, schema v7).** Before you update, on a
  build before 2026-11-20 set Row stripe opacity to 0.20 (20%) and leave Row hover opacity alone; log out.
  Install this build and log in → General → Interface: *Use the skin's stripe opacity* is unticked
  and Row stripe opacity still reads 20% (the band draws it); *Use the skin's hover opacity* is
  ticked and the hover wash takes the skin's 0.16. Do not look for a `[Migrate]` line: logging is off
  at every login, so it never reaches the console (INSTALL-8). **Fail:** a moved slider snapped onto the skin, or an untouched one
  left off it. Run it on Retail and on WoW Forever. Result:
- **PANEL-35. Each note keeps the row gap under it (LibKa0s#127, RV-BankLedger).** Open General →
  History: the storage read-out (*N movements recorded over N days.* and *Database size*) has the
  same 8 px gap above the *Purge history…* button that a setting row has under its line, where it sat
  flush on it. Open General → Filters → Blacklist, then Whitelist: the note at the top sits 8 px
  above the *Add an item by id, link or name* box (6 before), and *Clear all…* sits one row gap under
  the last entry (or *(none)*), 8 px where it was 14. The note's text and color are unchanged under
  Ka0s Default and under a second skin. **Fail:** a note touching the control below it, a doubled
  gap above *Clear all…*, or a note whose color stops following the skin.
  Result:
- **PANEL-36. A confirmation the settings page opened is refused if combat starts under it
  (options-ui-§2, LibKa0s v1.130.0).** Out of combat open General → History and press *Purge
  history…*, leave the confirm open, and enter combat (hit a training dummy). Press **Yes**: chat shows
  the library's gray *settings are locked during combat* line once and no *ledger purged.* line, and
  the ledger still holds its rows. Repeat with General → Filters → Blacklist → *Clear all…* (the list
  keeps its ids) and with Master controls → *Reset all settings* (nothing resets). In combat, *Clear
  all…* itself opens no confirm. Then type `/bl purge`, enter combat, and press **Yes**: the typed verb
  keeps the addon's own rule and the purge runs. **Fail:** a settings-page confirm that acts in combat,
  an addon-worded combat line beside the library's, or a `/bl purge` confirm refused by the settings
  lock.
  Result: pass (owner-marked 2026-12-10)
- **PANEL-37. The General page's Window tab (options-ui-§24, LibKa0s#98, FF-2).** Client: both.
  `/bl config` → General: the strip reads Master controls, Capture, Filters, Interface, History,
  Window, Skin, Keybindings. Open Window → three rows: **Fade windows and displays** (ticked),
  **Fade-in duration (s)** and **Fade-out duration (s)** (both 0.20, sliders 0 to 1 in 0.05 steps),
  each with a tooltip. Untick the box → both sliders gray; tick it → they come back. Set Fade-in to
  0.5, switch to another profile and back (Profiles) → each profile keeps its own value. *Reset all
  settings* → ticked, 0.20, 0.20. `/bl set settings.fadeIn 0.3` → the slider follows. **Fail:** the
  tab missing or out of place, a slider that stays live with the fade off, a value shared across
  profiles, or a Lua error. Added 2026-12-15. Result: pass (owner-marked 2026-12-16)
- **PANEL-38. Tool window scale (RV-BL, LibKa0s#167).** Client: both. General → Window has a fourth row,
  **Tool window scale**, 0.5 to 2, at 1. Set it to 1.5 with the debug console open (`/bl debug`) → the
  console grows around its own center. Open the copy window (the console's **Copy**), the Simulation step
  panel (`/bl sim`) and the skin picker (`/bl skin`) → all are larger, and each opens where it did before.
  Open Export: that dialog is larger too. Set Master scale to 1.2 too: the export dialog grows by both.
  The ledger and session windows follow Master scale alone. Fold the console → its title bar stays put. Set the
  two rows back to 1 → every open one returns to its size. **Fail:** a window that jumps or opens somewhere
  else, or a Lua error. Result: pass (owner-marked 2026-12-29)
- **PANEL-39. A composed row's tooltip says its default (RV-BL, LibKa0s#168).** Client: both. Hover three
  rows the library composes: Master controls → Master scale and Master opacity, and Window → Fade-in
  duration. Each tooltip gives the default once ("Default: 1.", "Default: 100%." and "Default: 0.2
  seconds."), and before any "Needs ..." line. **Fail:** no default, the default twice, or a Lua error.
  Result: pass (owner-marked 2026-12-29)
- **PANEL-40. Tool window scale names this addon's windows (R2-BL, LibKa0s#179).** Client: both. General →
  Window → hover **Tool window scale** → "Scales this addon's debug console, copy, export, simulator and skin
  picker windows. Separate from Master scale.", then "Default: 1." Open each: `/bl debug`, the console's
  **Copy**, Export on the ledger window, `/bl sim` and `/bl skin`. **Fail:** a performance or icon window
  named, one of the five missing, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **PANEL-41. Row height reaches both tables at once.** Client: both. Open the ledger window on History
  with more rows than fit and scroll down a little, open the session window (`/bl session`), and open
  General → Interface. **Row height (px)** reads 18. Drag it to 28, then to 14 → both tables redraw as
  you drag, the ledger stays on the row it was scrolled to, and the text, icons and arrows stay
  centered in their rows. Turn the mouse wheel once → the ledger moves a few rows, with no jump.
  `/bl set settings.rowHeight 99` → the slider reads 28. Switch profile and back (Profiles) → each
  profile keeps its own height. **Fail:** rows that overlap or leave gaps, a table that changes only
  after a reopen, a jump at the first wheel turn, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **PANEL-42. Date and time format.** Client: both. Open the ledger window on History, Group: Day, and
  General → Interface beside it. **Date format** reads 11-Jul-2026 and **Time format** reads 24-hour.
  Pick each of the other three dates → the Date cells and the Day headings change at once. Pick 12-hour
  → the Time cells read like 09:05 PM, uncut, and a ledger window at its smallest width grows a little;
  drag its corner in → no column runs into the next. On the Insights tab the date range card follows the
  date form (the charts are INS-27). Export the current view: the `date` and `time` columns still read
  like 11-Jul-2026 and 21:05. `/bl set settings.timeFormat 24h` → the cells change back. Switch profile and back → each
  profile keeps its own forms. **Fail:** a heading left in the old form, a cut-off time, an export that
  changed, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **PANEL-43. Capture's hover texts and the grayed quality row.** Client: both. General → Capture: hover
  every control, each bank box included → each says what it does and ends with its default ("Default:
  on.", and "Default: Poor and above." on *Minimum quality*, followed by "Needs Record items."). Untick
  *Record items* → *Minimum quality* grays at once; tick it → it comes back with the same choice. On
  WoW Forever the gold text names the guild bank alone. **Fail:** a box with no hover text, a default
  missing or said twice, a quality row that stays live, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **PANEL-44. Interface's hover texts and the percent read-outs.** Client: both. General → Interface:
  hover every control → each ends with its default. Both opacity sliders read in percent: 8% and 16%
  while they follow Ka0s Default. Untick *Use the skin's stripe opacity*, drag the slider → whole
  percents from 0% to 30%, and the banding follows. `/bl get settings.rowStripeAlpha` still prints a
  number like 0.08. Tick the box again. **Fail:** a read-out like 0.08 on the slider, a hover text with
  no default, a band that changed strength by itself, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **PANEL-45. History's hover text.** Client: both. General → History: hover *Keep history for* →
  "Account-wide: shared by every profile. Movements older than this are deleted automatically. Always
  keeps everything. Default: 90 days." **Fail:** other words, or a default that is not the one a new
  account starts on. Result: pass (the owner's word, 2027-01-01)

## PROFILE

- **PROFILE-1. The Profiles page.** Settings ▸ AddOns ▸ Ka0s Bank Ledger ▸ Profiles → last under
  General, no Defaults button, `Default` shown as the current profile. Result: pass (owner-marked 2026-10-10)
- **PROFILE-2. A new profile is fresh settings over the same history.** On the page create `Alt` → at
  once, with no `/reload`: General reads every default, the Blacklist is empty, both windows sit at
  their default positions, History still has every row. **Fail:** a history row missing, or a window or
  setting still showing `Default`'s values. Result: pass (owner-marked 2026-10-10)
- **PROFILE-3. Switching back restores.** Choose `Default` → every setting, the blacklist, the saved
  view and both window positions come back. Result: pass (owner-marked 2026-10-10)
- **PROFILE-4. Enable is per profile.** On `Alt` untick Enable Bank Ledger → it stands down. Choose
  `Default` → running (deposit something, it records). Choose `Alt` → stood down. Tick it again. Result: pass (owner-marked 2026-10-10)
- **PROFILE-5. Reset Profile keeps history.** On `Alt` change a setting, press the page's Reset Profile
  → `Alt` returns to defaults with no confirm, History keeps every row, `Default` is untouched when you
  switch back. (The `/bl resetall` popup and its Yes are PANEL-27 and PANEL-28.) Result: pass (owner-marked 2026-10-10)
- **PROFILE-6. One debug line per profile event.** `/bl debug on`, open the console. Switch profile →
  exactly one `[Profile] switched to profile '<name>'` line. Copy `Alt` into the current profile →
  exactly one `[Set] copied profile 'Alt' -> '<current>'` line. `/bl debug off`. Result: pass (owner-marked 2026-10-10)
- **PROFILE-7. Retention is account-wide and nothing prunes.** On `Default` set Keep history for to
  Always, with at least one History row older than 90 days. Hover the dropdown → the tooltip opens
  *Account-wide: shared by every profile.* Switch to `Alt`
  → still Always. Switch back, copy `Alt` into `Default`, press Reset Profile, then `/bl resetall` ▸
  Yes → after each the dropdown still reads Always and the old row is still in History, and with
  `/bl debug on` none of those writes a `[Prune]` line. Keep `Alt` for PROFILE-8 to 13. Rewritten 2026-10-24 (item 020); 30 days read as 90 since 2026-12-30 (BL-01). Result: pass (owner, 2026-10-24)
- **PROFILE-8. `/bl profile` lists.** With `Default` and `Alt` present, `/bl profile` → a `Profiles`
  header, one row per profile sorted without regard to case with the current one suffixed
  `(current)`, then `/bl profile <name> switches profile`. No line ends in a colon. Result: pass (owner-marked 2026-10-10)
- **PROFILE-9. `/bl profile <name>` switches.** On the page choose `Alt`, set Master scale to 1.25,
  choose `Default`. Open General on Master controls with the ledger shown, then `/bl profile Alt` →
  `Switched to profile 'Alt'.`; the slider moves to 1.25 and the ledger rescales without a `/reload`,
  exactly as choosing it on the page does. `/bl profile Alt` again → `Already on profile 'Alt'.` and
  nothing changes. `/bl profile Default` to go back. Result: pass (owner-marked 2026-10-10)
- **PROFILE-10. An unknown name is refused, never created.** `/bl profile Nope` → `No profile named
  'Nope'.` then the list; the Profiles page's list has no `Nope`. `/bl profile alt` → refused the same
  way, with `Did you mean 'Alt'?` before the list (names are case-sensitive). Result: pass (owner-marked 2026-10-10)
- **PROFILE-11. Quotes and spaces.** Create `My Alt` on the page and switch back to `Default`.
  `/bl profile "My Alt"` → switched to `My Alt`. `/bl profile 'Default'` → switched back. Delete
  `My Alt`. Result: pass (owner-marked 2026-10-10)
- **PROFILE-12. The verb answers while disabled.** `/bl profile Alt`, untick Enable Bank Ledger.
  `/bl profile` → the list, not the disabled refusal. `/bl profile Default` → switched, and the addon
  is running again (deposit something, it records). Result: pass (owner-marked 2026-10-10)
- **PROFILE-13. No switch in combat.** Pull a training dummy. `/bl profile Alt` → `Can't switch
  profiles in combat.` and the profile does not change. `/bl profile` → the list still prints. Leave
  combat and delete `Alt`. Result: pass (owner-marked 2026-10-10)
- **PROFILE-14. The schema v3 lift keeps your settings.** On a build before schema v3, set a minimum
  quality, a muted store and a row tint, blacklist an item, save a view and move the ledger. Install
  this build and log in → all of it as you left it, History complete. Log out and open
  `BankLedger.lua` → settings and both lists under `["profiles"]["Default"]`, and the saved view as
  `savedViews` with the same view under both `History` and `Insights` (v5); `["global"]`
  holds `ledger`, `minimap`, `schemaVersion = 9` and, if you changed Keep history for, a
  `settings` table holding `retentionDays` alone (D6). It may also hold the addon's own records:
  `bankShape` after a bank visit, `probe` after `/bl probe start`, `skinNotice` after the skin picker's notice. **Fail:** a setting back at its default, or any
  other key in a `settings` table under `["global"]`. Result:

## STATE

- **STATE-1. Disabling takes the windows down at once.** `/bl show` and `/bl session`, `/bl debug on`,
  `/bl debug` (leave the console open). Untick Enable Bank Ledger on Master controls (or `/bl
  disable`, the same write) → both windows go in the same turn as the click. Result: pass (owner-marked 2026-10-10)
- **STATE-2. Nothing is recorded while disabled.** Disabled, open your bank and move a stack in and out
  → nothing recorded (History's Database size line has not moved) and no session window. Result: pass (owner-marked 2026-10-10)
- **STATE-3. Silent on combat edges.** Disabled, pull a mob and drop combat → nothing in chat and no
  new console line. **Fail:** any line: the addon is still registered for that edge. Result: pass (owner-marked 2026-10-10)
- **STATE-4. The minimap button while disabled.** Disabled, left-click the button → the settings panel
  opens and nothing prints. Hover → `Enabled: No`. Right-click → Enabled unticked and live; Locked,
  Test mode, Sim mode, Show window and Open skin selector grayed out, each reading
  `(enable the addon first)`, and clicking one does nothing. Open settings stays live. Result:
- **STATE-5. Disabled survives a reload.** `/reload` while disabled → still disabled, still silent,
  still answering every live verb. Result: pass (owner-marked 2026-10-10)
- **STATE-6. Re-enabling resumes without a reload.** Tick the box again (or right-click the button ▸
  Enabled, which runs `/bl enable`; the other three entries are live on the next open). Open the bank
  and move a stack → the session window appears with the row. Then `/bl disable`,
  `/bl set settings.trackMoney false`, `/bl enable`, move gold → not recorded (the rebuild reads the
  settings as they are now). Set it back. Result: pass (owner-marked 2026-10-10)
- **STATE-7. A reset while disabled re-enables.** Untick Enable Bank Ledger, then Reset all settings ▸
  Yes → the box reads ticked and the addon runs: a deposit records. **Fail:** ticked but nothing
  records until a `/reload` or a toggle. Result: pass (owner-marked 2026-10-10)
- **STATE-8. Lock frame.** Tick Lock frame → the ledger, the session window and the export modal cannot
  be dragged by their title bars. Untick → all three drag again. Result: pass (owner-marked 2026-10-10)
- **STATE-9. General visibility: Never.** Set General visibility to Never → every window closes and
  `/bl show` does nothing (it refuses, it does not defer). Move something into your bank, set it back
  to Always → the movement is in the ledger. Result: pass (owner-marked 2026-10-10)
- **STATE-10. The ledger window's lock mark (AF-HDR-BL; standalone-windows, *Which marks a window
  owes*, v2.115.0).** Untick Lock frame, `/bl show` → the title bar reads, right to left, close, the
  gear, then an open padlock, all three in the same tint and pitch. Hover the padlock → *Lock the
  windows* above it, and the padlock lights in the hover color the gear lights in. Click it → the
  padlock closes, one chat line reads `settings.locked = true`, the tooltip now reads *Unlock the
  windows*, and the ledger, the session window and the export modal no longer drag by their title
  bars; `/bl config` → Master controls → Lock frame is ticked. Click it again → open padlock, all three
  drag, the box unticked. Tick and untick Lock frame on the panel with the window open → the padlock
  follows each click. The session window and the export modal carry no padlock. Switch to the
  Obsidian skin → the padlock rests and lights like the gear beside it. **Fail:** the padlock not
  following a change, a second state (the box and the padlock disagreeing), or a padlock on another
  window. Result:
- **STATE-11. `/bl lock` and `/bl unlock` (AF-HDR-BL; slash-commands-§8).** With the ledger window open
  and unlocked, `/bl lock` → one line, `settings.locked = true`, the padlock closes and no window drags;
  `/bl lock` again → the same line, still locked (not a toggle). `/bl unlock` → `settings.locked =
  false`, the padlock opens, the windows drag. `/bl help` lists `lock` and `unlock` right after `skin`.
  Right-click the minimap button ▸ Locked → the padlock closes and the entry reads ticked on the next
  open; again → it opens. `/bl disable`, then `/bl lock` and `/bl unlock` → each prints exactly one
  line, `Ka0s Bank Ledger is disabled — enable it with /bl enable`, and nothing changes; `/bl enable`.
  `/reload` while locked → the padlock is still closed and the windows still do not drag. **Fail:** a
  verb that answers unknown, toggles, or acts while disabled. Result:

- **STATE-12. The lock mark's face swaps through the library (RV124A-BL, WidgetsHeader 3 SetArt).** With
  the ledger window open, click the padlock on its title bar several times, and use `/bl lock` and
  `/bl unlock` → the padlock closes and opens each time, at the same size and position as before
  (no larger, smaller or stretched art), and its tooltip says what a click will do. Switch the skin
  (`/bl skin`) and toggle again → the same. **Fail:** a padlock that does not change face, art that
  changes size or crop, or a Lua error. Added 2026-12-01. Result:

- **STATE-13. A locked ledger window hides its resize grip (R8B-GRIP; standalone-windows, *Locking*).**
  Run on Retail and on WoW Forever. `/bl show`, unlocked → the size grip sits in the bottom-right
  corner. (1) Click the padlock on the title bar → the grip is gone, the footer's right line moves out
  to where the grip was, and pressing and dragging that corner does not resize the window. (2) Click
  the padlock again → the grip is back and resizes. Repeat (1) and (2) with `/bl lock` / `/bl unlock`,
  Master controls' *Lock frame* and the minimap menu's *Locked* → the same each time. (3) Lock, then
  click the minimize mark and the expand mark → the grip stays hidden after the expand; unlock → it
  comes back. (4) Close the window, `/bl lock`, `/bl show` → it opens with no grip; `/reload` while
  locked and reopen → still no grip. This replaces SESS-13's "the window still resizes" note for both
  windows. **Fail:** a grip showing on a locked window, a locked corner that resizes, a grip missing
  on an unlocked window, or a Lua error. Added 2026-12-16. Result: pass (owner-marked 2026-12-16)

- **STATE-14. A locked session window hides its resize grip (R8B-GRIP).** Run on Retail and on WoW
  Forever. Open a bank (or `/bl session` away from one), unlocked → the grip is in the bottom-right
  corner. (1) `/bl lock` → the grip is gone and the corner does not resize. (2) `/bl unlock` → it is
  back and resizes. Repeat with *Lock frame* and the ledger window's padlock → the same. (3) Lock, then
  minimize and expand the session window → no grip after the expand; unlock → it comes back. (4) Close
  it, `/bl lock`, reopen it → no grip. Switch to a profile with *Lock frame* ticked (Profiles page)
  → no grip; back to an unlocked one → the grip returns. **Fail:** as STATE-13. Added 2026-12-16.
  Result: pass (owner-marked 2026-12-16)
## COMBAT

- **COMBAT-1. No panel in combat.** Pull a training dummy, `/bl config` → a gray "cannot open settings
  during combat" notice and no panel. Leave combat → the panel does not open by itself. Result: pass (owner-marked 2026-10-10)
- **COMBAT-2. The ledger works in combat.** In combat, open, refresh and filter the ledger window → all
  work (it is not a secure frame). Result: pass (owner-marked 2026-10-10)
- **COMBAT-3. An open panel locks in combat.** Open the panel on General, pull a training dummy → a gray
  *Settings are locked during combat.* cover over the page; a click on a checkbox or tab does nothing
  and chat prints one gray line for the combat; Blizzard's settings window stays usable (no
  `ADDON_ACTION_BLOCKED`). Leave combat → the cover lifts and the page shows current values. Result: pass (owner-marked 2026-10-10)
- **COMBAT-4. Combat ends test mode.** Tick Test mode, close the ledger and the settings window, pull
  a dummy → one chat line, `test mode off — combat started.`, and the ledger does not open. Still in
  combat, `/bl test` → one line, `cannot start test mode during combat.`, and no sample opens (the box
  itself cannot be clicked in combat: COMBAT-3's lock refuses it). Leave combat, `/bl config`, open
  General → Test mode is unticked. Result: pass (owner-marked 2026-10-10)
- **COMBAT-5. Only out of combat, window open.** Set General visibility to Only out of combat with the
  ledger open, pull a dummy → it hides on the pull and returns when combat ends. Result: pass (owner-marked 2026-10-10)
- **COMBAT-6. Only out of combat, window closed.** Repeat COMBAT-5 with the ledger closed → it stays
  closed through both edges. Result: pass (owner-marked 2026-10-10)
- **COMBAT-7. Only in combat.** Set Only in combat → hidden out of combat, shown on the pull. Set it
  back to Always. Result: pass (owner-marked 2026-10-10)
- **COMBAT-8. Diagnostics in combat.** In combat, `/bl diagnostics` → no Lua error, and the identity
  header's `combat:` line reads `InCombatLockdown=true`. Result: pass (owner-marked 2026-10-10)
- **COMBAT-9. The visibility rule acts at the pull, not a beat later (BLS-2).** Set General
  visibility to Only out of combat with the ledger and the session window open (open the bank so the
  session window is up), pull a training dummy and do nothing else → both windows hide at the pull
  itself, not on the next event. Leave combat → both come back. Set Only in combat, pull again → the
  ledger window shows at the pull. Set it back to Always. Wrong: a window up through the fight under
  Only out of combat, or none at the pull under Only in combat. Added 2026-12-08. Result:
- **COMBAT-10. The login retention pass waits for combat (PL-R-BankLedger item 9).** Client: both.
  Logging is off at every login, so `/reload`, run `/bl debug on` at once and pull a training dummy
  within five seconds of the load, staying in combat past that mark → no `[Prune]`
  line while in combat (with logging on in time, a *login retention pass held: in combat* line), and
  `/bl diagnostics` in combat reads *held for combat=yes* on the retention line. Leave combat → about
  a second later the `[Prune]` line appears. **Fail:** a `[Prune]` line mid-fight, no prune after
  combat, or a Lua error. Added 2026-12-20. Result: owner reported pass (2026-12-25)

## CAPT

- **CAPT-1. Character bank deposit.** Open your bank, deposit a stack into a bank bag, `/bl show` → the
  top row is a Deposit to Character Bank with the right item and count. Result: pass (owner-marked 2026-10-10)
- **CAPT-2. Partial withdrawal.** Withdraw part of that stack → a Withdraw row with the partial count,
  not the whole stack. Result: pass (owner-marked 2026-10-10)
- **CAPT-3. Loot is not a movement.** With the bank open, take an item from the mailbox or loot one →
  no row. Result: pass (owner-marked 2026-10-10)
- **CAPT-4. Warband bank items.** On the Warband Bank tab move an item in, then out → a Warband Bank
  deposit row and a withdraw row, even though switching tabs fires no event. Each can take a second or
  two (the addon waits for both halves of the server round trip). Result: pass (owner-marked 2026-10-10)
- **CAPT-5. Warband gold.** Deposit gold at the warband bank → a Gold row: Qty as money, Type and
  Sub-type Gold, Quality a dash, Deposit (green ▼), a pale gold name. Hover → a Gold tooltip with the
  amount. Withdraw gold → a Withdraw row of the same shape. Result: pass (owner-marked 2026-10-10)
- **CAPT-6. The character bank holds no gold.** At the character bank, sell something to a vendor with
  the bank open → no gold row. Result: pass (owner-marked 2026-10-10)
- **CAPT-7. Spending is not a deposit.** With the bank open, buy a bank slot or repair → no gold row
  (the store's own balance must mirror a purse change). Result: pass (owner-marked 2026-10-10)
- **CAPT-8. The money API is readable.** At the bank, `/bl debug scan`, read the `money API:` block →
  `bankFetch=function` and a non-zero `C_Bank.FetchDepositedMoney(Account)`. If not, warband gold is
  declined rather than guessed. Result: pass (owner-marked 2026-10-10)
- **CAPT-9. Guild bank items.** Deposit an item at the guild bank → a Guild Bank row, and the exported
  CSV's `guild` column carries your guild name. Result: pass (owner-marked 2026-10-10)
- **CAPT-10. Guild bank gold.** Deposit gold at the guild bank → a Gold row against the guild bank.
  Result: pass (owner-marked 2026-10-10)
- **CAPT-11. A closed guild frame is not a zero balance.** From a fresh `/reload`, spend gold at a
  character bank, then open the guild bank → no guild-bank gold row (with the frame closed the client
  reports the guild balance as `0`, so a naive read would see a huge gain on open). Result: pass (owner-marked 2026-10-10)
- **CAPT-12. The guild bank arms on open.** With the guild bank open, `/bl debug scan` →
  `openContext=GUILD_BANK`. With `/bl debug on`, reopen it → `[Store] GUILD_BANK opened` with a
  non-zero `GUILD_BANK` baseline once the tab queries land. `nil` means no data reached the addon.
  Result: pass (owner-marked 2026-10-10)
- **CAPT-13. The guild bank disarms on close.** Close it, then move something in your bags → no further
  guild-bank scanning. If either half misbehaves, `/bl debug scan` says
  `guild bank frame hooks: NOT INSTALLED`. Result: pass (owner-marked 2026-10-10)
- **CAPT-14. No guild session away from a bank.** `/reload` somewhere with no bank in sight, then
  `/bl debug on` at once (a reload turns logging off) and stay a few minutes, ideally while a
  guildmate uses the vault → no session window and no `[Store] GUILD_BANK opened` line in the
  console. One with a `GUILD_BANK 0` baseline is the regression (issue #12). Result: pass (owner-marked 2026-10-10)
- **CAPT-15. An uncached item is refused, not guessed.** Set Minimum quality to Rare. `/reload`,
  `/bl debug on` (a reload turns logging off) and `/bl debug` to open the console, then at once move
  something unusual from a bank tab you have not opened → a `[Skip]` line naming it with `(uncached)`,
  and no row. Repeat the movement a few seconds later → judged properly: a row, or a `[Skip]` line
  naming it with `(quality)`. **Fail:** a row appearing at once at a quality nothing resolved. Result: pass (owner-marked 2026-10-10)
- **CAPT-18. Unnamed rows fill in at login.** With Minimum quality at 0 and a History holding
  `Item <id>` rows (deposit something the client has not cached, then `/reload` at once), log in,
  `/bl debug on`, wait about 10 seconds, open History → those rows show their real names, and the
  console shows a `[Backfill] done: …` line. **Fail:** a row still reading `Item <id>` with no
  `unresolved` count to explain it. Result: pass (owner, 2026-10-02)
- **CAPT-19. Insights counts them, once.** Open Insights → the previously unnamed items appear under
  Type, Sub-type and Quality. `/reload` again → no duplicate rows, nothing changes, and no
  `[Backfill]` line (nothing left to fill). Result: pass (owner, 2026-10-02)
- **CAPT-16. Retention.** `/bl set settings.retentionDays 7`, `/reload` → entries older than 7 days are
  gone. Result: pass (owner-marked 2026-10-10)
- **CAPT-17. Purge.** `/bl purge` → a confirm; accept → the ledger empties and the window shows its
  empty state. Result: pass (owner-marked 2026-10-10)
- **CAPT-20. Capture unchanged by the dispatch table (regression, SM-BL-16).** Every capture signal now
  runs through one table, guild-bank show and hide included. At the bank, deposit and withdraw an item
  on the Character Bank tab and on the Warband Bank tab, then deposit and withdraw gold at the
  warband bank → the same rows CAPT-1, CAPT-2, CAPT-4 and CAPT-5 describe. At the guild bank, deposit
  and withdraw an item and gold → the rows CAPT-9 and CAPT-10 describe. At both stores the Current
  Banking Session window opens with the frame and closes with it, and `/bl debug scan` lists no
  `GUILDBANK_FRAME_SHOWN` or `GUILDBANK_FRAME_HIDDEN` among the registered events. **Fail:** a
  missing or doubled row, a session window that stays up after the frame closes, or either name in
  the event list. Result: pass (owner-marked 2026-10-23)
- **CAPT-21. The idle simulator seam is invisible (regression, SM-BL-17).** Every `NS.Compat` read now
  passes through the simulator's seam, which answers live while no simulation runs. With the addon
  loaded normally, `/bl show` opens the ledger window as before; a bank visit (deposit and withdraw an
  item and some gold) and a guild-bank visit (deposit and withdraw an item, every tab's contents
  loading as you click through them) record exactly the rows CAPT-1, CAPT-4, CAPT-9 and CAPT-10
  describe. **Fail:** a missing or doubled row, a guild tab that stays empty, or any Lua error.
  Result: pass (owner-marked 2026-10-23)
- **CAPT-22. History is kept 90 days by default (BL-01).** Client: both. On an install that never
  touched *Keep history for*, or that was on 30 days, log in and open Settings → General → History → the
  dropdown reads 90 days. Set it to 14 days, `/reload` → still 14 days. Set it to 30 days, `/reload`
  → still 30 days. Put it back. **Fail:** 30 days on the first look, or a value you chose replaced by
  90. Result: pass (owner, 2026-12-30)

## LEDG

- **LEDG-1. Open and close.** `/bl toggle` → opens, again → closes. Esc also closes it. Result: pass (owner-marked 2026-10-10)
- **LEDG-2. Geometry persists.** Drag the title bar and resize from the bottom-right grip, `/reload` →
  position and size return. Resize only (never drag), releasing the grip well outside the button,
  `/reload` → kept. Again with the window open at `/reload` → kept. Result: pass (owner-marked 2026-10-10)
- **LEDG-3. Minimum width.** Shrink the window → it stops at the width that shows every column. Result: pass (owner-marked 2026-10-10)
- **LEDG-4. Search.** Type in the search box → the footer's row count falls as you type. Result: pass (owner-marked 2026-10-10)
- **LEDG-5. Store filter.** Open Store → only stores your data contains, both bank stores listed once
  both have rows. Pick two → both ticked, the button reads "Store: 2 selected". Result: pass (owner-marked 2026-10-10)
- **LEDG-6. Sorting.** Click a column header → sorts; again → reversed. Date starts newest first.
  Result: pass (owner-marked 2026-10-10)
- **LEDG-7. Group by Store.** Group by Store → collapsible headers with per-group counts; click one →
  it collapses. Result: pass (owner-marked 2026-10-10)
- **LEDG-8. Sub-type and Quality options.** Open both → only values your data contains; Quality runs
  Poor→Legendary, each option in its quality color. Result: pass (owner-marked 2026-10-10)
- **LEDG-9. Gold as a type.** After a gold movement → Type ▸ Gold and Sub-type ▸ Gold appear, filter to
  gold rows, and mix with item types in one multi-select. Result: pass (owner-marked 2026-10-10)
- **LEDG-10. Direction and Store colors.** Open Direction → a red ▲ Withdraw and a green ▼ Deposit.
  Open Store → each store in its column color, matching the table. Result: pass (owner-marked 2026-10-10)
- **LEDG-11. Character: Current by default.** On a fresh install, after a `/reload` and after Clear →
  the window is on Character: Current, not All. Result: pass (owner-marked 2026-10-10)
- **LEDG-12. Class icons.** Every character row and option shows its class icon and color;
  "Character: Current" has no icon. Result: pass (owner-marked 2026-10-10)
- **LEDG-13. More groupings.** Group by Type, Sub-type and Quality → Quality groups run Poor→Legendary
  and gold sits in its own "None" group. Group: Type & SubType → one header per pair, read
  "Type: Armor · Cloth", in type then sub-type order; an item with no sub-type reads "Type: Armor"
  (no trailing dot) ahead of its siblings, gold reads plain "Type: Gold". With it picked, the closed
  Group dropdown reads the whole "Group: Type & SubType", not clipped or ellipsized, clear of the ▼.
  Save the view, `/reload` → it comes back grouped the same way. Result: pass (owner-marked 2026-10-10)
- **LEDG-14. Clear.** With no saved view on History, change filters, grouping and sort, press Clear →
  all back to their defaults. Result: pass (owner-marked 2026-10-10)
- **LEDG-15. The button cluster.** Save · Reset · Clear sit in one cluster above Export, right edges
  flush with it, and stay put as the window widens. Result: pass (owner-marked 2026-10-10)
- **LEDG-16. Save a view.** Set a grouping, two column filters and a search term, press Save → a
  "History view saved as your default" line in chat. Change filters, press Clear → back on the saved view. `/reload`
  → the window opens on it. Result: pass (owner-marked 2026-10-10)
- **LEDG-17. Character scope is not saved.** Set Character: All, Save, `/reload` → opens on Current.
  Result: pass (owner-marked 2026-10-10)
- **LEDG-18. Reset the view.** Press Reset → chat confirms ("History view reset to stock defaults"),
  the bar returns to stock, and Clear now lands on stock. Result: pass (owner-marked 2026-10-10)
- **LEDG-19. Quality words.** The Quality column and the Quality filter read the quality names, and an
  export writes the same names into its rows. Result: pass (owner-marked 2026-10-10)
- **LEDG-20. Test mode.** `/bl test` → the window opens on a sample ledger with the amber test strip
  directly under the title bar (no red TEST MODE badge; that is only the library-absent fallback,
  DEGRADED-13) (procedure amended for one strip per mode, BL-10, 2026-10-23); filters, grouping, Insights and export all work on it.
  Result: owed (procedure amended for the docked strip, AD-88-BL, 2026-11-17; last pass owner-marked 2026-10-23)
- **LEDG-21. Test mode ignores the saved view.** With a view saved, `/bl test` → the sample opens
  unscoped and unfiltered. Leave test mode → the saved view is back, scoped to Current. Result: pass (owner-marked 2026-10-10)
- **LEDG-22. The sample reads like a real bank.** In test mode → character-bank rows dominate, warband
  mid-weight, guild lightest; about 60/40 deposit-leaning; one character for every class the client
  has (thirteen on Retail) with two or three clear mains; six real bank-city zones; a hot-item head
  over a long tail in Top Items; an evening-leaning hour curve; every store, both directions and
  qualities 0–5 at least once, plus on Retail one Artifact and one Heirloom row; a date range over 14
  days. Amended 2026-12-09 (TS-1, TS-10: every class, the two extra qualities; last pass owner-marked
  2026-10-10). Result: pass (owner-marked 2026-12-10)
- **LEDG-70. The sample ledger's people are the library's sample characters (AD-87-BL, LibKa0s#87;
  FB2-BL-01, LibKa0s#104).** `/bl test`, group by Character → thirteen characters, one per class, each
  named `Sample…` or `Mock…`: `Samplehunter` (hunter), `Mockflame` (mage), `Sampleblade` (paladin),
  `Samplemender` (priest) and `Mockshield` (warrior), the collection's shared five, plus eight from the
  library's seeded crowd: `Samplepalm` (rogue), `Sampleflare` (druid), `Samplemarsh` (shaman),
  `Samplefox` (evoker), `Sampletotem` (warlock), `Mockaxe` (death knight), `Mockgrave` (monk) and
  `Mockember` (demon hunter). `/reload` and `/bl test` again → the same thirteen. Export the sample as
  CSV → every `char` value ends `-Samplerealm` or `-Mockrealm`, and guild-bank rows carry `Sample
  Company`. **Fail:** a name like `Mage-Ravencrest`, any real realm, the guild `Ka0s`, the retired own
  names (`Mockshade`, `Samplegrove`, `Mocktotem`, `Samplescale`), a missing class, or a different
  thirteen after the reload. Amended 2026-12-09 (TS-10: every class the client has). Rewritten 2026-11-24 (FB2-BL-01: the crowd's
  four replace the ledger's own names). Result: pass (owner-marked 2026-12-10)
- **LEDG-71. The Character dropdown's selection reads apart from every other row (FB2-BL-01, D3;
  LibKa0s v1.113.0, Dropdown minor 4).** With rows from at least two characters of different classes,
  `/bl show` and open the Character dropdown → *Character: Current* (selected by default) is gold on Ka0s
  Default, plainly different from *Character: All* and from every class-colored character row. Switch
  to Azeroth (`/bl skin`, no reload) and open it again → *Character: Current* is gold, not the parchment
  color of *Character: All*. Switch to Obsidian, then to WoW Forever → it is the same gold on each,
  never the skin's accent (not WoW Forever's tan), again unlike the plain and the class-colored rows.
  On the WoW Forever client, under its default WoW Forever skin, it is gold too. Untick *Character:
  Current* and tick one character → that row trades its class color for the same gold, and
  *Character: Current* goes plain. Back on Ka0s Default. **Fail:** a selected row in a plain row's
  color or in the skin's accent (tan on WoW Forever), a selected character row still in its class
  color, or a Lua error. Added 2026-11-24; amended 2026-11-24 (FB2-BL-02: the owner's ruling, the
  selected row is gold in every skin). Result: owner reported pass (2026-12-25)
- **LEDG-23. Sample rows cannot touch real data.** Right-click a sample row → all four entries are
  grayed out and click-inert: Blacklist item, Whitelist item and Delete because the row is a sample,
  and Link to chat because a sample row carries no item link. Then both filter lists on Filters are
  unchanged. **Fail:** any entry live on a sample row, or a filter list changed. Amended 2026-12-09
  (TS-4: Link to chat is live only with an item link, which no sample row carries; last pass
  owner-marked 2026-10-10). Result: pass (owner-marked 2026-12-10)
- **LEDG-24. Back to real data.** `/bl test` again → real data, strip gone (procedure amended for one strip per mode, BL-10, 2026-10-23). Right-click a real row →
  all four entries live; Delete removes the row and the footer count drops.
  Result: pass (owner-marked 2026-10-23)
- **LEDG-25. The Master controls box is the same switch.** Close the ledger, tick Test mode on Master
  controls → the ledger opens on the sample with the strip (procedure amended for one strip per mode, BL-10, 2026-10-23). Untick → real data, the window stays.
  `/bl test` with the panel open → the box ticks; again → unticks. The session window never changes
  (its preview is `/bl session`'s). Result: pass (owner-marked 2026-10-23)
- **LEDG-26. A refused start leaves the box unticked.** General visibility Never, tick Test mode → one
  chat line saying General visibility keeps the window closed, and the box unticks. `/bl test` → the
  same answer, never `test mode on`. Set visibility back to Always. Result: pass (owner-marked 2026-10-10)
- **LEDG-27. Test mode is never saved.** Tick Test mode, `/reload` → off. (A reset ending it is
  PANEL-28.) Result: pass (owner-marked 2026-10-10)
- **LEDG-28. The copy window opens ready.** History ▸ Export ▸ Current View ▸ Export to CSV → the copy
  window opens centered on the ledger, above the modal, with the text already selected in a monospace
  font. Result: pass (owner-marked 2026-10-10)
- **LEDG-29. The copied CSV is whole.** Ctrl+C, paste into a text editor → the whole CSV with its
  `\r\n` line breaks, and a row count matching the table. Result: pass (owner-marked 2026-10-10)
- **LEDG-30. One copy window.** Switch the Data Set to All Data and export again → the same window, new
  text, selected again; no second window. Result: pass (owner-marked 2026-10-10)
- **LEDG-31. Esc closes only the copy window.** Esc → the copy window closes and the modal stays open.
  Result: pass (owner-marked 2026-10-10)
- **LEDG-32. The copy window follows the ledger.** Drag the ledger elsewhere and export again → the
  copy window opens centered on it. Result: pass (owner-marked 2026-10-10)
- **LEDG-33. Wowhead URLs carry bonuses.** In the CSV, the last column is `wowhead`. Open the URL from a
  gear row recorded by this build → the item at its item level with its sockets and tertiaries (the
  `?bonus=…` list). A stackable trade good is a plain `item=<id>` URL; a gold row's cell is empty.
  This is the Retail base; WoW Forever's `wowhead.com/forever/item=` base is FOREVER-11.
  Result: pass (owner-marked 2026-10-10)
- **LEDG-34. The Insights export.** Export from the Insights tab → the sectioned summary, not raw rows.
  Result: pass (owner-marked 2026-10-10)
- **LEDG-35. Host close marks.** `/bl show` → the close control is an outlined ×, not a font
  character; hover → the skin's close hover (red under Ka0s Default; BL-A1 retired the class
  color); click → closes. Check `/bl session` and the Export modal → the same mark (all three use
  `B:MakeCloseButton`). Result: pass (owner-marked 2026-10-23, against the class-colored hover);
  re-run after BL-A1: pass (owner-marked 2026-10-30)
- **LEDG-36. The copy window's close is the library's.** Export to CSV and look at the copy window's
  title bar → the library's outlined close mark, 18×18 with a red hover (the host's is 24×24, with the
  same red hover since BL-A1), reading as a close button and not clipped by the 30px bar (26px before LibKa0s v1.85.0). A font × there is a
  library regression. Result: Passed (owner, 2026-11-02)
- **LEDG-37. Dropdown art.** Count the filter bar's dropdowns → eight chevrons, not Blizzard's filled
  arrow: Group by on row 1, then Date, Direction, Store, Quality, Type, Sub-type, Character on row 2;
  the modal's Data set makes nine. Open a multi-select (Store, Type, Quality, Character), pick two →
  each chosen row has a flat full-white tick, not Blizzard's beveled `UI-CheckBox-Check`. Full white
  is correct: it is the one untinted inline mark ([media.md](media.md)). Result: pass (owner-marked 2026-10-23)
- **LEDG-38. Header marks are gold.** Click a column header → a sort-up / sort-down mark that flips on
  the next click. Group by Day → each group header opens with a chevron, right when collapsed, down
  when expanded. All four are the same gold as the label beside them (the gray `(count)` is not part of
  this). **Fail:** a near-white mark against a gold word (the vertex-color tail came off). Widget marks
  (close, dropdown chevron, magnifier, the modal's export mark) are 0.7–0.85 gray instead. Result: pass (owner-marked 2026-10-23)
- **LEDG-39. Button marks.** Export, Save, Reset and Clear on the bar → four plain centered words, no
  mark. The modal's Export to CSV → a small mark on its left with the words still centered, about
  two-fifths the width of the Data set dropdown above it and centered under it. **Fail:** a button
  spanning the modal edge to edge with the mark pinned far left. Result: pass (owner-marked 2026-10-23)
- **LEDG-40. The search magnifier and the focus line.** `/bl show` → the search box looks as before:
  flat gray, a magnifier on its left, "Search items…" starting just past it, and typed text starting
  in the same place. Click into it → its border lights gold; press Escape → focus drops and the line
  goes back to gray; click in again and press Enter → the same. Rewritten 2026-10-22 for
  LibKa0s-Widgets-1.0's SearchBox (LibKa0s#52). Result: pass (owner-marked 2026-10-23)
- **LEDG-41. Marks carry no tooltips.** Hover every mark → none shows a tooltip; the four filter-bar
  buttons still show theirs. Result: pass (owner-marked 2026-10-10)
- **LEDG-42. The first click opens the menu.** Right after logging in, `/bl show`, click Store as the
  first dropdown you touch → the menu drops. Click Direction → its ▲/▼ rows are glyphs, not boxes.
  Result: pass (owner-marked 2026-10-10)
- **LEDG-43. Escape takes the menu with the window.** Open Store's menu, press Escape → the ledger and
  the menu both close. Export ▸ open Data set's menu ▸ Escape → modal and menu both close. Reopen, open
  the menu, click the modal's × → the same. Result: pass (owner-marked 2026-10-10)
- **LEDG-44. A slash close takes the menu.** Open any filter menu, `/bl hide` → window and menu close.
  Again with `/bl toggle` on an open window → the same. (`/bl show` closes nothing; the session window
  owns no such menu, so a filter menu stays open when it closes.) Result: pass (owner-marked 2026-10-10)
- **LEDG-45. One menu at a time; clicks land.** Open Store's menu, then click Character → Store closes,
  Character opens. Open Export, open Data set's menu, left-click in the ledger behind → the menu closes
  and the click lands on what is under the cursor in the same press. Right-click there → the same.
  Two presses where one should do is the regression. Result: pass (owner-marked 2026-10-10)
- **LEDG-46. A filter it can no longer list keeps its name.** Filter History to one Type only one
  character owns, Save, switch to a character with none of it (or `/bl test` and back) → the Type
  button reads the type's name, not "Type: All", and the row count is unchanged. The same for Store,
  Quality and Sub-type (Character always has its All and Current rows). Result: pass (owner-marked 2026-10-10)
- **LEDG-47. The ledger grip is the library's.** `/bl show` → a size grip sits in the bottom-right
  corner, 1px inside the edge, and darkens while pressed. Drag it out and in on both axes → the table
  and its header cells re-flow live. It stops at the width that shows every column, and the DB-size
  text in the footer never sits under the grip. Right-click the grip and drag → nothing happens.
  Result: pass (owner-marked 2026-10-10)
- **LEDG-48. Resize-only geometry survives a reload.** Without dragging the title bar, resize the
  ledger, releasing on the grip, then `/reload` and `/bl show` → the size you chose returns. Repeat,
  releasing well outside the grip, and `/reload` with the window open → it is still kept. Then Master
  controls ▸ Reset position, `/reload` → the default size and center return, not the old size.
  Result: pass (owner-marked 2026-10-10)
- **LEDG-49. Search suggestions.** On History, type two letters of an item you have moved → a list
  drops directly under the search box, exactly as wide as it, its top edge one gray line with the
  box's bottom edge, rows in quality colors (a gold movement reads "Gold" in pale gold), names that
  start with the letters first, at most eight. Down/Up move a gold highlight; Enter picks it → the
  box reads that name, the list closes and the table filters to it at once. Type again, press Escape
  → the list closes and the typed text stays. Type again and click a table row or the window title →
  the list closes. Filter Store to one store → only that store's names are offered. Widen and
  narrow the window → the list stays the box's width. Repeat the pick on Insights → the charts
  follow it. `/bl test` → the suggestions are the sample's names. Result: pass (owner-marked 2026-10-10)
- **LEDG-50. Each tab keeps its own filters and its own saved view.** On History set Store to one
  store, Character: All and a search term; switch to Insights → the bar reads its own state (stock
  on a first visit, Character: Current), not History's. Set Quality to Epic there and switch back
  → History's store, All and search term are exactly as you left them; back on Insights → Epic is
  still set. Save on each tab with different filters → each chat line names its tab. Press Clear on
  Insights → Insights' saved view, never History's; History is untouched. Press Reset on Insights →
  Insights goes to stock, then switch to History and press Clear → History's saved view is still
  there. `/reload` → each tab opens on its own saved view. Result: pass (owner-marked 2026-10-10)
- **LEDG-51. Typing still filters and suggests.** `/bl show`, type part of an item name → the
  History table filters after the short debounce, the suggestion list still opens directly under the
  box at its width, and picking a name applies it at once. Added 2026-10-22 (LibKa0s#52).
  Result: pass (owner-marked 2026-10-23)
- **LEDG-52. The test-mode strip.** `/bl test` → an amber strip with the info mark reads "TEST MODE: a
  sample ledger, not your bank. Combat ends it." directly under the title bar, the tabs, the filter
  bar and the History table start below it, and no red TEST MODE badge sits beside the title (procedure amended for one strip per mode, BL-10, 2026-10-23; for the docked strip, AD-88-BL, 2026-11-17). **Fail:** the
  strip overlapping the tabs or the table's header, or the badge beside it. Added 2026-10-22 (BankLedger#23).
  Result: owed (procedure amended for the docked strip and the library footer, AD-88-BL + AD-89-BL, 2026-11-17; last pass owner-marked 2026-10-23)
- **LEDG-53. Insights makes the same room.** In test mode, switch to Insights → its content is shifted
  down by the same amount, clear of the strip. Added 2026-10-22 (BankLedger#23). Result: pass (owner-marked 2026-10-23)
- **LEDG-54. Combat ends the strip.** In test mode, enter combat → test mode ends, the strip hides and
  the tabs, the filter bar and both panes move back up under the title bar. Added 2026-10-22 (BankLedger#23). Result: owed (procedure amended for the docked strip and the library footer, AD-88-BL + AD-89-BL, 2026-11-17; last pass owner-marked 2026-10-23)
- **LEDG-55. The strip's tooltip.** In test mode, hover the strip → a tooltip reads Test mode / Shows:
  a sample ledger, not your bank / Ended by: combat, /bl test, the launcher menu. Added 2026-10-22
  (BankLedger#23). Result: pass (owner-marked 2026-10-23)
- **LEDG-56. Opening in test mode.** With test mode on, close the window and `/bl show` → the strip
  is there at once and the table starts below it. Added 2026-10-22 (BankLedger#23). Result: pass (owner-marked 2026-10-23)
- **LEDG-57. One marker in test mode (SM-BL-10).** With the ledger open, `/bl test` → the amber strip
  sits under the title bar, there is NO red TEST MODE beside the title, the tabs, the filter bar and
  both panes start under the strip, and hovering the strip shows the Test mode tooltip. **Fail:** the
  badge beside the title, a pane under the strip, or no tooltip. Added 2026-10-23 (BL-10). Result: owed (procedure amended for the docked strip and the library footer, AD-88-BL + AD-89-BL, 2026-11-17; last pass owner-marked 2026-10-23)
- **LEDG-58. The simulation's cyan strip (SM-BL-11).** `/bl sim start bank` → the ledger window shows
  a CYAN strip under the title bar saying `SIM: Personal bank. Nothing here is saved. /bl sim stop ends it.`,
  and no word beside the title. Hover it → the SIM tooltip (SIM / Shows: a simulated bank visit;
  nothing here is saved / Ended by: /bl sim stop, combat, a real bank window). `/bl sim stop`
  → the strip goes and the tabs, the filter bar and both panes move back up under the title bar.
  **Fail:** an amber strip, a badge, or panes left low. Added 2026-10-23 (BL-10); procedure amended
  for the docked strip and the library footer (AD-88-BL + AD-89-BL, 2026-11-17), and 2026-12-09 for
  the strip's line and tooltip title as the code draws them (TS-4); last pass owner-marked
  2026-10-23. Result: pass (owner-marked 2026-12-10)
- **LEDG-59. A click raises the ledger window (SM-BL-ZS).** Open a bank so the session window shows,
  then `/bl show` and drag the ledger window over it. Click the session window → it comes to the
  front; click the ledger window → it is in front again. With `/bl config` open, drag the ledger
  window over the Settings panel and click each in turn → the one clicked is on top. Every dropdown
  of the filter bar still opens over the window. **Fail:** a click that leaves the other window on
  top. Added 2026-10-24 (item 030, BAN-Z01). Result: pass (owner, 2026-10-24)
- **LEDG-60. The row menu lets the dismissing click through (SM-BL-ZS).** Right-click a History row
  → the menu opens over the window. Left-click an empty part of the window → the menu closes. Open
  it again and right-click a different row → the menu re-opens at that row in the same click. Open
  it again, then click the title bar's close button → the menu closes and the window closes in that
  one click. Pick an entry (Link to chat) → it runs. **Fail:** a click that only closes the menu, a
  menu that closes under its own entry, or any click that does nothing. Added 2026-10-24 (item 030,
  BAN-Z03). Result: pass (owner, 2026-10-24)
- **LEDG-61. The row menu closes with the window (SM-BL-ZS).** Right-click a History row, then press
  Escape → the window and the menu both go. Repeat with the Show window key binding and with
  `/bl hide` → the same. Click anywhere afterwards → the click works (nothing invisible ate it).
  **Fail:** a menu floating over nothing, or a swallowed click. Added 2026-10-24 (item 030,
  BAN-Z09). Result: pass (owner, 2026-10-24)
- **LEDG-62. A click raises the export dialog (SM-BL-ZS).** Open the export dialog from the filter
  bar, then `/bl debug` and `/bl sim` so the console and the step panel overlap it. Click the export
  dialog → it comes to the front; click the console → it does. Its Data Set menu still opens over it,
  and Copy CSV still opens the copy window above it. **Fail:** a click that leaves another window on
  top, or a copy window under the dialog. Added 2026-10-24 (item 030, BAN-Z05). Result: pass (owner, 2026-10-24)
- **LEDG-63. The window chrome after the move (FX-BL-SIZE).** Open the ledger window → it wears its
  edge and its close control. Drag it, resize it with the grip, `/reload` → it reopens where you left
  it, at that size. Hover the close control → it takes the skin's hover color; click it → the window
  closes. Open the session window and the export dialog → both wear the same edge and close control.
  Run *Reset position* → the ledger window goes back to the center. **Fail:** a Lua error, a window
  with no edge or no close control, or a position lost across the `/reload`. Result: owner reported pass (2026-12-25)
- **LEDG-64. The strip sits directly under the title bar (AD-88-BL, LibKa0s#88).** `/bl show`, note
  where the History and Insights tabs sit, then `/bl test` → the amber strip spans the window's full
  width inside its edge, flush under the title bar with no gap, and the tabs, the filter bar and the
  table all move down by the strip's height; nothing is covered. Switch to Insights → the same.
  `/bl test` again → everything moves back up to where it was. `/bl sim start bank` → the cyan strip
  takes the same place, and `/bl sim stop` puts the window back. Resize the window → the strip keeps
  the full width. **Fail:** a strip between the filter bar and the table, a gap above it, a tab or a
  dropdown under it, or chrome left low after the strip goes. Added 2026-11-17. Result: owner reported pass (2026-12-25)
- **LEDG-65. The footer is the library's, 24 px (AD-89-BL, LibKa0s#89).** `/bl show` under Ka0s
  Default → the footer has no dark band: the window's own background shows through, with one faint
  hairline along its top. `Showing n of N` sits at the left and `Database ~size` at the right, both
  in the same muted gray, centered in a footer a little taller than before (24 px), with the size
  text clear of the grip, and the grip in the bottom-right corner still resizes. The table's last row
  ends above the hairline. Type in the search box → the count follows. Switch through the other
  skins with the window open, no reload → the hairline and both lines repaint. **Fail:** a filled
  band, text under the grip, a row under the hairline, or a dead grip. Added 2026-11-17. Result: owner reported pass (2026-12-25)
- **LEDG-66. The ledger window's settings mark (AD-86-BL, LibKa0s#86).** `/bl show` under Ka0s
  Default → the title bar's right end carries two marks, left to right a gear and the close ×, the
  gear a little left of the ×, both on the band's middle and the title still centered. Hover the gear →
  it turns orange (`text.link`) and "Open settings" shows above it; leave → it goes back to gray, the
  same gray as the ×. Hover the × → it still turns red and says "Close". Click the gear → the
  Settings panel opens on Ka0s Bank Ledger and comes up over the ledger window, which stays open.
  Switch to Obsidian with the window open, no reload → the gear repaints in that skin's gray, and its
  hover is that skin's link color. **Fail:** no gear, a gear right of the ×, a gear that opens nothing
  or another addon's settings, the panel under the window, or a Lua error. Added 2026-11-17. Result: owner reported pass (2026-12-25)
- **LEDG-67. The export dialog is a companion: the close alone (FB-BL-01, S-T5; LibKa0s v1.112.0,
  WidgetsHeader minor 2; standalone-windows, *Settings is on every window but a companion*, v2.119.0).**
  `/bl show`, then Export on the filter bar → the dialog's title bar carries the close × alone at its
  right end, 6 px in, with no gear; the title stays centered. Hover the × → it turns red and says
  "Close"; click it → the dialog closes and the ledger window stays open. Open the dialog again and
  click Export to CSV → the copy window opens with its close × alone, no gear. The ledger window and
  the session window still carry their gear (LEDG-66, SESS). **Fail:** a gear on the export dialog or
  on the copy window, a gear missing from the ledger or session window, or a Lua error. Rewritten
  2026-11-24 (it checked the dialog's gear, added 2026-11-17). Result: owner reported pass (2026-12-25)
- **LEDG-68. History tooltips open beside the window (AD-92-BL, LibKa0s#92).** `/bl show` with the
  window in the middle of the screen. Hover an item row → the item's tooltip, with its *Shift-click
  to link · right-click for options* line, opens just right of the window, its top level with the
  row, covering no row. Hold Shift over an equippable item → the comparison opens on the far side
  of it, away from the window. Hover a gold row → its gold tooltip in the same place. Hover a column
  header → its tooltip in the same place, level with the header. Drag the window to the right edge
  of the screen and hover the same row → the tooltip now opens left of the window. **Fail:** a
  tooltip over the rows, off the row's right corner or under the cursor, a tooltip that opens on the
  same side when there is no room, or lost lines. Added 2026-11-18. Result: owner reported pass (2026-12-25)
- **LEDG-69. Filter-bar and strip tooltips sit above their control (AD-92-BL, LibKa0s#92).** `/bl
  show`. Hover Export, Save, Reset and Clear in turn → each tooltip is centered just above its
  button, not below it, and covers none of the filter bar's other controls' labels. `/bl test` and
  hover the test-mode strip → its tooltip (Test mode, what it shows, what ends it) is centered above
  the strip. Move the window to the top of the screen and hover the strip again → the tooltip flips
  below the strip. **Fail:** a tooltip under the button, under the cursor or off a corner, or lost
  lines. Added 2026-11-18. Result: owner reported pass (2026-12-25)

- **LEDG-72. An item tooltip that fills in late stays on screen (RV124A-BL, Tooltip minor 2 FollowGrowth).**
  `/reload` (so item data is not cached yet), `/bl show` and drag the ledger window to the bottom of the
  screen. Hover an item row near the window's bottom edge whose item you have not looked at this
  session → the tooltip opens beside the window, and when its lines arrive and it grows it is placed
  again: its bottom stays on the screen and it moves to the other side of the window if it no longer
  fits where it opened. Do the same on a session window row (`/bl session`). **Fail:** a tooltip whose
  bottom runs off the screen after it fills in, or one that ends up over the window. Added 2026-12-01.
  Result: owner reported pass (2026-12-25)
- **LEDG-73. A leave hides only the tooltip its element owns (RV124A-BL, Tooltip minor 2 HideFor).**
  `/bl show`. Sweep the pointer quickly down several History rows, then across the filter bar's buttons
  and the Insights cards and bars → each tooltip shows for the element under the pointer, and the
  tooltip of the element you moved onto is never blanked by the leave of the one you left. Leave the
  window entirely → the tooltip hides. **Fail:** a tooltip that flickers off as the pointer moves
  from one element to the next, a tooltip left up after the pointer leaves the window, or a Lua error.
  Added 2026-12-01. Result: owner reported pass (2026-12-25)
- **LEDG-74. The row menu stays on screen at the bottom edge (BLS-5, frame-layering-§4).** `/bl show`,
  drag the ledger window down until its bottom edge sits on the screen's bottom edge, scroll the
  History list to its end and right-click the last visible row → the whole menu, Delete included, is
  on screen (it is pushed up rather than hanging below the edge). **Fail:** any entry of the menu cut
  off by the screen's edge. Added 2026-12-08. Result: owner reported pass (2026-12-25)
- **LEDG-75. The placeholders name real items of this client (TS-1).** Client: both. `/bl test` →
  every Item cell names a real item of the client, each in its own quality's color. On Retail:
  Midnight trade goods, consumables and gear first (Refulgent Copper Ore, Bright Linen, Sunfire Silk,
  Flask of the Magisters, ...), with Linen Cloth, the Hearthstone, Thunderfury and Sulfuras among
  them, and an Artifact (Ashbringer) and an Heirloom (Bloodied Arcanite Reaper) row once each. On WoW
  Forever: classic items only (Linen Cloth, Copper Ore, Arcanite Bar, Black Lotus, Lionheart Helm,
  Thunderfury, ...), no Artifact or Heirloom row and nothing from Retail. Export the sample as CSV and
  open two `wowhead` links → each opens the item its row names. Leave test mode; away from a bank,
  `/bl session` → the preview's rows name Refulgent Copper Ore, Bright Linen, Flask of the Magisters
  (Retail) or Linen Cloth, Copper Ore, Flask of the Titans (WoW Forever), then Thunderfury and the
  Hearthstone. Close it. With your bags emptied to fewer than four distinct items, `/bl sim start
  bank` → its rows name Refulgent Copper Ore, Bright Linen, Silvermoon Health Potion (Retail) or Linen
  Cloth, Copper Ore, Healing Potion (WoW Forever), and the Hearthstone; hover a History row → the
  item's own tooltip with its icon, never *Retrieving item information* or a blank icon. `/bl sim
  stop`. Record the Retail and the WoW Forever results on two lines. **Fail:** a bare id, `Item
  <id>`, a blank icon, a Retail item on WoW Forever, a Wowhead link to a different item, a Linen Cloth
  in epic purple, or a Lua error. Added 2026-12-09. Result: pass (owner-marked 2026-12-10) on Retail
  Result: pass (owner-marked 2026-12-10) on WoW Forever
- **LEDG-76. A gold amount too wide for its cell (TS-6).** Client: both. `/bl test`, sort by Qty
  descending → the top gold rows (about 9,876,543 g at the Warband Bank and 2,500,000 g at the Guild
  Bank on Retail; about 213,456 g and 50,000 g at the Guild Bank on WoW Forever) are cut short in the
  Qty cell; hover one → the tooltip's Amount line shows the whole amount in coins. Insights → the gold
  cards read the larger totals in coins, whole. **Fail:** a Qty cell spilling into the next column, a
  tooltip that truncates too, or a gold card cut short. Added 2026-12-09. Result: pass (owner-marked 2026-12-10)
- **LEDG-77. The ledger window folds to its title bar (MIN-BL; standalone-windows, *The minimize
  mark*).** Client: both. `/bl show`, resize the window taller than its default and drag it somewhere
  off center → its title bar reads, left to right, the padlock, a minimize mark, the gear and the
  close. Hover the minimize mark → *Minimize window* above it. Click it → the window shrinks to its
  title bar where it stood (the title bar does not move), the tabs, the filter bar, the table, the
  footer and the resize grip are gone, and the mark now reads *Expand window* with a plus face. Drag
  the folded bar and close it with Escape, then `/bl show` → it opens folded where you left it.
  `/reload` → still folded. Click the mark → the window comes back at the height you gave it, on the
  tab you were on, with the other tab's pane hidden. Fold it, tick Test mode → no amber strip shows,
  and the title bar says TEST MODE in amber beside the title; expand → the strip is back and the
  word is gone (amended by FF-3: the word is the fold's marker, in the strip's color). Untick Test mode. Fold it, switch to another profile (`/bl config` ▸ Profiles) → the
  window lays out from that profile (expanded on a profile that never folded it). Fold it in combat
  on a training dummy → it folds and expands (no secure child). The Export dialog and the copy window
  carry no minimize mark. **Fail:** the title bar moving on a fold, a folded height written as the
  window's size (it reopens short after an expand and a `/reload`), a pane, the strip or the grip
  showing while folded, the wrong tab after an expand, or a Lua error. Added 2026-12-14. Result: pass (owner-marked 2026-12-16)
- **LEDG-78. The folded ledger window keeps its marker through a simulation and every mode change
  (TS-6, `docs/test-sim/2026-12-14/`; preview-mode, *A minimized window keeps a marker*).** Client:
  both. `/bl show`, fold the window → no word in the title bar (live data). `/bl sim` and start
  Personal bank → the folded title bar says SIM in cyan and no cyan strip shows; expand → the cyan
  strip reads `SIM: Personal bank. Nothing here is saved. /bl sim stop ends it.` and the word is
  gone. Fold it, `/bl sim stop` → the word goes; expand → no strip. Fold it, tick Test mode →
  TEST MODE in amber; untick → the word goes. Tick Test mode, fold the window, pull a training dummy →
  test mode ends and the word goes; out of combat, expand → no strip. Repeat the SIM step under
  two other skins → the word takes that skin's strip color and stays legible on each title band.
  **Fail:** a folded window in test mode or a simulation with no word, a word left after the mode
  ended, a strip over a folded window, or a Lua error. Added 2026-12-14; colors amended by FF-3 (the
  word is the fold's marker, LibKa0s v1.134.0). Result: pass (owner-marked 2026-12-16)
- **LEDG-79. The ledger window fades in and out (LibKa0s#98, FF-2).** Client: both. Defaults on the
  Window tab (on, 0.20, 0.20). `/bl show` → the window fades in over about a fifth of a second, not
  popping in. Its close button → it fades out, then is gone. `/bl toggle` twice in quick succession
  (bind *Toggle ledger window* to a key and double-tap it) → the second press catches the fade-out and
  the window fades back to full, still open. Set Master alpha to 0.6, close and reopen → the fade-in
  ends at 0.6, not at full. Set both durations to 1.0 → the fades are slow and plainly visible. Set
  both to 0 → it opens and closes at once. Untick **Fade windows and displays** with the durations at
  1.0 → it opens and closes at once. Escape still closes it at once. **Fail:** a pop-in with the fade
  on, a second press that hides the window, a fade-in ending at full opacity under a lower Master
  alpha, any fade at 0 s or with the fade off, or a Lua error. Added 2026-12-15. Result: pass (owner-marked 2026-12-16)
- **LEDG-80. The Export dialog fades in and out (LibKa0s#98, FF-2).** Client: both. Open the ledger
  window, press Export → the dialog fades in over the window. Its close button → it fades out. With
  both durations at 0, or the fade off, it opens and closes at once. The Data Set menu still closes
  with the dialog. **Fail:** a pop-in with the fade on, a fade with it off, a menu left floating, or a
  Lua error. Added 2026-12-15. Result: pass (owner-marked 2026-12-16)
- **LEDG-81. The folded ledger window's mode word is the fold's own (LibKa0s v1.134.0, FF-3,
  preview-mode, *A minimized window keeps a marker*).** Client: both. Ka0s Default. Tick Test mode,
  fold the ledger window → TEST MODE sits just right of the title, in the amber of the test strip, in
  the title's own font and size, never larger than the title (R8-BL1), and no amber strip shows. Expand → the strip is back
  and the word is gone. `/bl sim`, Personal bank, fold → SIM in the cyan of the sim strip. Switch to
  two other skins while folded → the word repaints in each skin's strip color. **Fail:** a red word
  (the old hand-built badge), a word in a bigger font than the title, two words at once, a word that keeps the old skin's color, a strip over
  the folded window, or a Lua error. Added 2026-12-15. Result: pass (owner-marked 2026-12-16)
- **LEDG-82. Test mode and the skin picker's preview open the ledger window with a fade (FF-2,
  `docs/test-sim/2026-12-16/` TS-3).** Client: both. General > Window: both durations at 1.0. With the
  ledger window closed, tick Master controls → *Test mode* → the window fades in slowly with the amber
  strip. Untick it → the window stays open on your ledger. Close the window and, while it is still
  fading out, open the skin picker (`/bl skin`) and pick a skin's preview → the window fades back in
  with test mode's rows. Leave the preview → the window fades out and is gone. Put both durations back.
  **Fail:** a pop-in, a window left open after the preview it was opened for, or a Lua error. Added
  2026-12-16. Result: pass (owner-marked 2026-12-17)
- **LEDG-83. The title bars read the bare name (WT-BL, BL-63).** Client: both. `/bl show` → the ledger
  window's title bar reads **Bank Ledger**, not *Ka0s Bank Ledger*. Open a bank → the session window
  reads **Bank Ledger · Current Banking Session**, clear of its marks at the window's smallest width.
  The bar's **Export** on History → the dialog reads **Bank Ledger · Export History**; on Insights →
  **Bank Ledger · Export Insights**. Export either → the copy window reads **Bank Ledger · Export
  (Ctrl+C, then Esc)**. `/bl sim` → the step panel reads **Bank Ledger - SIM**. `/bl debug show` → the console reads **Bank Ledger — Debug**. The brand stays where the addon
  sits beside others: the settings category and page headers, the key-binding header and the broker
  label still read *Ka0s Bank Ledger*. **Fail:** any of these title bars reading *Ka0s Bank Ledger*,
  a title cut off or under a mark, or a Lua error. Added 2026-12-18. Rewritten 2026-12-31 (BL-63: the
  middle dot, and the export dialog's and copy window's titles). Result: pass (the owner's word, 2027-01-01)
- **LEDG-84. The search box's clear mark (PL-R-BankLedger, LibKa0s v1.137.0).** Client: both.
  `/bl show`, type part of an item name → an "x" appears at the box's right edge and the typed text
  stops short of it; the table filters a moment after the last key (one pause, not two). Hover the
  "x" → a "Clear" tooltip. Click it → the box empties, keeps the keys, the "x" goes and the table
  shows every row at once. Set a filter and a search, then press the bar's **Clear** → the whole tab
  view resets as before (it stays the view reset). Pick a suggested name → it applies at once.
  Type a search and at once `/bl disable`, then `/bl enable` and `/bl show` → the table is filtered
  by the text the box holds. **Fail:** no "x" with text in the box, an "x" on an empty box, the table lagging a second
  pause after typing or after the click, or a Lua error. Added 2026-12-20. Result: owner reported pass (2026-12-25)
## INS
- **LEDG-85. A big ledger stays smooth on History (PL-R-BankLedger step 3).** Client: both. Use a
  ledger of several thousand rows (a long-played account, or `/bl test` for the sample). `/bl show`,
  close, `/bl show` again → the reopen is instant. Sort by a column, pick a Character, type a search,
  set Group: Day and fold and unfold a day → each answers without a visible hitch. Group: Day heads
  each group with the right local date (check a row near midnight against its Time cell), including
  across a daylight-saving change if the ledger has one. With the bank open, move an item → its row
  appears and the settings History tab's storage line counts it. **Fail:** a visible stall on a
  reopen or a fold, a row under the wrong day, a recorded row missing until a reload, or a Lua
  error. Added 2026-12-20. Result: owner reported pass (2026-12-25)
- **LEDG-86. Export builds a big CSV behind "Preparing…" (PL-R-BankLedger item 6).** Client: both.
  On a ledger of more than 1,000 rows, open Export, pick All Data and press **Export to CSV** → the
  button reads *Preparing…* for a moment (no freeze), then the copy window opens with every row; a
  second press while it reads Preparing does nothing. Do it again on Insights → the same, with the
  Insights CSV. Press it, then close the dialog before the copy window opens → no copy window opens
  and the button reads *Export to CSV* next time. Press it on History, then (still Preparing) click
  the Insights tab and the bar's **Export** → the dialog reads *Bank Ledger · Export Insights*, the
  button *Export to CSV*, and no History CSV opens. A small export (Current View with a narrow filter)
  opens the copy window at once. **Fail:** a freeze on the press, a CSV missing rows, a copy window
  after the close, the button stuck on Preparing, or a Lua error. Added 2026-12-20. Rewritten
  2026-12-31 (BL-63: the dialog's title). Result:
- **LEDG-87. Search suggestions keep up with typing (PL-R-BankLedger item 7).** Client: both. On a
  big ledger, type an item name into the search box letter by letter, then delete back → the list
  under the box follows without a stutter and still ranks the names as before. Change the Character
  filter and type again → the list offers only that character's names. Move an item at the bank,
  then type its name → it is offered. **Fail:** a stutter per key, a name from outside the filter, a
  newly recorded item missing, or a Lua error. Added 2026-12-20. Result: owner reported pass (2026-12-25)
- **LEDG-88. The Export dialog is the library's (IR-R-BankLedger, LibKa0s#159).** Client: both. On
  History press the bar's **Export** → a dialog titled *Bank Ledger · Export History* over the
  ledger window, centered on it, with a **Data set** dropdown (All Data, Current View), a **Format** dropdown offering *CSV* and
  *TSV* only, and a full-width **Export to CSV** button with the export mark just left of the words; the
  title bar carries the close alone. Pick TSV → the button reads *Export to TSV*; export → paste into a
  spreadsheet → the same columns as CSV, lined up. On Insights the Format dropdown offers CSV, TSV,
  Markdown and Plain text, and a Markdown export pastes as a table. Each export over the same rows
  matches what the CSV export wrote before this run (same columns, same order, same quoting). Escape
  closes the dialog with an open dropdown menu. Master scale, Master alpha and Lock frame reach it as
  before (locked: the title bar does not drag), and the skin paints it on a switch. **Fail:** a
  missing Data set or Format row, the mark away from the words, a column moved or missing, a menu
  left floating after the close, the dialog under the ledger window, or a Lua error. Added
  2026-12-22. Rewritten 2026-12-31 (BL-63: the dialog's title). Result:
- **LEDG-89. A big export steps, shows its progress and cancels (IR-R-BankLedger, LibKa0s#159).**
  Client: both. On a ledger of several thousand rows open Export, All Data, CSV, press the button →
  it reads *Preparing... N% (click to cancel)* with N climbing and no freeze, then the copy window
  opens with every row. Press again, then click the button while it reads Preparing → it returns to
  *Export to CSV* and no copy window opens. Press, then close the dialog (its close, or Escape) →
  no copy window opens. Press, then switch to Insights and press the bar's **Export** → the dialog
  reads *Bank Ledger · Export Insights* and no History CSV opens. Insights' own export opens its copy window
  (briefly Preparing when its summary is not cached). Start one in combat → it still completes
  with no error. Supersedes LEDG-86's "a second press does nothing": a press on Preparing now
  cancels. **Fail:** a freeze before the copy window, a copy window after a cancel or close, the
  button stuck on Preparing, a missing row, or a Lua error. Added 2026-12-22. Rewritten 2026-12-31
  (BL-63: the dialog's title). Result:
- **LEDG-90. Titles and settings pages after LibKa0s v1.138.0 (IR-R-BankLedger, #140, #160).**
  Client: both. Shrink the ledger window to its minimum and fold it; open the session window
  (`/bl session`), the Export dialog, the sim panel (`/bl sim`) and the debug console → every
  title reads whole and centered, none clipped or overlapping its marks (a title too long for its
  bar slides left and ends in "..."), and the folded ledger's mode word sits right after the title.
  In the settings, switch between General's tabs, the Window tab and Profiles, change profile and
  switch the skin → each page redraws with its current values, nothing stale and nothing blank.
  **Fail:** a clipped or overlapping title, a page showing another profile's or skin's values, a
  blank page, or a Lua error. Added 2026-12-22. Result: owner reported pass (2026-12-25)
- **LEDG-91. A sample or simulated ledger is marked on the Export dialog (BL-171, LibKa0s#171).**
  Client: both. Turn test mode on and open Export. An amber strip under the title says the rows are
  samples, and no row is covered. Turn test mode off with the dialog open: the strip goes and the
  dialog shrinks back. Do the same with `/bl sim start`: the strip is cyan. **Fail:** no strip, a
  strip over a control, or a Lua error. Added 2026-12-28. Result: pass (owner-marked 2026-12-29)
- **LEDG-92. The copy window carries the marker, the text does not (BL-171, LibKa0s#171).** Client: both.
  Export while test mode is on. The copy window carries the same strip. Turn test mode off while it is
  open: its strip stays, because its text is still samples. The copied text holds no such line.
  Added 2026-12-28. Result: pass (owner-marked 2026-12-29)

- **INS-1. Stat cards.** Open Insights → fourteen cards: three rows of four, then two double-width
  (date range, busiest day). Hover each → what it counts. No value or biggest-move card. Result: pass (owner-marked 2026-10-10)
- **INS-2. Card text fits.** Every card shares one headline size; the date-range and busiest-day
  strings shrink to one line rather than clip or wrap. Result: pass (owner-marked 2026-10-10)
- **INS-3. Net colors.** Net items and Net gold → green `+` when positive, red `-` when negative, a gray
  dash at zero. Result: pass (owner-marked 2026-10-10)
- **INS-4. Deposits vs Withdrawals.** One back-to-back bar: withdrawals grow left in red, deposits
  right in green, scaled against the larger; its center line on the companions' axis. A caption row
  below reads `Withdrawals <n> · <pct>%` left in red and `Deposits <n> · <pct>%` right in green, still
  readable on a slice that is almost all one direction (the small side keeps a sliver). Hover either
  half → its name and exact count. Result: pass (owner-marked 2026-10-10)
- **INS-5. By Character.** Movements By Character → class colors and real class icons, never a raw
  `|TInterface\...|t` path. Movements By Character × Store → one left-aligned segment per store, each
  hover-tipped, with a legend. Result: pass (owner-marked 2026-10-10)
- **INS-6. Back-to-back companions.** Every `× Deposits/Withdrawals` companion → red grows left of a
  center line in the same position on every row, green right; a mostly-withdraw row leans left. Hover
  → direction and count. Legend reads Withdraw then Deposit. Result: pass (owner-marked 2026-10-10)
- **INS-7. Companion titles.** Under Movements By Item Type → Movements By Item Type ×
  Deposits/Withdrawals, not Item Type × …; the same for Store, Quality, Sub-type and Character. Result: pass (owner-marked 2026-10-10)
- **INS-8. By Quality.** Movements By Quality → Poor→Legendary in the game's quality colors, followed
  by its companion. Result: pass (owner-marked 2026-10-10)
- **INS-9. Type and Sub-type bars.** Visibly different colors (no two adjacent alike), each with a
  legend and its own companion whose labels keep the parent's colors; a parent capped at 12 bars has
  a companion capped at 12. Result: pass (owner-marked 2026-10-10)
- **INS-10. The per-day strip.** Movements (and gold, if any) share an x-axis with the hour and weekday
  charts; quiet days show a faint ghost bar; the rotated date labels thin out and never overlap; hover
  names the day and figure. No value-moved strip. Result: pass (owner-marked 2026-10-10)
- **INS-11. By Hour Of Day.** All 24 buckets, empty ones included. Result: pass (owner-marked 2026-10-10)
- **INS-12. An enriched slice.** In test mode → every store has a bar, both directions show on every
  split chart, and the character, zone, type and quality spreads are visibly uneven. Result: pass (owner-marked 2026-10-10)
- **INS-13. Top Of The List.** A three-column grid under ITEMS (Top Items By Movements, then By
  Quantity, each All / Deposits / Withdrawals), CATEGORIES (Top Type · Sub-type), WHERE (Top Banking
  Spots) and BY STORE (a sub-section per store with movements, each its own row of three; a coin-only
  store absent). A slice with no withdrawals has no Withdrawals column rather than an empty panel. Names
  in quality color, a truncated one full on hover. No Top Items By Value. Result: pass (owner-marked 2026-10-10)
- **INS-14. The GOLD block.** Move gold, refresh → the GOLD divider and its two charts. Filter out every
  gold movement → the whole block disappears rather than rendering empty. Result: pass (owner-marked 2026-10-10)
- **INS-15. Insights keeps its own filter.** Filter on History, switch to Insights → the numbers and
  bars reflect Insights' own filter state (stock on a first visit), not History's. Filter Insights to
  one store → every number and bar reflects that store; switch to History and back → still that
  store. Result: pass (owner-marked 2026-10-10)
- **INS-16. Resize.** Resize the window → cards re-flow, bars and strips re-stretch, the Top Of The List
  columns stay side by side. Result: pass (owner-marked 2026-10-10)
- **INS-17. Live update.** With Insights open, move something at a bank → it updates. Result: pass (owner-marked 2026-10-10)
- **INS-18. Empty ledger.** After a purge (CAPT-17) → the cards read 0 and one centered line replaces
  every section: `No movements match your filters.` while any filter is set (Character: Current, the
  default, counts), or `No bank movements recorded yet. Open your bank and move something.` on
  Character: All with nothing else set. Result: pass (owner-marked 2026-10-10)
- **INS-19. Every chart shape after the move (FX-BL-SIZE).** In test mode open Insights → the bars, the
  stacked bars, the back-to-back companions with their legends, the Day and Hour strips and the Top
  Of The List panels all draw as INS-11 to INS-13 describe, and hovering one of each shows its tip.
  **Fail:** a Lua error, or a section that draws empty or misplaced. Result: owner reported pass (2026-12-25)
- **INS-20. Every Insights tip opens beside the window (AD-92-BL, LibKa0s#92).** In test mode open
  Insights with the window in the middle of the screen. Hover a card, a bar, one side of a split bar,
  a stacked segment, a Day strip column, a Top Of The List row and a legend swatch in turn → each
  tip opens just right of the ledger window, its top level with what you hover, and stays put while
  the mouse moves over that element. Drag the window to the right edge of the screen → the tips open
  left of it. **Fail:** a tip that follows the cursor, a tip over the charts, or lost text. Added
  2026-11-18. Result: owner reported pass (2026-12-25)
- **INS-21. Insights shows a loading state while a big pass runs (PL-R-BankLedger item 4).** Client:
  both. On a ledger of more than 3,000 rows (`/bl test` is smaller, so use a real one), switch to
  Insights → the tab answers at once with a loading indicator at the top of the pane, and the cards
  and charts arrive a moment later with the footer's count; no freeze on the click. Switch back to
  History and to Insights again → the charts paint at once (kept). Change a filter on Insights → the
  loading indicator shows again, then the new figures. **Fail:** a freeze on the switch, an indicator
  that never goes, stale figures after the filter, or a Lua error. Added 2026-12-20. Result: owner reported pass (2026-12-25)
- **INS-22. Leaving Insights mid-pass drops it (PL-R-BankLedger item 4).** Client: both. On the same
  big ledger, switch to Insights and at once back to History, or close the window → nothing paints
  later and no error appears. Reopen on Insights → the pass starts again and lands. Enter combat
  while the indicator shows → it holds and finishes after combat. **Fail:** charts drawn on History,
  a pass that never finishes, or a Lua error. Added 2026-12-20. Result: owner reported pass (2026-12-25)
- **INS-23. The cards wear the figure-box look.** Client: both. In test mode open Insights → each of the
  fourteen cards has its caption first, small and muted, and its figure under it, larger and white,
  both centered, the cards the size they were. *Net items* and *net gold* alone keep green or red.
  Beside Ka0s Loot History's Farm Session boxes on the same skin → the same fill, edge and text colors.
  Shrink the window to its minimum → the *date range* and *busiest day* figures stay on one line, clear
  of their captions. Switch through a few skins → fill, edge, caption and figure follow each one.
  **Fail:** a gold figure, a figure over its caption, the two overlapping, a card of another size, or
  a card left in the old skin. Added 2026-12-26. Result: pass (the owner's word, 2027-01-01)
- **INS-24. When The Bank Is Used (BL-169, LibKa0s#169).** Client: both. Open Insights with a week of
  data, or `/bl test`. When The Bank Is Used shows days down and hours across, quiet hours green, the
  busiest red, empty hours dark. Hover a cell, a day and an hour: each names itself and its count.
  Change the date, store and character filters: the map follows. Change the skin: the map recolors at
  once. **Fail:** a count that does not match its tip, a day or hour out of place, cells left behind
  by an empty filter, or a Lua error. Added 2026-12-28. Result: pass (owner-marked 2026-12-29)
- **INS-25. The sample's busy hours do not move with the clock (TS-1 of `docs/test-sim/2026-12-30/`).**
  Client: both. In the morning or around midday, `/bl test` and open Insights → Movements By Hour Of Day
  peaks between 17:00 and 23:00 with next to nothing from 00:00 to 06:00, and When The Bank Is Used
  has its red cells in the same evening hours. Close test mode and turn it on again a few hours later
  → the same busy hours. On History no sample row is dated later than now. **Fail:** a peak in the
  early or middle hours, a peak that moved, a row in the future, or a Lua error. Added 2026-12-30.
  Result: pass (the owner's word, 2027-01-01)
- **INS-26. The per-day strip keeps today after the clocks go back (TS-2 of `docs/test-sim/2026-12-30/`).**
  Client: both. Where daylight saving ended in the last 90 days, on a ledger with a movement from before
  the change and one from today, open Insights on Date: All, Character: All → the Day strip's last bar is
  today's, and the day of the change has one bar. **Fail:** yesterday as the last bar, a day listed
  twice, or a Lua error. Added 2026-12-31. Result: pass (the owner's word, 2027-01-01)
- **INS-27. The charts follow Date format and Time format (SC-1 of `docs/settings/2026-12-31/`).**
  Client: both. `/bl test`, open Insights, and General → Interface beside it. On the defaults the days
  under Movements Over Time and Gold Moved Over Time read like 7/11 and the hours like 18, as before;
  hover a day → its date reads like 11-Jul-2026, as the *busiest day* card does. Pick each other **Date
  format** → the open charts change at once: 07-11 for the year-first form, 11/7 for day first, 7/11
  for month first, with the full date in that form in the hover texts and on the card. Pick 12-hour →
  Movements By Hour Of Day and When The Bank Is Used read like 6 PM, uncut, axis and hover texts alike. Hover
  both rows in the settings → "How dates are written in the ledger window." and "How times are written
  in the ledger window.". Export Insights → its days and hours still read like 2026-07-11 and 18:00.
  **Fail:** a chart left in the old form, an hour label cut off or over its neighbor, an export that
  changed, or a Lua error. Added 2026-12-31. Result: pass (the owner's word, 2027-01-01)

## FILT

- **FILT-1. Blacklist from a row.** Right-click a ledger row ▸ Blacklist item → `[BL] blacklisted
  <name> — manage it in Settings > General > Filters > Blacklist.`, naming the tab and sub-tab.
  Whitelisting names General > Filters > Whitelist. Rewritten 2026-10-24 (item 020). Result: pass (owner, 2026-10-24)
- **FILT-2. Blacklisting is point in time.** Move that item to your bank again → no new row, and the
  row you clicked is still there. Result: pass (owner-marked 2026-10-10)
- **FILT-3. A list entry.** Filters ▸ Blacklist → the item with an X on the left, its icon, its name,
  its id in gray, no Remove button. Hover → the game's item tooltip. Click the X → removed. Result: pass (owner-marked 2026-10-10)
- **FILT-4. Three ways to add.** In the add box, shift-click an item link, type a bare item id, and type
  an item's name in lower case (one in your bags) → each lands on the list. An uncached id reads
  `Unknown item <id>` and fills in its name a moment later with no reopen. Result: pass (owner-marked 2026-10-10)
- **FILT-5. The whitelist beats the quality floor.** Whitelist an item, set Minimum quality to Epic,
  move the item → still recorded. Result: pass (owner-marked 2026-10-10)
- **FILT-6. The name dropdown.** Type two or more letters of a recorded item → a list under the box,
  above the panel and not clipped: icon, name in quality color, id in gray. A crafted-quality item
  shows one row per rank you carry, recorded or listed, each with its tier icon, and no other rank; a
  name with one known rank adds that rank on Enter. Over ten matches end in a gray `+N more`. Result: pass (owner-marked 2026-10-10)
- **FILT-7. Picking adds.** Click a row, or Up/Down and Enter → that id added once, the box clears, the
  dropdown closes. Escape or a click elsewhere closes it without adding. A name several ranks share,
  typed in full with Enter and no pick → nothing added, the orange line reads `Several items are named
  '<name>' — pick one from the list, or use the id.`, the ranks stay listed. Result: pass (owner-marked 2026-10-10)
- **FILT-8. A name not seen this session.** `/reload`, then with a recorded (or listed) item not in
  your bags, type its exact name, Enter → added, perhaps after a gray `Looking up items...`. On a large,
  uncached ledger the first name after a `/reload` can take up to about ten seconds; later ones answer
  at once. Result: pass (owner-marked 2026-10-10)
- **FILT-9. A name nothing knows is refused.** Type the exact name of a real item you have not carried
  this session, on neither list and never recorded, Enter → nothing added, the text stays, the orange
  line reads `No item named '<text>' that the game can find. Names work for items you carry (or carried
  this session), items on either list and items your ledger has recorded; otherwise use the id or
  shift-click a link.` The box's tooltip ends with the same sentence. Its id or link still adds it.
  Result: pass (owner-marked 2026-10-10)
- **FILT-10. Two to a row.** With at least five blacklisted items → entries two to a row, left to right
  then down, the X, icon and name aligned across both columns and down each. Whitelist → the same.
  Result: pass (owner-marked 2026-10-10)
- **FILT-11. An odd count.** With an odd count → the last row has one entry in the left column and
  empty space on the right, not one stretched entry. Result: pass (owner-marked 2026-10-10)
- **FILT-12. Long names truncate.** Blacklist an item with a long name → cut at the tail, not wrapped (a
  long one may lose its gray `(id)`); hovering still names the item. Result: pass (owner-marked 2026-10-10)
- **FILT-13. Remove and add repack.** Remove an entry with its X → the grid rebuilds and repacks left to
  right. Add one → the same. Result: pass (owner-marked 2026-10-10)
- **FILT-14. One column when narrow.** Narrow the settings canvas (windowed at a small width, or
  `/console uiScale 1`) → below about 580px of panel the lists draw one full-width column, correctly
  formed; never icons over wrapped names or an X on its own row. Widen and reopen → two columns. (If
  you cannot get narrow enough, FILT-10 passing is still the meaningful result.) Result: pass (owner-marked 2026-10-10)
- **FILT-15. The lists after the help-art descriptor.** With entries on both lists, open Settings ▸
  General ▸ Filters ▸ Blacklist, then Whitelist → each renders exactly as in FILT-3 and FILT-10, with
  no help mark on any entry (none carries help) and no Lua error on opening the panel or either tab.
  This build passes the addon's folder name to the settings library for its help-mark art
  (LibKa0s#42); nothing here draws one yet, so a pass means nothing broke. Result: pass (owner-marked 2026-10-10)

## SESS

- **SESS-1. It opens with the bank.** Open your character bank → a second window, *Bank Ledger ·
  Current Banking Session*, empty, reading "Nothing has moved yet this session." Result: pass (the owner's word, 2027-01-01)
- **SESS-2. Its shape.** No tabs, filter bar, search, Clear, Export or footer. Columns: Direction,
  Store, Item, Qty, Quality, Type, Sub-type; no Date, Time or Character. Result: pass (owner-marked 2026-10-10)
- **SESS-3. Headers do not sort.** Click a header → nothing; hover → the column's explanation. Result: pass (owner-marked 2026-10-10)
- **SESS-4. Rows arrive at once.** Deposit something → a row at once, colored as History colors it,
  newest on top. Withdraw → a second row above it with the red ▲. Result: pass (owner-marked 2026-10-10)
- **SESS-5. Gold.** Move gold at the warband bank → the row reads Gold with the amount in coins.
  Result: pass (owner-marked 2026-10-10)
- **SESS-6. It is this visit only.** Drag and resize it, close the bank → it closes. Reopen → empty, at
  the position and size you left. Result: pass (owner-marked 2026-10-10)
- **SESS-7. History holds it.** Open the ledger → every movement from that visit is there. Delete one in
  History with the bank open → it leaves the session window too. Result: pass (owner-marked 2026-10-10)
- **SESS-8. Every store drives it.** Repeat SESS-1 and SESS-4 at the warband tabs and at a guild bank →
  the same window. Result: pass (owner-marked 2026-10-10)
- **SESS-9. The guild bank's open and close.** Open the guild bank → the window appears (on the frame's
  `OnShow`). Move something → the row. Close it without touching your bags → the window disappears at
  once, not on the next bag change. Result: pass (owner-marked 2026-10-10)
- **SESS-10. Geometry across a game session.** Move and resize it, close the bank, `/reload`, reopen →
  same size and place, no rows. Log in on another character on the same profile → the geometry
  follows (it belongs to the profile). Again resizing only, and again with it on screen at `/reload` →
  both kept. Result: pass (owner-marked 2026-10-10)
- **SESS-11. The Show session window setting.** Untick *Show session window* on Interface, open a bank
  → no window, but movements still record in History. Tick it with a bank open → it appears on the
  next movement. Untick it while shown → it closes at once. Rewritten 2026-10-24 (item 020). Result: pass (owner, 2026-10-24)
- **SESS-12. The preview.** Away from any bank, `/bl session` → it opens on a sample visit; again →
  dismissed. During a real session, `/bl session` → refuses and says so. Result: pass (owner-marked 2026-10-10)
- **SESS-13. The session window grip is the library's.** Open a bank → resize the session window
  from its grip → the rows re-bind live, and the scroll bar's down arrow stays clickable above the
  grip. Close the bank, `/reload`, reopen → same size. Reset position, `/reload`, reopen → the default
  size, right of center. With Lock frame ticked the window still resizes, which is today's behavior,
  but cannot be dragged; say if the lock should gate the grip too. Result: pass (owner-marked 2026-10-10)
- **SESS-14. The session window's cyan strip (SM-BL-12).** `/bl sim start bank` and let it reach the
  bank's open → the session window shows the cyan simulation strip, with the same line as the ledger
  window's, under its title bar, and its rows sit under the strip. After the stop the strip is gone.
  `/bl test` never puts a strip on this window. **Fail:** an amber strip, rows under the strip, or a
  strip in test mode. Added 2026-10-23 (BL-10). Result: owed (procedure unchanged; the strip moved in
  AD-88-BL, 2026-11-17, see SESS-16; last pass owner-marked 2026-10-23)
- **SESS-15. A click raises the session window (SM-BL-ZS).** Open a bank, `/bl show`, and drag the
  ledger window over the session window. Click the session window → it comes to the front, still
  above the bank frame; click the ledger window → it is in front again. **Fail:** the session window
  stuck under the ledger window or under the bank frame. Added 2026-10-24 (item 030, BAN-Z02).
  Result: pass (owner, 2026-10-24)
- **SESS-16. The session strip is docked under the title bar (AD-88-BL, LibKa0s#88).** `/bl sim start
  bank` and let it reach the bank's open → the cyan strip spans the session window's full width
  inside its edge, flush under the title bar (it used to sit a few pixels in from each side and 2 px
  down), and the column header and rows start just below it. After the stop the rows move back up.
  **Fail:** a gap or side inset around the strip, or rows under it. Added 2026-11-17. Result: owner reported pass (2026-12-25)
- **SESS-17. The session window's settings mark (AD-86-BL, LibKa0s#86).** `/bl session` → the
  title bar carries a gear left of the ×, like the ledger window's. Hover the gear → orange and
  "Open settings" above it; leave → gray. Click it → the Settings panel opens on Ka0s Bank Ledger,
  over the session window, which stays open. **Fail:** no gear, a gear that opens nothing, the panel
  under the window, or a Lua error. Added 2026-11-17. Result: owner reported pass (2026-12-25)
- **SESS-18. The session window's tooltips (AD-92-BL, LibKa0s#92).** `/bl sim start bank` and let it
  record rows. Hover a session row → the item's tooltip opens just right of the session window, top
  level with the row; a gold row's the same. Hover a column header → its tooltip in the same place.
  Hover the cyan strip → the Simulation tooltip is centered above the strip. Drag the session window
  to the right edge of the screen and hover a row again → it opens left of the window. `/bl sim
  stop`. **Fail:** a tooltip over the rows, off a corner or under the cursor, or lost lines. Added
  2026-11-18. Result: owner reported pass (2026-12-25)
- **SESS-19. The preview session says it is a sample (TS-5).** Client: both. Away from a bank,
  `/bl session` → the window opens on its sample rows with an amber strip directly under the title
  bar saying `SAMPLE: a placeholder banking session, not a real visit.`, and the rows start below it.
  Hover the strip → the *Sample session* tooltip above it (what it shows, and that `/bl session` or a
  real bank visit ends it). `/bl session` again → the window and the strip go. `/bl session`, then
  right-click the strip and end it → the preview ends. `/bl session`, then open your bank → the
  strip goes and the window shows the real visit. **Fail:** placeholder rows with no strip, the cyan
  strip in its place, both strips at once, rows under the strip, or the strip left on a real visit.
  Added 2026-12-09. Result: pass (owner-marked 2026-12-10)
- **SESS-20. The preview overflows the window (TS-7).** Client: both. Master controls ▸ Reset
  position, `/reload`, then `/bl session` →
  sixteen rows (fifteen items and one gold movement), more than the window shows at its default
  height: the list scrolls with the mouse wheel to the last row, and no row is cut in half at the
  bottom. Drag the resize grip down until every row shows → the scroll stops. `/bl session` to close.
  **Fail:** every row fitting at the default height, a list that will not scroll to its end, or a
  half-drawn row. Added 2026-12-09. Result: pass (owner-marked 2026-12-10)
- **SESS-21. The preview never names your character (LibKa0s#138).** Client: both. Away from a bank,
  `/bl session` → the window has no Character column (its rows are keyed to the sample "you",
  `Sampleself-Samplerealm` on Retail, `Sampleself Mockmirror` on WoW Forever, which it does not
  draw); hover each row, the amber preview strip and the title → nowhere in the window or its
  tooltips does your real character name or realm appear. `/bl session` to close. **Fail:** your
  real name or realm in any row, strip or tooltip, or a Lua error. Added 2026-12-13 (RV-BL, LibKa0s
  v1.132.0); amended 2026-12-14 (BL-REV: the window draws no Character column). Result: pass (owner-marked 2026-12-16)
- **SESS-22. The session window folds to its title bar (MIN-BL; standalone-windows, *The minimize
  mark*).** Client: both. At a bank, with a few movements made, resize the Current Banking Session
  window taller and drag it off center → its title bar reads minimize mark, gear, close. Click the
  minimize mark → the window shrinks to its title bar where it stood, the rows and the resize grip
  are gone, and the mark reads *Expand window*. Close the bank and open it again → the window comes
  back folded. `/reload` at the bank → still folded. Expand → the rows are back at the height you
  gave it. Away from a bank, `/bl session`, fold the preview → the amber strip is gone and the title
  bar says SAMPLE in amber (FF-3); expand → the strip is back and the word is gone; `/bl session` to
  close. During `/bl sim`, fold the session window → the cyan strip hides and the title bar says SIM;
  expand → the strip is back. **Fail:** the title bar moving, the window reopening short after an
  expand and a `/reload`, a strip or the grip showing while folded, no mode word on a folded preview
  or simulation, or a Lua error. Added 2026-12-14. Result: pass (owner-marked 2026-12-16)
- **SESS-23. The folded session window keeps its marker when a mode opens it (TS-6,
  `docs/test-sim/2026-12-14/`; preview-mode, *A minimized window keeps a marker*).** Client: both.
  Fold the Current Banking Session window and close it. Away from a bank, `/bl session` → it opens
  folded, with SAMPLE in amber in the title bar; `/bl session` closes it. `/bl sim` and start Personal
  bank → its first step opens the session window folded, with SIM in cyan; expand → the cyan strip
  with its `SIM:` line; fold it, `/bl sim stop` → the word goes (colors amended by FF-3). Drag the session window to its
  narrowest, fold it, `/bl session` → SAMPLE sits between the title and the minimize mark,
  overlapping neither. Switch skin while folded → the word takes the new skin's strip color. **Fail:**
  a window opened by a mode with no word, the word under the title or the marks, or a Lua error. Added 2026-12-14.
  Result: pass (owner-marked 2026-12-16)
- **SESS-24. The session window fades in and out (LibKa0s#98, FF-2).** Client: both. Open a bank →
  the Current Banking Session window fades in; close the bank → it fades out. Away from a bank,
  `/bl session` → it fades in with the sample session; `/bl session` again while it is still fading
  out after a first close → it comes straight back to full. With both durations at 0, or the fade
  off, it opens and closes at once. With *Visibility* set to *Only out of combat*, pull a training
  dummy → it goes (fading) and comes back when combat ends; close it yourself during combat and it
  stays closed after. **Fail:** a pop-in with the fade on, a second toggle that hides it, a window the
  player closed coming back after combat, or a Lua error. Added 2026-12-15. Result: pass (owner-marked 2026-12-16)
- **SESS-25. The folded session window's mode word is the fold's own (LibKa0s v1.134.0, FF-3).**
  Client: both. Ka0s Default. Away from a bank, `/bl session`, fold → SAMPLE right of the title in the
  amber of the preview strip, the title's own font and size (R8-BL1), no strip. Expand → the strip, no word. `/bl session` to close; `/bl sim`,
  Personal bank, step until the session window opens, fold → SIM in cyan. Switch skin while folded →
  the word repaints in the new skin's strip color. **Fail:** a red word, a word in a bigger font than the
  title, a word over the title or the marks, a strip over the folded window, or a Lua error. Added 2026-12-15. Result: pass (owner-marked 2026-12-16)

## DIAG

- **DIAG-1. The console opens.** `/bl debug` → the console, header **Debug: OFF** in red. Result: pass (owner-marked 2026-10-10)
- **DIAG-2. Logging on.** `/bl debug on` → a green ON ack, `[Debug] logging enabled` and an `[Init]`
  summary naming the build, schema and profile, ending `bank addons: …` (no launcher fact), then
  `[Launcher] registered` and `[State] events at login: N registered, 0 unavailable`, each once.
  `/bl debug off`, `/bl debug on` → neither of those two lines comes back. Result: pass (owner-marked 2026-10-10)
- **DIAG-3. One summary per pass.** Move something at your bank → one `[Move]` summary line per pass,
  not one per item. Result: pass (owner-marked 2026-10-10)
- **DIAG-4. Scroll and counter.** The scrollbar follows the wheel both ways; the counter reads
  `N / 3000 lines`. Result: pass (owner-marked 2026-10-10)
- **DIAG-5. Copy and Clear.** Copy → a monospace box with the plain log, no color codes. Clear → both
  empty and the counter reads `0 / 3000`. Result: pass (owner-marked 2026-10-10)
- **DIAG-6. Logging off.** `/bl debug off` → a red OFF ack and `[Debug] logging disabled`. Turn it on
  and `/reload` → off again (the flag is session-only). Result: pass (owner-marked 2026-10-10)
- **DIAG-7. Chrome.** The console and its Copy box wear the ledger window's edge (a flat 1px black
  border with a 1px light-gray line inside, a gold title, no line under the title band), with a smaller close
  control, 18×18 on a 30px title bar (26px before LibKa0s v1.85.0), drawn as the outlined × mark. That
  size is the library's, not drift. The console's gray divider under the title went with LibKa0s R4-SEP
  (R4-RV2); the rule above its status line stays. Re-opened 2026-11-03 for R4-RV2. Result: owner reported pass (2026-12-25)
- **DIAG-8. Three title-bar marks.** Right to left: close, clear, copy, one size and pitch, gray at rest
  and brighter under the pointer, the art every Ka0s window uses. **Fail:** the words `Copy` and
  `Clear`, or a thin multiplication sign for close: `core/DebugLogSetup.lua` stopped passing
  `addonName`, or the art is missing from the payload (with the marks clear is 18 wide and copy sits
  at `-54`; with words, 42 and `-78`). Result: pass (owner-marked 2026-10-23)
- **DIAG-9. No tooltips on the marks.** Hover copy, clear and close, here and on the Copy box → each
  brightens and nothing pops up. A tooltip there is a regression. Result: pass (owner-marked 2026-10-10)
- **DIAG-10. A monospace log.** Timestamps, `[Tag]` prefixes and `[Move]` numbers line up in straight
  columns, in the console and the Copy box. **Fail:** proportional text: `NS.MediaFont("JetBrains
  Mono")` answered nil (`LibKa0s-Media-1.0` missing, or `core\MediaSetup.lua` after
  `core\Constants.lua` in the TOC). Result: pass (owner-marked 2026-10-10)
- **DIAG-11. One console look.** Open another Ka0s addon's console beside this one → apart from the
  titles, indistinguishable: border, inner line, gold title, no line under the title, the same three marks in order. A
  difference is fixed in `../LibKa0s`, never in `libs/`. Re-opened 2026-11-03 for R4-RV2 (the divider
  under the title went with LibKa0s R4-SEP). Result: owner reported pass (2026-12-25)
- **DIAG-12. The addon's own dumps.** With logging off and the console closed, `/bl debug scan` at a
  bank, then `/bl debug panel` after opening `/bl config` once → both open the console and write their
  lines anyway, each under a `/bl debug scan` or `/bl debug panel` header, tagged `[Scan]` and
  `[Panel]`; the scan ends with the `events registered` / `events UNAVAILABLE` pair
  ([debug.md](debug.md)). An empty console means a dump went through the gated sink. Re-opened
  2026-11-18 for AD-79-BL (the dumps moved onto `D:Report`). Result: owner reported pass (2026-12-25)
- **DIAG-13. The report appends with logging off.** `/bl debug on`, move something, `/bl debug off`,
  then `/bl diagnostics` at the open bank → the `[Move]` lines sit above a `[Diag] ==== Ka0s Bank Ledger
  diagnostics begin ====` line and the report is complete, although logging was off when it ran (the
  run turns logging on first, DIAG-29). Chat prints one line, *Diagnostic report written to the debug
  console: N lines. Use Copy to share it.* `/bl debug off`. Result: pass (owner-marked 2026-10-10)
- **DIAG-14. The report's sections.** In order, each under its tag: `[State]`, `[Set]`, `[Filter]`,
  `[Ledger]`, `[Capture]`, `[Session]`, `[Sim]`, `[Scan]`, `[Window]`, `[Launcher]`, `[Env]`, `[TIMING]`, ending
  `[Diag] ==== Ka0s Bank Ledger diagnostics end: N line(s) ====` with the chat line's N. A
  `section <name> failed:` line names a section that raised. Result:
- **DIAG-15. A second report and the copy.** `/bl debug diagnostics` → a second report of the same shape
  below the first. Copy, paste into an editor → the trace and both reports, no `|c`, `|T` or `|H`
  escapes; ledger entries show an item id and a plain name, never a link. Result: pass (owner-marked 2026-10-10)
- **DIAG-16. The guild cache caveat.** Run the report with the guild bank closed → `[Scan]` opens with
  `guild bank frame closed: the tab counts below are the client's cache, not fact`. Result: pass (owner-marked 2026-10-10)
- **DIAG-17. Diagnostics while disabled.** Untick Enable Bank Ledger, run `/bl diagnostics` and
  `/bl debug diagnostics` → both write a full report; `[State]` reads `disabled=true stood down=true`;
  `[Capture]` and `[Session]` each print one `stood down:` line. `/bl debug diag` toggles the console
  and `/bl diag` is an unknown command. Re-enable. Result: pass (owner-marked 2026-10-10)
- **DIAG-18. The buffer cap.** With logging on, keep logging (moves, or repeated `/bl diagnostics`) past
  3000 → the counter pins at `3000 / 3000 lines`, the oldest lines scroll away, and Copy still opens
  without a hitch. Result: pass (owner-marked 2026-10-10)
- **DIAG-19. A reset logs one line.** With logging off, `/bl resetall` ▸ Yes first: earlier checks
  leave settings off their defaults (Minimum quality, Show session window), and the count takes in every
  one. `/bl debug on`, `/bl debug` to open the console. `/bl set settings.qualityThreshold 4`,
  `/bl set settings.rowHoverAlpha 0.3`, `/bl resetall` ▸ Yes → the console closes (a reset ends it,
  PANEL-28); `/bl debug` reopens it on exactly one
  `[Set] reset profile 'Default' to defaults (2 rows)` line and no `[Set] settings.… = …` line under
  it. `/bl resetall` ▸ Yes again, `/bl debug` → one `… (0 rows)` line. General's Defaults ▸ Yes,
  `/bl debug` → one more `… (0 rows)` line (`debug-logging-§10`). `/bl debug off`. Result: pass (owner-marked 2026-10-10)
- **DIAG-20. The console resizes.** `/bl debug` → the console opens at its usual 700 × 344, with a
  small size grip in the bottom-right corner. Drag the grip out and back in → the window follows on
  both axes; the log reflows to the new width, the scrollbar still reaches the first and the last
  line, the counter stays readable beside the grip, and copy, clear and close stay in the title bar.
  The lines and the scroll position are the ones you had. Result: pass (owner-marked 2026-10-10)
- **DIAG-21. The console's minimum holds.** Drag the grip as far up and left as it goes → it stops
  while the title and all three marks still fit in the title bar and a few log lines still show
  between the bars; nothing overlaps. Result: pass (owner-marked 2026-10-10)
- **DIAG-22. The size is kept for the session only.** Resize the console, close it, `/bl debug` → it
  reopens at the size you left. `/reload`, `/bl debug` → back at 700 × 344. Result: pass (owner-marked 2026-10-10)
- **DIAG-23. Each copy window resizes on its own.** Copy on the console → the Copy box has its own
  grip; resize it on both axes → the text box widens and narrows with it, the scroll bar's down button
  stays clickable above the grip, and it will not shrink below about 240 × 140. Close and Copy again →
  the size you left. Then History ▸ Export ▸ Export to CSV → the export's copy window opens at its own
  default, not the Copy box's size; resize it, export again → it keeps its own size. `/reload` → both
  back at their defaults. Result: pass (owner-marked 2026-10-10)
- **DIAG-24. Another addon's console is unaffected.** With a second Ka0s addon installed, resize this
  console, then open the other addon's console → it opens at its own size (700 × 344 on a fresh
  session). Resize that one → this console keeps the size you gave it. Result: pass (owner-marked 2026-10-10)
- **DIAG-25. An idle bank is quiet.** `/bl debug on`, `/bl debug`, open your bank and move nothing for
  a minute, opening and closing a bag or two → after the `[Store] BANK_FRAME opened` line and one
  `[Diff]` line per store, nothing more, however many passes ran. A pass that repeats an identical
  `[Diff]` line (or folds it into `(x2)`) is the regression ([debug.md](debug.md#coverage)). Result: pass (owner-marked 2026-10-10)
- **DIAG-26. The combat edges are in the log.** With logging on, set General visibility to Only out of combat with the ledger window open, pull a
  training dummy → `[Combat] entered: visibility outOfCombat, hid 1, re-showed 0`; leave combat → the
  window is back and a `[Combat] left: … re-showed 1` line. Put visibility back to Always. Result: pass (owner-marked 2026-10-10)
- **DIAG-27. A refusal names its guard.** With logging on and General visibility on Never,
  `/bl show` → the window stays shut and the console has `[UI] window show refused: visibility
  never`. In combat, `/bl test` → `[Table] test mode start refused: in combat`. Put visibility back.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-28. The Diagnostics link.** `/bl debug` → in the title bar, top left, the word
  **Diagnostics** in orange sits just after the Debug: OFF label with a small gap: plain text like that
  label, no button art, brighter under the pointer. `/bl debug on` → the same gap after Debug: ON.
  Click it → a full report is written into the console exactly as `/bl diagnostics` writes it, with
  the same chat line. `/bl debug off`. Result: pass (owner-marked 2026-10-10)
- **DIAG-29. Diagnostics turns logging on for the session.** With logging off, click Diagnostics →
  the header flips to Debug: ON, and `[Debug] logging enabled` and an `[Init]` summary sit above the
  report's begin marker; move something at your bank → a `[Move]` line. Click it again → a second
  report and no second `[Debug] logging enabled` line. `/bl debug off`, then `/bl diagnostics` →
  logging is on again, the same way. `/reload`, `/bl debug` → Debug: OFF: the report turned logging
  on for that session only. Result: pass (owner-marked 2026-10-10)
- **DIAG-30. A slash refusal shows in the console.** `/bl debug on`, `/bl debug`, then `/bl
  frobnicate` → chat says `unknown command 'frobnicate'` as before, and the console has one `[Cmd]
  refused frobnicate: unknown verb` line. Untick Enable Bank Ledger, `/bl show` → chat has the
  disabled line, the console one `[Cmd] refused show: disabled` line and no second line repeating
  it. Re-tick Enable Bank Ledger. Result: pass (owner-marked 2026-10-10)
- **DIAG-31. A Lifecycle edge shows in the console, once.** With logging on, untick and re-tick
  Enable Bank Ledger → one `[Lifecycle] stood down: added disabled (holds: disabled)` line, then
  one `[Lifecycle] stood up: released disabled (holds: none)` line followed by `[State] events: N
  registered, 0 unavailable`; no `[State] stood down` or `[State] stood up` line beside them. Now
  untick Enable Bank Ledger, `/reload`, `/bl debug on` → after `[Init]`, one `[State] stood down at
  login (holds: disabled)` line. Re-tick Enable Bank Ledger. Result: pass (owner-marked 2026-10-10)
- **DIAG-32. The identity header names Charts (LibKa0s v1.84.0).** `/bl debug`, click Diagnostics
  → the library line of the identity header lists Charts between Toast and Media, and no module
  on it reads missing. Fail: no Charts, or a module reported missing. Result: owner reported pass (2026-12-25)
- **DIAG-33. A report prints one chat pointer (AD-79-BL, LibKa0s#79).** With the console closed,
  `/bl debug scan` → chat shows exactly one new line, `debug scan: N lines written to the debug
  console. Use Copy to share it.`, the console opens, and its last N lines are the header and the
  scan. Copy pastes them with no `|c` color codes. `/bl session` and `/bl list` still answer in chat
  and open nothing. **Fail:** the scan in chat, a second chat line, the console staying shut, or N
  not matching the lines written. Result: owner reported pass (2026-12-25)
- **DIAG-34. The debug console folds to its title bar (LibKa0s v1.133.0, LK-139).** `/bl debug` →
  the console's title bar reads Copy, Clear, a minimize mark, the gear and the close, each in its own
  art (no blank square, no `-` or `+` text in place of the mark). Click the minimize mark → the
  console shrinks to its title bar where it stood and the mark reads *Expand window*; click it again
  → the log, the footer and the resize grip come back at the height it had. **Fail:** a blank mark,
  the title bar moving, or a Lua error. Added 2026-12-14 (RV133-BL). Result: pass (owner-marked 2026-12-16)
- **DIAG-35. The library's windows follow this addon's Window tab (LibKa0s v1.134.0, FF-1/FF-2).**
  Client: both. Fade on, durations at 1.0: `/bl debug` → the console fades in slowly; its close → it
  fades out; its Copy → the copy box fades in. `/bl sim` → the step panel fades in; `/bl sim stop` →
  it fades out. Untick **Fade windows and displays** → each of them opens and closes at once. Ticking
  Master controls → *Debug console* twice quickly → the second tick brings a fading console back.
  **Fail:** a library window that ignores this addon's setting, the console checkbox out of step with
  the console, or a Lua error. Added 2026-12-15. Result: pass (owner-marked 2026-12-16)
- **DIAG-36. [TIMING] lines and the timing section (PL-R-BankLedger, LibKa0s v1.137.0).** Client:
  both. `/bl debug on`, then `/bl show`, switch to Insights and back, open Export and press Export
  to CSV, and open the session window (`/bl session` or the bank) → the console has one `[TIMING]`
  line for each: *ledger window open (first)*, *tab Insights*, *tab History*, *export open*, *export
  csv* and *session window open*, each with its ms and heap change, and *(over the N ms budget)* only
  where one ran long. `/bl diagnostics` → the report ends with a *timing* section listing each label
  with its count. With logging on, a frame over 100 ms adds a *long frame* line naming the last
  timed open; with logging off nothing is written. **Fail:** a missing line
  or section, lines written with logging off, or a Lua error. Added 2026-12-20. Result: owner reported pass (2026-12-25)
- **DIAG-37. A held change is named, and a guild close is one line (DC-2, DC-3).** Client: both.
  `/bl debug on`, `/bl debug`, open your bank and loot or craft one item into your bags → a `[Diff]
  one-sided change held up to 6s:` line naming that item's id and `bags +1`, and about 6 s later a `never
  settled; baseline re-anchored:` line with the same names. At the guild bank deposit one item, wait for
  its `[Move]` line, then close the window → one `[Store] GUILD_BANK closed` line and one `[Session]
  ended, 1 movements` line. `/bl debug off`. **Fail:** a held line with no name, a `disarmed (window
  gone)` line beside the close, a second `ended` line, or a Lua error. Added 2026-12-31. Result: pass (the owner's word, 2027-01-01)
- **DIAG-38. Settings, lists and the view are named (DC-4, DC-5, DC-6).** Client: both. With logging on,
  on the Capture tab untick Guild Bank under Banks to record and tick it again → `[Set] settings.excludedStores =
  {GUILD_BANK}` and then `(none)`. Add an item id to the Blacklist, then to the Whitelist, then remove it →
  three `[Filters]` lines naming the id: `added to blacklist`, `moved to whitelist`, `removed from
  whitelist`. Open the ledger window, pick one Store, `/bl diagnostics` → a `[Window] view:` line naming the
  tab, your character and that store, and a `saved views:` line. **Fail:** `table: 0x`, a line with sizes
  alone, a filter missing from the view line, or a Lua error. Added 2026-12-31. Result: pass (the owner's word, 2027-01-01)
- **DIAG-39. The skin picker is in the log (DC-7).** Client: both. With logging on and the ledger window
  closed, `/bl skin` → `[UI] skin picker shown` above the `[Table] test mode on` line it causes; close the
  picker → `[UI] skin picker closed`. **Fail:** the test-mode line with no picker line above it, a line
  written twice, or a Lua error. Added 2026-12-31. Result: pass (the owner's word, 2027-01-01)

## SIM

The in-game simulator, `/bl sim` (BankLedger#24). It plays a scripted visit through the real capture
engine in an invented world and saves nothing. Before SIM-1, note the movement count on the minimap
button's tooltip: SIM-1 and SIM-6 compare against it. Expected row counts assume the default Capture
settings; a quality threshold, an unticked store or a Track toggle changes them, and that is not a
failure.

- **SIM-1. A bank simulation, start to stop (SM-BL-18).** `/bl sim start bank` → the ledger window
  opens with the cyan strip `SIM: Personal bank. Nothing here is saved. /bl sim stop ends it.` under
  the title bar (no red TEST MODE badge), and the step panel, *Bank Ledger - SIM*, docks beside
  the window. The run plays on its own → the five steps play in order (procedure amended for
  auto-play, BL-01, 2026-10-23; the strip's color for one strip per mode, BL-10, 2026-10-23); History gains three
  Character Bank rows (two deposits, one withdrawal) named after items from your own bags, Insights
  describes the same three, and the Current Banking Session window opens with the simulated bank,
  lists them, and closes when it closes. `/bl sim stop` → one stop line, the strip and the panel
  go, the window shows your real history, and the tooltip's movement count is the number you noted.
  **Fail:** a simulated row left in the real history, a changed count, or the TEST MODE badge.
  Amended 2026-12-09 (TS-4: the strip's line, its place under the title bar and the panel's title as
  the code draws them); amended 2027-01-01 (the panel's title is the plain name now; last pass
  owner-marked 2026-12-10). Result:
- **SIM-2. Each refusal is one line (SM-BL-19).** Try `/bl sim start bank` in each state below → the
  quoted line, nothing opens and no strip appears. In combat (a training dummy): `A simulation cannot
  start in combat.` With `/bl test` on: `Turn test mode off before starting a simulation.` (turn it
  off after). With the real bank open, then with the guild bank open: `Close the bank first: a
  simulation cannot run beside a real bank visit.` With General visibility on Never: `A simulation
  cannot start while General visibility keeps the ledger window closed.` (set it back). After `/bl
  disable`: the addon's disabled line (`/bl enable` after). **Fail:** a second line, a different
  line, or anything opening. Result: pass (owner-marked 2026-10-23)
- **SIM-3. The warband transfer (SM-BL-20).** `/bl sim start warband`, `/bl sim pause` at once (the
  run plays on its own), then `/bl sim step` once at a time (procedure amended for auto-play, BL-01,
  2026-10-23). The second step (the item deposit) → no row at once; the Warband Bank row appears about
  1.5 s later, when the store half lands. Run the rest → four Warband Bank rows: your item and gold
  deposits, then the alt's item and gold withdrawals, whose Character column reads `Sampleblade`
  in paladin pink (`Mockshield` in warrior tan when you are a paladin), a class color that is not
  yours (procedure amended for the shared sample characters, AD-87-BL, 2026-11-18). `/bl sim stop`.
  **Fail:** the deposit row appearing before the delay, a doubled row, the alt's rows under your name,
  or `Simbanker`. Result: owner reported pass (2026-12-25)
- **SIM-4. The guild bank (SM-BL-21).** On a guilded character, `/bl sim start guild` and step
  through. The first step (guild data arriving while you are away) → no row and no session window.
  The rest → three Guild Bank rows (an item withdrawal, an item deposit and a gold withdrawal)
  carrying your guild's name. Repeat on an unguilded character → the same three rows carrying
  `Sample Company` (amended for AD-87-BL, 2026-11-18, was `Simulated Guild`). **Fail:** a row from
  the first step, or a guild row with no guild name. Result: owner reported pass (2026-12-25)
- **SIM-5. A one-sided visit records nothing (SM-BL-22).** `/bl debug on`, `/bl sim start onesided`,
  run it all → no row in History or the session window, and the console has a `[Store]` line saying
  `closed, held change dropped:` and what was dropped when the simulated bank closes. `/bl sim stop`, `/bl debug off`.
  **Fail:** any row, or no dropped-change line. Result: pass (owner-marked 2026-10-23)
- **SIM-6. What stops it (SM-BL-23).** Start a simulation and open your real bank → it stops at
  once with `Simulation stopped: a real bank window opened or closed.`, and a real deposit at that
  bank records a real row as usual. Start one and enter combat → `Simulation stopped: you entered
  combat.` Start one and `/reload` → no strip, no panel, the real history, and the movement count
  from SIM-1 plus only the real rows you made. **Fail:** a simulation surviving any of the three, or
  a simulated row in the real history. Result: pass (owner-marked 2026-10-23)
- **SIM-7. Click-ahead and the step tooltips (SM-BL-24).** `/bl sim start bank`, then click the
  panel's fourth row → steps one to four play in order, pausing while the ledger settles (chat may
  say `Waiting for the ledger to settle.`), and the fifth has not run. Hover a completed row → its
  tooltip says what it injected and fired, what it did and how many rows it recorded, and when it
  ran. `/bl sim stop`. **Fail:** steps out of order, a step skipped, or a played step whose tooltip
  has no recorded count. Result: pass (owner-marked 2026-10-23)
- **SIM-8. Purge and test mode wait (SM-BL-25).** With a simulation running: `/bl purge` → `Stop the
  simulation first.` and no confirm opens; the *Purge history…* button on Settings > General > History
  does the same. `/bl test`
  → `Stop the simulation before turning on test mode.` and the sample does not load. `/bl sim stop`,
  then `/bl purge` → the usual confirm (cancel it). **Fail:** a confirm opening during the
  simulation, or test mode starting. Rewritten 2026-10-24 (item 020). Result: pass (owner, 2026-10-24)
- **SIM-9. The panel's position is session-only (SM-BL-26).** Start a simulation, drag the panel
  away from the ledger window, then `/bl sim panel` twice (hide, show) → it comes back where you
  dragged it. `/reload`, start again → it docks beside the ledger window again. Nothing about it
  appears in `BankLedgerDB` after a logout. **Fail:** the dragged spot surviving the `/reload`.
  Result: pass (owner-marked 2026-10-23)
- **SIM-10. The real 12.1.5 warband event sequence (SM-BL-27).** This records a fact; it does not
  pass or fail the addon. With `/bl debug on` and Blizzard's `/etrace` running, deposit one item
  into a REAL Warband Bank tab and then withdraw it. Write down every event that fires, in order,
  for each move (look for `PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED`, `BANK_TABS_CHANGED`, `BAG_UPDATE`
  and `BAG_UPDATE_DELAYED`). Compare with `D.EVENTS.WarbandBag` and `D.EVENTS.WarbandStore` in
  `modules/SimDrivers.lua`. If they differ, file the one-line correction to that list.
  Result: pass (owner-marked 2026-10-23)
- **SIM-11. The simulation step delay is a setting (owner ask 2026-10-23).** Settings > General >
  Interface → a **Simulator** heading below the Windows rows, over *Simulation step delay (seconds)*
  at **1.0 s**.
  `/bl sim start bank`; the run plays on its own → the steps play about one second apart (the
  first deposit's step can wait longer while the ledger settles) (procedure amended for auto-play,
  BL-01, 2026-10-23). Drag the slider to 4.0 s while it
  runs → the next pause is about four seconds. `/bl set settings.sim.stepDelay 0.75` → refused, the
  value unchanged; `/bl get settings.sim.stepDelay` → four seconds. Put it back with
  `/bl reset settings.sim.stepDelay` (→ 1.0 s). **Fail:** a 1.5 s pace at the default, a change that
  waits for the next session, or 0.75 stored. Rewritten 2026-10-24 (item 020). Result: pass (owner, 2026-10-24)
- **SIM-12. A started simulation plays on its own; the run-all button is gone (SM-BL-01, SM-BL-02).**
  `/bl sim start bank` → the ledger window and the step panel open, the panel's footer shows
  **Pause**, **Restart** and **Stop** (no run-all button), and the five steps play about one second
  apart with nothing pressed; History gains the simulated rows as in SIM-1. Start it again and,
  mid-run, click the next row → the run pauses (the first button reads **Resume**) and that one step
  plays. Press **Resume** → the rest play on their own. Hover Settings > General > Interface >
  *Simulation step delay (seconds)* → its tooltip no longer mentions a run-all button. `/bl sim stop`. **Fail:** a
  run-all button, a start that waits for a press, a click that plays two steps or leaves the run
  playing, or a run-all button named in the tooltip. Rewritten 2026-10-24 (item 020). Result: pass (owner, 2026-10-24)
- **SIM-13. No stall on any step (SM-BL-14, BL-11).** In a freshly started client (log in, do not
  open a bank), `/bl sim start bank` → every step, including the flask (bonus-item) deposit and the
  withdrawal after it, follows the previous one about 1 s later with no multi-second stall, and
  chat never says `Waiting for the ledger to settle.` Then put an item from your bags on the
  Blacklist (the Hearthstone is the usual one) and run it again → still no stall; a step that moves
  the blacklisted item records no row (its panel row has no `(N recorded)`). With `/bl debug on`
  the console has no `one-sided change held up to` line in either run. `/bl sim stop`.
  **Fail:** any step waiting several seconds before the next plays, or a held-baseline line.
  Result: pass (owner-marked 2026-10-23)
- **SIM-14. The idle panel names the real items (SM-BL-15, BL-12).** With at least four different
  items in your bags and no simulation running, `/bl sim`, pick **Personal bank** → before Start, the
  item rows name real items from your bags (for example `Deposit 20 × Hearthstone to Character
  Bank`), never `item A` or `item B`. Note the rows, then press Start → the same rows keep the same
  names; only the state and, once a step plays, its `(N recorded)` suffix change. Repeat with
  **Warband transfer** and **Guild bank**. `/bl sim stop`. **Fail:** a letter (`item A`, `item B`,
  ...) before Start, or any item name that changes when the run starts.
  Result: pass (owner-marked 2026-10-23)
- **SIM-15. The Master controls Sim mode box is `/bl sim` (R6-SIM, LibKa0s R6-SIM-L).** Out of combat,
  with test mode off and no bank open, `/bl config` → General → Master controls → *Sim mode* sits alone
  on the line below *Minimap button · Test mode*, unticked. Hover it → the library's sentence, then
  *The same as /bl sim: ticked while the sim panel is open or a simulation runs. Ticking opens the
  panel, where you start a scenario; unticking stops a running one and closes the panel. Combat and a
  real bank visit end a simulation, and test mode must be off to start one.* Tick it → chat prints the
  status line and the sim verbs, the step panel opens, exactly as a bare `/bl sim` does, and the box
  stays ticked (the panel is open). On the panel pick **Personal bank** and press Start → the box stays
  ticked. Untick it → the simulation stops (its stop line prints), the ledger window's sim strip goes,
  the step panel closes and the box reads unticked. With the page open, `/bl sim start bank` → the box
  ticks at once; `/bl sim stop` → it stays ticked while the step panel is still open, and closing the
  panel from the minimap button's right-click *Sim mode* unticks it at once. Close the settings window, `/bl sim start bank`,
  reopen Master controls → the box is ticked; the launcher's right-click menu shows *Sim mode* checked
  too. Pull a target dummy → combat ends the simulation; the box stays ticked while the step panel is
  open and unticks once you close it from the launcher's *Sim mode*. In combat, with the panel closed, tick it → no simulation starts
  and the panel opens, so the box reads ticked; untick it → the panel closes. Start one,
  then Reset all settings ▸ Yes → the simulation keeps running and the box stays ticked (OWNER_SCOPE
  C.13: a reset touches no state the session reads). `/reload` → the box is unticked. **Fail:** a
  tick that does anything other than what bare `/bl sim` does, an untick that leaves the simulation
  running or the step panel open, a box that disagrees with "the step panel is open or `/bl sim
  status` says one runs", or a Lua error. Rewritten 2026-11-04 (R7-SIM: the box follows the panel);
  amended 2026-12-09 (TS-3: the step panel has no close button, so it is closed from the launcher;
  last pass owner, 2026-11-04). Result: pass (owner-marked 2026-12-10)
- **SIM-16. The Sim mode box follows the step panel as well as the run (R7-SIM, LibKa0s R7-L1).** Out
  of combat, with test mode off and no bank open, open `/bl config` → General → Master controls and
  leave it open. `/bl sim` → the step panel opens idle and the box ticks at once. Untick it → the panel
  closes and the box is unticked. Tick it → the panel opens and the box stays ticked. Press Escape →
  the idle panel closes and the box unticks at once. Tick it again, then click the minimap button's
  right-click *Sim mode* → the panel closes and the box unticks at once. `/bl sim start bank`, then
  close the ledger window while the run plays and press Escape → the panel stays and the box stays
  ticked; `/bl sim stop` → the run ends, the panel stays open idle and the box stays ticked. `/bl sim` again, so the panel is open and idle, then open the
  minimap button's right-click menu → *Sim mode* is checked; click it → the panel closes, and the box
  and the menu entry both read unchecked. **Fail:** the box or the menu entry unticked while the panel
  is open, ticked with the panel closed and nothing running, a tick that leaves it unticked, an untick
  that leaves the panel open, or a Lua error. Amended 2026-12-09 (TS-3: the pinned panel; last pass
  owner, 2026-11-04); amended again 2026-12-09 (LibKa0s v1.130.0, `close = "session"`: Escape closes
  the idle panel, never a running one). Result: pass (owner-marked 2026-12-10)
- **SIM-17. Every start shows the step panel (FB2-BL-01, D2; LibKa0s v1.113.0, Sim minor 5).** Out of
  combat, test mode off, no bank open. With the step panel closed, `/bl sim start bank` → the panel
  opens docked beside the ledger window and the run plays. `/bl sim restart` → the panel is still up
  and the run starts over. `/bl sim stop`, close the panel from the minimap button's right-click
  *Sim mode*, then `/bl sim start guild` → the panel opens. `/bl sim stop`, close it the same way,
  `/bl sim` → it opens idle; press its Start → the session starts with the panel still up. Close
  everything, then tick Master controls' *Sim mode* → the panel opens; and from the minimap button's
  right-click *Sim mode* the same. **Fail:** any start that leaves the panel closed, a panel that
  floats while the ledger window is open, or a Lua error. Added 2026-11-24; amended 2026-12-09 (TS-3:
  the panel has no close button, so it is closed from the launcher). Result: pass (owner-marked 2026-12-10)
- **SIM-18. The step panel stays up for the whole session (TS-3).** Out of combat, test mode off, no
  bank open. `/bl sim start bank` → the step panel opens beside the ledger window with no close
  button in its title band (the settings mark alone). Close the ledger window by its close button,
  then press Escape → the step panel stays on screen, the run keeps playing, and the panel floats
  where the window was. `/bl sim stop` → the panel stays, idle, and its close button is back in the
  title band. Press Escape → the idle panel closes. `/bl sim`, then untick Master controls' *Sim mode*
  → the panel closes. `/bl sim`, and close it by its close button → it closes. **Fail:** a close button
  on the panel while a session runs, the running panel closing on Escape or with the ledger window, a
  running session with neither the strip nor the panel on screen, or an idle panel with no close
  button or deaf to Escape. Added 2026-12-09; amended the same day (LibKa0s v1.130.0, `close =
  "session"`: the pin lasts only while a session runs). Result: pass (owner-marked 2026-12-10)
- **SIM-19. A simulation never names your character (LibKa0s#138).** Client: both. Out of combat,
  test mode off, no bank open. `/bl sim start bank` and let it play (it runs on its own) → every
  row the session records reads, in the ledger window's Character column, the sample "you"
  (`Sampleself-Samplerealm` on Retail, `Sampleself Mockmirror` on WoW Forever) in your own class
  color; the session window, which has no Character column, names nobody. On Retail, `/bl sim start
  warband` and let it play → main's rows read the sample "you" and the alt's the sample paladin (or
  warrior for a paladin). Open the ledger's Character filter during the run → it lists the sample names only.
  `/bl sim stop` → the ledger window shows your saved ledger again, under your real name. **Fail:**
  your real name or realm on any simulated row, filter entry, tooltip or chat line, a sample name in
  a class color that is not yours, or a Lua error. Added 2026-12-13 (RV-BL, LibKa0s v1.132.0);
  amended 2026-12-14 (BL-REV: the session window draws no Character column). Result: pass (owner-marked 2026-12-16)
- **SIM-20. A simulation's windows fade in and out (FF-2, `docs/test-sim/2026-12-16/` TS-3).**
  Client: both. General > Window: both durations at 1.0; Lock frame ticked. With the ledger window
  closed, `/bl sim start bank` → the ledger window fades in and the step panel docks beside it; the
  first step opens the session window with a slow fade-in and no resize grip; the bank-closing step
  fades it out. `/bl sim stop`. Close the ledger window and, while it is still fading out, `/bl sim
  start bank` → the window fades back to full and the panel docks beside it, not floating. `/bl sim
  stop`, untick Lock frame and put both durations back. **Fail:** a pop-in, a panel left floating
  beside a shown window or docked to one fading out, a grip on the locked session window, or a Lua
  error. Added 2026-12-16. Result: pass (owner-marked 2026-12-17)

## SKIN

The skinning rollout's checks (Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, items
BL-01 to BL-04; each check names the items it verifies). Start from a **fresh client start** (the
skins' fonts and bar textures are new files). Pick skins on `/bl config` → General → **Skin**. A Lua
error or a taint warning fails every check. Under Ka0s Default every earlier check in this file still
describes what you see, apart from the changes SKIN-1 lists.

- **SKIN-1. Ka0s Default, and what changed on it (BL-01, BL-02).** With the skin on **Ka0s Default**,
  open the ledger window and walk History and Insights, a row's right-click menu, a filter dropdown
  and the search suggestions, the session window (`/bl session`), the Export modal and its copy
  window → the same colors, edges and spacing as before the rollout, with these changes and no
  others: every string reads in **Prototype** (LibKa0s v1.82.0; Oxanium before it), with no
  outline (the Font outline's default, *HUD text only*, and Bank Ledger has no HUD), instead of Friz
  Quadrata, except the ▲/▼ direction glyphs (mono) and the close ×; the Insights bars of data (ranked, stacked,
  split and back-to-back bars and the day and hour strips) wear the **Ka0s Default** bar texture in
  the colors they had; the three title bars carry the skin's title band (since LibKa0s R4-L2, Ka0s
  Default's is a dark gold gradient, SKIN-42) and both tables' header
  rows a faint header band (DECISIONS BankLedger D6); the close control wears the skin's gray at rest
  and red on hover, no longer 0.85 and your class color (SKIN-4, BL-A1). Since the full skinning run
  (FS-BL-FIX, LibKa0s v1.85.0) the ledger tabs wear the skin's tab, with a dark backing, a full-width
  gold underline on the active one and no line under the strip (SKIN-35); the footer sat on a
  dark band (SKIN-35) until AD-89-BL (2026-11-17) made it the library's unfilled footer; the Export modal's title bar is 30 high, not 26 (SKIN-36); and every scroll bar's
  up and down buttons are the Ka0s chevrons. Since LibKa0s v1.81.0
  (BL-RV of the skin library follow-ups) the library's own strings read in Ka0s Default's face too: the
  dropdowns' menu rows, the search suggestions, the test and sim strips' lines, and the labels of the
  debug console, the copy windows and the sim panel (they drew Friz Quadrata before); and item quality
  colors are the client's exact values (a sub-byte move from the rounded ones, not visible by eye). Bank Ledger has no HUD, so the rollout's
  one-time HUD style reset (O2) changes nothing here and there is no HUD change to look for (the
  rollout's X5 does not apply; BL-03 is recorded as an exception). **Fail:** any other changed color,
  edge or spacing, a string still in Friz Quadrata, text clipped or overlapping because the face is
  wider, or a bar of data still flat. Re-opened 2026-10-30 for LibKa0s v1.82.0 (the face is Prototype)
  and 2026-10-31 for LibKa0s v1.83.0 (no outline by default), and 2026-11-01 for the look changes above
  (FS-BL-FIX), and 2026-11-03 for Ka0s Default's gold title band (R4-RV2). Result: owner reported pass (2026-12-25)
- **SKIN-2. The Skin tab (BL-01).** General → the strip reads Master controls · Capture · Filters ·
  Interface · History · **Skin** · Keybindings. Open **Skin** → **Skin source**, the nine skins with
  their swatches under **Look** (the note that skins change every visual element leads it), **Font and
  texture** (**Font** and **Texture**, both *Skin's default* on a new profile; under them **Reset font**
  and **Reset texture**, each disabled while its half is the skin's own; under those **Font
  outline**, *HUD text only* on a new profile), the Scope (**Ignore settings panel**, on in a new profile,
  and **Ignore fonts**, off, each as wide as the dropdowns above), and **Copy to every Ka0s addon…**
  under its own heading, **Other Ka0s addons**. **Fail:** the tab missing, out of place, or a heading
  repeating the tab's name. Re-opened 2026-10-30 for LibKa0s v1.82.0's layout and 2026-10-31 for
  v1.83.0's labels and outline default. Result: Owner reported pass, 2026-10-31
- **SKIN-3. Each skin, live (BL-02).** With the ledger window open on History, pick each skin in turn:
  Obsidian, Azeroth, Glass, High Contrast, Ember, WoW Default, WoW Midnight, WoW Forever, then Ka0s
  Default again → with **no reload** the window edge, title bar, tab labels and underline,
  the four bar buttons, the search box, the dropdowns and their menus, the footers, the table header,
  its sort and group marks, the rows (scroll to reach pooled rows), the scroll bar and the row menu all
  repaint, and text stays readable. Switch to Insights and repeat for a few skins → the cards, panels,
  headings, rules, bars, tracks, axes and legend repaint. Do the same with the session window open
  (`/bl session`). **Fail:** a surface that keeps the old skin until `/reload`. Re-opened 2026-11-03
  for R4-SEP: neither window has a divider under its title any more (SKIN-43). Result: owner reported pass (2026-12-25)
- **SKIN-4. The close control (BL-02, rewritten for BL-A1).** Under **Ka0s Default** hover the close
  control on the ledger window, the session window and the Export modal → the skin's gray at rest and
  **red** on hover, the same as the copy window's and the debug console's library close control. Under
  **Obsidian** and **Azeroth** → each skin's own close tints at rest and on hover, the same on all
  three windows, and back to gray-and-red on Ka0s Default with no reload and no hover needed. **Fail:**
  your class color on hover in any skin, a 0.85 near-white rest, or a window whose close control keeps
  the previous skin's tint after a switch. Result: pass (owner-marked 2026-10-30)
- **SKIN-5. Row bands follow the skin, and keep their sliders when unticked (BL-02; SD-SK-BL.1).**
  Under a non-default skin (Azeroth reads clearest), look at History's even rows and hover a row →
  the band and the hover wash are the skin's colors at the skin's strength. General → Interface:
  untick both *Use the skin's …* boxes, drag both row sliders to their maximum, then to 0 → the band
  and the wash strengthen and vanish in that skin's colors, live, in both tables. Tick both boxes
  again. **Fail:** a white band or gold wash under a skin that has its own, or a slider with no effect
  while its box is unticked. Rewritten 2026-11-20 (SD-SK-BL.1, which retired the slider-only alpha of
  D2). Result: PASS (owner, 2026-11-24) on WoW Forever
  Result: PASS (owner, 2026-11-24) on Retail
- **SKIN-6. Game colors stay (BL-02; the rollout's exceptions).** Under **Azeroth** and **High
  Contrast** → item names keep their quality colors, the Character column and Insights' per-character
  labels their class colors, and the Store column, the Store filter's options and Insights' store bars
  their store colors (bank gold, warband cyan, guild magenta, bags gray); gold rows read in the skin's
  pale gold, deposits and withdrawals in its good and bad colors. **Fail:** a quality, class or store
  color re-hued by the skin. Result: pass (owner-marked 2026-10-30)
- **SKIN-7. The tool windows follow the skin (BL-04).** With a non-default skin, open the debug
  console (`/bl debug`) and its **Copy** window, the sim panel and the sim strip (`/bl sim start
  bank`, then `/bl sim stop`), the test strip (`/bl test`, then `/bl test`), and the Export copy window
  (History → Export → Export to CSV) → each wears Bank Ledger's skin: the window edge and title, the
  console's log lines, line counter and scroll bar, the copy windows' scroll bar and fill, the panel's
  buttons. Switch back to **Ka0s Default** with the console open → its lines recolor with no reload.
  **Fail:** a window, log line or scroll bar on the old colors. Result: pass (owner-marked 2026-10-30)
- **SKIN-8. The settings pages, and other addons stay stock (BL-04).** With a non-default skin, turn
  **Ignore settings panel** off → Bank Ledger's settings pages repaint in the skin: the tabs, the
  headings, the check boxes, the sliders, the Capture tab's store grid, the Filters tab's sub-strip,
  description, id list and **Clear all…**, and the Profiles page's controls. Open another AceGUI
  addon's settings and another Ka0s addon's, flip back and forth a few times → those stay **stock**
  every time. Turn **Ignore settings panel** on → Bank Ledger's pages go back to the game's look with
  no reload, and its windows keep the skin. Since LibKa0s v1.81.0 (BL-RV, BL-01 of the skin library
  follow-ups) the id list's last pieces follow the switch too: type part of an item name into the
  Filters box for its suggestion rows. With the switch **off** the rows, their ids' gray and the
  empty list's *(none)* (Filters → an empty Blacklist) wear the skin: under **Obsidian** *(none)* is
  Obsidian's darker gray, and under **Ka0s Default** the suggestion rows read in Prototype, a touch off
  white. With it **on** every one of them is the game's look, *(none)* in the plain mid gray.
  **Fail:** one control on the page still skinned while the rest are stock, or the reverse. Re-opened
  2026-10-30 for LibKa0s v1.82.0 (Ka0s Default's face is Prototype). Result: Owner reported pass, 2026-10-31
- **SKIN-9. Fonts (BL-02).** On an English client each skin draws its own family, body and titles
  with no fallback squares: Ka0s Default Prototype, Obsidian Expressway, Azeroth Open Sans Semibold
  (Open Sans Bold titles), Glass Avant Garde, High Contrast Doris PP, Ember Emblem, WoW Midnight Segoe
  UI Semibold (Segoe UI Bold titles), WoW Forever Fira Sans (Medium body, SemiBold titles), WoW Default
  Ka0s Ubuntu (LibKa0s R3-L6; Ka0s Friz Quadrata before), which differs from Ka0s Default whatever the client's own font file holds. The History table's columns, the Insights cards'
  headline figures (they shrink to fit) and the section titles do not truncate or overlap under any
  of them. The ▲/▼ glyphs stay in the mono face everywhere. **Fail:** an empty square, a clipped
  headline figure, or a ▲/▼ drawn as a box. Re-opened 2026-10-30 for LibKa0s v1.82.0 (Prototype,
  Expressway and Fira Sans Medium replace Oxanium, Inter and Fira Sans Regular) and 2026-10-31 for
  LibKa0s v1.83.0 (six skins take new faces and sizes), and 2026-11-02 for R3-FRIZ (WoW Default on Ka0s
  Ubuntu; a full client restart first, for the new font file). Result: not run
- **SKIN-10. A font override, and Ignore fonts (BL-01).** With the ledger window open, pick a clearly
  different face from **Font** → with no reload the title, tabs, buttons, cells and Insights text take
  it at the sizes they had; the debug console keeps its mono face. Turn **Ignore fonts** on → every
  string goes back to the game's own face, the override still selected; off → the override returns.
  Since LibKa0s v1.81.0 that includes the library's controls and tool windows: with **Ignore fonts**
  on, open a filter dropdown's menu, type into the search box for its suggestions, show the test strip
  (`/bl test`) and the sim panel and strip (`/bl sim start bank`), the debug console's labels and its
  **Copy** window, and the Export copy window → each in the game's face, live, and back in the skin's
  (or the override's) with it off; any of them still in the skin's face with Ignore fonts on fails.
  Pick *Skin's default* → the skin's face. `/bl get settings.appearance.font` shows the key while set and
  an empty value after. Re-opened 2026-10-31 for LibKa0s v1.83.0 (the row's new name). Result: Owner reported pass, 2026-10-31
- **SKIN-11. A texture override reaches the bars (BL-01, BL-02).** Open Insights with a range that
  draws its charts, pick a clearly different status bar from **Texture** → with no reload every bar of
  data takes it, each keeping its own color; the gray tracks, baselines, axes and the legend chips
  stay flat. Pick *Skin's default* → the skin's texture comes back. **Fail:** a bar on the old texture
  until `/reload`, a bar that turned white, or a track or chip that took the texture. Re-opened 2026-10-31 for LibKa0s v1.83.0 (the row's new
  name). Result: Owner reported pass, 2026-10-31
- **SKIN-12. EllesmereUI on (BL-01).** With EllesmereUI loaded, its third-party skinning on and Ka0s
  Bank Ledger on in its Third-Party list → Skin → **Skin source** offers **EllesmereUI**; choosing it
  repaints the ledger window, the session window and the Export modal in the EllesmereUI look, live.
  Result: pass (owner-marked 2026-10-30)
- **SKIN-13. EllesmereUI off (BL-01).** Turn Ka0s Bank Ledger off in EllesmereUI's Third-Party list
  (or disable EllesmereUI) and `/reload` → the EllesmereUI choice is disabled with the failing
  condition and its fix listed, and Bank Ledger wears its Ka0s skin. Result: pass (owner-marked 2026-10-30)
- **SKIN-14. Back from EllesmereUI needs a reload (BL-01).** With EllesmereUI as the source, pick
  **Ka0s skins** → a reload is offered; after the reload the Ka0s skin shows. Result: pass (owner-marked 2026-10-30)
- **SKIN-15. Copy to every Ka0s addon (BL-01).** With another Ka0s addon that uses skins loaded (Ka0s
  Loot History), set a skin, a font and a texture here and press **Copy to every Ka0s addon…** → the
  confirmation names the other addon and mentions the font, texture and font outline; accept → it
  wears the same skin, font, texture and outline with no reload. With no other adopter loaded the
  button is disabled with its hint. Re-opened 2026-10-30 for LibKa0s v1.82.0 (the copy carries the
  outline). Result: Owner reported pass, 2026-10-31
- **SKIN-16. Per profile (BL-01).** Give two profiles different skins, switch between them on the
  Profiles page, then reset one → the skin (and its Scope, font and texture) follows the profile each
  time with no reload; a reset profile is back on Ka0s Default. `/reload` keeps the active profile's
  skin. Result: pass (owner-marked 2026-10-30)
- **SKIN-17. Combat (BL-01).** Change the skin in combat (a target dummy) with the ledger window open →
  no Lua error and no taint warning; the settings page behaves as it does for any other setting in
  combat. Result: pass (owner-marked 2026-10-30)
- **SKIN-18. Tooltips, popups and the minimap button (BL-02).** Under **Azeroth** and **High
  Contrast**, hover a History row, a column header, an Insights card, bar and legend swatch, and a
  strip → the lines are readable in the skin's tooltip colors, and the tooltip frame itself is
  Blizzard's. The purge and reset confirmations are stock. Hover the minimap button → the button and
  its tooltip look as before the run (the movement count in the same gray). Result: pass (owner-marked 2026-10-30)
- **SKIN-19. The picker on an existing profile (BL-04; the rollout's ruling O3).** On a character whose
  profile predates this build, log in → about two seconds after the world loads a small window titled
  **Choose a skin** opens about three quarters of the way up the screen, already in the profile's skin:
  **Ka0s Bank Ledger** on its own line under the title and above the dropdown, whole and not cut off
  (the window is wide enough for it; LibKa0s v1.81.0), then a dropdown of the skins, an eye and a gear beside it, the rows SKIN-33
  checks, **Apply** under them, and a close mark (**Apply to all Ka0s addons** only while another Ka0s addon that uses skins is
  loaded). Close it, `/reload` → it does not come back on that profile. Create a new profile → it opens
  again. **Fail:** no picker on a profile that never closed it, or one on a profile that did, or the
  addon's name missing, truncated or in the title. Result: pass (owner-marked 2026-10-30)
- **SKIN-20. The picker previews, and Apply saves (BL-04).** On a fresh profile open the dropdown →
  every skin listed with three swatches and its name in its own face. Pick **Obsidian** → Bank Ledger
  repaints at once, the picker stays open, and `/bl get settings.appearance.skin` still prints the old
  skin. Press **Apply** → the picker closes, Obsidian stays, and the Skin tab and `/bl get` show
  `obsidian`; `/reload` keeps it and the picker does not return. Result: pass (owner-marked 2026-10-30)
- **SKIN-21. The picker's eye (BL-04; DECISIONS BankLedger D8).** With a preview pending press the eye
  → the ledger window opens in test mode (the amber strip shows) with the sample rows in the
  previewed skin, and the picker stays above it, clickable. In combat press the eye → test mode's own
  refusal prints and nothing opens. **Fail:** the ledger window covering the picker, or the preview
  lost. Since R6-PV the picker enters test mode at show and the eye toggles it, so the first press
  turns test mode off: SKIN-48 is the check now, and this one's pass mark came off. Result: owner reported pass (2026-12-25)
- **SKIN-22. The picker's gear (BL-04).** On a fresh profile preview **Obsidian** and press the gear →
  the settings panel opens on **General** with **Skin** selected, showing Obsidian, and the picker
  closes; `/reload` keeps Obsidian. Result: pass (owner-marked 2026-10-30)
- **SKIN-23. Closing the picker puts the skin back (BL-04).** On a fresh profile on Ka0s Default,
  preview **Obsidian** and close with the close mark → Ka0s Default again with no reload and `/bl get
  settings.appearance.skin` prints `ka0s`; the picker does not return after `/reload`. On another fresh
  profile do the same with **Escape** → the same. Result: pass (owner-marked 2026-10-30)
- **SKIN-24. The picker and the stand-down (BL-04).** With the picker open and a preview pending,
  `/bl disable` → the picker closes and the stored skin is back. `/bl enable`, `/reload` → the picker
  opens again (it was never closed). While disabled it never opens. Result: pass (owner-marked 2026-10-30)
- **SKIN-25. The picker in combat (BL-04).** On a fresh profile, enter combat, then `/reload` while
  still in combat → no picker until combat ends, then it opens. With the picker open, enter combat →
  a pick, **Apply** and the gear each say they cannot be done in combat, and the close mark still
  closes it. Result: pass (owner-marked 2026-10-30)
- **SKIN-26. One picker at a time (BL-04).** With Ka0s Loot History also on a fresh profile,
  `/reload` → one picker opens, the one addon it is for named above its dropdown; close it → the
  other's opens, naming the other addon there. Reset both and
  `/reload` → press **Apply to all Ka0s addons** on the first → it closes, no second picker opens, and
  both addons wear the picked skin. Result: pass (owner-marked 2026-10-30)
- **SKIN-27. The Font outline (LibKa0s v1.82.0; BL-01 of the skin fonts run, ruling D-06).** On a new
  profile, Skin → **Font outline** reads *HUD text only*, and no string in the ledger window, the
  session window or the Export modal is outlined (Bank Ledger has no HUD, so nothing takes one). A
  profile that stored *Off* keeps it. Pick *All text* → with no reload every one of them is outlined
  (the ▲/▼ mono glyphs are not); *HUD text only* → every one loses it again; *Off* → the same.
  `/bl get settings.appearance.outline` prints `hud`, then `off`; `/bl set
  settings.appearance.outline thick` is refused; `/bl set settings.appearance.outline all` puts the
  outline back, live. Turn **Ignore fonts** on → the Font outline is grayed out and the game's own
  font comes back unoutlined. Switch to another profile and back → each keeps its own outline;
  `/reload` keeps it. **Fail:** an outline that only changes after `/reload`, a string that keeps its
  outline on *Off*, or a mono glyph outlined. Re-opened 2026-10-31 for LibKa0s v1.83.0's default.
  Result: Owner reported pass, 2026-10-31
- **SKIN-28. From skin flags (BL-01, ruling D-07).** Bank Ledger stores no font setting of its own:
  every string takes its face, size and outline from the skin (and the Font outline above). With the
  outline on *All text*, compare the ledger window's title, tab labels, a History cell, an Insights
  headline figure and the session window's copy → all outlined alike; on *Off* → none is. Settings →
  General: no tab has a font, size or flags control. **Fail:** a string outlined on *Off* or plain on
  *All text* (a flag typed into the code instead of the skin's), or a font setting that does not
  offer size, color with a class color, flags with *From skin* and shadow. Result: Owner reported pass, 2026-10-31
- **SKIN-29. Width parity (LibKa0s v1.82.0, ruling D-08).** With the outline on *All text*, open the
  ledger window on History at its default size under **Ka0s Default** and note where the column
  headers, a long item name, the footer and the tab labels end. Switch through every other skin →
  the same text reads at about the same width (each skin's sizes are measured to Ka0s Default's), so
  nothing truncates, wraps or overlaps that did not under Ka0s Default. Repeat on Insights (the KPI
  cards' captions and headline figures, the section titles, the chart legends) and on the session
  window. **Fail:** a header, caption or figure clipped or overlapping under one skin and not under
  Ka0s Default. Sizes and faces moved in LibKa0s v1.83.0. Result: Owner reported pass, 2026-10-31
- **SKIN-30. Characters every skin face draws (BL-02 of the skin fonts run, ruling D-19).** Under
  **Obsidian**, then **WoW Forever** and **Glass**, read the ledger window's footer → *Database ~1.2
  MB* (a tilde, never an empty box), and General → History's read-out → *Database size: ~1.2 MB*.
  Hover History's **Direction** column header → *Deposit means it left your bags for the store;
  withdraw means it came back out.*, with no arrow and no box. The cells' and the session window's
  ▲/▼ still draw (in the mono face). **Fail:** an empty box or a missing character anywhere in Bank
  Ledger's windows, tooltips or settings under any skin. Result: Owner reported pass, 2026-10-31
- **SKIN-31. A skin change resets the font and texture overrides (BL-01 of the skin fonts run,
  rulings D-10 and D-11).** On the Skin tab pick a **Font** override and a **Texture** override →
  the ledger window wears both. Press **Reset font** → only the font goes back to the skin's own and
  the button grays out; press **Reset texture** → the same for the texture. Pick both overrides
  again, then pick another skin on the tab → both dropdowns read *Skin's default* and, with no reload,
  the ledger and session windows take the new skin's face and texture. Pick both again and run
  `/bl skin`: preview another skin → both overrides clear; press the close mark → the old skin and
  both overrides come back; preview again and press **Apply** → the new skin is saved with both
  overrides cleared. Pick both again and press **Apply to all Ka0s addons** with another skin → they
  clear here too. Pick both again and run `/bl set settings.appearance.skin <key>` with another skin's key → a raw
  write: both overrides stay. **Fail:** an override that survives a skin change from the tab, the
  picker or Apply to all, a Reset button that does nothing, or the raw `/bl set` clearing them.
  Result: Owner reported pass, 2026-10-31
- **SKIN-32. The pickers preview (BL-F02, options-ui-§23).** On the Skin tab open **Font** → the first
  row reads *Skin's default (<key>)* and every row is drawn in its own face, with none blank on the
  first open after a `/reload`; the closed row wears the chosen face. Open **Texture** → every row
  shows its bar. Under a non-default skin with **Ignore settings panel** off both pull-outs wear the
  skin. Bank Ledger has no other font, texture, border, background or sound picker. **Fail:** a plain
  text list, a row blank until reopened, or a picked key that does not apply. Result: Owner reported pass, 2026-10-31
- **SKIN-33. The picker's Skin tab rows (LibKa0s v1.83.0, LK-A3).** Open the picker with `/bl skin` →
  under the skin dropdown it carries **Font** and **Texture**, each with a reset icon at its right,
  then **Font outline**, then **Scope** with **Ignore settings panel** and **Ignore fonts** side by
  side, all above **Apply**. Change the Font, the Texture, the outline and one Scope box, each
  previewing live → **Apply** saves all four, and `/reload` keeps them. Open it again, change them and
  close the window → they go back. With another Ka0s addon that uses skins loaded, **Apply to all Ka0s
  addons** carries them to it. **Fail:** a row missing, a change that does not preview, a change Apply
  drops, or one that survives closing the window. Result: owner reported pass (2026-12-25)
- **SKIN-34. The skin paints the media rows (LibKa0s v1.84.0, the one media picker).** Bank Ledger's
  panel has no border row; its two media rows are **Font** and **Texture** on the Skin tab. Under a
  non-default skin, open each one's dropdown → the closed bar and the pull-out wear the skin like the
  **Font outline** dropdown under them, the same height and width, with each face or bar previewed
  in its row. Pick an entry → it is stored and takes effect as in SKIN-10 and SKIN-11. Repeat with
  another addon that loads AceGUI-3.0-SharedMediaWidgets enabled → the same picker, not the stock
  LSM30 look. **Fail:** a stock-looking bar or pull-out, a row that does not line up, or a Lua error.
  Result: owner reported pass (2026-12-25)
- **SKIN-35. The ledger tabs and footer are the skin's (FS-BL-FIX, cause A1).** Under **Ka0s Default**
  `/bl show` → History and Insights each have a dark backing, the active one in gold with a gold
  underline across the whole tab, the other in gray, and no line under the strip. Click between
  them → the backing, label and underline move at once. The footer's `Showing n of N` and `Database ~`
  sit on the library's footer (no band since AD-89-BL, 2026-11-17: a hairline along its top, both
  lines muted gray, the panes ending above it), with the size text clear of the grip and the grip
  still draggable. Switch through the other skins with the window open, no reload → the tabs, the
  hairline and both lines repaint from each skin. **Fail:** a label or underline left in the old
  skin's color, a line under the tabs, a filled band, a hairline overlapping a table row, or a dead grip.
  Result: owed (procedure amended for the library footer, AD-89-BL, 2026-11-17, and for no line under the
  tabs, 2026-12-26; last pass owner, 2026-11-02)
- **SKIN-36. One title bar shape (FS-BL-FIX, cause L9).** Open the ledger window, the session window,
  and the Export modal with its Data set dropdown → all three title bars are 30 high with a centered
  title and an unclipped close control, and the modal's dropdown still clears its bar. The debug
  console and the copy window match at 30 high. **Fail:** a 26px bar, a title off center, or a control
  overlapping a bar.
  Result: Passed (owner, 2026-11-02)
- **SKIN-37. Grips and sort marks follow the skin (FS-BL-FIX, cause L8).** Under **Ka0s Default** both
  resize grips stay the client's art and the sort arrows and group chevrons stay gold. Switch to a
  skin that tints the grip, such as **Obsidian** → the grips of the ledger and session windows take
  the skin's color with no reload, and the arrows and chevrons take the skin's arrow color, with the
  headers' words in theirs. Back to Ka0s Default → the client's art again. **Fail:** a stock grip under
  a tinting skin, or a mark left in the old skin's color. Result: Passed (owner, 2026-11-02)
- **SKIN-38. The Insights headings keep their size (SF-BL-1).** Open Insights with the ledger in a skin,
  then switch skins five times in a row, such as Ka0s Default, Obsidian, Slate, Obsidian, Ka0s Default
  → the section headings ITEMS & FLOW, GOLD and TOP OF THE LIST stay the same size on every skin and
  never grow, and the cards, bars and list rows keep theirs. **Fail:** any heading larger than after
  the first switch.
  Result: Passed (owner, 2026-11-02)

- **SKIN-39. The sort arrow's own color (SF-FIX, not run).** Under a skin whose sort arrow differs from its header text (Obsidian), the History table's sort arrows wear that arrow color, and the group expanders keep the icon arrow color. Result: Passed (owner, 2026-11-02)
- **SKIN-40. A stored Font override of the deleted Friz lands on Ka0s Ubuntu (R3-FRIZ, not run).** Before you update, set the Skin tab's **Font** to *Ka0s Friz Quadrata TT* and log out. Install the re-vendored build and fully restart the client (a new font file) → the ledger window draws in Ubuntu and the Font row reads *Ka0s Ubuntu* (schema v6 moves the stored override, R3-FRIZ). **Fail:** the window on the game's default face, or the row still naming Ka0s Friz Quadrata TT. Result: not run
- **SKIN-41. A picker's list closes on a click outside it (R4-RV, LibKa0s R4-L1).** Open the settings panel on the Skin tab and open the **Font** picker's list, then click an empty part of the page beside it → the list closes. Open it again and click another dropdown on the page → the first list closes and the second opens. Open the **Texture** picker and click inside its list, on its scrollbar or on the dropdown itself → it stays open or toggles as before. **Fail:** a list that stays open after a click elsewhere on the page, or a click inside the list that closes it without a pick.
  Result: owner reported pass (2026-12-25)
- **SKIN-42. Ka0s Default's gold title band (R4-RV2, LibKa0s R4-L2 and R4-SEP).** Under Ka0s Default open the
  ledger window, the session window (`/bl session`), the Export modal and its copy window, and the debug console
  (`/bl debug`) with its Copy box → each title band is a dark gold gradient, lighter at the top and darker at
  the bottom (darker than round 4 since R5-RV), not the near-black band it was, with the gold title readable on it. The
  debug console and its Copy box have no line under the title band; the rule above the console's status
  line stays. Pick Obsidian, then Ka0s Default again → the bands follow with no reload. **Fail:** a
  near-black or flat band under Ka0s Default, a gray line under the console's title, or a title hard to read.
  Result: owner reported pass (2026-12-25)
- **SKIN-43. No line under any window's title (R4-SEP).** Open the ledger window (`/bl show`), the session
  window (`/bl session`), the Export modal and its copy window, the debug console (`/bl debug`) and its Copy
  box, the simulation panel (`/bl sim`) and the skin picker (`/bl skin`) → none has a line under its title
  band: the band meets the body directly, like the Skin Tester's showroom (`/skintester`). The ledger
  window's tabs still sit where they did, with no line under the tab strip either, and Insights' section
  dividers and chart axes stay. Repeat under Obsidian and WoW Default. **Fail:** a gray or colored 1px line
  under any title band or under the tabs, or the tab strip moved up or down.
  Result: owed (procedure amended for no line under the tabs, 2026-12-26; last pass owner, 2026-12-25)
- **SKIN-44. The HUD icon edge leaves the windows alone (R4-RV3, LibKa0s R4-L4).** Install the re-vendored
  build and `/reload` under Ka0s Default → no Lua error, and the ledger window (`/bl show`), the session window
  (`/bl session`), the settings panel (`/bl config`) and the debug console (`/bl debug`) look exactly as they did
  on the R4-RV2 build. R4-L4 changes only icons a HUD edges through `S.IconBorder` with `hud = true`, and Bank
  Ledger has no HUD and no `S.IconBorder` caller, so nothing here moves. Switch to Obsidian and back → the same.
  **Fail:** a Lua error naming `SkinPaintControls.lua`, or any window's edge, title band or rows changed.
  Result: owner reported pass (2026-12-25)
- **SKIN-45. The round 5 library: a darker band, and the skin list closes on an outside press (R5-RV, LibKa0s
  R5-L1 to R5-L5).** Install the re-vendored build and `/reload` under Ka0s Default → no Lua error. Open the
  ledger window (`/bl show`), the session window (`/bl session`), the Export modal and its copy window, the
  debug console (`/bl debug`), the simulation panel (`/bl sim`) and the skin picker (`/bl skin`) → every title
  band is the same gold gradient, a little darker than round 4, and each window shows exactly one band, flush
  inside its edge with no strip of body color above or beside it. On every band the title and the close
  button sit on the band's vertical middle. Now open the skin picker's skin list and press, in turn, the
  picker window's body, the game world, and the settings panel's **Font** dropdown on the Skin tab → each press
  closes the list, and the last one also opens the Font list. Escape still closes the picker window. Switch to
  Obsidian and back → the same. **Fail:** a Lua error naming `SkinPaint.lua`, `SkinPaintExtras.lua` or
  `OptionsSkinPicker.lua`, two bands on one window, a body-color strip between the edge and the band, a title
  above or below the close button's middle, or a skin list that stays open after a press outside it.
  Result: owner reported pass (2026-12-25)
- **SKIN-46. Each window's header sits on its band (R5-WIN).** Under Ka0s Default open the ledger window
  (`/bl show`), the session window (`/bl session`) and the Export modal (the ledger's **Export** button) →
  each title band starts right inside the window's edge, with no strip of body color above it or at its
  ends, and the title and the close button sit on the band's vertical middle (the title's letters level
  with the close mark's center line). Turn on test mode → the TEST MODE badge beside the ledger's title sits
  on the same middle. Switch to WoW Midnight (a 2 px edge) → the band moves 1 px down with the edge, still
  flush inside it, and the title and close follow it (the content under the band moves the same 1 px).
  Every skin this build ships centers its title (`title.align` CENTER), so in each one the title stays
  centered along the band and on its middle. Back to Ka0s Default → as before. **Fail:** a strip of body
  color between the edge and the band, the band overlapping the edge, a title or close above or below the
  band's middle, or, under Ka0s Default, the tab strip, filter bar or export form moved.
  Result: owner reported pass (2026-12-25)
- **SKIN-47. The round 6 library's picker loads (R6-RV, LibKa0s R6-L1).** Install the re-vendored build and
  `/reload` → no Lua error. Run `/bl skin` → the skin picker opens, with the eye beside the gear. Pick
  **Obsidian** → the addon repaints; press the close control → Ka0s Default comes back. Run `/bl skin`
  again, pick Obsidian and press **Apply** → Obsidian stays; set it back to Ka0s Default the same way.
  **Fail:** a Lua error naming `OptionsSkinPicker.lua`, no eye, or a pick that does not preview or save as
  SKIN-19 to SKIN-23 describe. The eye's own behavior is SKIN-48.
  Result: owner reported pass (2026-12-25)
- **SKIN-48. The picker's preview: `/bl test` mode (R6-PV, LibKa0s R6-L1).** `/bl skin` with the ledger
  window closed and test mode off → test mode turns on: the ledger window opens with the sample rows
  and the amber test strip, the picker stays in front of it, and the eye is lit; hover the eye → its
  tooltip says test mode is on. Press the eye → test mode turns off, the ledger window closes, and the
  eye dims with a tooltip saying test mode is off. Press it again → test mode and the window are back.
  Now close the picker by each route in turn, reopening it with `/bl skin` each time: the close
  control, Escape, **Apply**, and the gear → after each, test mode is off and the ledger window is
  closed (the gear leaves the settings panel open; its Master controls **Test mode** box is
  unticked). Open the window yourself (`/bl show`), then `/bl skin` → test mode stays off and the
  window shows your real rows; press the eye twice (on, off) → the window stays open; close the
  picker → the window is still open on real rows. Turn test mode on (`/bl test`), close the window,
  `/bl skin` → test mode stays on; press the eye → it turns off; close the picker → test mode is on
  again and the ledger window is closed, as it was when the picker opened. With the window closed, `/bl skin` (test mode turns on), then enter combat → test mode ends,
  as it always does on the pull; press the eye in combat → test mode's own "cannot start test mode
  during combat." line prints and nothing opens; close the picker → the ledger window the picker
  opened closes, and test mode stays off. **Fail:** a picker that opens with the window closed and
  leaves test mode off, an eye that only turns test mode on, a close that leaves test mode on or the
  sample window open, a window you opened that the picker closes, or the ledger window covering the
  picker.
  Result: owner reported pass (2026-12-25)
- **SKIN-49. The Minimum quality labels follow a skinned settings page (SD-SK-BL.2).** On the Skin
  tab untick *Ignore settings panel*, pick the EllesmereUI source (or any skin whose quality colors
  differ from the client's), then General → Capture → open *Minimum quality* → Uncommon, Rare and Epic
  read in the skin's quality colors, the same ones the History table's item names draw. Tick *Ignore
  settings panel* again and reopen the list → the six names are back in the client's own colors
  (PANEL-6). Switch skins with the list's page open → the labels follow without a `/reload`. **Fail:**
  a skinned page whose labels keep the client's colors, a stock page whose labels take the skin's, or
  labels that only change after a `/reload`.
  Result: PASS (owner, 2026-11-24) on WoW Forever
  Result: PASS (owner, 2026-11-24) on Retail

## DEGRADED

With `libs/LibKa0s` renamed aside (Before you start). Nothing about the addon's own function depends
on the library; the thirteen seams (`core/CoreSetup.lua`, `core/DebugLogSetup.lua`, `core/EnvSetup.lua`,
`core/ItemSetup.lua`, `core/LauncherSetup.lua`, `core/LifecycleSetup.lua`, `core/MediaSetup.lua`,
`core/PoolSetup.lua`, `core/SimSetup.lua`, `core/SkinSetup.lua`, `settings/OptionsSetup.lua`, `settings/Schema.lua`,
`settings/Slash.lua`) each degrade rather than error.

- **DEGRADED-1. Zero errors, two lines at login.** Log in → not one Lua error, and the addon prints
  exactly two lines: the notice (DEGRADED-2), then `[BL] The LibKa0s library is missing from this
  installation of Ka0s Bank Ledger (expected in libs/LibKa0s), so the settings panel is unavailable.`
  The second comes from the settings category registering at login (`NS.Panel:Register` in
  `addon:OnInitialize`), whose stub answers once per session; as the addon's first printed line it
  brings the notice with it. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-2. The notice.** The first of the two login lines reads `[BL] The LibKa0s library is
  missing from this installation of Ka0s Bank Ledger (expected in libs/LibKa0s); running on reduced
  built-in fallbacks.` The clause up to `(expected in libs/LibKa0s)` matches every other Ka0s addon's
  word for word; a difference is the finding. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-3. Said once.** `/bl version`, then `/bl version` again → one line each time,
  `[BL] v<version>`, and no notice above either. It prints once per session, on the first line the
  addon prints, and that line came at login. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-4. The settings CLI explains itself.** `/bl list` and `/bl get settings.enabled` → each
  one line, `[BL] The LibKa0s library is missing from this installation of Ka0s Bank Ledger (expected
  in libs/LibKa0s), so the slash help index and the settings CLI (list/get/set/reset) are
  unavailable.`, and nothing else. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-5. The addon still works.** `/bl show` → the ledger opens and behaves, and chat reads
  `[BL] Filters need LibKa0s. The ledger itself is unaffected.` This first `/bl show` of the session
  builds the window, and only the build prints that line (DEGRADED-8 checks the bar itself). A bank
  movement still records. `/bl config` and bare `/bl` → no panel and nothing in chat (the settings
  panel's one line printed at login, DEGRADED-1). `/bl debug` → one line ending
  `, so the debug console window is unavailable.` and no console. `/bl diagnostics` → one line, `/bl diagnostics is unavailable: the LibKa0s library did not
  load.`, and nothing else. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-6. The profile verb explains itself.** `/bl profile` and `/bl profile Default` → each one
  line, `/bl profile is unavailable: the LibKa0s library did not load.`, and no switch. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-7. The Media fallbacks.** The ▲/▼ column in History and in the session window →
  proportional text, and ▲/▼ drawn as boxes. Correct here; the same with `libs/LibKa0s` in place is a
  broken seam. (The console and the Copy box are unreachable in this state; DEGRADED-11 checks the
  console's font on restore.) Result: pass (owner-marked 2026-10-10)
- **DEGRADED-8. No filter bar.** In the ledger DEGRADED-5 opened → no filter bar (none of its eight
  dropdowns), and the History table below still works unfiltered. `/bl hide`, then `/bl show` → the
  same window comes back and chat stays quiet: the window is built once per session, and the
  filter-bar line came with that build (DEGRADED-5). Result: pass (owner-marked 2026-10-10)
- **DEGRADED-9. The fallback marks.** Every other surface still draws something: the font-character ×,
  `Arrow-Up-Up` sort arrows, boxed `+`/`-` group expanders, and the four header marks still gold (the
  tint rides on the escape). A near-white one means the fallback lost the tail. Nothing blank or off
  center. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-10. The export modal is unreachable.** There is no Export button anywhere and no way to
  open the modal (it lives on the filter bar). `tests/test_export.lua` covers the modal on this rung.
  Result: pass (owner-marked 2026-10-10)
- **DEGRADED-11. Restore.** Quit, rename `libs/LibKa0s.off` back, log in → no notice, `/bl list`
  byte for byte the healthy listing kept before the rename (Before you start), the console monospace
  again with its three marks. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-12. Windows still resize without the library.** Run it before DEGRADED-11's restore.
  `/bl show` → the grip is there at the old 2px inset with no pressed art, and dragging it resizes
  the window. Open a bank → the session window's grip does the same. `/reload` → both sizes are
  kept. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-13. The badge is the fallback marker (SM-BL-13).** Run it before DEGRADED-11's restore.
  `/bl show`, then `/bl test` → no strip under the title bar, the red TEST MODE badge beside the
  title, and the panes where they were. `/bl test` again → the badge goes. **Fail:** no marker at
  all in test mode, or panes that moved. Added 2026-10-23 (BL-10). Result: pass (owner, 2026-10-23)
- **DEGRADED-14. The fallback grip sits over the rows (SM-BL-ZS).** Run it before DEGRADED-11's
  restore. `/bl show` with enough History rows to reach the bottom of the window → hover the
  bottom-right grip → its highlight shows, not a row's hover, and dragging it resizes the window.
  **Fail:** the row under the corner highlights or takes the drag. Added 2026-10-24 (item 030,
  BAN-Z07). Result: pass (owner, 2026-10-24)
- **DEGRADED-15. Today's look without the skin engine (BL-01, BL-02).** Run it before DEGRADED-11's
  restore. `/bl show`, `/bl test`, then `/bl session` → both windows draw the Ka0s Default edge (a 1px
  black border with a light-gray line inside, the gold title, no line under the title, R4-SEP), the tab labels in
  gold and gray, the bar buttons, the table's gold headers, the row bands and the red `TEST MODE`
  title badge, all in the game's own fonts, the close control gray at rest and red on hover (BL-A1);
  no skin picker opens. **Fail:** a Lua error naming
  `core/SkinSetup.lua` or `NS.Skin`, a window with no edge, or white text where gold was. Re-opened 2026-11-03 for R4-SEP (the gray divider under
  the title is gone). Result: owner reported pass (2026-12-25)
- **DEGRADED-16. The tabs without the skin engine (FS-BL-FIX).** With no library the ledger window
  does not build its filter bar's controls, but its tabs do → the active tab's label is gold over a
  2px gold underline, the other is gray, with no backing and no footer band, and clicking moves both.
  **Fail:** two identical tabs, no underline, or a Lua error naming `S.Tab`. Result: Passed (owner, 2026-11-02)
- **DEGRADED-17. A report without the library goes to chat (AD-79-BL).** With `libs/LibKa0s` renamed
  aside, `/bl debug scan` → the scan's lines print in chat, one per line, with no "lines written to
  the debug console" pointer after them. **Fail:** nothing printed, only the "debug console window is
  unavailable" line, or a Lua error. Result: owner reported pass (2026-12-25)

- **DEGRADED-18. The fallback grip follows Lock frame (R8B-GRIP).** Run on Retail and on WoW Forever.
  With `libs/LibKa0s` renamed aside, `/bl show` → the fallback grip is in the corner. `/bl lock` → it is
  gone and the corner does not resize; `/bl unlock` → it is back and resizes. Close the window, `/bl
  lock`, `/bl show` → no grip. Open a bank → the session window shows no grip while locked. **Fail:** a
  grip on a locked window, a locked corner that resizes, or a Lua error. Added 2026-12-16. Result: pass (owner-marked 2026-12-16)

## WoW Forever

The WoW Forever port (Ka0sAddonsCommonTasks `docs/2026-11-22-LOOTHISTORY_BANKLEDGER_FOREVER_PORT/`,
items BL-01 to BL-13). Each check names its client after its title: `Client: WoW Forever.`,
`Client: Retail.` or `Client: both.` (run it on each and record each client's result on its own
`Result:` line). FOREVER-1 to FOREVER-14 run on the Forever client; FOREVER-15 says how the rest of
this file runs there. FOREVER-16 to FOREVER-19 are the Retail regression checks for ruling R8, the
two port changes that alter Retail on purpose (the bank readiness guard with
`C_Bank.CanViewBank(Enum.BankType.Character)`, and the money text): run them on Retail before a
release even when the Forever client is not to hand. The in-game probes a check leans on are in
[`forever-probes.md`](forever-probes.md); run the probe first when a check names one. A result that
contradicts what a check expects is a finding to file, not a tolerance. The Forever install is the
repo folder linked as `<WoW>\_forever_\Interface\AddOns\BankLedger`, and its SavedVariables are under
`_forever_\WTF\`. A Forever character needs a character bank with at least one bag tab bought, a
guild bank it can deposit to, some gold, and a key on its keyring for FOREVER-6.

- **FOREVER-1. The install loads clean (BL-13, probe P12).** Client: WoW Forever. Start the Forever
  client and open the AddOns list → Ka0s Bank Ledger is listed and not out of date (the TOC's
  `## Interface: 120107, 16001`). Log in, then `/reload` → no Lua error; `/bl version` answers one
  line; the minimap button shows; `/bl show` opens the ledger window. `/bl diagnostics` → the report
  opens with no error line. At a banker, `/bl debug scan` → the report prints; copy any event it
  lists as UNAVAILABLE onto the Result line (P12 reads them). **Fail:** a Lua error, an out-of-date
  listing, or a verb that answers nothing. Result: PASS (owner, 2026-11-24)
- **FOREVER-2. No Warband Bank in the settings or the copy (R1, BL-05).** Client: WoW Forever.
  Settings → General → Capture → the *Banks to record* grid has two boxes, Character Bank and Guild
  Bank, and no Warband Bank box. Hover *Record gold* → its tooltip reads `Record gold deposited to or
  withdrawn from the guild bank. The character bank has no gold slot, so it is never counted.` Open
  Insights and hover the *gold deposited* and *gold withdrawn* cards → their tooltips name the guild
  bank alone. The filter bar's Store dropdown and Insights' Movements By Store list no Warband Bank.
  At a banker, `/bl debug scan` → the group lines are `group BANK` and `group BAGS`, with no
  `group WARBAND_BANK`. **Fail:** the word Warband anywhere on these surfaces, an empty box where
  Warband Bank was, or a tooltip that names the warband bank. Result: PASS (owner, 2026-11-24)
- **FOREVER-3. No warband scenario in the simulator (R1, BL-05).** Client: WoW Forever.
  `/bl sim start warband` → one line, `Unknown scenario 'warband'. Scenarios: bank, guild, onesided.`,
  and nothing opens. Open the idle step panel (Master controls → *Sim mode*) → its scenario list is
  Personal bank, Guild bank and One-sided change, with no Warband transfer. `/bl debug on`,
  `/bl sim start onesided` and run it → no step names the warband bank, and SIM-5's outcome holds (no
  row, one `closed, held change dropped` line). `/bl sim stop`, `/bl debug off`. **Fail:** a warband
  scenario or step anywhere, or a Lua error. Result: PASS (owner, 2026-11-24)
- **FOREVER-4. Test mode and the session preview are Forever's (BL-05, BL-09).** Client: WoW Forever.
  `/bl test` → the sample has Character Bank and Guild Bank rows and no Warband Bank row; the
  characters read "First Surname" with no realm; the classes are the classic nine, each once at least
  (a Hunter and a Warlock among them, never an Evoker); the zones are the classic capitals (Ironforge, Orgrimmar,
  Undercity, Stormwind City, Thunder Bluff, Darnassus). Leave test mode. Away from a bank,
  `/bl session` → the preview's item rows sit on Character Bank and Guild Bank, and its gold row is
  on Guild Bank with your guild's name. **Fail:** a Warband Bank row, an Evoker, a Retail zone such
  as Valdrakken or Dornogal, a `Name-Realm` character, or a Lua error. Amended 2026-12-09 (TS-4: the
  sample never had Bags rows; TS-10: every classic class; last pass owner, 2026-11-24). Result: pass (owner-marked 2026-12-10)
- **FOREVER-5. The character bank records (probes P1, P2).** Client: WoW Forever. CAPT-1 and CAPT-2
  at a Forever banker: deposit a stack into the first bank tab, then withdraw part of it → a Deposit
  and a Withdraw to Character Bank with the right counts. Repeat in a bought bag tab → the same rows.
  With the bank open, sell something to a vendor → no gold row (CAPT-6: the character bank holds no
  coin). The session window opens with the bank, lists the rows, and closes with it. **Fail:** a
  missing or doubled row, a row against the wrong store, or a gold row at the character bank.
  Result: PASS (owner, 2026-11-24)
- **FOREVER-6. The keyring is in the bags (R5, BL-06, probe P3).** Client: WoW Forever. Probe P3
  first. At a banker, `/bl debug scan` → `group BAGS = [-1, 0, 1, 2, 3, 4, 5]`. If the client lets a
  key go from the Keyring into a bank tab, move one → a Deposit to Character Bank naming the key;
  move it back to the Keyring → a Withdraw from Character Bank. Move a key between the Keyring and
  your backpack → no row. If the client refuses the bank move, record that on the Result line (a
  probe fact, not a failure). **Fail:** a keyring-to-bank move that records nothing or records
  against Bags, or any row for a keyring-to-backpack move. Result: PASS (owner, 2026-11-24)
- **FOREVER-7. No phantom rows while the bank loads (R8, BL-07, probe P1).** Client: WoW Forever.
  `/bl debug on`, `/bl debug` to open the console. `/reload` (then `/bl debug on` again), walk to a
  banker and open the bank, and at once move an item in and out of a bag tab before every tab has
  drawn → exactly one Deposit and one Withdraw row, and no row for an item you did not touch. If a
  tab read 0 slots at the open, the console shows `[Store] bank not ready: containers … read 0
  slots`, then `bank ready after Ns` (or, after 6 s, `bank still not ready after Ns; its shape is
  accepted and re-anchored`). Close the bank and open it a second time in the same session → the
  same. **Fail:** a Deposit or Withdraw of a whole tab's contents you never moved, a missing row, or
  a Lua error. Result: PASS (owner, 2026-11-24)
- **FOREVER-8. A socketed bank bag records nothing (R6, probe P10).** Client: WoW Forever. With the
  bank open, socket an empty bag into a bank tab's bag slot, then take it out → no row either way
  (sockets are not scanned). Then deposit an item into the bag-backed tab → one Deposit to Character
  Bank. **Fail:** a row for the bag itself, or a Lua error. Result: PASS (owner, 2026-11-24)
- **FOREVER-9. Two-word names (D6, D12, BL-03, BL-10, probe P-NAME).** Client: WoW Forever. Probe
  P-NAME first. A row this character records reads its whole "First Surname" in the Character column,
  with no realm, and the column header's tooltip reads `Who moved it — full name and surname,
  class-colored, behind its class icon.` The filter bar's Character dropdown, closed on this
  character, shows the whole name behind its class icon. In Insights, Movements By Character,
  Movements By Character × Store and Movements By Character × Deposits/Withdrawals → a name too long
  for its bar label ends in `…`, and hovering the bar shows the whole name. **Fail:** a name cut to
  its first word, a `Name-Realm` key, a label clipped with no `…`, or a tooltip without the full
  name. Result: PASS (owner, 2026-11-24)
- **FOREVER-10. The WoW Forever skin is the default (BL-04, probe P-SKIN).** Client: WoW Forever. On
  a fresh profile (Settings → Profiles → create one), `/reload` → the first-run skin picker opens with
  WoW Forever preselected; Apply it → every window wears the WoW Forever skin, and General → Skin
  reads WoW Forever. A profile created before this build keeps the skin it stored. On Retail a fresh
  profile still preselects Ka0s Default (SKIN-20). **Fail:** a fresh Forever profile on Ka0s Default,
  or a stored skin changed. Result: PASS (owner, 2026-11-24)
- **FOREVER-11. The Wowhead links are Forever's (R7, BL-11, probe P-WOWHEAD).** Client: WoW Forever.
  History ▸ Export ▸ Current View ▸ Export to CSV → an item row's `wowhead` cell reads
  `https://www.wowhead.com/forever/item=<id>`, and opening it shows the right item on Wowhead's
  Forever pages; a gold row's cell is empty. LEDG-33 is this check's Retail half. **Fail:** a Retail
  `wowhead.com/item=` URL on Forever, a URL that opens the wrong item, or a cell on a gold row.
  Result: PASS (owner, 2026-11-24)
- **FOREVER-12. The simulator's Forever bank (BL-09).** Client: WoW Forever. `/bl sim start bank`,
  `/bl sim pause` at once, then `/bl debug scan` → the report says `simulation running: Compat
  answers are simulated`, and its container probe lists two bank tabs, `6: 48` and `7: 16` slots (on
  Retail, one 98-slot tab). `/bl sim step` through the rest → SIM-1's three Character Bank rows.
  `/bl sim stop` → the real history is back. **Fail:** a single 98-slot tab on Forever, a warband
  container, a simulated row left behind, or a Lua error. Result: PASS (owner, 2026-11-24)
- **FOREVER-13. The guild bank (D7, probe P6).** Client: WoW Forever. Probe P6 first. CAPT-9,
  CAPT-10 and CAPT-12 at a Forever guild vault: an item and gold deposited each make a Guild Bank row,
  the CSV's `guild` column carries the guild name, and `/bl debug scan` with the vault open reads
  `openContext=GUILD_BANK`. Click through the vault's tabs → no row for a tab merely loading. The
  session window opens and closes with the vault. **Fail:** a missing or doubled row, a gold row on
  the vault's first open (CAPT-11), or a session window that stays up. Result: PASS (owner, 2026-11-24)
- **FOREVER-14. The probe verbs (R4, BL-12).** Client: both. `/bl debug probe status` → one line,
  `probe off: no record. /bl debug probe start begins one.` (or the record's line). `/bl debug probe
  start` → one line, `probe on: N of 200 entries kept, 0 dropped; <client> <build>`, naming
  `forever` on Forever and `retail` on Retail. Open the bank, wait five seconds, close it, then `/bl debug probe
  stop` → one line reading `probe off: …`. `/bl debug probe clear` → `probe record cleared.`, then
  start again and visit the bank once more, stop, and log out → the SavedVariables file
  (`BankLedgerDB` → `global` → `probe`) holds three `bank` entries for that visit, `phase` 0, 1 and
  3. `/bl disable`, then `/bl debug probe start` → one line, `probe refused: the addon is disabled.
  /bl enable first.`; `/bl enable` after. `/bl debug probe` alone → one line, `usage: /bl debug probe start | stop |
  status | clear`. **Fail:** a verb
  that prints more than one line or none, a start that runs while disabled, or a visit with fewer than
  three `bank` entries. Record the Forever and the Retail results on two lines. Result: PASS (owner, 2026-11-24) on WoW Forever
  Result: PASS (owner, 2026-11-24) on Retail
- **FOREVER-15. Running the rest of this file on Forever.** Client: WoW Forever. Every other check
  in this file runs on Forever too, apart from the ones that need the warband bank, which Forever
  locks (R1): CAPT-4, CAPT-5, CAPT-8, SIM-3, SIM-10 and SESS-5 are Retail's alone (on Forever, move
  gold at the guild bank for SESS-5's coin row), and the warband steps of CAPT-20, LEDG-22, SESS-8 and
  SIM-14 are skipped. Where a check quotes Retail's test-mode zones, classes or a `Name-Realm`, read
  FOREVER-4 and FOREVER-9 instead. Record a Forever result on its own `Result:` line in that check,
  not here. A skipped step is no fail. Run the SKIN checks under the WoW Forever skin as well as the
  others. **Fail:** a check outside that list that cannot run on Forever: record it here and file
  it. Result: PASS (owner, 2026-11-24)

### Retail regression checks (R8)

The R8 changes alter Retail on purpose: the bank readiness guard and the
`C_Bank.CanViewBank(Enum.BankType.Character)` read (BL-07), and the money text, which now tries
`C_CurrencyInfo.GetCoinTextureString`, then `GetMoneyString`, then plain text (BL-08). Nothing else
in the port moves a Retail result.

- **FOREVER-16. A normal bank visit records as before (R8, BL-07).** Client: Retail. `/bl debug on`.
  Run CAPT-1, CAPT-2, CAPT-4 and CAPT-5 at an ordinary banker → the same rows they describe, no more
  and no fewer. The console shows the open's `[Store]` baseline line; a `bank not ready` line, if
  one appears right after a `/reload`, is followed by `bank ready after Ns` and the rows still
  arrive. **Fail:** a missing, doubled or late row (more than the second or two CAPT-4 allows), or a
  `bank still not ready` line on a bank that had loaded. Result: PASS (owner, 2026-11-24)
- **FOREVER-17. A warband-only banker records Warband rows only (R8, BL-07, probe P2).**
  Client: Retail. `/bl debug on`, `/bl debug`. Open the warband bank where the character bank is not shown
  (a warband-only access point) and move an item in and out → a Warband Bank Deposit and Withdraw, and
  no Character Bank row at all. The console shows `[Store] BANK not viewable at this banker
  (CanViewBank(Character) false): not read`. Then open an ordinary banker → the character bank
  records again (CAPT-1), with no row for its whole contents. **Fail:** a Character Bank Withdraw of
  everything in the bank at the warband-only banker, or a Deposit of it all at the next ordinary
  visit. Result: PASS (owner, 2026-11-24)
- **FOREVER-18. No phantom rows on a second visit (R8, BL-07, probe P1).** Client: Retail.
  `/reload`, open the bank, close it, open it again and at once move one item in and out → exactly
  one Deposit and one Withdraw row, and nothing for items you did not touch. **Fail:** any row for an
  item you did not move, or a missing row. Result: PASS (owner, 2026-11-24)
- **FOREVER-19. Gold reads in coins (R8, BL-08, probe P9).** Client: both. Move gold at a coin bank
  (the warband or guild bank on Retail, the guild bank on Forever) → in History the row's Qty shows
  the amount with gold, silver and copper coin icons; hover it → the tooltip's Amount line shows the
  same coins; the session window's gold row does too; Insights' *gold deposited*, *gold withdrawn*
  and *net gold* cards show coins. Probe P9 records which reader answered. Record the Forever and the
  Retail results on two lines. **Fail:** a `12g 34s 56c` text amount, a blank amount, or a Lua error
  naming `FormatMoney` or `GetCoinTextureString`. Result: PASS (owner, 2026-11-24) on WoW Forever
  Result: PASS (owner, 2026-11-24) on Retail

## Non-English client

Run on a client set to **deDE or frFR**, the two the collection's other locale checks use
(ConsumableMaster LOC-1, KickCD LOC-1). Any character with a bank works. The headless suite is blind
here: `tests/wow_mock.lua` answers enUS for every localized global, so a path keyed on a display
string is green whether it is right or wrong.

What this addon reads in the player's language:

- **`entry.itemType` / `entry.itemSubType`** (`modules/Ledger.lua`, `L:BuildEntry`, via
  `core/Compat.lua`, `Compat.GetItemDetails`): `C_Item.GetItemInfo`'s localized strings. `core/DatabaseStats.lua`'s `accumulateItemTaxonomy`
  uses them as analytics keys (`byItemType`, `byItemSubType`, `byTypeSub`), they are persisted on every
  row, and the CSV emits them raw. `Compat.GetItemDetails` discards the locale-independent `classID` /
  `subClassID`; unlike `quality` and `store`, these two have no `*Raw` column.
- **`NS.Item.QualityLabel`** (`core/ItemSetup.lua`): `_G["ITEM_QUALITY" .. q .. "_DESC"]`,
  localized by design, with the numeric `qualityRaw` beside it in the CSV.
- **`Util.FormatDate`** and **`Util.ExportDate`** (`core/Util.lua`): `date("%d-%b-%Y")` by default
  (always, in the export), whose `%b` is the month in the client's language.
- **Case folding**: `modules/LedgerTable.lua`'s `LT.COLUMNS` sort the Item, Type, Sub-type and Character columns on `:lower()`, and
  `core/Database.lua` (`textOK`, `Database:QueryList`) lowercases names and search text. Lua's `string.lower` folds ASCII
  only.

English by design, and not a failure: `C.StoreLabel`, `C.DirectionLabel`, `C.KindLabel` and every
label, tooltip and chat line the addon prints; the CSV header row stays byte-identical to enUS (a key
another tool parses).

- **LOC-1. Type facets in the client's language.** Deposit armor and a trade good, open Insights and
  read Movements By Item Type and the sub-type facets → labels in the client's words (`Rüstung`,
  `Handelswaren`), right counts, and the type × sub-type pivot paired correctly. **Fail:** a numeric or
  empty label, or one category counted twice. If this account has rows captured on an English client
  (or you capture some and switch language), look for both spellings in one facet list: one category
  under an English and a German label is the persisted-display-string defect. Record what you see
  either way; a split list is a finding to file. Result: pass (owner-marked 2026-10-10)
- **LOC-2. The export contract.** History ▸ Export ▸ Current View ▸ Export to CSV → the header row
  byte-identical to enUS (`ts,date,time,char,classFile,…`, all ASCII), `quality` localized with
  `qualityRaw` numeric beside it, `direction` / `store` / `kind` English. **Fail:** a translated header
  key, or a `storeRaw` / `qualityRaw` cell that is not the raw token. Write down the `date` cell's month
  token (`11-Jul-2026` on enUS) and one `itemType` / `itemSubType` pair: they decide whether the CSV
  is locale-independent in fact. Result: pass (owner-marked 2026-10-10)
- **LOC-3. Sort and search over non-ASCII text.** With item names starting with an accented or
  umlauted letter, sort the Item column both ways, then search the name in lower case with the accent
  (`änderung`, `épée`) → accented names sort among their unaccented neighbors and search finds the
  row in either case. **Fail:** accented names clumped at one end, or a search that needs the exact
  capital. This is the check most likely to fail. Result: pass (owner-marked 2026-10-10)
- **LOC-4. Nothing else moved.** Run INSTALL-1 to INSTALL-7, CAPT-1, CAPT-2, LEDG-4 to LEDG-18 and
  LEDG-21 on this client → they behave as on English. **Fail:** any Lua error (a localized string
  reached code that assumed English). Result: pass (owner-marked 2026-10-10)
- **LOC-5. Quality names are the client's.** Capture ▸ Minimum quality → the six names in the client's
  language, never English. Result: pass (owner-marked 2026-10-10)

No sign-off exists without a non-English client for LOC-1 to LOC-3 and LOC-5: the headless cases on
these paths (`test_database`'s analytics grouping, `test_export`'s column contract,
`test_ledgertable`'s sort keys) feed the mock's English in and read the same English back. Until the
pass runs, record this section as unrun, not as coverage.

## Pending sign-off

On 2026-10-10 the owner marked every check in this file as passed, recorded on its
`Result:` line as `pass (owner-marked 2026-10-10)`; a check that already carried a dated owner pass
keeps it. A check added or rewritten after that date is listed here until its `Result:` line records
a pass.

On 2026-10-24 the owner reported that every check of the keybindings, settings layout and frame
layering run passed (items 015, 020 and 030, and the one key button follow-up to 015), recorded on
each check's `Result:` line as `pass (owner, 2026-10-24)`.

On 2026-10-30 the owner reported that every check of the skinning rollout (2026-10-29,
Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, items BL-01 to BL-04 and BL-A1) and the
skin library follow-ups (2026-10-30, Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`,
items BL-RV, BL-01 and BL-02 on LibKa0s v1.81.0) passed: PANEL-4, SKIN-1 to SKIN-26, DEGRADED-15 and
the re-run of LEDG-35, each recorded on its `Result:` line as `pass (owner-marked 2026-10-30)`.
Bank Ledger has no HUD, so the release's Ignore-fonts-on-the-HUD change and its per-skin HUD faces
have no check here.

On 2026-10-31 the owner reported that every check of the skin fonts and feedback run (Ka0sAddonsCommonTasks
`docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, items BL-01 and BL-02 on LibKa0s v1.82.0) and the font
pickers and skin faces run (Ka0sAddonsCommonTasks `docs/2026-10-31-FONT_PICKERS_AND_SKIN_FACES/`, items
BL-F01 and BL-F02 on LibKa0s v1.83.0) passed: SLASH-11, PANEL-8, SKIN-1, SKIN-2, SKIN-8 to SKIN-11,
SKIN-15 and SKIN-27 to SKIN-32, each recorded on its `Result:` line as `Owner reported pass, 2026-10-31`.
Bank Ledger has no HUD, so the HUD size scale (ruling D-09) has no check here.

Added by the findings remediation (Ka0sAddonsCommonTasks `docs/2026-10-31-FINDINGS_REMEDIATION/`, item
BL-RV on LibKa0s v1.84.0), awaiting the owner: DIAG-32, and SKIN-34 for the owner's one media picker ruling of
2026-11-01 (item M3-MEDIA).

Owed by the full skinning run (Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/`, items FS-BL-RV and
FS-BL-FIX on LibKa0s v1.85.0), awaiting the owner: new checks SKIN-35 to SKIN-37 and DEGRADED-16, and
SKIN-1, LEDG-36 and DIAG-7, whose expected results changed, so their pass marks came off. The re-vendor
also moves the look of the sim panel and both strips, with no check of its own: the Steps title band
is 30 high, an owned tooltip title takes `gtip.title`, and an owned strip's icon wears `icon.tint`. Item FS-BL-GATE's re-cut of the tag moves no expected
result here: this addon draws no bar, icon border, glow or cover value of its own, so no pass mark came
off and no check was added.

Pending since 2026-10-31, the findings remediation (Ka0sAddonsCommonTasks
`docs/2026-10-31-FINDINGS_REMEDIATION/`, items FX-BL-SIZE and FX-BL-DOCS): new checks LEDG-63 and INS-19
for the moved window chrome and chart renderers, and SKIN-33 for the picker's rows, which SKIN-19 now
points at.

Owed by the owner's third smoke round (Ka0sAddonsCommonTasks `docs/2026-11-02-SMOKE_ROUND3/`, item R3-FRIZ):
new check SKIN-40, and SKIN-9 and PROFILE-14, whose WoW Default face (now Ka0s Ubuntu) and schema stamp
(now 6) changed, so their pass marks came off.

Owed by the owner's fourth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND4/`, item R4-RV):
new check SKIN-41, the AceGUI pickers' outside-click close that LibKa0s R4-L1 brings with the copy.

Owed by the same round's second milestone (item R4-RV2): new check SKIN-42, Ka0s Default's dark gold title
band (LibKa0s R4-L2) and the debug console with no line under its title (LibKa0s R4-SEP); SKIN-1, DIAG-7 and
DIAG-11, whose title band or console divider changed, so their pass marks came off.

Owed by the same round's item R4-SEP: new check SKIN-43, no line under the ledger or session window's
title; SKIN-3 and DEGRADED-15, which named that divider, so their pass marks came off.

Owed by the same round's item R4-RV3: new check SKIN-44, the re-vendored LibKa0s R4-L4 (a HUD icon's
edge drawn in `icon.border`), which changes nothing in this addon; no pass mark came off.

Owed by the owner's fifth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`, item R5-RV):
new check SKIN-45, the re-vendored LibKa0s R5-L1 to R5-L5 (Ka0s Default's darker band, the band over a
backdrop window's fill, header children on the band, the skin list's outside-press close); SKIN-42 no longer
quotes round 4's hexes.

Owed by the same round's item R5-WIN: new check SKIN-46, each window's title bar on the band's rect and its
title, close and test badge on the band's middle; no pass mark came off.

Owed by the owner's sixth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/`, item R6-RV):
new check SKIN-47, the re-vendored LibKa0s R6-L1 (the skin picker at minor 11); no pass mark came off.

Owed by the same round's item R6-PV: new check SKIN-48, the picker's preview in test mode (entered at
show with the ledger window closed, toggled by the eye, put back on every close); SKIN-21, whose eye
now toggles, so its pass mark came off.

Owed by the same round's item R6-SIM (the owner's "a sim checkbox in settings (next to test)", LibKa0s
R6-SIM-L): new check SIM-15, the Master controls *Sim mode* box; PANEL-5, which gains its line, so its
pass mark came off.

Owed by the owner's seventh smoke round (Ka0sAddonsCommonTasks `docs/2026-11-04-SMOKE_ROUND7/`, item
R7-SIM, LibKa0s R7-L1: the box is checked while the sim window is open or a sim runs): new check SIM-16;
SIM-15, rewritten because it said a tick goes back to unticked, and it carried no pass mark.

On 2026-11-02 the owner reported that every check on the smoke lists of the full skinning run and its smoke feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/` and `docs/2026-11-01-SMOKE_FEEDBACK/`) passed, apart from DpsRace's clock font, the skinned look of the AceGUI Dropdown and the Ka0sMedia_Font and Ka0sMedia_Statusbar pickers, FadeNineSlice and IconBorder (`docs/2026-11-02-SMOKE_ROUND3/`, R3-SMOKE). Passed, recorded on each `Result:` line as `Passed (owner, 2026-11-02)`: DEGRADED-16, DIAG-7, LEDG-36, SKIN-1, SKIN-35, SKIN-36, SKIN-37, SKIN-38 and SKIN-39.

On 2026-11-04 the owner reported that every check of the seventh smoke round passed (Ka0sAddonsCommonTasks `docs/2026-11-04-SMOKE_ROUND7/`, R7-SMOKE). Passed, recorded on each `Result:` line as `Passed (owner, 2026-11-04)`: SIM-15 and SIM-16.

Owed by the LibKa0s v1.105.0 adoption, wave C (Ka0sAddonsCommonTasks `docs/2026-11-17-LIBKA0S_V1_105_ADOPTION/`,
item AD-92-BL, LibKa0s#92): new checks LEDG-68, LEDG-69, INS-20 and SESS-18, where every tooltip the
addon places itself now opens. No pass mark came off: no other check names where a tooltip opens.

Owed by the LibKa0s v1.105.0 adoption, wave D (the same bundle, item AD-79-BL, LibKa0s#79): new checks
DIAG-33 and DEGRADED-17, the two report verbs on `D:Report`; DIAG-12, re-opened, so its pass mark came
off. Item AD-87-BL (LibKa0s#87): new check LEDG-70, the sample ledger's characters; SIM-3 and SIM-4,
amended for the simulator's sample alt and guild, so their pass marks came off.

Owed by the adoption feedback run (Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/`, item
AF-HDR-BL): new checks STATE-10 (the ledger window's lock mark) and STATE-11 (`/bl lock`, `/bl unlock`
and the launcher's *Locked* entry on the same seam). No pass mark came off: the Lock frame row's
behavior (STATE-8) and the Locked entry's (STATE-4) are unchanged. Item AF-RV-BL (LibKa0s v1.107.0)
moves nothing this addon draws: it builds no drag strip.

Owed by the run for LibKa0s#94, #97, #99 and #100 (Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/`,
item SD-RV-BL, LibKa0s v1.108.0 and test kit revision 58): no new check. The release moves nothing this
addon draws: its footer carries no marks, and it builds no `W.Bar`, Charts context, drag strip or call-out.
Owed by the same run, item SD-SK-BL (the skin-defaults audit's SD-SK-BL.1 to .3, the owner's R-2):
new checks PANEL-33 (the row tint opacities follow the skin), PANEL-34 (an upgrade keeps a moved
row slider, schema v7) and SKIN-49 (the Minimum quality labels on a skinned settings page). PANEL-7,
PANEL-21, PANEL-22, PANEL-23, PANEL-28 and SKIN-5 were rewritten for the companions, so their pass
marks came off. SD-SK-BL.3 and the guard declarations are headless only: no check.

Owed by the WoW Forever port (Ka0sAddonsCommonTasks `docs/2026-11-22-LOOTHISTORY_BANKLEDGER_FOREVER_PORT/`,
items BL-01 to BL-14): new checks FOREVER-1 to FOREVER-15 on the Forever client, and FOREVER-16 to
FOREVER-19, the Retail regression checks for ruling R8 (the bank readiness guard and the money
text). LEDG-33 gained one sentence pointing at FOREVER-11 and keeps its pass mark: its Retail result
is unchanged. No other pass mark came off; the warband checks (CAPT-4, CAPT-5, CAPT-8, SIM-3, SIM-10,
SESS-5) stay Retail's, as FOREVER-15 lists.

The feedback batch of 2026-11-24 (Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/`, FB-BL-01, LibKa0s v1.112.0, standard v2.119.0) rewrites LEDG-67: the export dialog is a companion of the ledger window, so it carries its close alone, and so does the library's copy window. The ledger and session windows keep their gear. Owed: LEDG-67.

Round 2 of the feedback batch (the same bundle's `R2_SMOKE_FEEDBACK.md`, FB2-BL-01, LibKa0s v1.113.0, standard v2.120.0): new checks SIM-17 (every start shows the step panel, decision D2) and LEDG-71 (the Character dropdown's selected color, D3); LEDG-70, rewritten because test mode's four non-protagonist characters are now the library's seeded crowd (D1, LibKa0s#104), and it carried no pass mark. Owed: SIM-17, LEDG-70, LEDG-71. LEDG-71 amended by FB2-BL-02 (LibKa0s v1.113.0 re-cut): the selected row is Ka0s Default's gold in every skin, the WoW Forever skin included.

On 2026-11-24 the owner reported that every check of the WoW Forever port (Ka0sAddonsCommonTasks
`docs/2026-11-22-LOOTHISTORY_BANKLEDGER_FOREVER_PORT/`) and of the skin-defaults rewrites (SD-SK-BL) passed.
Passed, recorded on each `Result:` line as `PASS (owner, 2026-11-24)`, one line per client where the
check runs on both: FOREVER-1 to FOREVER-19, PANEL-7, PANEL-21 to PANEL-23, PANEL-28, PANEL-33,
PANEL-34, SKIN-5 and SKIN-49. The owner's answer to probe P3 (a key can go into the bank) is on its
`Result:` line in [`forever-probes.md`](forever-probes.md).

Added by the seeds and ForeverDB run (Ka0sAddonsCommonTasks `docs/2026-11-25-SEEDS_AND_FOREVERDB/`, item
SF-BL-01 on LibKa0s v1.114.0), awaiting the owner: FOREVER-20 to FOREVER-23, the vendor buy price from
ForeverDB with it, without it, in combat and on Retail.

On 2026-11-25 the owner reported that every check of the seeds and ForeverDB run (Ka0sAddonsCommonTasks
`docs/2026-11-25-SEEDS_AND_FOREVERDB/`, item SF-BL-01 on LibKa0s v1.114.0) passed. Passed, recorded on
each `Result:` line as `PASS (owner, 2026-11-25)`: FOREVER-20 to FOREVER-23.

The Item Search run (IS-BL-01, 2026-11-25; Ka0sAddonsCommonTasks `docs/2026-11-25-ITEM_SEARCH/`) removed the vendor buy
price, so FOREVER-20 to FOREVER-23 were retired with it after they passed.

Added by the LibKa0s v1.124.0 re-vendor run (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`,
item RV124A-BL), awaiting the owner: LEDG-72 (an item tooltip that fills in late is placed again,
FollowGrowth), LEDG-73 (a leave hides only the tooltip its element owns, HideFor) and STATE-12 (the
lock mark's face swaps through WidgetsHeader 3's SetArt). The PlaceOr adoption changes no placement,
so LEDG-68, LEDG-69, SESS-18 and INS keep their pass marks.

Added by the 2026-12-08 collection sweep (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`),
awaiting the owner: COMBAT-9 (the visibility rule acts at the pull itself, BLS-2), LEDG-74 (the row
menu clamped to the screen, BLS-5) and SLASH-12 (the top-level `/bl probe` verb and its
`D:Report` status, BLS-6). FOREVER-14 keeps its pass marks as the record of the verbs it checked; its
status and usage lines are SLASH-12's now, which is the current check for them.

Added by the same sweep's LibKa0s v1.129.0 re-vendor (item RV-BankLedger), awaiting the owner:
PANEL-35 (each settings note keeps the row gap under it, LibKa0s#127). The skin notice's combat
retry moved onto the library's `O.SkinNoticeArm` with the same timing and the same stand-down, so it
has no check of its own.
The *Sim mode* box now follows the step panel through the library's `onShown` (Sim minor 7) in
place of hooks on the panel's frame; SIM-16's expected result is unchanged and keeps its pass mark,
and it is the check to re-run for it.

Rewritten by the 2026-12-09 test and sim mode re-look (`docs/test-sim/2026-12-09/`, item TS-4) to
what the code draws, so their pass marks came off, awaiting the owner: LEDG-23 (Link to chat grayed
on a sample row), LEDG-58 and SIM-1 (the strip's `SIM:` line, its place under the title bar and the
panel's *Ka0s Bank Ledger - SIM* title) and FOREVER-4 (no Bags rows). The step panel is pinned
(TS-3: no close button, no Escape), so SIM-15, SIM-16 and SIM-17 close it from the launcher and
their pass marks came off; SIM-18 is new, awaiting the owner. The sample data moved to real items
of each client, every class and two gold rows near the cap (TS-1, TS-6, TS-10): LEDG-22, LEDG-70
and FOREVER-4 were amended and their pass marks came off; LEDG-75 (on both clients) and LEDG-76 are
new, awaiting the owner. The session preview wears the amber test strip (TS-5) and overflows
the window's default height (TS-7): SESS-19 and SESS-20 are new, awaiting the owner.

Added by the LibKa0s v1.130.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, its P4
follow-up), awaiting the owner: PANEL-36 (a settings-page confirmation refused when combat starts
under it, `O.RefuseInCombat`). The step panel's pin follows the session (`close = "session"`, Sim
minor 8): SIM-16 and SIM-18 were amended (the idle panel has its close button and Escape back), with
no pass mark to come off.

On 2026-12-10 the owner reported that every BankLedger check on the 2026-12-09 addon polish smoke
list passed (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/SMOKE.md`). Passed, recorded on each
`Result:` line as `pass (owner-marked 2026-12-10)`: PANEL-6, PANEL-36, LEDG-22, LEDG-23, LEDG-58,
LEDG-70, LEDG-75 (Retail and WoW Forever), LEDG-76, SESS-19, SESS-20, SIM-1, SIM-15, SIM-16, SIM-17,
SIM-18 and FOREVER-4.

Added by the LibKa0s v1.132.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, item
RV-BL), awaiting the owner: SESS-21 (the session preview draws the sample "you") and SIM-19 (a
simulation draws the sample "you"), LibKa0s#138. The rest of the release reaches this addon with no
check of its own.

Added by the LibKa0s v1.133.0 re-vendor and the minimize rollout (Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`, items RV133-BL and MIN-BL), awaiting the owner:
DIAG-34 (the debug console's minimize mark, LK-139), LEDG-77 (the ledger window folds to its title
bar) and SESS-22 (the session window folds to its title bar).

Added by the 2026-12-14 test and sim mode re-look (`docs/test-sim/2026-12-14/`, item TS-6), awaiting
the owner: LEDG-78 (the folded ledger window's mode word through a simulation, test mode turned on
and off, combat and other skins) and SESS-23 (the session window opened folded by the `/bl session`
preview or a simulation, at its narrowest width, and across a skin switch). LEDG-77 and SESS-22 are
unchanged.

Added by the fade run (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`, items FF-1 and
FF-2, LibKa0s v1.134.0, LibKa0s#98), awaiting the owner: PANEL-37 (the General > Window tab), LEDG-79
(the ledger window fades), LEDG-80 (the Export dialog fades), SESS-24 (the session window fades) and
DIAG-35 (the library's windows follow the Window tab).

Added by the folded marker (same bundle, item FF-3, LibKa0s v1.134.0 WidgetsHeader minor 6), awaiting
the owner: LEDG-81 and SESS-25 (the folded mode word is the fold's own marker, in the strip's color).
LEDG-77, LEDG-78, SESS-22 and SESS-23 carried no pass mark and are amended: the folded word is amber
(TEST MODE, SAMPLE) or cyan (SIM), the skin's strip colors, no longer red.

Amended by the owner's feedback round 8 (Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/`,
item R8-BL1), awaiting the owner: LEDG-81 and SESS-25, the folded mode word in the title's own font and
size, no longer the larger GameFontNormalLarge.

Added by the owner's feedback round 8b (Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/`,
item R8B-GRIP, LibKa0s v1.135.0 Core minor 22), awaiting the owner on Retail and WoW Forever: STATE-13
(the ledger window), STATE-14 (the session window) and DEGRADED-18 (the fallback grip), a locked window
hiding its resize grip. SESS-13's note that a locked window still resizes no longer holds.

Added by the 2026-12-16 test and sim mode re-look (`docs/test-sim/2026-12-16/`, item TS-3), awaiting
the owner: LEDG-82 (test mode and the skin picker's preview open the ledger window with a fade, and the
preview closes the window it reopened mid fade-out) and SIM-20 (a simulation's windows fade: the start,
the panel docking during a fade-out, the OpenBank and CloseBank steps, no grip on the locked session
window). No signed-off check changed.

Added by the window-titles run (Ka0sAddonsCommonTasks `docs/2026-12-18-WINDOW_TITLES/`, 2026-12-18),
awaiting the owner on both clients: LEDG-83 (the ledger, session, sim panel and debug console title
bars read the bare name, WT-BL).

Added by the perf loads run (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, PL-R-BankLedger
step 3, 2026-12-20), awaiting the owner on both clients: LEDG-85 (a big ledger stays smooth on History),
LEDG-86 (Export behind Preparing…), LEDG-87 (suggestions keep up with typing), INS-21 and INS-22
(the Insights loading state and leaving it mid-pass), DIAG-36 ([TIMING] lines and the timing
section) and COMBAT-10 (the login retention pass waits for combat).

Added by the Item Search redesign and LibKa0s #140+ run (Ka0sAddonsCommonTasks
`docs/2026-12-21-IS_REDESIGN_LK140/`, IR-R-BankLedger, 2026-12-22), awaiting the owner on both
clients: LEDG-88 (the Export dialog on LibKa0s-Export-1.0: the Format row, TSV, the mark beside the
words), LEDG-89 (a big export's "Preparing... N%", its cancel by a click, a close or a re-open, in
combat) and LEDG-90 (titles unclipped and settings pages redrawn after v1.138.0's #140 and #160).
Bank Ledger draws no game icon art (its only inline art is the round class circles, exempt under
skinning-§11, and the collection's own marks), so the 0.08 icon crop changes nothing here and has no
check.

Amended 2026-12-26, awaiting the owner on both clients: SKIN-35 and SKIN-43 now expect no line under
the ledger window's tabs (the owner's ruling of that day; standalone-windows).

Added 2026-12-26 with the figure boxes, awaiting the owner on both clients: INS-23 (the Insights cards
in the look of Loot History's Farm Session boxes).

Added by the LibKa0s v1.148.0 re-vendor (2026-12-28; `docs/revendor/2026-12-28-v1.148.0/`, RV-BL of
Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`), awaiting the owner on both clients: PANEL-38 (Tool
window scale) and PANEL-39 (the default a composed row's tooltip says).

Added by the 2026-12-28 issue batch (Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`), awaiting the
owner on both clients: INS-24 (the Insights heatmap), LEDG-91 and LEDG-92 (the marker on a sample
export).

Added by the LibKa0s v1.149.0 re-vendor (2026-12-29; `docs/revendor/2026-12-29-v1.149.0/`, R2-BL of
Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`), awaiting the owner on both clients: PANEL-40 (the
windows Tool window scale's tooltip names).

Added by the 90-day retention default (2026-12-30, BL-01), awaiting the owner: CAPT-22.

Added by the test and sim re-look of 2026-12-30 (`docs/test-sim/2026-12-30/`, TS-1), awaiting the owner on
both clients: INS-25 (the sample's busy hours do not move with the clock).

Added by the pre-release fixes of 2026-12-31 (TS-2 of the same re-look), awaiting the owner on both
clients: INS-26 (the per-day strip keeps today after the clocks go back).

Added by the settings review of 2026-12-30 (`docs/settings/2026-12-30/`, built 2026-12-31), awaiting the
owner on both clients: PANEL-41 (Row height), PANEL-42 (Date format and Time format), PANEL-43 (Capture's hover texts and
the grayed quality row), PANEL-44 (Interface's hover texts and the percent read-outs) and PANEL-45
(History's hover text). PANEL-7 was rewritten by the same review.

Added by the settings review of 2026-12-31 (`docs/settings/2026-12-31/`), awaiting the owner on both
clients: INS-27 (the Insights charts follow Date format and Time format).

Added by the debug coverage review of 2026-12-30 (`docs/debug-coverage/2026-12-30/`, built 2026-12-31),
awaiting the owner on both clients: DIAG-37 (a held change's names, one line for a guild bank close), DIAG-38
(the excluded stores, the lists and the view by name) and DIAG-39 (the skin picker's lines).

The test and sim re-look of 2026-12-31 (`docs/test-sim/2026-12-31/`, TS-1) adds no check. SIM-5 now quotes the
dropped line as the log writes it since DC-2; its steps and what it checks are unchanged, so its pass stays.

Rewritten by the audit fixes of 2026-12-31 (`docs/audits/2026-12-31/`, BL-63), awaiting the owner on both
clients: LEDG-83 (the session window's, export dialog's and copy window's titles), LEDG-86, LEDG-88 and
LEDG-89 (the export dialog's title). All four had passed with the old titles.

Corrected by the docs sync of 2027-01-01 to what the code draws, so their old results came off, awaiting
the owner: INSTALL-5 and STATE-4 (the menu's *Sim mode*, Open settings and Open skin selector entries),
INSTALL-8, INSTALL-9 and PROFILE-14 (the schema stamp is 9; PROFILE-14 also names the other account-wide records), PANEL-34 (no `[Migrate]` line reaches the
console at login), SESS-1 (the session window's title), DIAG-14 (the report's `[Sim]` and `[TIMING]`
sections) and SIM-1 (the step panel's title). PROFILE-14 had not been run; the other eight had passed.

## Release load check

- **REL-LOAD-1. The release build loads clean on each client (releasing-§2.B7).** With Lua errors on
  (`/console scriptErrors 1`, or BugSack), log in to the world on Retail, then `/reload`; repeat on WoW
  Forever. No Lua error and no taint warning at login or after the reload, on either client. **Fail:**
  any Lua error naming this addon or LibKa0s, at login or after the reload.
  Result: Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)
