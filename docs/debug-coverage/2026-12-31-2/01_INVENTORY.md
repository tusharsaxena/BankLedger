# Bank Ledger: debug coverage, inventory, 2026-12-31, second pass

- **Standard:** v2.154.0
- **Evaluated:** 77ed11f208bba4c26eee2ae70a9b26c95e79892e
- **Clients:** Retail and WoW Forever (roster).
- **LibKa0s:** v1.152.0, read from the vendored files, which the re-vendor step matched to that tag. Its debug files
  are the same as in v1.151.1.
- **Earlier bundles:** `docs/debug-coverage/2026-12-30/`, whose seven addon rows are built, and
  `docs/debug-coverage/2026-12-31/`. "Was DC-n" below means a row of the first.
- **Commit gate:** Retail 2085 passed, 0 failed, 4 skipped; Forever 2063 passed, 0 failed, 26 skipped; luacheck 0
  warnings, 0 errors in 147 files.

## Flows and decision points

| Flow | Class | Where | Trace today |
|---|---|---|---|
| Login, enable, session summary | main | `core/BankLedger.lua:60` | `[Init]`, `[Launcher]`, `[State] events at login`, held until logging is on |
| Stand-down and stand-up | main | `core/BankLedger.lua:134`, `:275`, `:297` | Library `[Lifecycle]`; `[State]` for what only the addon knows |
| Schema migration | main | `core/Database.lua:354` | `[Migrate]`; at login the report carries the version instead |
| Profile switch, copy, reset | main | `core/Database.lua:449` | `[Set]` or `[Profile]`, one line |
| Setting written or refused | main | `settings/Schema.lua:971` | Library `[Set]`, `[Cmd]`, `[Cfg]`; a set value reads as its names (was DC-4) |
| Retention pass: armed, held for combat, run | main | `core/BankLedger.lua:381`, `core/Database.lua:941` | `[Prune]` |
| A bank opens: baseline taken, or put off | main | `modules/Ledger.lua:990`, `:824` | `[Store]`, naming each store and any that is unreadable |
| Guild bank opens, or is refused | main | `modules/Ledger.lua:1131` | `[Store]`, naming the armed store |
| A change is compared: moved, nothing, one-sided | main | `modules/Ledger.lua:853`, `:535`, `:654` | `[Diff]`, `[Move]`; a held or dropped change is named, gold with its reason (was DC-2) |
| A movement is refused by the settings | main | `modules/Ledger.lua:323` | `[Skip]`, with id, direction and reason |
| A bank closes | main | `modules/Ledger.lua:1042`, `:697`, `:1076` | `[Store]`, one line a close, naming what it drops (was DC-3) |
| Banking session starts and ends | main | `modules/SessionWindow.lua:123`, `:149` | `[Session]`, with why the window stayed shut; one end a session (was DC-3) |
| Rows deleted, ledger purged or purge refused | main | `core/Database.lua:826`, `:861`, `:851` | `[Data]`, `[Sim]`, library `[Cfg]` |
| Ledger window shown, refused, hidden, tab changed | main | `modules/Browser.lua:1109`, `:120` | `[UI]`, `[TIMING]` |
| Table and Insights recomputed | main | `modules/LedgerTable.lua:933`, `modules/Insights.lua:220` | `[Table]`, `[Insights]`; the report names the filters (was DC-6) |
| Blacklist and whitelist changed | minor | `modules/Filters.lua:75` | `[Filters]`, naming the id or the list (was DC-5) |
| Combat | minor | `core/BankLedger.lua:333` | `[Combat]`, only when something changed |
| Missing item details filled in after login | minor | `modules/Backfill.lua:177` | `[Backfill]` |
| Export | minor | `modules/Export.lua:406` | `[UI]`, `[TIMING]` |
| Test mode, session sample | main | `modules/LedgerTable_TestMode.lua:374`, `modules/SessionWindow.lua:292` | `[Table]`, `[Session]`, with refusals |
| Simulation | main | `modules/Sim.lua:93` | `[Sim]`, with refusals and each event |
| Skin picker held, shown, closed | minor | `core/SkinSetup.lua:568`, `:441` | `[UI]`: held for combat, shown, closed (was DC-7); queued behind another addon's picker, none (DC-1, left by the owner) |
| Other bank addons found | minor | `modules/Diagnostics.lua:317` | On the `[Init]` line; the report |
| Events the client refused | minor | `core/CoreSetup.lua:209` | `[State]`; the report |

The addon owns no `pcall` that hides an error on a repeating path: each one in the capture and window code raises the
error again. The ones in the probe and the scan print it.

Since the last bundle the Insights charts follow Date format and Time format (`core/Util.lua:396`), and the vendored
library's save box left the settings panel. The first is a setting write: the library's `[Set]` line gives the new form and
the recompute after it writes its one `[Insights]` line. The second took out a call that had nothing to say, in an addon
that draws no text box. No debug line and no section of the report was added, moved or removed: the same 80 places match the
search as at the last bundle.

## Lines the library writes for this addon

| Line | Turned on by |
|---|---|
| `[Debug]`, `[Init]` | `initSummary`, `core/DebugLogSetup.lua:140` |
| `[Set]` | `debug` and `debugEnabled`, `settings/Schema.lua:977` |
| `[Cmd]` | `debug`, `settings/Slash.lua:461` |
| `[Cfg]` | `debug`, `settings/OptionsSetup.lua:46` |
| `[Lifecycle]` | `debug`, `core/LifecycleSetup.lua:63` |
| `[Launcher]` | `debug` and `debugAtEnable`, `core/LauncherSetup.lua:308` |
| `[TIMING]` | the timers in `modules/Browser.lua`, `modules/SessionWindow.lua`, `modules/Export.lua`; the steppers |
| `[Sim]` | `debug`, `modules/Sim.lua:464` |

No addon line repeats one of these.

## Sections of the diagnostics report

`state`, `settings`, `filters`, `ledger`, `capture`, `session`, `sim`, `scan`, `windows`, `launcher`, `environment`
and `timing`, all listed in `modules/Diagnostics.lua:336`. Each answers a question a bug report raises.
