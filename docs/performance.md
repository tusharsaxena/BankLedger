# Performance — Ka0s Bank Ledger

**This addon brackets nothing, and holds a recorded `performance-§12` no-combat-path exemption.**
The register row is in [`ARCHITECTURE.md` ▸ Documented deviations](./ARCHITECTURE.md#documented-deviations);
this page is the evidence behind it.

So the answer to *how much does this addon cost?* is **nothing measurable while you are fighting**,
and the rest of this page is why we know that rather than assume it.

## What the exemption means here

`performance`'s combat wiring — `core/PerfSetup.lua`, a `BankLedgerPerfDB` SavedVariables global, a
`perf` verb, the suspend/resume contract and `docs/perf-analysis/` — is **not** shipped. `tests/perf.lua`
**is**, carrying only the `performance-§13` frame-budget scenarios (below), which the exemption does
not suspend.
The capture protocol opens its measurement windows on the player's **combat state**
(`performance-§7`), and this addon runs no code in that window: every declared bucket would read
`0.000` by construction, which `performance-§3` itself calls *a lie in every report*. That is
criterion **(b)**.

What the exemption does **not** suspend, and what this repo therefore still does:

- `libs/LibKa0s/` is vendored **whole**, `Perf.lua` and `PerfPanel.lua` included (`library-stack-§7`,
  anti-pattern #48). Dropping the two files this addon does not wire is partial vendoring.
- **The `perf` HOLD exists in the key space and nothing takes it.** `slash-commands-§7`'s latch has
  two named holds, `disabled` and `perf`, and this addon wires the latch (`core/LifecycleSetup.lua`)
  because `disabled` needs it. `LibKa0s-Perf-1.0` takes the other hold itself, and there is no Perf
  instance here to take it — so in production the hold set is only ever empty or `{ disabled }`.
  That is not a shortfall: the key space is the library's, a host never writes `Hold("perf")`, and
  the day this exemption's re-check trigger fires the wiring is already correct.
  `tests/test_disabled.lua` exercises both holds together anyway, because the invariant that matters
  — releasing one hold must not stand the addon up while the other is held — is the library's, and a
  host that never tested it would find out the first time both were taken.
- **`perf` stays a reserved verb** (`slash-commands-§2`). It is not registered here, and it may never
  come to mean anything else.
- **The `performance-§13` frame budgets.** The exemption is about combat; the ledger window, its
  tabs and views, the session window, the Export dialog, the settings page's host-drawn tabs, the
  report verbs and the test and sim starts are frames a player causes out of combat. Since
  PL-R-BankLedger (2026-12-20) `tests/perf.lua` measures them, so the runner's `perf` suite is a real
  run with a verdict, no longer the exemption's skip. See *Frame budgets* below.

## The sweep — criterion (a), whole repo

`grep -rn 'RegisterEvent\|SetScript("OnUpdate"\|C_Timer' core modules settings defaults locales BankLedger.toc`,
with the per-hit work named. Re-run it: the moment it grows a row this page cannot explain, the
exemption is over.

| Site | What it is | Work while in combat |
|---|---|---|
| `core/BankLedger.lua` `NS.StandUp` | `PLAYER_ENTERING_WORLD` -> `OnEnterWorld` | Two field checks. Latched by `NS.State.cleanupDone` (set when the prune runs) and `NS.State.cleanupPending` (while it is armed), so it does its work once per session. |
| `core/BankLedger.lua` `NS.StandUp` | `PLAYER_REGEN_DISABLED`, `PLAYER_REGEN_ENABLED` -> `OnCombatChanged` -> `NS.Util.ApplyVisibility` | **On the combat EDGE, twice a fight, never inside one.** One `settings.visibility` read (the combat state arrives from the event, never from `InCombatLockdown()`, which still reads false inside `PLAYER_REGEN_DISABLED`), then a fixed two-entry loop over `NS.Browser` / `NS.SessionWindow` that hides or re-shows a window the rule itself took (`core/State.lua`'s `hiddenByVisibility`). No allocation, no scan, no timer. On the shipped default `always`, `Util.VisibilityAllows` answers before it reads the combat state and the loop finds nothing to do. |
| `core/BankLedger.lua` `OnEnterWorld` | `addon:ScheduleTimer(…, 5)` -> `Database:PruneOld` | **One-shot**, not a ticker. Fires five seconds after the first login/zone, off the boot spike. An AceTimer handle (`NS.State.cleanupPending`), so the stand-down's `CancelAllTimers` cancels it; the once-per-session latch `cleanupDone` is set only when the prune runs, so a stand-down inside the window postpones the prune to the next `PLAYER_ENTERING_WORLD`. |
| `modules/Backfill.lua` `Backfill:Run` | `GET_ITEM_INFO_RECEIVED` -> `onItemInfo`, and `addon:ScheduleTimer(…, C.BACKFILL_TIMEOUT)` | **Once per session**, from the login prune's timer, and only when the ledger holds item rows with no name or type. The event is registered only while the pass waits (at most 10 s, at most `C.BACKFILL_MAX_IDS` = 40 ids), so in combat after that it is not registered at all; while registered, an answer for an id the pass did not ask about is one table lookup. The timeout is one AceTimer one-shot the stand-down's `CancelAllTimers` takes. |
| `core/ItemSetup.lua` `LoadItem` | `C_Timer.After(0.4, cb)` | **One-shot**, and only when the caller passes a callback. Two callers, and neither passes one: the bank-scan quality gate (`L:GateReason`, `modules/Ledger.lua`) and the login backfill (`modules/Backfill.lua`), so both request the item and arm **no timer at all**. The Filters tab's lists no longer call it: their vendored LibKa0s `IdList` asks `LibKa0s-Item-1.0`'s own `LoadItem` (the same one-shot), and since the v1.35.0 re-cut it batches, so one render's uncached ids share **one** 0.4 s check and at most one repaint, each id asked for at most five times. An options-panel repaint the player opened by hand, not a combat path. |
| `modules/Ledger.lua` — `L.HANDLERS` / `L.CLIENT_EVENTS`, via `L:Dispatch` | `BANKFRAME_OPENED`, `BANKFRAME_CLOSED` | **Cannot fire in combat**: a bank frame is an out-of-combat NPC interaction. These, with `GuildBankFrame`'s `OnShow`/`OnHide` hooks for the guild bank (whose `GUILDBANKFRAME_*` events never fire and are not registered), are what set `NS.State.openContext`, the gate everything else reads. The hooks dispatch the host-internal pseudo-events `GUILDBANK_FRAME_SHOWN` / `GUILDBANK_FRAME_HIDDEN` (`L.PSEUDO_EVENTS`, never registered with the client) through the same `L:Dispatch`. |
| `modules/Ledger.lua` — `L.HANDLERS` / `L.CLIENT_EVENTS`, via `L:Dispatch` | `BAG_UPDATE_DELAYED`, `PLAYERBANKSLOTS_CHANGED`, `BAG_CONTAINER_UPDATE`, `BANK_TABS_CHANGED`, `PLAYER_MONEY` -> `ScheduleReconcile` | These **do** fire in combat — looting money, a bag update. `L:ScheduleReconcile` opens with `if not NS.State.openContext then return end`, so in combat each one is a single nil check and nothing more. With a bank open it debounces onto **one** AceTimer one-shot (`L.DEBOUNCE_SECONDS`), replacing any pending one. |
| `modules/Ledger.lua` — `L.HANDLERS` / `L.CLIENT_EVENTS`, via `L:Dispatch` | `GUILDBANKBAGSLOTS_CHANGED` -> `OnGuildBankData` | **Can** fire in combat: the server pushes tab contents on reload sync and whenever another guild member moves something (issue #12). The handler is an already-hooked short-circuit, one three-valued visibility read and `ScheduleReconcile`, which opens with the `openContext` nil check — so away from a vault it is a handful of comparisons. |
| `modules/Ledger.lua` — `ADDON_LOADED` | `OnAddonLoaded` -> `HookGuildBankFrame` | Fires once per addon that loads. Latched by `L._guildHooked` and gated on one string compare, so every firing after the guild bank UI lands is two comparisons. |
| `modules/Browser.lua`, `modules/SessionWindow.lua` | `PLAYER_LOGOUT` on each window's private bus target (`NS.NewBusTarget()`) | Saves the window's view state. Fires once, at logout. |
| `core/SkinSetup.lua` `NS.MaybeShowSkinPicker` | `PLAYER_REGEN_ENABLED` on a private bus target | **One-shot, on the combat edge.** Armed only when the first-run skin picker falls due in combat, and dropped the moment it fires, so it shows the picker after combat and does nothing during it. |
| `core/SkinSetup.lua` `NS.MaybeShowSkinNotice` | the library's `O.SkinNoticeArm` retry (LibKa0s v1.129.0, LIB-PCS-25), scheduled through the host as `NS.addon:ScheduleTimer(…, 5)` (an AceTimer handle: `NS.StandDown`'s `CancelAllTimers` takes it and `NS.CancelSkinNotice` puts it out with `notice.Cancel()`, BLS-4) | **One-shot, re-armed one at a time, and only while the account's skin notice is pending.** The library's `SkinNotice` answers `"combat"` when the player is in combat. The retry is armed only then, and only when none is already waiting (the arm's own `Pending()`). Each tick is one library call, which shows nothing and records nothing in combat; the retries stop at the first tick out of combat, when the notice is shown or recorded. |
| `modules/Probe.lua` `P:Arm` | `BANKFRAME_OPENED`, `GUILDBANKFRAME_OPENED`, `BAG_CONTAINER_UPDATE`, `BANK_TABS_CHANGED`, `PLAYER_INTERACTION_MANAGER_FRAME_SHOW` on the probe's own bus target, and the +1 s / +3 s reads after a bank or vault open | **Only while a probe runs**, which the player starts by hand (`/bl probe start`, the WoW Forever port's R4 diagnostic) and stops with `/bl probe stop`; no probe is running by default, and the stand-down disarms it. Of these, `BAG_CONTAINER_UPDATE` and `BANK_TABS_CHANGED` can fire in combat, and each appends one capped entry (`P.CAP`, 200) to `db.global.probe`. The open reads are one-shot timers taken at an out-of-combat NPC interaction. A debugging aid the player switched on, not a combat path the addon runs. |
| `modules/LedgerTable.lua` `LT:ShowRowMenu` | `GLOBAL_MOUSE_DOWN` on the row menu | **Only while the row menu is open.** Registered on show and dropped on hide, and one press closes the menu. Opening the menu is a player's click on a row, and the handler is one `IsMouseOver` check and a `Hide`. |

The combat pair is the one row that arrived *after* this exemption was ratified — the **General
visibility** rule (`options-ui-§15`) needs both edges or its two combat modes are declared and never
honored. It was assessed against the register row's own re-check trigger and does **not** trip it:
the trigger is an in-combat handler *doing real work*, and this one is bounded, allocation-free,
fires twice per fight rather than per frame or per event, and does nothing at all on the default
setting. It is named here rather than left for the next sweep to find.

The skin notice's combat retry (`NS.MaybeShowSkinNotice`) is the second row added after ratification, and the owner ruled on it on 2026-11-06: it is **not** a combat path. It is a one-shot that re-arms one at a time, only while the account's notice is pending, and each tick is one library call that shows or records nothing in combat. It does not trip the register row's re-check trigger.

The probe's in-combat writes (`modules/Probe.lua`, the `/bl probe` verbs) are the third, and the owner ruled on them on 2026-11-22 (ruling F3, `Ka0sAddonsCommonTasks/docs/2026-11-22-LIBKA0S_101_CONTAINER_READER/inputs/OWNER_RULINGS_FOREVER_FOLLOWUPS.md`): they are an **accepted debug-only exemption**, not a combat path. `BAG_CONTAINER_UPDATE` and `BANK_TABS_CHANGED` can append an entry to `db.global.probe` mid-fight, but only while the player has run `/bl probe start` by hand, and the log is capped at `P.CAP` (200) entries. Nothing is armed by default, and the stand-down disarms it. A started probe keeps recording across logins and reloads until `/bl probe stop`, which is the player's own choice carried forward and still inside the exemption. **Re-check trigger:** the exemption ends if the probe ever arms without the player having run `/bl probe start` (by default, from a setting, or on a fresh profile), if the 200-entry cap is raised or removed, or if a probe entry starts doing work beyond appending one capped entry. Any of those makes it a combat path, and the register row's trigger applies.

**No `OnUpdate` handler exists in this repo** — `grep -rn "OnUpdate" core modules settings` returns
one comment and no handler — and **no repeating ticker**: no `C_Timer.NewTicker`, no `ScheduleRepeatingTimer`. Every
timer above is a one-shot.

The whole capture engine hangs off one gate: `NS.State.openContext`, set only by a bank or
guild-bank frame opening. The reasoning was first written up in closed issue
[**LIBKA0S-17**](https://github.com/tusharsaxena/BankLedger/issues/9), when `LibKa0s-Perf-1.0`
was declined; that issue is the argument, and the register row is the ratification.

The simulator's idle seam (`core/SimSetup.lua`, BankLedger#24) costs one boolean test per `NS.Compat`
call, about 3,200 per full reconcile pass, and adds no combat path: it arms no event, no timer and
no `OnUpdate`, so the exemption stands. A running simulation adds none either: it is refused in
combat and stopped on `PLAYER_REGEN_DISABLED`, and its step pauses and lagged warband halves are
one-shot timers on the session (`LibKa0s-Sim-1.0`), canceled by the stop.

## Frame budgets (`performance-§13`)

`lua tests/perf.lua` (and `KA0S_KIT_CLIENT=forever lua tests/perf.lua`) runs every check through the
kit's `tests/_kit/perf_budget.lua`, one `budget:` line each, and exits 1 on any breach. The owner's
budgets (2026-12-19): a window's first open 50 ms, a transition, repaint or any later frame 16 ms, a
step of stepped work 5 ms. Offline, wall clock is held to the budget times the kit's machine factor
(2); the deterministic figures are held strictly to the ceilings in the file's `CEIL` table, the
figures measured when each scenario was added (both kit profiles, the larger) plus about 2%: bytes
allocated, client API calls, frames created, AceGUI widgets, and this addon's own work counters:
ledger queries (`Database:QueryList`), `Database:Stats` passes, `Database:StorageStats` walks, table
rows bound and, for the reports, console lines.

The fixture is an invented 5,000-row ledger (six made-up characters, 800 item ids, 60 days, one row
in ten a gold movement), the size the audit measured at
(`Ka0sAddonsCommonTasks/docs/2026-12-19-PERF_LOADS_WINDOWS/inputs/audit/BankLedger.md`).

| Surface | Checks |
|---|---|
| Ledger window | first open, reopen, a Character filter pick, a search apply, the suggestion provider (first ask, then typing), a column sort, group by Type & SubType, group by Day, a group fold, a scroll step, the window fold, the bar's Clear, the row menu's first open, the live repaint while banking, the storage walk, test mode's start and end |
| Insights | the first switch (the click's frame, then every frame until the stepped pass lands), a filter on Insights (the same two), the Stats job's steps, History back from Insights, Insights again |
| Export | the dialog's first open, the Export to CSV click's frame, every frame until the stepped build lands |
| Session window | first open (the `/bl session` sample) |
| Simulator | `/bl sim start bank` |
| Settings | the General page's first draw; the Capture, Filters and History tabs (host-drawn blocks); the Filters sub-strip |
| Reports | `/bl debug diagnostics` (walks the ledger), `/bl debug panel`, `/bl debug scan` |

### What step 3 changed (PL-R-BankLedger, 2026-12-20)

The audit measured eight surfaces over budget at 5,000 rows. Each now has its check, and each check
passes. Figures are the default profile's, offline, before and after (the audit's for test mode):

| Surface | Before | After | How |
|---|---|---|---|
| Group by Day | 41.1 ms, 10,040 API calls | 6-11 ms, 284 | day clock: one `date()` read per UTC day |
| First switch to Insights | 81.9 ms in one frame, 2 Stats passes, 11.1 MB | 1.4-1.6 ms click, then 6 steps each under 5 ms | one Stats pass, stepped behind a loading state |
| A filter on Insights | 53.1 ms | 3.9-9 ms click, then 6 steps | the same |
| History back from Insights | 29.6 ms | 3-7.5 ms | kept sorted list, no hidden Insights refresh |
| Insights again | 57.8 ms | 4.7-10 ms | kept Stats pass |
| Reopen | 13.5 ms, 1 query, 1 walk | 2.0-2.4 ms, 0, 0 | kept views by revision |
| Export to CSV click | 119 ms, 17.6 MB in one frame | 3-4 ms click, 21 frames each 6-7 ms | stepped CSV job behind "Preparing…" (since IR-R-BankLedger, LibKa0s-Export-1.0's `Export.Job` and `ExportWindow` build, below) |
| Search suggestions while typing | 10.9 ms, 1 query per ask | 2.7 ms, 0 | names kept for the slice |
| Live repaint while banking | 17.5 ms, 1.60 MB, 1 storage walk | 13.6-21 ms, 0.64 MB, 0 walks | running storage total |
| Test mode start (window up) | 19-35 ms, 3 queries, 1 Stats, 2 walks | 6-13 ms, 2 queries, 0, 0 | no hidden Insights refresh, kept views |
| A sort / a Character filter | 2.62 / 2.59 MB | 0.98 / 0.62 MB | reused sort keys, per-entry key memos |

In game, the debug console writes a `[TIMING]` line for each window open (ledger, session, export),
the Export button's build (`export csv`) and each tab switch, with its parts and how the heap
moved, and `/bl diagnostics` ends with a `timing` section of the session's counts. With logging
on, a frame over 100 ms writes a long-frame line naming the last timed open. That watch is the library's one `OnUpdate`, set only while logging
is on: it reads a clock and does no work, so it does not end the exemption below. The Stepper's
timers are `C_Timer` one-shots that pause in combat. The login retention pass (PruneOld, then the
backfill) waits for combat to end.

### The export on the library (IR-R-BankLedger, 2026-12-22)

LibKa0s#159 promoted this addon's CSV job and Preparing button into LibKa0s-Export-1.0
(`Export.Job`, `ExportWindow` 3), and the export moved onto them. What changed for the budgets:

- **Same bytes, same cancel paths.** `E:CSV` and `E:InsightsCSV` are `Export.Serialize`, the job run
  to its end in one call; the characterization cases pin the text byte for byte. A History export
  past the library's `STEP_ROWS` (1,000) rows and an Insights export whose Stats pass is not kept are
  built a step a frame; closing, a re-open, the stand-down and now a click on the button cancel it.
- **The step is the library's.** A step reads the clock every 16 rows and stops at the Stepper's
  5 ms budget, with a cap of `JOB_ROWS` (1,000) rows. The mock's clock stands still, so
  `tests/perf.lua` holds `JOB_ROWS` at 250 for `exportLands` (this addon's former cap) to keep the
  step count, 21, deterministic. The export's build runs in combat (the library's `combat = "run"`),
  where this addon's own Stepper paused; an export is something the player asked for.
- **Ceilings moved.** `exportFirstOpen` builds the library modal's Format dropdown beside the Data
  set one (frames 9 to 12, API calls 29 to 44, 0.22 MB); `exportClick` makes the library's job
  (0.15 MB); `exportLands` joins its lines in pieces (14.1 MB over the build, every step under the
  16 ms frame budget). Re-measured on both profiles, the larger plus about 2%.

### Not stepped, and why

- **The History table's refresh.** A new filter, search or sort sorts and groups the whole slice in
  one frame: at 5,000 rows `sortColumn` measures 18 ms, `searchApply` 16.4 ms, `filterCharacter`
  14.5 ms and `bankingRepaint` (the live repaint's re-query) 13.6-21 ms offline, against the 16 ms
  budget (the checks pass inside the kit's machine factor of 2). At 20,000 rows a sort will exceed it.
  Stepping it needs a stepped sort with the table's partial state on screen, which is more change
  than this pass could make safely. The kept views mean only a changed filter, search, sort or a
  recorded row pays it.
- **The copy window's text is neither capped nor paged.** The audit asked for one or the other.
  Capping drops rows from the player's own export, and paging needs a page control that
  LibKa0s-Widgets-1.0's `CopyWindow` does not have; it is a library follow-up. The CSV itself is
  built a step a frame, so only the client's own `SetText` of the finished text remains in one frame
  (accepted and documented by the library: the lead's call on LibKa0s#159).

## What ends this

**The first `OnUpdate` handler, repeating ticker, or in-combat event handler doing real work re-arms
the full `performance` wiring MUST.** In this addon the likeliest shape of that change is an event
handler that stops checking `NS.State.openContext` first, or a scan moved off the bank-open gate onto
a bag event. If you write one, delete the register row and wire the harness — the exemption is
conditional on the sweep above still being true, and this is the change nobody would re-read the
standard during.

## Where the numbers still come from

Nothing here says the addon is unmeasured. The **offline** record — lint, the headless suite and
lizard complexity, every run — lives in [`automated-tests/`](./automated-tests/) with `RESULTS.md` as
the trend line. Complexity is the standing cost signal for this repo: no function above CCN 15, read
at every release. Since 2026-12-20 the **offline frame budgets** are measured too (*Frame budgets*
above). What is missing is only the **in-game, in-combat** capture, because there is no in-combat
path to capture.
