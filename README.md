# Bank Ledger

![WoW](https://img.shields.io/badge/WoW-Midnight_12.1.5_and_Forever_1.60.1-purple)
![CurseForge Version](https://img.shields.io/curseforge/v/1629058)
![License](https://img.shields.io/badge/License-MIT-orange)
![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
![Tests](https://img.shields.io/badge/Tests-1921%2F1921_passing-green)

Supports Retail and WoW Forever. Bank Ledger is a passbook for your banks. Put something in or take something out, at your own
bank, the warband bank (Retail only) or the guild bank, and it writes a line: what moved, which way, how much, and
when. Gold is tracked the same way at the banks that hold gold: the guild bank and, on Retail, the warband bank.

It records movements, not contents. The game already shows you what is sitting in your bank right
now. What the client forgets the moment the bank window closes is how it got that way, and that is
what this addon keeps. There is one book for the whole account, so every character writes to it and
reads from it.

## Screenshots

**_History browser_**

![History browser](https://media.forgecdn.net/attachments/1936/483/bankledger-screenshot-01-png.png)

![History browser](https://media.forgecdn.net/attachments/1936/484/bankledger-screenshot-02-png.png)

**_Insights panel_**

![Insights panel](https://media.forgecdn.net/attachments/1936/485/bankledger-screenshot-03-png.png)

![Insights panel](https://media.forgecdn.net/attachments/1936/486/bankledger-screenshot-04-png.png)

**_Current Banking Session (opens automatically at a bank)_**

![Current Banking Session](https://media.forgecdn.net/attachments/1936/487/bankledger-screenshot-05-png.png)

## Usage

On a fresh install two things appear: the minimap button and a small **Choose a skin** window (more
on that below). Left-click the minimap button for the settings, or right-click it for a menu with
Enabled, Locked, Test mode, Sim mode, Show window and **Open skin selector**. The ledger window and
the session window both drag by their title bar and resize from the bottom-right corner. **Lock
frame** on the settings' Master controls tab pins them in place, and so do the padlock in the ledger
window's title bar and `/bl lock` (`/bl unlock` frees them again). The gear beside either window's
close button opens the settings.

Want to see the ledger before you have any history? `/bl test`, or the **Test mode** box on that same
tab, fills it with a sample, and an amber strip under the window's title bar says so. The sample uses
real items from your game client (this season's on Retail, classic ones on WoW Forever), a character
of every class and two gold amounts close to the gold cap, so it looks like a real bank. It turns
itself off when you enter combat.

You don't have to do anything to start recording. A first visit to the bank goes like this.

- Go to a bank. Open your character bank, the warband bank (Retail only) or your guild bank and move
  something in or out. **Current Banking Session** opens alongside and lists each movement as you
  make it, then closes when the bank does. It's only a view, and everything in it lands in your
  history too. To place it without a bank in the way, `/bl session` opens it filled with sample
  rows, and an amber strip under its title bar says they are a sample.
- Open the ledger. Type `/bl show`, tick **Show window** in the minimap button's right-click menu,
  or bind a key to **Toggle ledger window** under Options → Keybindings → Ka0s Bank Ledger (the
  same binding sits on the Keybindings tab of this addon's settings). There is no default key, and
  each press opens or closes the window. It opens on the History tab, one line per movement with
  the newest at the top, and it only shows the character you're logged in as until you pick All.
  `/bl hide`, Escape or the X closes it.
- Narrow it down. The bar above the table has a search box for item names and dropdowns for date,
  direction, store, quality, type, sub-type and character. The Group dropdown folds rows into
  blocks you can collapse, and a click on any column header sorts by it. History and Insights each
  keep their own filters. **Save** keeps the tab's view as the one that tab opens on. **Clear**
  brings that tab back to it, and **Reset** sends that tab back to stock. The other tab's filters
  and saved view are left alone.
- Act on a row. Hover it for the item's tooltip, or shift-click it to drop the item into chat.
  Right-click gives you a menu to link it, delete that one line, or blacklist or whitelist the
  item. The two lists only decide what gets recorded from now on, and what's already in the book
  stays put.
- Look at the totals. The Insights tab turns whatever you've filtered into headline figures and
  charts, so the two tabs always describe the same rows. **Export** hands you either tab as CSV,
  all of it or just the current view, in a box you copy with Ctrl+C. History rows carry a Wowhead
  link to the item that moved.

Movements older than 30 days are dropped at login, and **Keep history for** on the settings'
History tab changes that. `/bl purge` deletes your history and leaves your settings alone.
`/bl resetall` does the opposite: it puts the current profile's settings, filter lists and saved
views (one per tab) back to defaults and keeps your history. Both ask before they do anything.

Your settings live in a profile. Every character shares the one **Default** profile until you
choose otherwise under Settings → AddOns → Ka0s Bank Ledger → **Profiles**, where you can give a
character its own. From chat, `/bl profile` lists your profiles, and `/bl profile` followed by a
profile's name switches to one you already have. The history is never part of a profile: every
character on every profile reads and writes the same ledger. **Keep history for** is shared the
same way, so switching, copying or resetting a profile never deletes history.

Want to watch the ledger record a bank visit without touching your real history? `/bl sim start
bank` plays one through the addon's real recording engine, in a made-up world stocked from the items
in your own bags. There are four scenarios on Retail and three on WoW Forever: `bank` (two deposits
and a withdrawal at your character bank), `warband` (Retail only: items and gold put in the warband
bank, then taken out by an invented alt), `guild` (a guild-bank visit, including guild data that
arrives while you are away and must not be recorded) and `onesided` (a visit where nothing should be
recorded, because nothing crossed both ways). The ledger window opens on the simulated rows with a
cyan strip saying nothing here is saved, and a step panel docks beside it. A started simulation plays
on its own, a second between steps (**Simulation step delay (seconds)** on the settings' Interface
tab changes that); Pause holds it, and clicking a row plays it by hand. It won't start in combat, in
test mode, with a real bank open, while General visibility keeps the window shut, or while the addon
is disabled. `/bl sim stop` ends it, and so do entering combat, opening a real bank and `/reload`.
`/bl purge` is refused until it is over.

`/bl sim` on its own opens the step panel so you can pick a scenario. The **Sim mode** box on the
settings' Master controls tab and the matching entry in the minimap button's menu are the same
switch: ticked while the step panel is open or a simulation runs, and unticking it stops any running
simulation and closes the panel. While a simulation runs the panel has no close button and Escape
leaves it alone, so it stays on screen even if you close the ledger window. Once the simulation is
over it closes like any other window.

The look is per profile too. The **Choose a skin** window opens once on each profile, and `/bl skin`
brings it back any time. Hover or select a skin in its list to preview it on the addon's windows,
and **Apply** keeps it. With the ledger window closed, the picker turns test mode on so there is a
sample ledger to see the skin on; the eye beside the list turns test mode off and on, and closing
the picker puts it back as it was. The settings' Skin tab has the same skins plus the font, texture
and text outline, and **Copy to every Ka0s addon…** to give your other Ka0s addons the same look.
Table rows take their stripe and hover shading from the skin until you untick **Use the skin's
stripe opacity** or **Use the skin's hover opacity** on the Interface tab and set your own.

Everything else is on the addon's page under Settings → AddOns, which a bare `/bl` opens, and
`/bl help` (or `/bankledger help`) lists every command.

## How the ledger works

The game never announces "you deposited this", so the addon works it out by watching. What the game
does give an addon is a read of every bag and bank slot, plus an event each time one of them
changes. The whole ledger is built from those two.

- When you open a bank, it takes a private snapshot of your bags and of that bank's contents.
- Every time something changes, it takes a fresh snapshot and compares the two.
- If an item's count went **down in your bags** and **up in the bank**, that is a deposit. The
  other way round is a withdrawal.
- If something changed on only one side (say you looted an item into your bags while the bank
  happened to be open), nothing is recorded, because nothing crossed between the two.
- Gold works the same way, but only at the guild bank and, on Retail, the warband bank. Those are
  the only banks with a gold slot, so a change in your money anywhere else came from something that
  was not a deposit.

While every bank window is closed, the addon watches nothing. Ordinary play, looting and vendoring
and questing, never ends up in the book.

## FAQ

| Question | Answer |
| -------- | ------ |
| Does it work on WoW Forever? | Yes, from the same download. WoW Forever has no warband bank, so there it records your character bank and your guild bank, and gold at the guild bank. Keys count as carried: a key moved from your keyring into the bank is a deposit. Characters are listed by their whole name, first name and surname. If a bank misbehaves there, the maintainer may ask you to run `/bl probe start`, which keeps a record of what your client reports about its bags and banks until `/bl probe stop`. |
| Does it track what's in my bank right now? | No, and that is what a bag addon is for. This one keeps the record of what crossed in and out. |
| Is my history shared between characters? | Yes. One account-wide ledger, so an alt's deposits and your withdrawals sit in the same list. |
| Can one character use different settings? | Yes. Settings, the two filter lists and the saved views belong to a profile, and the **Profiles** page lets a character switch to (or create) its own. `/bl profile` followed by a profile's name switches from chat. The history stays shared whatever profile you are on. |
| Does it record currencies like Valorstones? | No. The book covers items and gold; currencies are deliberately out of scope. |
| Will it see what other people put in the guild bank? | No. It only sees what your own character does. |
| What is the small window that opens with my bank? | Current Banking Session, a live list of what you have moved during this visit. It keeps nothing of its own; everything in it is also in your history. Turn it off with **Show session window** on Settings > General > Interface if you would rather it did not appear. |
| Why does the session window forget everything when I reopen the bank? | Because it covers the visit you are on and nothing else. Anything older is in the main window. |
| Does it slow the game down? | It only does anything while a bank window is open, and both windows build rows only for what fits on screen. |
| Why did old history disappear? | By default, movements older than 30 days are removed at login. Keep them longer under Settings > General > History > **Keep history for**; **Always** keeps everything. |
| Where is my data kept? | In the addon's SavedVariables file, on your own machine. Nothing is sent anywhere. |

## Troubleshooting

| Symptom | Fix |
| ------- | --- |
| Nothing is recorded | Check `Enable Bank Ledger` is on in Settings > General > Master controls, that **Record items** or **Record gold** is ticked under **Items and gold** on Settings > General > Capture, and that the bank you are using is ticked under **Banks to record** on the same tab. |
| An item is missing from the list | It may be below **Minimum quality** (Settings > General > Capture > Items and gold), or on the blacklist. Check Settings > General > Filters > Blacklist. |
| Gold deposits are not showing | Gold is only tracked at the guild bank and, on Retail, the warband bank. The character bank has no gold slot. |
| Settings won't open in combat | That is deliberate. Blizzard protects the settings panel in combat, so the addon refuses rather than risk breaking it. Run `/bl config` again after the fight. A purge, reset or clear you confirm from the settings after a fight starts does nothing either, so confirm it again once you are out of combat. |
| The window vanished off-screen | The **Reset position** button on Settings > General > Master controls recenters both windows and changes nothing else. Every reset control (**Defaults**, **Reset all settings** and `/bl resetall`) recenters them too, but it asks first and then resets the current profile's settings, filter lists and saved views (one per tab) as well. Your recorded history is kept; `/bl purge` is what deletes it. |
| The session window is in the way at the bank | Drag it by its title bar and resize it from the bottom-right corner; it remembers where you put it. `/bl session` opens it away from a bank so you can place it in peace, and **Show session window** on Settings > General > Interface turns it off for good. |
| The addon switched itself back on after Reset all settings | That is deliberate. **Reset all settings** returns the current profile to its defaults, and a fresh profile is enabled, so a reset made while the addon is disabled turns it back on. Untick `Enable Bank Ledger` again if you want it off. |
| The addon switched itself off (or on) when I changed profile | *Enable Bank Ledger* is a setting like any other, so it belongs to the profile. Switching to a profile where it is off turns the addon off. Tick it again on that profile, or switch back. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/bl debug on` and reproduce the bug.
- Type `/bl diagnostics`.
- If the debug window isn't open, open it with `/bl debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Bugs and feature requests are tracked at
[github.com/tusharsaxena/BankLedger/issues](https://github.com/tusharsaxena/BankLedger/issues).
Please file them there rather than in comments. That's where the project's whole to-do list
lives.

## Version History

| Version | Date | Highlights |
| ------- | ---- | ---------- |
| Unreleased | Unreleased | - Runs on WoW Forever as well as Retail, from the same download. There it records your character bank and your guild bank, and a key moved from your keyring into the bank counts as a deposit<br>- Skins: a **Choose a skin** window on first run and `/bl skin` any time, previewing each skin on a sample ledger, and a **Skin** tab in the settings for the skin, font, texture and text outline, with **Copy to every Ka0s addon…**<br>- A simulator: `/bl sim` plays a bank visit through the real recording engine in a made-up world and saves nothing. A **Sim mode** box on Master controls and a Sim mode entry in the minimap button's menu open it, and **Simulation step delay (seconds)** on the Interface tab paces it<br>- A padlock in the ledger window's title bar, `/bl lock` and `/bl unlock`, and a gear on the ledger and session windows that opens the settings<br>- A **Toggle ledger window** key binding, in its own Ka0s Bank Ledger section of the game's Keybindings and on a new **Keybindings** tab in the settings. The minimap button's menu also gained **Open skin selector**<br>- Renamed and moved settings: **Track items** and **Track gold** are now **Record items** and **Record gold**, under a new **Items and gold** heading on Capture. **Session window** is now **Show session window**, and the row stripe and hover sliders moved from Table rows into Interface > Windows<br>- Row stripe and hover shading follow the skin. Untick **Use the skin's stripe opacity** or **Use the skin's hover opacity** to set your own<br>- Test mode's sample shows real items from your game client, a character of every class and gold amounts near the cap. The `/bl session` sample now wears an amber strip and has enough rows to scroll<br>- While a simulation runs, its step panel stays on screen with no close button, even if you close the ledger window<br>- Tooltips open beside the window rather than over it, and clicking a window brings it in front of the other one and of the settings panel<br>- Fixed two overlapping moves at the bank or warband bank losing one of their rows, the in-combat choices of **General visibility** acting late at the pull, and the row menu opening off the bottom of the screen<br>- A purge, reset or clear confirmed from the settings after a fight starts now does nothing<br>- `/bl probe` keeps a record of what your client reports about its bags and banks, for WoW Forever bug reports<br>- Updated for game patch 12.1.5 |
| 1.3.0 | 2026-10-09 | - Settings now live in profiles, with a Profiles page. Every character starts on the shared Default profile, and the history and its retention stay account-wide<br>- `/bl profile` lists your profiles, and `/bl profile` followed by a profile's name switches to it<br>- History and Insights each keep their own filters and saved view, and Save, Reset and Clear act only on the tab you are on<br>- The search box suggests item names as you type, and History can group by Type & SubType<br>- Items recorded before the game had cached them now get their name, quality, type and link filled in at login<br>_Checked by lint, tests and complexity. The perf suite was skipped, not measured: the addon has no combat path to time, under its ratified `performance-§12` exemption._ |
| 1.2.0 | 2026-09-27 | - `/bl diagnostics` writes a bug report into the same window, after the debug log<br>- `/bl enable` and `/bl disable`: turning the addon off now stops it completely, no reload needed<br>- A reworked minimap button: left-click opens the settings, right-click offers Enabled, Locked, Test mode and Show window, and hovering shows a status card<br>- A Test mode checkbox on Master controls, and a bare `/bl` now opens the settings<br>- The blacklist and whitelist suggest item names as you type, including items not in your bags, and every reset control is now a single reset behind one confirmation<br>_Checked by lint, tests and complexity. The perf suite was skipped, not measured: the addon has no combat path to time, under its ratified `performance-§12` exemption._ |
| 1.1.0 | 2026-09-10 | - The two id-lists are now one **Filters** tab, and the settings pages gained **Master controls**<br>- Fixed the guild bank arming on data arriving rather than on its frame showing, which could miss the first deposit of a session<br>- A disabled addon can now be re-enabled without a reload, and `/bl test` no longer confirms a toggle that never happened<br>- **Reset Everything** now clears the capture gate's stored settings instead of leaving dead ones behind<br>- Updated for game patch 12.1.0 |
| 1.0.0 | 2026-07-28 | - First release: a complete passbook of item and gold movements across the character, warband and guild banks<br>- History tab with search, per-column filters, grouping, sorting and a saved view<br>- Insights tab with fourteen headline figures and seventeen charts<br>- A live Current Banking Session window<br>- CSV export for either tab, with a Wowhead link per row |

## Credits

The icons come from [Open Iconic](https://github.com/iconic/open-iconic) by Waybury, under the MIT
license: the windows' close, settings and padlock marks, the search magnifier, the dropdown chevron
and its tick, the sort arrows and group expanders, the export mark, the debug console's close, copy
and clear buttons, the test-mode strip's info mark, the scroll bars' arrows, the skin picker's
preview eye, settings gear and reset mark, and the move and sound marks of the library's shared
controls. Only the icons the addon draws are shipped, with their license text beside them.
