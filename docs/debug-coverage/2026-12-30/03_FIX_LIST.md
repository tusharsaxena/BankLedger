# Bank Ledger: debug coverage, fix list, 2026-12-30

Seven findings: 2 block the release (1 unsafe, 1 missing) and 5 do not (4 missing, 1 noise). One more is for LibKa0s.
Every row applies to both clients. The newest audit (`docs/audits/2026-12-30`) lists none of them, and there is no earlier
bundle. Values in the examples are invented.

## Blocking

### DC-1: Stop two debug sites building their text while logging is off?

- **Id:** `DEBUG:unsafe:modules/Ledger.lua:OpenContext`
- **Where:** `modules/Ledger.lua:967`, `modules/Export.lua:431`. **Rule:** debug-logging-§4. **Blocks the release:** yes.
- **Before:** Each bank open joins one key per store (modules/Ledger.lua:967) and each export formats its whole log line (modules/Export.lua:431) before anything checks whether logging is on.
- **After:** Both check first. The lines read as they do now, such as "[UI] export csv: data set=allData, 2 rows, 429 chars".
- **How often:** Once per bank open and once per export. No change to the line counts.
- **Test:** Logging off: a bank open and an export build no text at either site.
- **Recommendation:** Yes. The cost is tiny, but the rule allows none.

### DC-2: Say which item or gold a held or dropped bank change was about?

- **Id:** `DEBUG:missing:modules/Ledger.lua:settleBaseline`
- **Where:** `modules/Ledger.lua:640`, `modules/Ledger.lua:556`, `:663`. **Rule:** debug-logging-§8. **Blocks the release:** yes.
- **Before:** "one-sided change never settled; baseline re-anchored" names nothing. Gold that was not recorded because the store balance could not be read gives that same line, so the log cannot show that gold was involved.
- **After:** "[Diff] one-sided change held up to 6s: gold -5000 (GUILD_BANK balance unreadable), 171278 bags +1", and the same names when it is dropped. A long list is cut at ten, then "+N more".
- **How often:** The same lines as now, longer. +0 lines.
- **Test:** Play a looted item, a late half and a gold change with no readable balance: each line names it and the last gives the reason. 100 unchanged passes add none.
- **Recommendation:** Yes. "My deposit was not recorded" is the likeliest report, and this is where the log stops short.

## Not blocking

### DC-3: Write one close and one session end per guild bank visit, not two of each?

- **Id:** `DEBUG:noise:modules/Ledger.lua:CloseContext`
- **Where:** `modules/Ledger.lua:1011`, `modules/Ledger.lua:678`, `modules/SessionWindow.lua:148`. **Rule:** debug-logging-§9, §8. **Blocks the release:** no.
- **Before:** A guild bank close writes "disarmed (window gone)", "ended, 1 movements", "closed" and "ended, 0 movements". The last count is wrong, and a held change that is thrown away is not mentioned.
- **After:** "[Store] GUILD_BANK closed, held change dropped" and "[Session] ended, 1 movements". The disarmed line stays for a window that vanished without a close.
- **How often:** Once per guild bank visit. 2 fewer lines each time.
- **Test:** Open and close the guild bank with one movement and one hold: one line of each kind, with the right count and the held suffix.
- **Recommendation:** Yes. Debug lines only; the doubled message behind them is listed as a side finding.

### DC-4: Show the store names in the log when the excluded stores change?

- **Id:** `DEBUG:missing:settings/Schema.lua:SchemaRuntime:settings.excludedStores`
- **Where:** `settings/Schema.lua:924`. **Rule:** debug-logging-§10. **Blocks the release:** no.
- **Before:** "[Set] settings.excludedStores = table: 0x5ad37d840d80", which says nothing.
- **After:** "[Set] settings.excludedStores = {GUILD_BANK}", or "(none)", as /bl get shows it.
- **How often:** One line per write, as now.
- **Test:** Write one store and then none: the lines hold the names and never "table:".
- **Recommendation:** Yes. The library already takes a format function for this; the addon passes none.

