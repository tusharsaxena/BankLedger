# Bank Ledger: debug coverage, inventory, 2026-12-30

- **Standard:** v2.153.1
- **Evaluated:** 260f42f409a85e10c1c81124ee932634866c6a7a
- **Clients:** Retail and WoW Forever (roster).
- **LibKa0s:** v1.150.0, read from the vendored files, which the re-vendor step matched to that tag.
- **Earlier bundles:** none.
- **Commit gate:** Retail 2047 passed, 0 failed, 4 skipped; Forever 2025 passed, 0 failed, 26 skipped; luacheck 0
  warnings, 0 errors in 144 files.

## Flows and decision points

| Flow | Class | Where | Trace today |
|---|---|---|---|
| Login, enable, session summary | main | `core/BankLedger.lua:60` | `[Init]`, `[Launcher]`, `[State] events at login`, held until logging is on |
| Stand-down and stand-up | main | `core/BankLedger.lua:134`, `:275`, `:297` | Library `[Lifecycle]`; `[State]` for what only the addon knows |
| Schema migration | main | `core/Database.lua:353` | `[Migrate]`; at login the report carries the version instead |
| Profile switch, copy, reset | main | `core/Database.lua:447` | `[Set]` or `[Profile]`, one line |
| Setting written or refused | main | `settings/Schema.lua:924` | Library `[Set]`, `[Cmd]`, `[Cfg]` (DC-4) |
| Retention pass: armed, held for combat, run | main | `core/BankLedger.lua:355`, `core/Database.lua:937` | `[Prune]` |
| A bank opens: baseline taken, or put off | main | `modules/Ledger.lua:963`, `:798` | `[Store]`, naming each store and any that is unreadable (DC-1) |
| Guild bank opens, or is refused | main | `modules/Ledger.lua:1002`, and the shown handler | `[Store]`, naming the armed store |
| A change is compared: moved, nothing, one-sided | main | `modules/Ledger.lua:827`, `:535`, `:640` | `[Diff]`, `[Move]` (DC-2) |
| A movement is refused by the settings | main | `modules/Ledger.lua:323` | `[Skip]`, with id, direction and reason |
| A bank closes | main | `modules/Ledger.lua:1011`, `:678`, `:1043` | `[Store]` (DC-3) |
| Banking session starts and ends | main | `modules/SessionWindow.lua:124`, `:148` | `[Session]`, with why the window stayed shut (DC-3) |
| Rows deleted, ledger purged or purge refused | main | `core/Database.lua:822`, `:857`, `:847` | `[Data]`, `[Sim]`, library `[Cfg]` |
| Ledger window shown, refused, hidden, tab changed | main | `modules/Browser.lua:1231`, `:120` | `[UI]`, `[TIMING]` |
| Table and Insights recomputed | main | `modules/LedgerTable.lua:929`, `modules/Insights.lua:216` | `[Table]`, `[Insights]` (DC-6) |
| Blacklist and whitelist changed | minor | `modules/Filters.lua:72` | `[Filters]` (DC-5) |
| Combat | minor | `core/BankLedger.lua:333` | `[Combat]`, only when something changed |
| Missing item details filled in after login | minor | `modules/Backfill.lua:169` | `[Backfill]` |
| Export | minor | `modules/Export.lua:431` | `[UI]`, `[TIMING]` (DC-1) |
| Test mode, session sample | main | `modules/LedgerTable_TestMode.lua:358`, `modules/SessionWindow.lua:290` | `[Table]`, `[Session]`, with refusals |
| Simulation | main | `modules/Sim.lua:93` | `[Sim]`, with refusals and each event |
| Skin picker held, shown, closed | minor | `core/SkinSetup.lua:537`, `:482` | None (DC-7) |
| Other bank addons found | minor | `modules/Diagnostics.lua:298` | On the `[Init]` line; the report |
| Events the client refused | minor | `core/CoreSetup.lua:209` | `[State]`; the report |

The addon owns no `pcall` that hides an error on a repeating path: each one in the capture and window code raises the
error again. The ones in the probe and the scan print it.

## Lines the library writes for this addon

| Line | Turned on by |
|---|---|
| `[Debug]`, `[Init]` | `initSummary`, `core/DebugLogSetup.lua:140` |
| `[Set]` | `debug` and `debugEnabled`, `settings/Schema.lua:928` |
| `[Cmd]` | `debug`, `settings/Slash.lua:472` |
| `[Cfg]` | `debug`, `settings/OptionsSetup.lua:46` |
| `[Lifecycle]` | `debug`, `core/LifecycleSetup.lua:63` |
| `[Launcher]` | `debug` and `debugAtEnable`, `core/LauncherSetup.lua:308` |
| `[TIMING]` | the timers in `modules/Browser.lua`, `modules/SessionWindow.lua`, `modules/Export.lua`; the steppers |
| `[Sim]` | `debug`, `modules/Sim.lua:465` |

No addon line repeats one of these.

## Sections of the diagnostics report

`state`, `settings`, `filters`, `ledger`, `capture`, `session`, `sim`, `scan`, `windows`, `launcher`, `environment`
and `timing`, all listed in `modules/Diagnostics.lua:316`. Each answers a question a bug report raises.
