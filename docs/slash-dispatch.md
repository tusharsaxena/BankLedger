# Slash dispatch

`/bl`, aliased `/bankledger`. `settings/Slash.lua` is the **LibKa0s-Slash-1.0 seam**: the dispatcher,
the help renderer, the `list`/`get`/`set`/`reset` CLI and the `profile` verb are the library's; what
stays the host's is AceConsole registration, the four confirm dialogs, `Sl:Version`, and the full
reset, which is what `resetall` reaches (after its confirm).

`/bl`, aliased `/bankledger`. The table below is generated from `NS.COMMANDS`, so `/bl help` and the
settings landing page both read from one place.

| Command | What it does |
|---|---|
| `/bl` | Open the settings panel on its landing page (runs `config`) |
| `/bl show` / `hide` / `toggle` | Open, close or toggle the ledger window. **Feature verbs**: refused on one line while the addon is disabled (see below). |
| `/bl config` | Open the settings panel |
| `/bl skin` | Choose a skin: open the skin picker, the one a new profile shows, whatever this profile's `pickerSeen` says (a reserved verb, LibKa0s v1.82.0's `O.SkinVerb`, ruling D-16; `NS.RunSkinVerb` in `core/SkinSetup.lua`). In combat it shows nothing and prints a gray line on every call; behind another Ka0s addon's picker it says it is queued. **Feature verb**: refused on one line while the addon is disabled. Without LibKa0s it prints `/bl skin is unavailable: the LibKa0s library did not load.` |
| `/bl lock` / `unlock` | Lock the ledger, session and export windows in place, or unlock them so they drag (`slash-commands-§8`, AF-HDR-BL). **Aliases**, not a second switch: both write `settings.locked`, the path the Master controls **Lock frame** checkbox writes, through `Sl:CliLocked` (`Sl:CliSet`, then `NS.Util.ApplyMasterChrome`), and echo `settings.locked = <value>`. The ledger window's lock mark (`Sl:ToggleLock`) and the launcher's *Locked* entry reach the same seam. Neither is a toggle: a second `/bl lock` leaves it locked. **Feature verbs**: refused on one line while the addon is disabled. They keep working without the library, through the same `S.WRITE_THROUGH` route as `enable` / `disable` below |
| `/bl enable` / `disable` | Turn the addon on or off. **Aliases**, not a second switch: both write `settings.enabled` — the path the Master controls **Enable Bank Ledger** checkbox writes — through `NS.Schema:Set`, and hold no state of their own (`slash-commands-§2`). `/bl set settings.enabled true|false` is the same write by its long name. The dispatcher keeps answering while the addon is disabled, so the pair is never one-way. |
| `/bl version` | Print the addon version |
| `/bl get` / `set` / `list` / `reset` | Read and write settings |
| `/bl resetall` | Reset the **current profile's** settings to defaults; **recorded history is kept**. Asks first: the same confirm popup, and the same act, as *Reset all settings* and both **Defaults** controls (`options-ui-§12`); the Profiles page's Reset Profile is the same act too |
| `/bl profile` / `profile <name>` | Bare, list the profiles with the current one marked. With a name, switch to that **existing** profile: exact case, one pair of surrounding quotes stripped, spaces allowed (`/bl profile "My Alt"`). An unknown name is refused with a did-you-mean and the list, and is never created. Refused in combat. Live while disabled. The verb is `LibKa0s-Slash-1.0`'s `CliProfile` (minor 17); see [profiles.md](profiles.md) |
| `/bl test` | Toggle a sample ledger for previewing the window (the same switch as the Master controls **Test mode** box). Refused while a simulation runs |
| `/bl session` | Toggle the banking-session window (on sample data when no bank is open) |
| `/bl purge` | Delete all history (confirm-gated). Refused while a simulation runs: `Stop the simulation first.`, and no confirm opens (`Database:PurgeRefused`) |
| `/bl debug` | Toggle the console; `on`/`off` set logging |
| `/bl diagnostics` / `/bl debug diagnostics` | Write the diagnostics report into the console, after whatever it already holds, and show it, first turning debug logging on for the session when it is off (`debug-logging-§14`; the console's Diagnostics link runs the same report). The only two forms: no `diag` or other alias exists, and `/bl debug` tests `diagnostics` before its other words. Live while disabled. Sections in `modules/Diagnostics.lua` |
| `/bl debug scan` | A report (`debug-logging-§15`): the client's live container model **and its money-balance readers**, written to the console through `D:Report` whether or not logging is on, the console revealed, and one chat pointer (`debug scan: N lines written to the debug console. Use Copy to share it.`). The same lines are the diagnostics report's `scan` section; the verb stays as a topic dump |
| `/bl debug panel` | A report, the same way: what the settings header's Defaults button actually is at runtime. With no settings panel loaded it refuses in chat and writes nothing |
| `/bl debug probe start\|stop\|status\|clear` | The alias of `/bl probe` (slash-commands-§2 lets it stay): the same act, `NS.Probe:RunVerb` |
| `/bl probe start\|stop\|status\|clear` | The probe verbs (WoW Forever port, ruling R4; `modules/Probe.lua`), a top-level reserved verb (slash-commands-§2, v2.127.0; BLS-6): record what the client answers at bank and guild-vault visits into `db.global.probe`, capped at 200 entries. `start`, `stop` and `clear` answer one chat line each; `status` is a report, written to the console through `D:Report` under `[Probe]` (the status line, then one line per entry) with one chat pointer; any other word prints the usage. `start` is refused while the addon is disabled. **Live while disabled** (`HOST_LIVE_VERBS`, beside `profile`): a diagnostic, and its alias answers through the live `debug` verb anyway. [forever-probes.md](forever-probes.md) |
| `/bl sim` | The simulator (BankLedger#24): bare, the status line, the usage and the step panel. `start <bank\|warband\|guild\|onesided>`, `step`, `run`, `pause`, `resume`, `restart`, `stop`, `status` and `panel` are `LibKa0s-Sim-1.0`'s grammar: the row's handler is `NS.Sim:RunVerb(rest)` and nothing else (host contract H7). Each verb prints one line, for example `Simulation step 3 of 5: Deposit 1 × Thunderfury to Character Bank.` There is no `help` verb (any unknown word prints the usage), no per-driver verb and no key binding. OWNER_SCOPE C.11 made the simulator slash-only; the owner has since added the launcher menu's *Sim mode* entry and the Master controls *Sim mode* checkbox (R6-SIM), both on `NS.IsSimMode` / `NS.ToggleSim`, so they run this same verb: the bare line when neither the step panel is open nor a session runs, and otherwise `stop` while a session runs followed by closing the step panel (R7-SIM). **Feature verb**: refused on one line while the addon is disabled |
| `/bl help` | Print the command list (the help index) |

A bare `/bl`, or one that is only whitespace, runs the `config` verb with an empty argument
(`slash-commands-§4`, LibKa0s Slash minor 11). That opens the settings panel on its landing page,
and in combat it gets the panel's own refusal line. `/bl help` is what prints the list. The
library-absent stub in `settings/Slash.lua` does the same: it runs `config` if `NS.COMMANDS`
registers one, and prints the help index only if it does not.

**`/bl enable` and `/bl disable` keep working without the library.** `settings.enabled` is a
composed row, so a library-absent load has no row for it, but `settings/Schema.lua` lists the path
in `S.WRITE_THROUGH` (`options-ui-§1` route (a)) and the seam still stores it, raw. The degraded arm
carries its own `Sl:CliEnabled`, because its `Sl:CliSet` can only print the CLI-unavailable line: it
writes through `NS.Schema:Set`, re-runs the latch with `NS.ReevaluateEnabled` (a write-through row
has no `onChange`), and echoes `settings.enabled = <value>`. With no settings store yet it prints
the seam's refusal and acknowledges nothing. The shared live `Sl:CliEnabled` re-runs the latch too,
which is a no-op on a full load and is what stands the addon down on a partial one (Schema present,
Options absent). The degraded refusal line is built from `Sl.__DISABLED_LINE_FORMAT`, which
`tests/test_surface_parity.lua` holds to `LibKa0s-Slash-1.0`'s `DISABLED_LINE_FORMAT` byte for byte.

`/bl test` is the renamed History-table sample data (`LT:IsTestMode`, `LT:ToggleTestMode`,
`LT:BuildTestData`; marked by the amber test-flavor `TestStrip` under the title bar, or by the red
`TEST MODE` title badge only where no strip was built (no Widgets library), both shown by
`B:UpdateTestStrip`, see [windows.md](windows.md)) — matching the Ka0s house vocabulary set by LootHistory's
`/lh test`. It is one of two ways to flip one switch: `LT:ToggleTestMode` calls `LT:SetTestMode`,
the same path the Master controls **Test mode** checkbox (`state.testMode`, `options-ui-§15`) and
the combat ending take, and that path repaints an open panel so the box follows the verb. A start
refused in combat, or by General visibility, prints its one reason line, never `test mode on`. `/bl session`'s `previewSession` / `TogglePreview` on `NS.SessionWindow` **deliberately
keep the "preview" name**: it is a separate synthetic-data feature (placeholder movements for
positioning the Current Banking Session window away from a bank) with no LootHistory counterpart to
match, so it was left alone rather than folded into the rename.

## While the addon is disabled

**Disabled means the addon is not running** - every registration gone, every timer canceled, every
window shut (`slash-commands-§7`; see [stand-down.md](stand-down.md)). This
page is about the other half of that ruling: the command surface, which is **not** the addon.

`/bl` and every verb reachable from it stay registered while the addon is off — the dispatcher and
the settings registration are **setup**, not features, so the pair is never one-way
(`slash-commands-§2`). What changes is that a verb which **drives this addon's features** answers on
**one** tagged line naming `/bl enable`, and does nothing else.

| | Verbs |
|---|---|
| Refused while `settings.enabled` is false | `show`, `hide`, `toggle`, `skin`, `lock`, `unlock`, `session`, `test`, `purge`, `sim` |
| Always live | `help`, `config`, `version`, `enable`, `disable`, `debug`, `perf`, `diagnostics`, the schema CLI — `get`, `set`, `list`, `reset`, `resetall` — `profile`, `probe`, and the bare `/bl`, which opens the settings panel |

The live set is the standard's, and its reasoning is that a player must be able to **read and repair
settings**, and to **reach the panel**, while the addon is off — which is precisely when they are most
likely to need to — and **`enable` above all**. `debug`, `perf` and `diagnostics` are diagnostics
rather than features; the usual reason to reach for any of them is that the addon is misbehaving.
`perf` is on the list although this addon registers no `perf` verb (the `performance-§12`
exemption). `diagnostics` (reserved since `LibKa0s-Slash-1.0` minor 16, LibKa0s v1.60.0) is
registered here and answers in both states. A verb is
reserved always and registered when wired, so arming the harness later is a registration rather
than a rename. Typed today, `/bl perf` answers `unknown command 'perf'` and the index **in either
state**: from `LibKa0s-Slash-1.0` minor 14 (LibKa0s v1.42.0) the gate refuses only a verb the host
ships, so a reserved verb with no `COMMANDS` entry behind it is not made to look as though the
disabled state swallowed it.

**The gate is the library's, and the host's copy is gone.** `settings/Slash.lua` used to carry its
own `ALWAYS_LIVE` table, its own stored-path read and its own refusal wording. From
`LibKa0s-Slash-1.0` minor 14 the whole adoption is two descriptor fields — `isEnabled`, asked at
dispatch time and never cached, and `brandName`, the plain-text brand the broker row already wears
(spelled once, in `core/LauncherSetup.lua`). The library keeps `lib.LIVE_VERBS` and renders the line
from `lib.DISABLED_LINE_FORMAT`.

**`liveVerbs` is `lib.LIVE_VERBS` plus `profile` and `probe`, and nothing else.** That field narrows or widens
the live set. This addon never narrows it. Standard v2.56.0 *did* narrow the disabled surface to
`enable` and `help`, and v2.57.0 reversed it the same day: the bare `/bl` on a disabled addon
answered with a refusal instead of opening the settings panel, which is the one surface a player
uses to switch it back on by hand. It widens it by two host verbs. `profile` is not reserved, so
`LibKa0s-Slash-1.0` leaves it out of `lib.LIVE_VERBS` (minor 17), and a player on a disabled profile
has to be able to leave it by the verb. `probe` is a reserved diagnostic (slash-commands-§2, v2.127.0)
that the library's set predates. `settings/Slash.lua` names the widening once, as
`HOST_LIVE_VERBS`, and both arms read it: the descriptor's `liveVerbs` is a copy of `lib.LIVE_VERBS`
with it appended, so a verb the library adds to its set still arrives, and the library-absent
gate's hand-copied set gains the same entry.

An **unknown** verb is never refused: the gate sits **after** the `COMMANDS` lookup, so a word this
addon does not ship still gets `unknown command '<verb>'` and the index. Telling a player who
mistyped that the addon is disabled is a true sentence and the wrong answer — it says their spelling
was fine. `/bl help` prints its index **in full**, with the refusal line under the header: that line
is a statement about the feature rows below it, not a refusal of `help`, and the player has to be
able to see `enable` in the list. A bare `/bl` is the `config` verb, which is live.

**The wording is the collection's, not this addon's.** It reads
`[BL] Ka0s Bank Ledger is disabled — enable it with /bl enable`, one line, the command in gold. It
is **not** routed through `NS.L`: the standard says in as many words that the `L` override does not
reach it, and the entry that used to sit in `locales/enUS.lua` was deleted rather than translated.

**The minimap button runs these same verbs.** Since Launcher minor 4 (LibKa0s v1.58.0,
`launcher-§2` as of standard v2.67.0) its left click opens the settings panel in either state, and
its right click opens an options menu, four of whose five checkboxes call the handlers in `NS.COMMANDS`
directly: *Enabled* → `enable` / `disable`, *Locked* → `lock` / `unlock`, *Test mode* →
`test`, *Show window* → `toggle` (`core/LauncherSetup.lua`'s `verb`). The fifth, *Sim mode*, calls
`NS.ToggleSim`. The menu does not go through
`Sl:OnSlash`, so it does not meet this gate: while the addon is disabled the **library** grays
Locked, Test mode, Sim mode and Show window instead, and a grayed entry calls nothing. *Enabled* stays live,
the way `enable` does here. Until v1.58.0 the left click was rung (a)'s ledger toggle and printed
this refusal line while disabled; that refusal and the `disabledLine` field that fed it are retired.

**The Show window key press is `toggle` too** (`launcher-§6`). The `CLICK BankLedgerToggleWindow`
binding in the root `Bindings.xml` (Options → Keybindings → Ka0s Bank Ledger, or General > Keybindings in this addon's settings; no default key) clicks
a hidden button whose `OnClick` runs the same `verb("toggle")` the menu's *Show window* runs. That
skips this gate as the menu does, but a key cannot be grayed, so the button asks `NS.IsStoodDown()`
first and prints `Sl:DisabledLine()` — exactly the one line `/bl toggle` answers with while
disabled. This addon takes no `perf` hold, so that is the only refusal a press can owe.

## What the host supplies to the library

- **`groupKey`** — this schema groups by `group`, not by `page`, so the help renderer is told which
  field to bucket on. `group` also names the panel **tab** the row draws on (`options-ui-§13`), so
  `/bl list`'s headings and the settings strip are the same partition read two ways — *Master
  controls*, *Capture*, *Interface*, *History*, *Window*, *Appearance* (the Skin tab's key), in
  declaration order. *Master controls* leads because
  `S:ComposeMaster` splices the composed rows at the **head** of `S.Schema`; in a degraded install
  the composers emit nothing, so *Master controls* and *Window* are simply absent from `/bl list`
  along with their rows.
- **A `format` hook** for the set-typed `settings.excludedStores` row, which has no scalar rendering.
- **A `parse` override** that refuses a chat edit of that same row by name — a muted-store set is not
  something a `set` line can express unambiguously.
- **`CliResetAll` is the host's, not the library's walk.** `/bl resetall` is the ONE global reset
  (`options-ui-§12`): `Sl:CliResetAll` returns `Sl:RequestResetAll()`, the single entry point that
  the Master controls tab's *Reset all settings*, the General page's **Defaults** and Blizzard's
  footer **Defaults** share too. It raises the confirm popup `KA0S_BANKLEDGER_RESETALL`, whose
  `OnAccept` is `Sl:ResetEverything` — `db:ResetProfile()`: the active profile's settings, both filter lists and the saved views (one per tab) back to
  their defaults, with the account-wide ledger and the `minimap` table untouched (`launcher-§3`) and
  the rest done by the profile handler, `NS.OnProfileEvent` ([profiles.md](profiles.md)), which also
  ends test mode and closes the debug console by name. With no
  popup API it runs the reset directly. The degraded arm defines the same one-line member, so
  `NS.Slash` keeps its shape with or without the library. `/bl purge` deletes history alone.
- **The bulk bracket** (`bulkBegin` / `bulkEnd`, Slash minor 8), so a library row walk logs one line
  (`debug-logging-§10`). Both are the `LibKa0s-Schema-1.0` instance's pair, which
  `settings/Schema.lua` publishes as `S.BulkBegin` / `S.BulkEnd`. While the
  library's `CliResetAll` walks the rows, the write seam mutes its per-row `[Set]` line and counts the
  rows whose value changed. The walk then logs exactly `[Set] reset all: N rows`, which is `0 rows`
  when everything was already at its default. A walk that raises part-way logs the same line once
  with ` (stopped by an error)` appended, then the error is re-raised. The library hands `bulkEnd`
  `err = nil` for a raise of nil or false, so that raise gets no marker. **No host route runs that
  walk any more** — `/bl resetall` is the profile reset above, whose one
  `[Set] reset profile '<name>' to defaults (N rows)` line the profile handler writes — but the descriptor keeps the pair
  so the library's seam stays whole, and `tests/test_slash.lua` drives the walk directly.
- **`profiles = function() return NS.db end`** (Slash minor 17), the store `/bl profile` lists and
  switches. It is asked at call time, because `NS.db` is built at `ADDON_LOADED`, after this file
  runs. A switch calls `NS.db:SetProfile`, and AceDB's `OnProfileChanged` reaches
  `NS.OnProfileEvent`, which adopts the profile and writes the one `[Profile]` line; the library
  logs nothing for a switch, only for a refusal (next bullet). `Sl:CliProfile` and `Sl:ProfileSwitch` forward to the instance. The library-absent
  arm carries both members, and each prints
  `/bl profile is unavailable: the LibKa0s library did not load.` and switches nothing.
- **`debug = NS.DebugSink`** (Slash minor 18, `debug-logging-§4`), the host's gated sink. Every
  refusal the dispatcher decides writes one `[Cmd] refused <verb>[ <arg>]: <guard>` line after its
  unchanged chat line: the disabled gate, an unknown verb, `get` / `set` / `reset` usage and
  not-found, a parse or write refusal, and the `profile` verb's four. The line is the library's, so
  nothing host-side logs or matches a refusal ([debug.md](debug.md#coverage)); the degraded arm has
  no console and writes none.

Adding a verb is one entry in `NS.COMMANDS` (`settings/Schema.lua`); `/bl help` and the settings
landing page both read from that one table.