### DC-5: Name the item when the blacklist or whitelist changes?

- **Id:** `DEBUG:missing:modules/Filters.lua:_notify`
- **Where:** `modules/Filters.lua:72`. **Rule:** debug-logging-§8. **Blocks the release:** no.
- **Before:** "[Filters] blacklist=1 whitelist=0" gives the sizes only.
- **After:** "[Filters] 171277 added to blacklist (blacklist=1 whitelist=0)", and likewise for removed, moved and cleared.
- **How often:** One line per change, as now.
- **Test:** Add, move, remove and clear: one line each, naming the id or the list.
- **Recommendation:** Yes. The report shows the lists as they are now; only the trace can show when an item went on one.

### DC-6: Show in the diagnostics report which filters and tab the ledger window is on?

- **Id:** `DEBUG:missing:diagnostics:view`
- **Where:** `modules/Diagnostics.lua:272`, `modules/LedgerTable.lua:929`. **Rule:** debug-logging-§14. **Blocks the release:** no.
- **Before:** The report gives the window's place and size only, and the trace says "filters=1" without naming the filter. The window starts on the current character alone, so rows of other characters are hidden by default.
- **After:** "[Window] view: tab=History minimized=no group=none sort=date desc filters: char=Name-Realm, store=BANK", and "saved views: History=yes Insights=no".
- **How often:** +2 lines in the report (128 to 130 on Retail). None in the trace.
- **Test:** Set a store filter and a search, then build the report: the line names both. Stood down it still prints and raises nothing.
- **Recommendation:** Yes. It answers "rows are missing from my ledger".

### DC-7: Say in the log when the skin picker is held for combat, shown or closed?

- **Id:** `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker`
- **Where:** `core/SkinSetup.lua:537`, `core/SkinSetup.lua:482`, `:525`, `:609`. **Rule:** debug-logging-§8. **Blocks the release:** no.
- **Before:** Nothing. The picker turns test mode on by itself, so the log shows "test mode on: 275 sample rows" with no cause, and a picker held for combat leaves no line.
- **After:** "[UI] skin picker held: in combat", "[UI] skin picker shown", "[UI] skin picker closed".
- **How often:** At most a few lines, on a new or reset profile or /bl skin. 0 in the measured session.
- **Test:** Ask in combat, leave combat, close it: three lines in that order; a profile that has seen it writes none.
- **Recommendation:** Yes. It explains sample rows nobody asked for.

## For LibKa0s

### DC-8: Report on LibKa0s that the open timer builds its log text while logging is off?

- **Id:** `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`
- **Where:** `libs/LibKa0s/DebugLogTiming.lua:121`, `:126`, `:137`. **Rule:** debug-logging-§4. **Blocks the release:** no.
- **Before:** Every timed window open or tab switch formats its parts, heap and total before the library checks whether logging is on.
- **After:** The timer keeps its counts for the report, which need no text, and formats the line only while logging is on.
- **How often:** Once per window open or tab switch.
- **Recommendation:** Yes, as a low-severity issue. A yes files a public issue on LibKa0s; nothing changes in this addon.

## Side findings

Bugs seen while playing the flows. Not fixed here, and not asked. All three were reproduced from fakes, not in the game.

- **Two stacks of one item can be recorded as one.** Two stacks of 5 left the bags together and the bank showed the
  second 0.4 s after the first. Only 5 were recorded. A first movement of an item settles that item
  (`modules/Ledger.lua:535`), so its late half is then dropped as one-sided. The capture code says halves can
  arrive seconds apart, so a slow Warband Bank could do this.
- **Gold put in the guild bank just before closing it is not recorded.** The pass waits 0.35 s, and closing the window
  runs it at once, but the guild balance is unreadable once the window is hidden (`core/Compat.lua:90`). The same gold
  with the window left open was recorded.
- **A guild bank close ends the session twice.** The final pass ends it (`modules/Ledger.lua:678`) and the close ends it
  again (`modules/Ledger.lua:1011`). The second message finds an empty session, so nothing but the log shows it.
