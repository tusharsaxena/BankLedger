# Debug verbs

The console itself is **`LibKa0s-DebugLog-1.0`**'s, wired by `core/DebugLogSetup.lua`: the window,
the buffer (3000 lines, `lib.MAX_BUFFER`), the **Copy** box, the `on`/`off` seam and the chat
acknowledgment are the library's, and `/bl debug`, `/bl debug on` and `/bl debug off` drive it the
way they drive every Ka0s console (`debug-logging`; the in-game walk is the DIAG checks in
[smoke-tests.md](smoke-tests.md)).

This page covers what the library does not: the **diagnostics report**, whose sections this addon
writes, and the three **addon-owned** reports that also write into that console: `debug scan`,
`debug panel` and `probe status`.

| Verb | Runs | Console tag | Answers |
|---|---|---|---|
| `/bl diagnostics` or `/bl debug diagnostics` | `NS.DebugLog:RunDiagnostics()` over `NS.Diagnostics.Sections()` (`modules/Diagnostics.lua`) | `[Diag]` markers, one tag per section | Everything a maintainer asks first: build, state, settings, filters, the ledger, the capture engine, the session, the container model, windows, the launcher and other bank addons |
| `/bl debug scan` | `NS.Ledger:Diagnose()` (`modules/Ledger_Diagnose.lua`) | `[Scan]` | What the client's container, money and guild-bank model actually is, and which events registered |
| `/bl debug panel` | `NS.Panel:Diagnose()` (`settings/Panel.lua`) | `[Panel]` | What the settings header's **Defaults** button actually is at runtime |
| `/bl probe status` (alias `/bl debug probe status`) | `NS.Probe:Report()` (`modules/Probe.lua`) | `[Probe]` | The probe's record (slash-commands-§2, BLS-6): the status line, then one line per entry. `start`, `stop` and `clear` are not reports: one chat line each. A probe records what the client answers at each bank and guild-vault visit into `db.global.probe` (capped at 200 entries) until it is stopped; the record is read back from SavedVariables after logout. [forever-probes.md](forever-probes.md) lists what each entry holds and which default each fact settles |

All four are wired in `NS.COMMANDS` (`settings/Schema.lua`): the report as its own `diagnostics`
row and as the first word the `debug` row tests, the two dumps as words of the `debug` row, and the
probe as its own top-level `probe` row, with `probe` also a word of the `debug` row as its alias.
`Diagnose()` returns plain strings rather than printing, which is what lets `tests/` assert on them,
and it is also what lets the report fold the scan in as a section.

