# Bank Ledger (Retail and Forever)

![Interface](https://img.shields.io/badge/Midnight-12.1.7-purple)
![Interface](https://img.shields.io/badge/Forever-1.60.1-brown)
![CurseForge Version](https://img.shields.io/curseforge/v/1629058)
<br>
[![License](https://img.shields.io/badge/License-MIT-orange)](LICENSE)
[![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)](https://github.com/tusharsaxena/WowAddonStandards)
[![Tests](https://img.shields.io/badge/Tests-2087%2F2087_passing-green)](docs/automated-tests/RESULTS.md)

![Bank Ledger: A passbook for your banks](https://media.forgecdn.net/attachments/2505/142/bankledger-showcase-webp.webp)

Bank Ledger is a passbook for your banks. Put something in or take something out, at your own
bank, the warband bank (Retail only) or the guild bank, and it writes a line: what moved, which way,
how much, and when. Gold is tracked the same way at the banks that hold gold: the guild bank and, on
Retail, the warband bank.

It records movements, not contents. The game already shows you what is sitting in your bank right
now. What the game forgets the moment the bank window closes is how it got that way, and that is
what this addon keeps. There is one book for the whole account, so every character writes to it and
reads from it.

Supports Retail and WoW Forever.

## Screenshots

**_Every deposit, every withdrawal_**

![Every deposit, every withdrawal](https://media.forgecdn.net/attachments/2505/143/bankledger-showcase-01-jpg.jpg)

**_Find any move in seconds_**

![Find any move in seconds](https://media.forgecdn.net/attachments/2505/144/bankledger-showcase-02-jpg.jpg)

**_Your banking in numbers_**

![Your banking in numbers](https://media.forgecdn.net/attachments/2505/145/bankledger-showcase-03-jpg.jpg)

**_Watch it write as you bank_**

![Watch it write as you bank](https://media.forgecdn.net/attachments/2505/146/bankledger-showcase-04-jpg.jpg)

**_Nine skins, one click_**

![Nine skins, one click](https://media.forgecdn.net/attachments/2505/147/bankledger-showcase-05-jpg.jpg)

## Usage

### Getting started

On a fresh install two things appear: the minimap button and a small **Choose a skin** window (more
on that under Test mode and looks). Left-click the minimap button for the settings, or right-click it
for a menu with Enabled, Locked, Test mode, Sim mode, Show window and **Open skin selector**.
`/bl disable` turns the whole addon off and `/bl enable` turns it back on.

Recording needs no setup. Go to a bank: open your character bank, the warband bank (Retail only) or
your guild bank and move something in or out. **Current Banking Session** opens alongside, lists each
movement as you make it and closes with the bank; everything in it lands in your history too.
`/bl session` opens it away from a bank, filled with sample rows, so you can place it.

### The ledger window

Type `/bl show`, tick **Show window** in the minimap menu, or bind a key to **Toggle ledger window**
under Options → Keybindings → Ka0s Bank Ledger (also on the Keybindings tab of this addon's settings;
there is no default key). It opens on the History tab, one line per movement, newest first, showing
only the character you're logged in as until you pick All. `/bl hide`, Escape or the X closes it, and
`/bl toggle` opens or closes it.

The ledger window and the session window both drag by their title bar and resize from the
bottom-right corner. **Lock frame** on the settings' Master controls tab, the padlock in the ledger
window's title bar and `/bl lock` all pin them in place and hide the resize corner; `/bl unlock` frees
them. The gear beside either window's close button opens the settings, and the minus mark beside the
gear folds the window to its title bar (click it again, now a plus, to restore it). A folded window
stays folded across a `/reload`, and its title bar names test mode, the `/bl session` preview or a
simulation in that mode's color (amber for test mode and the preview, cyan for a simulation).

Windows fade in when they open and out when they close. The settings' Window tab turns that off
(**Fade windows and displays**) or sets how long each way takes (**Fade-in duration (s)** and
**Fade-out duration (s)**, 0.2 seconds by default; 0 means no fade). **Tool window scale** on the
same tab sets the size of the export, simulator, skin picker and debug windows. Master controls also
holds **General visibility** (Always, Only in combat, Only out of combat or Never), **Master scale**,
**Master opacity** and the **Minimap button** box.

### The History tab

The bar above the table has a search box for item names and dropdowns for date, direction, store,
quality, type, sub-type and character. The Group dropdown folds rows into blocks you can collapse,
and a click on a column header sorts by it. History and Insights keep their own filters: **Save**
makes the current view the one that tab opens on, **Clear** brings the tab back to it, and **Reset**
sends the tab back to stock. Dates read 11-Jul-2026 and times are 24-hour until you pick
another **Date format** or **Time format** on the settings' Interface tab. **Row height (px)** on the
same tab makes the lines shorter, so more fit on screen, or taller; the session window follows it too.

Hover a row for the item's tooltip, or shift-click it to link the item in chat. Right-click for a
menu to link it, delete that line, or blacklist or whitelist the item. The two lists only decide what
gets recorded from now on; what's already in the book stays.

### Insights and export

The Insights tab turns whatever you've filtered into headline figures and charts, so both tabs
describe the same rows. Some of those charts show the hours and weekdays you use the bank most.
**Export** gives you either tab as CSV or TSV (Insights also as Markdown or plain text), all of it or
just the current view, in a box you copy with Ctrl+C; History rows carry a Wowhead link to the item.

### History retention and profiles

Movements older than 90 days are dropped at login; **Keep history for** on the settings' History tab
changes that. `/bl purge` deletes your history and keeps your settings. `/bl resetall` does the
opposite: it resets the current profile's settings, filter lists and saved views and keeps your
history. Both ask first.

Settings, filter lists, saved views and the skin belong to a profile. Every character shares the
**Default** profile until you give one its own on the **Profiles** page; `/bl profile` lists your
profiles, and `/bl profile` followed by a name switches to it. The history and **Keep history for**
are shared by every profile, so switching, copying or resetting a profile never deletes history.

### Test mode and looks

To see the ledger before you have any history, type `/bl test` or tick **Test mode** on the settings'
Master controls tab. It fills the window with a sample under an amber strip: real items from your
client (this season's on Retail, classic ones on WoW Forever), a character of every class and two
very large gold amounts, one of them just under the gold cap. It turns itself off when you enter
combat.

`/bl skin` brings back the **Choose a skin** window, which opens once on each profile. Hover or
select a skin to preview it on the addon's windows; **Apply** keeps it, and closing without applying
brings your old skin back. With the ledger window closed, the picker turns test mode on so there is
a ledger to see the skin on (the eye beside the list toggles it) and puts test mode back when it
closes. The settings' Skin tab has the same skins plus the font, texture and text outline, can
take EllesmereUI's look instead when that addon is installed, and has **Copy to every Ka0s addon…**
to give your other Ka0s addons the same look. Table rows take their stripe and hover shading from the
skin until you untick **Use the skin's stripe opacity** or **Use the skin's hover opacity** on the
Interface tab.

### The simulator

To watch the ledger record a bank visit without touching your real history, type
`/bl sim start bank`. It plays a visit through the same recording a real bank uses, in a made-up
world stocked from your own bags. The scenarios are `bank` (two deposits and a withdrawal at your
character bank), `warband` (Retail only: items and gold put in the warband bank, then taken out by
an invented alt), `guild` (a guild-bank visit, including guild data that arrives while you're away
and must not be recorded) and `onesided` (a visit where nothing should be recorded). The ledger
window shows the simulated rows under a cyan strip saying nothing is saved, with a step panel docked
beside it. Steps play a second apart (**Simulation step delay (seconds)** on the Interface tab);
Pause holds it, and clicking a row plays it by hand. `/bl sim` alone opens the panel to pick a
scenario, and the **Sim mode** box on Master controls and the minimap menu entry are the same
switch. A sim won't start in combat, in test mode, with a real bank open, while General visibility
keeps the window shut, or while the addon is disabled. `/bl sim stop` ends it, as do combat, opening
a real bank and `/reload`, and `/bl purge` is refused until it's over.

Everything else is on the addon's page under Settings → AddOns, which a bare `/bl` (or `/bl config`)
opens, and `/bl help` (or `/bankledger help`) lists every command.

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
| Can one character use different settings? | Yes. Settings, the two filter lists and the saved views belong to a profile, and the **Profiles** page lets a character switch to (or create) its own. The history stays shared whatever profile you are on. |
| Does it record currencies like Valorstones? | No. The book covers items and gold; currencies are deliberately out of scope. |
| Will it see what other people put in the guild bank? | No. It only sees what your own character does. |
| What is the small window that opens with my bank? | Current Banking Session, a live list of what you have moved during this visit. It forgets everything when the bank closes, because everything in it is also in your history. Turn it off with **Show session window** on Settings → General → Interface. |
| Does it slow the game down? | It only does anything while a bank window is open, and both windows build rows only for what fits on screen. |
| Why did old history disappear? | By default, movements older than 90 days are removed at login. Keep them longer under Settings → General → History → **Keep history for**; **Always** keeps everything. |
| Where is my data kept? | In the addon's SavedVariables file, on your own machine. Nothing is sent anywhere. |

## Troubleshooting

| Symptom | Fix |
| ------- | --- |
| Nothing is recorded | Check **Enable Bank Ledger** is on in Settings → General → Master controls, that **Record items** or **Record gold** is ticked under **Items and gold** on Settings → General → Capture, and that the bank you are using is ticked under **Banks to record** on the same tab. |
| An item is missing from the list | It may be below **Minimum quality** (Settings → General → Capture → Items and gold), or on the blacklist. Check Settings → General → Filters → Blacklist. |
| Gold deposits are not showing | Gold is only tracked at the guild bank and, on Retail, the warband bank. The character bank has no gold slot. |
| Settings won't open in combat | Blizzard protects the settings panel in combat, so the addon refuses rather than risk breaking it. Run `/bl config` again after the fight. A purge, reset or clear confirmed from the settings after a fight starts does nothing either, so confirm it again out of combat. |
| The window vanished off-screen | The **Reset position** button on Settings → General → Master controls recenters both windows and changes nothing else. **Defaults**, **Reset all settings** and `/bl resetall` recenter them too, but also reset the current profile's settings, filter lists and saved views (they ask first, and keep your history). |
| The session window is in the way at the bank | Drag it by its title bar and resize it from the bottom-right corner (`/bl unlock` first if the windows are locked); it remembers where you put it. `/bl session` opens it away from a bank so you can place it, and **Show session window** on Settings → General → Interface turns it off. |
| The addon switched itself on or off after a reset or a profile change | **Enable Bank Ledger** belongs to the profile like any other setting. **Reset all settings** returns it to on, and switching to a profile where it is off turns the addon off. Set it again on that profile. |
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
| 2.3.0 | 2027-01-02 | - Added **Date format** and **Time format** for the ledger window, with four ways to write a date and a 12-hour clock, and **Row height (px)** for the ledger and session tables. All three are on the settings' **Interface** tab<br>- Added an Insights chart, When The Bank Is Used, that shows which weekdays and hours you use the bank most<br>- History is now kept for 90 days by default, up from 30. If yours was set to 30 days, this update moves it to 90 once, and you can pick 30 again<br>- Added **Tool window scale** to the settings' **Window** tab. It sizes the export, copy, simulator, skin picker and debug windows<br>- Fixed the per-day Insights charts listing one day twice and leaving out the newest day after the clocks go back |
| 2.2.0 | 2026-12-26 | - Opening the ledger, switching tabs and filtering no longer re-read the whole ledger when nothing has changed, and Insights and Export to CSV build a large history over several frames instead of stalling the game<br>- The export window now matches the other Ka0s addons' export windows<br>- The cleanup of old history at login waits until you leave combat<br>- The search box has a clear mark while it holds text, and a typed search answers sooner<br>- Window titles read "Bank Ledger" |
| 2.1.0 | 2026-12-17 | - The ledger and session windows gained a minimize mark that folds the window to its title bar. A folded window keeps its place and size, stays folded with the profile, and its title shows TEST MODE, SAMPLE or SIM when one of those is on. The debug console folds the same way<br>- Added window fades. The ledger window, the session window and the Export dialog fade in when they open and out when they close, set on the new **Window** tab in the settings (on by default, 0.2 seconds each way)<br>- **Lock frame** and `/bl lock` now also hide the resize corner, so a locked window can't be resized<br>- The simulator and the `/bl session` preview show a sample name and realm instead of your own character's<br>_Checked by lint, tests and complexity. The perf suite was skipped, not measured: the addon has no combat path to time, under its ratified `performance-§12` exemption._ |
| 2.0.0 | 2026-12-13 | - Added WoW Forever support, in the same download as Retail. On WoW Forever it records your character bank and your guild bank, and a key moved from your keyring into the bank counts as a deposit<br>- Added skins, picked in the **Choose a skin** window (shown on first run and by `/bl skin`) or on a new **Skin** tab in the settings, which also sets the font, texture and text outline and has **Copy to every Ka0s addon…**<br>- Added a simulator. `/bl sim`, or the **Sim mode** box on Master controls, plays a bank visit through the real recording engine in a made-up world and saves nothing. Test mode's sample now shows real items from your client, a character of every class and gold amounts near the cap<br>- The ledger window gained a padlock with `/bl lock` and `/bl unlock`, a settings gear, and a **Toggle ledger window** key binding. **Track items** and **Track gold** were renamed to **Record items** and **Record gold** on the Capture page<br>- Fixed two overlapping moves at the bank or warband bank losing one of their rows, the in-combat **General visibility** choices acting late at the pull, and the row menu opening off the bottom of the screen. Updated for game patch 12.1.7<br>_Checked by lint, tests and complexity. The perf suite was skipped, not measured: the addon has no combat path to time, under its ratified `performance-§12` exemption._ |
| 1.3.0 | 2026-10-09 | - Settings now live in profiles, with a Profiles page. Every character starts on the shared Default profile, and the history and its retention stay account-wide<br>- `/bl profile` lists your profiles, and `/bl profile` followed by a profile's name switches to it<br>- History and Insights each keep their own filters and saved view, and Save, Reset and Clear act only on the tab you are on<br>- The search box suggests item names as you type, and History can group by Type & SubType<br>- Items recorded before the game had cached them now get their name, quality, type and link filled in at login |
| 1.2.0 | 2026-09-27 | - `/bl diagnostics` writes a bug report into the same window, after the debug log<br>- `/bl enable` and `/bl disable`: turning the addon off now stops it completely, no reload needed<br>- A reworked minimap button: left-click opens the settings, right-click offers Enabled, Locked, Test mode and Show window, and hovering shows a status card<br>- A Test mode checkbox on Master controls, and a bare `/bl` now opens the settings<br>- The blacklist and whitelist suggest item names as you type, including items not in your bags, and every reset control is now a single reset behind one confirmation |
| 1.1.0 | 2026-09-10 | - The two id-lists are now one **Filters** tab, and the settings pages gained **Master controls**<br>- Fixed the guild bank arming on data arriving rather than on its frame showing, which could miss the first deposit of a session<br>- A disabled addon can now be re-enabled without a reload, and `/bl test` no longer confirms a toggle that never happened<br>- **Reset Everything** now clears the capture gate's stored settings instead of leaving dead ones behind<br>- Updated for game patch 12.1.0 |
| 1.0.0 | 2026-07-28 | - First release: a complete passbook of item and gold movements across the character, warband and guild banks<br>- History tab with search, per-column filters, grouping, sorting and a saved view<br>- Insights tab with fourteen headline figures and seventeen charts<br>- A live Current Banking Session window<br>- CSV export for either tab, with a Wowhead link per row |

## Credits

The icons come from [Open Iconic](https://github.com/iconic/open-iconic) by Waybury, under the MIT
license: the windows' close, settings, padlock and minimize marks, the search magnifier, the dropdown chevron
and its tick, the sort arrows and group expanders, the export mark, the debug console's close, copy,
clear, minimize and expand buttons, the test-mode strip's info mark, the scroll bars' arrows, the skin picker's
preview eye, settings gear and reset mark, and the move and sound marks of the library's shared
controls. Only the icons the addon draws are shipped, with their license text beside them.