**The report verbs** (`debug-logging-§15`, LibKa0s#79): `/bl debug scan` and `/bl debug panel` are
reports, and they write through the library's `NS.DebugLog:Report(tag, title, fn)`. Each writes a
`/bl debug scan` (or `/bl debug panel`) header and then one line per entry of its `Diagnose()`, under
its tag, whether or not logging is on. It opens the console if it is hidden, and prints **exactly one**
chat line: `debug scan: N lines written to the debug console. Use Copy to share it.`, where N counts
the header. `/bl debug panel` with no settings panel loaded is a refusal: its one line,
`settings panel not built yet — run /bl config first`, stays in chat and nothing is written. The
diagnostics report keeps its own helper and pointer line (`debug-logging-§14`). Every other verb's
answer is one or two lines and stays in chat: `/bl session` toggles the session window's sample and
says which way it went, and `/bl list` is the reserved settings list (`slash-commands-§5`).
`tests/test_report_verbs.lua` holds both report verbs to this.

**The probe verbs** (WoW Forever port, ruling R4) are the `probe` row's, and words of the `debug` row as
their alias. `start`, `stop` and `clear` each answer one chat line, and an unknown word prints the
usage; `status` is a report, written through the same `D:Report` with its one chat pointer. A probe listens on its own AceEvent target (`PLAYER_INTERACTION_MANAGER_FRAME_SHOW`,
`BANKFRAME_OPENED`, `GUILDBANKFRAME_OPENED`, `BAG_CONTAINER_UPDATE`, `BANK_TABS_CHANGED`), registered
through `NS.RegisterEventSafely`, so while one runs `/bl debug scan`'s `events registered` line names
them too. `start` is refused while the addon is disabled; `NS.StandDown` disarms a running probe and
`NS.StandUp` re-arms one whose record is still active. `tests/test_probe.lua` holds the verbs, the
record's shape, the cap and the lifecycle.

## Coverage

What the gated sink `NS.Debug` writes while `/bl debug on` is set, tag by tag
(`debug-logging-§8`, and `§9` for what stays quiet). Every event line is built behind the gate, so
with logging off none of it costs a string. The trace answers "what did the addon do, and why did
it not do something else"; the report above answers "what state was it in". Both go out in one
**Copy**.

**Which tags are the library's.** From LibKa0s v1.65.0 four modules log what they decide through
the host's sink, which `core/DebugLogSetup.lua` publishes as `NS.DebugSink` and every descriptor
is handed as its `debug` field (`debug-logging-§4`): `[Cmd]` (Slash), `[Lifecycle]`, `[Cfg]`
(the Options combat lock) and `[Launcher]`, plus `[Debug]`, `[Init]` and `[TIMING]` (DebugLogTiming 1,
LibKa0s v1.137.0) from the console itself.
The addon writes no line of its own for a refusal or an edge the library logs, so each is one line,
not two (`tests/test_debug_library.lua`). Every other tag below is the addon's.

**State lines at login.** The flag is off at every login (`debug-logging-§5`), so a line written at
`OnEnable` through the gated sink never lands. The few that describe STATE (the Launcher's
registration, the login's event record, a load in the disabled state) go through the console's
at-enable queue (`NS.DebugAtEnable`, DebugLogGates 1) instead: built at load, held, and written
once, right after `[Init]`, the first time logging is turned on. Those are the only lines built
while logging is off.

| Tag | Emitted by | When |
|---|---|---|
| `[Debug]` | the library | `logging enabled` / `logging disabled`, on each flip of the flag |
| `[Init]` | the library, from `NS.InitSummary` (`core/Database.lua`) | Once, as logging is switched on: build, schema, profile, entry count, then the **dependency tail**: the bank-replacing addons loaded (`bank addons: none` or their names, from `NS.Diagnostics.LoadedBankAddons`). The launcher's state is the `[Launcher]` line written right after it |
| `[Lifecycle]` | the library (LibKa0s-Lifecycle-1.0), through `core/LifecycleSetup.lua` | Each stand-down and stand-up edge, before the addon's callback runs: `stood down: added disabled (holds: disabled)`, `stood up: released disabled (holds: none)`. A call that changes nothing writes nothing |
| `[State]` | `NS.StandUp` / `NS.StandDown` / `addon:OnEnable` / `addon:OnDisable` (`core/BankLedger.lua`) | What only the addon knows about an edge: after each stand-up `events: N registered, M unavailable` (with the refused names); `login prune postponed` when a stand-down canceled an armed prune; `stood down: AceAddon OnDisable`. Held at login and written after `[Init]`: `events at login: …`, or `stood down at login (holds: …)` for a load in the disabled state |
| `[Combat]` | `addon:OnCombatChanged` (`core/BankLedger.lua`) | A combat edge the addon reacted to: `entered` / `left`, the visibility rule, and how many windows the pass hid and re-showed. Under `always` with no test mode to end, an edge writes nothing |
| `[Set]` | the schema write seam (LibKa0s-Schema-1.0); `NS.OnProfileEvent` (`core/Database.lua`) | Every settings write, `path = value`, once (`debug-logging-§10`), the excluded stores as their names (`{BANK, GUILD_BANK}` or `(none)`, `S.FormatValue`, the words `/bl get` and the report use); a profile reset or copy as one line |
| `[Profile]` | `NS.OnProfileEvent` | A profile switch |
| `[Migrate]` | `NS:RunMigrations` (`core/Database.lua`) | Only when a migration runs |
| `[Prune]` | `addon:OnEnterWorld`, `Database:PruneOld` | The login pass armed (`runs in 5s`), then its result on every run: `retention Nd: removed N entries`, or `retention always: nothing pruned`. A pass that falls due in combat writes `login retention pass held: in combat` and runs 1s after combat ends (`addon:ResumeCleanup`) |
| `[Sim]` | `modules/Sim.lua` (the library's session lines through its `debug` sink), `core/SimSetup.lua`, `modules/SimWorld.lua`, `core/Database.lua`, `modules/LedgerTable_TestMode.lua` | The simulator (BankLedger#24): a refused start naming its guard (`start refused: test mode`, `combat`, `real bank open`, `visibility <mode>`, `stood down`); `started <scenario> (size, seed)`, `world built: N pool items` and `ready`; one `event <NAME>` per event it fires; one `guarded QueryGuildBankTab(<tab>)` per guarded tab query; `stopped (<reason>): N events`; the item pool's fallback; a purge refused while it runs. Test mode's own refusal while it runs is its `[Table]` line. While a simulation runs, `/bl debug scan` (and the report's `scan` section) opens with the header `simulation running: Compat answers are simulated` (`modules/Ledger_Diagnose.lua`), and the report carries a `sim` section (below) |
| `[Backfill]` | `modules/Backfill.lua` | The login backfill, only when the ledger holds rows to fill: `N rows over M ids filled now, K requested` as it starts, then `done: N rows filled, K unresolved` when every id has answered or the 10s window closes. A ledger with nothing to fill writes nothing |
| `[Data]` | `Database:Delete`, `DeleteAt`, `Purge` | Each user delete or purge, with the count |
| `[Filters]` | `NS.Filters` | Each blacklist or whitelist change, naming the item id or the list, with both sizes after it: `171277 added to blacklist (blacklist=1 whitelist=0)`, and likewise `moved to`, `removed from` and `blacklist cleared, N removed` |
| `[Store]` | `modules/Ledger.lua` | A store opened (with its baseline counts), closed (one line a visit, ending `, held change dropped: <names>` when a hold was thrown away), dropped by a stand-down, the guild bank's hooks installed, its tabs queried, its self-disarm (only for a window that vanished without a close), the guild frame showing while another store is armed (`context kept`), and the bank readiness guard (R8): `bank not ready` with the containers that read 0 slots, `bank ready after Ns`, `bank still not ready after Ns; its shape is accepted and re-anchored`, the open's `baseline deferred` line, and `BANK not viewable at this banker` |
| `[Diff]` | `modules/Ledger.lua` | One line per store per reconcile pass, **change-gated**: the first pass after an open, every pass that found a movement, and any pass whose summary differs from the last one written for that store. The settle hold's two edges (`one-sided change held up to 6s: <names>`, `held change settled after Ns`) and its timeout (`never settled; baseline re-anchored: <names>`). The names say what is held (`L.HeldSummary`): `gold -5000 (GUILD_BANK balance unreadable), 171278 bags +1`, gold first with what the store's own balance did, cut at ten and `+N more` |
| `[Skip]` | `modules/Ledger.lua` | One line per store per pass that the capture gate refused movements in, listing each as `<item id or gold> <direction> (<reason>)`: `disabled`, `kind`, `store`, `blacklist`, `quality` or `uncached` |
| `[Move]` | `modules/Ledger.lua` | One line per store per pass that found movements: recorded and skipped counts |
| `[Session]` | `modules/SessionWindow.lua` | A banking session started (with `window not shown: <guard>` when the session window stays shut) and ended (with its movement count, once a session); each `/bl session` outcome: `preview on` (with `window not shown: <guard>` when the window is held shut), `preview off`, and `preview refused: a real session is open` |
| `[UI]` | `modules/Browser.lua`, `modules/Export.lua`, `core/SkinSetup.lua` | The skin picker, which turns test mode on by itself: `skin picker held: in combat` (once per hold), `skin picker shown` above the test mode it starts, and `skin picker closed`. The ledger window shown or hidden, a tab switch, and a refused show (`window show refused: stood down` or `visibility <mode>`); each export, `export <format>: data set=<set>, N rows, N chars` (`, stepped` when it was built a step a frame), never the text |
| `[Table]` | `modules/LedgerTable.lua`, `LedgerTable_TestMode.lua` | Each table render, one summary line; test mode on (with the sample row count), off, or refused (`in combat`, `a simulation is running`, `visibility <mode>`) |
| `[Insights]` | `modules/Insights.lua` | Each Insights recompute, one summary line |
| `[TIMING]` | the library (DebugLogTiming), through `D:OpenTimer` in `modules/Browser.lua`, `modules/SessionWindow.lua` and `modules/Export.lua` | Each timed open or transition, one line with its milliseconds, its parts and the heap move, flagged when over its budget: `ledger window open`, `tab <name>`, `session window open`, `export open` and `export csv` (ending `stepped` or `written`). While logging is on, a frame over 100 ms writes a `long frame:` line naming the last timed work (`D:WatchLongFrames`, set from `core/DebugLogSetup.lua`; the library's one `OnUpdate`, armed only while logging is on) |
| `[Launcher]` | the library (LibKa0s-Launcher-1.0), through `core/LauncherSetup.lua` | Its registration state (`registered`, `LibDataBroker-1.1 absent; no launcher`, `LibDBIcon-1.0 absent; broker plugin only`, no minimap table) through `debugAtEnable`: held at login and written once after `[Init]`. Its events (a raised accessor) through `debug` |
| `[Cmd]` | the library (LibKa0s-Slash-1.0), through `settings/Slash.lua` | Each refusal the dispatcher decides, after its chat line: `refused <verb>[ <arg>]: <guard>`, for the disabled gate (`disabled`), an unknown verb, `get` / `set` / `reset` usage and not-found, a parse or write refusal, and the `profile` verb's unavailable, already-current, in-combat and unknown-profile refusals |
| `[Cfg]` | the library (LibKa0s-Options-1.0), through `settings/OptionsSetup.lua` | The settings panel's combat lock: `<what> refused (in combat)` for a write, a Defaults or reset button, a toggle or a tab switch, once per text per combat; `register parked (in combat)` and its `register flushed (combat ended)` |

**Quiet steady state (`debug-logging-§9`).** An open bank is a repeating path: every
`BAG_UPDATE_DELAYED`, `PLAYERBANKSLOTS_CHANGED`, `BAG_CONTAINER_UPDATE`, `BANK_TABS_CHANGED`,
`PLAYER_MONEY` and `GUILDBANKBAGSLOTS_CHANGED` drives a reconcile pass, and so does the settle deadline. A pass that changes nothing it reports
writes nothing: the `[Diff]` line goes through the console's change gate (`D.DebugChanged`, keyed
per store), so a match with no movement is dropped. The comparison is behind the gate too. The gate
starts fresh on every open, so a visit always says what it first saw, and the console re-arms it on
**Clear** and when logging is turned on, so a cleared console is never silent about an open bank. The console's `(xN)` folding is not relied
on. Every other line above is written by a user action or a state edge, not by a timer; the long-frame
watch writes only for a frame over 100 ms.

**Deliberately not traced.**

- **A refused schema write from the panel.** It belongs to LibKa0s-Schema, which prints its own
  chat line and logs nothing; the same refusal through `/bl set` is the library's `[Cmd]` line.
- **Guild-bank data arriving away from a bank.** `GUILDBANKBAGSLOTS_CHANGED` fires on login sync and
  on every guildmate's deposit; declining to arm on it is a high-frequency no-op, and a line per
  event would be the spam `§9` forbids. The absence of a `[Store] GUILD_BANK opened` line is the
  evidence (smoke CAPT-14).
- **Named non-setting state.** Window geometry and the saved views (one per ledger-window tab) are
  written outside the seam and are not logged per change (`debug-logging-§10`'s SHOULD NOT); a saved
  or reset view prints its own chat line. The active tab (`lastTab` in `modules/Browser.lua`) is
  remembered for the session only and is never written to SavedVariables.
- **Events at login.** The flag is off at every login (`debug-logging-§5`), so a migration and the
  login prune run before anything can be logged, and they are events, not state, so the at-enable
  queue does not hold them. The report's `state` section carries what they left behind: the schema
  version and whether the prune ran.

## The raw-append rule

The report and both dumps write through the library's ungated append (the diagnostics report
through `RunDiagnostics`, the two dumps through `D:Report`), and **not** through the gated sink
`NS.Debug`. So they print
whether logging is on or off: you do not need `/bl debug on` first, and turning logging on adds
nothing to them (running the report does turn logging on for the session, below, but it writes
in full either way). A dump the player asked for explicitly is not idle cost, and a console that stays
empty because the flag happened to be off reads as a broken verb (`debug-logging-§4`).

Two consequences follow:

- `debug` and `diagnostics` are reserved verbs (`slash-commands-§2`), so the report and both dumps
  still answer while the addon is **disabled**. `/bl debug scan` then describes a stood-down addon
  (see the event record below), and the report says which of its sections are stood down.
- Without LibKa0s, `core/DebugLogSetup.lua`'s degraded stub keeps the verbs from raising. Its
  `Report` streams a dump to chat, one line per body line, with no pointer: the player asked for
  that read-out by name and chat is the only place left to show it (`debug-logging-§15`).
  `/bl diagnostics` prints `/bl diagnostics is unavailable: the LibKa0s library did not load.` and
  writes nothing. Unlike the scan, the diagnostics report runs to a few hundred lines, and sent
  to chat instead it would be worse than none.

## `/bl diagnostics`

The report (`debug-logging-§14`). Run it **after** reproducing the problem, not before: it is
appended below whatever the console already holds, so the trace you just produced and the state it
left behind travel in one **Copy**.

**Two forms, no third.** `/bl diagnostics` and `/bl debug diagnostics` (either case, and through
`/bankledger` as well as `/bl`) are the same call. `/bl debug` tests `diagnostics` before `on`,
`off`, `scan` and `panel`. There is no `diag`, `dump` or `dx` alias: `/bl debug diag` is an ordinary
unknown word, which toggles the console like any other.

**The Diagnostics link.** The console's title bar carries an orange **Diagnostics** text link
beside the Debug On/Off label. Clicking it runs the same `NS.DebugLog:RunDiagnostics()` the two
slash forms run, so everything below holds for it too.

**It turns logging on for the session.** When logging is off, running the report (either slash
form or the link) first turns debug logging on, through the flag's one seam (`SetEnabled(true)`),
so the `[Debug] logging enabled` line and the `[Init]` summary land above the report and your next
reproduction is traced (`debug-logging-§14`). It never turns logging off, and with logging already
on it writes no second enable line. The flag is session-only, so a `/reload` turns it off again.
This addon keeps the library's default: its descriptor does not set
`diagnosticsEnablesLogging = false`. The report's sections only print the flag; they never change
it.

**What it does to the console.** It never clears it, and it shows the console if it was hidden.
Then it prints one chat line: *Diagnostic report written to the debug console: N lines. Use Copy to
share it.*

**The shape.** The library writes the frame and this addon writes the sections:

| Part | Tag | Written by | What it holds |
|---|---|---|---|
| Begin marker | `[Diag]` | the library | `==== Ka0s Bank Ledger diagnostics begin ====` |
| Identity header | `[Diag]` | the library | The `[Init]` summary line (build, schema, profile), the client version, build, date and interface, the locale, the debug flag, `InCombatLockdown()` and `UnitAffectingCombat("player")`, and every LibKa0s file **running** in the client with its minor. Running, because under LibStub another addon's newer copy may be the one loaded |
| `state` | `[State]` | `X.State` | Stored enabled, disabled, stood down; the Lifecycle holds; the schema version stored and in code, and the active profile's name; test mode and its sample-row count; whether this session's retention prune has run or is armed; `simulation=yes/no` and the dataset (`Database:DatasetKind()`: `live`, `test` or `sim`) |
| `settings` | `[Set]` | `X.Settings` | The six capture-critical rows always (`enabled`, `trackItems`, `trackMoney`, `qualityThreshold`, `excludedStores`, `retentionDays`), every other row only when it differs from its default, each as `path = value (default)`. `excludedStores` prints as its members, the way `/bl get` shows it |
| `filters` | `[Filter]` | `X.Filters` | The blacklist and the whitelist, each as its size and its sorted ids |
| `ledger` | `[Ledger]` | `X.Ledger` | Entry count (the real ledger, even while test mode is showing sample rows), counts by store, by direction and by kind, the oldest and newest timestamps, the account-wide retention days, and the last 20 entries as stored: timestamp, store, direction, kind, quantity, item id, item name as plain text, character |
| `capture` | `[Capture]` | `X.Capture` | `openContext`, whether a pre-move snapshot is held and what it holds (distinct items per store, money), whether a settle is pending and the debounce armed, and the gate's cached upvalues from `L:GateState()`: enabled, the two track switches, the quality floor, the excluded stores and both filter sizes |
| `session` | `[Session]` | `X.Session` | Whether a banking session is active, its entry count, and whether the session window is on preview data |
| `sim` | `[Sim]` | `X.Sim` | The simulator (BankLedger#24, host contract H8), from `NS.Sim:Status()` merged with `NS.SimHost`. Idle: one line, `active=no` and the seam's wrapped-key count. Running: the scenario, seed, step position of total, ready, playing and paused; then the simulated character's key, the session log's row count, the events fired, the guarded tab queries and the seam's key count |
| `scan` | `[Scan]` | `X.Scan` | `NS.Ledger:Diagnose()`, line for line: everything `/bl debug scan` prints (below) |
| `windows` | `[Window]` | `X.Windows` | The ledger and session windows, each built, shown and its stored geometry; what the ledger window is showing (`view: tab=History minimized=no group=none sort=date desc filters: char=Name-Realm, store=BANK`, the active tab's filters, `-` for none) and which tabs have a saved view; the console shown; the master window scale |
| `launcher` | `[Launcher]` | `X.Launcher` | The minimap button shown, registered, running degraded, and its stored angle |
| `environment` | `[Env]` | `X.Environment` | Which bank-replacing addons are loaded, from a fixed list (ArkInventory, AdiBags, Baganator, Bagnon, BetterBags, Combuctor, ElvUI, LiteBag, OneBag3, OneBank3). A loaded one is the first suspect when a bank visit records nothing |
| `timing` | `[TIMING]` | the library's `D.TimingSection` | One line per timed label this session: how many, then the first, last and largest milliseconds; `no timed opens this session` when nothing was timed |
| `truncated` line | `[Diag]` | the library | Only when a cap bit: `truncated: N line(s) omitted, per-list caps hit=yes/no` |
| End marker | `[Diag]` | the library | `==== Ka0s Bank Ledger diagnostics end: N line(s) ====`, counting both markers |

**Stood down.** While the addon is disabled every section still runs. `capture` and `session`
describe machinery that stand-down released, so each prints one `stood down: ...` line rather than
an idle engine that looks like a healthy one. Stored configuration (settings, filters, the ledger)
prints as normal, and `scan` shows the emptied event record the way `/bl debug scan` does.

**Caps.**

- The whole report: at most `min(lib.DIAG_MAX_LINES, lib.MAX_BUFFER - 100)` lines, markers
  included. That is **1200** at LibKa0s v1.60.0 (`min(1200, 3000 - 100)`), so a full report leaves at
  least 1800 lines of trace above it in a full console. Two lines stay reserved for the `truncated`
  line and the end marker, so a capped report still ends properly.
- Each filter list: 40 ids (`LIST_CAP`, the library's default), then `(+N more)`.
- The ledger tail: the newest 20 entries (`TAIL`). The counts above it cover every entry.
- A long list on one line (holds, excluded stores, loaded addons) wraps onto indented continuation
  lines at 200 characters rather than being cut.

**What it deliberately does not read or call.**

- **No server requests.** It never calls `QueryGuildBankTab`. The guild-bank tab counts in the
  `scan` section are the client's cache, and when the guild-bank frame is shut the section says so
  on its first line (`guild bank frame closed: the tab counts below are the client's cache, not
  fact`).
- **No writes and no machinery.** No Lifecycle hold is taken or released, no event is registered,
  no timer is armed, no setting is written, and nothing is stood up. It never calls `Clear()`.
- **No protected API**, so it is safe in combat.
- **No raw values.** Every value reaches a line as an argument to the library's `out:add`, which
  stringifies it through `SafeToString` before any format sees it, so a secret value prints as
  `<secret>` instead of raising. Timestamps are tested with `out:readable` before they are compared.
  Item links are not printed: the tail carries the item id and the name as plain text, and every
  color, texture and hyperlink escape is stripped, so the **Copy** text is clean.
- **Each section under its own `pcall`.** A section that raises costs one line, `section <name>
  failed: <err>`, and the next section still runs.

Nothing is redacted: the report goes to the maintainer privately with a bug report, so it prints
what reproducing a bug needs, purse and bank balances included. Report lines are English diagnostic
text and do not go through `NS.L`; the one chat line does.

## `/bl debug scan`

Run it **with the bank window open** (or the guild bank, or the warband bank) that is misbehaving.
The dump reads, in order:

| Line | What it tells you |
|---|---|
| `simulation running: Compat answers are simulated` | Only while a simulation runs: every line below describes the simulated world, not the client |
| `openContext=… snapshot=yes/no` | Which store the engine thinks is open, and whether a pre-move snapshot is held. `nil` at a bank means the open was never noticed, so nothing will be recorded |
| `Enum.BagIndex has N members`, then `BagIndex.<name> = <id>` | Which container ids this client build actually exposes, sorted by id |
| `group BAGS / BANK / WARBAND_BANK = [...]` | What the addon's own id groups (`C.STORE_CONTAINERS`) resolved to, beside the truth above |
| `container probe` rows (`id: slots / filled / distinct ids`) | Every id from -8 to 40 that reports slots right now. This is where the bank really lives on this client |
| `money=` and the `money API:` block | The purse, which balance readers exist (`GetGuildBankMoney`, `C_Bank.FetchDepositedMoney`, `Enum.BankType`), and what each returns when called, or `absent` / `ERROR …` |
| `guild bank API:` / `guild bank frame hooks:` / `guild bank tabs=` | Which guild-bank globals exist, whether the `GuildBankFrame` show/hide hooks are installed (they are the only open and close path the guild bank has), and each tab's filled / distinct-id count |
| `events registered (N): …` / `events UNAVAILABLE (N): …` | The event record, below |

The same lines are the diagnostics report's `scan` section, so a report run at the bank carries
them already. The verb stays for a quick look without the rest of the report.

### The event record

Every registration in the addon goes through `NS.RegisterEventSafely` (`core/CoreSetup.lua`), and
every outcome lands in one table, **`NS.EventRecord`** — `registered` and `unavailable`, each a
list of event names recorded once. The scan prints both. An event in the `UNAVAILABLE` list is one
this client refused (`C_EventUtils.IsEventValid` said no, or `RegisterEvent` raised). If a
capture-critical event is there, that is why nothing is being recorded.

`NS.StandDown` (`core/BankLedger.lua`) **empties** the record when it unregisters everything, and
the next stand-up rebuilds it from what actually registered. So on a disabled addon the scan
reports `events registered (0)` and `events UNAVAILABLE (0): none`, which is correct, not a fault.

## `/bl debug panel`

Run it after the settings panel has been opened once (`/bl config`), because the General page and
its **Defaults** button are built on first show. The dump reads:

| Line | What it tells you |
|---|---|
| `AceGUI=… minor=…`, `Button widget registered=… version=…` | Which copy of AceGUI-3.0 served the widget. With several addons loaded, the first copy to load wins for all of them |
| `defaultsBtn=NIL — no button was built; anything on screen is not ours` | The page has not been built yet, or the button is someone else's. The dump stops here |
| `defaultsBtn type=… aceType=…`, then `frame objectType=… shown=… size=…` and `parent chain:` | What the widget is, and whether it really sits on this addon's canvas panel (the chain is capped at depth 6) |
| `normal:` / `highlight:` / `pushed:` | Each state texture's atlas, path and vertex color |
| `btn: N regions` and the `btn[i] <layer>` rows (and `btn.NineSlice` when present) | The full region tree. A bare 5-region button whose texture is fileID `130828` is Blizzard's unskinned red stone button; a skinned one carries extra BORDER / BACKGROUND regions |
| `label="…" color=…` | The button's text and its color |

This is the tool that found the load-order skinning race (a Defaults button built before a UI skin
hooked AceGUI): whether a button is stock art or restyled by a UI skin is invisible in code and plain in its region list.

The report does not fold this dump in: it describes one widget on a page that may never have been
built, and it matters only for how the settings panel looks.

## Which to paste

For any bug, follow the README's **Reporting a bug** steps: `/bl debug on`, reproduce the problem,
run `/bl diagnostics`, then open the console with `/bl debug` if it is not already open, press
**Copy** and include the entire output with the report. That one copy holds the trace and the whole
report, and the report already carries everything `/bl debug scan` prints.

- For anything about **capture** (a movement that was not recorded or was filed against the wrong
  store, a gold row missing or wrong, a guild-bank visit that was never noticed, a session that never
  opened or never closed), run `/bl diagnostics` **at the bank involved, with it still open**. Then
  the report's `capture` and `scan` sections describe that bank, and its guild-bank tab counts are
  live rather than cached. The same goes for any report from a new client build, since the `scan`
  section is what shows a changed `Enum.BagIndex` or a retired event.
- For anything about how the settings panel's **Defaults** button looks (typically it rendering as
  the red stone button, or looking different with a UI skin loaded), also run `/bl debug panel`
  after opening `/bl config`, before pressing **Copy**. The report does not include it.
