# Data flow

How a bank visit becomes ledger rows: the snapshot-and-diff engine, the corroboration rule that keeps
ordinary play out of the book, and the event choreography that decides when a pass runs. The shape the
rows are stored in is [schema.md](schema.md); where the code lives is [module-map.md](module-map.md).

The README's *How the ledger works* is the player-facing version of this same pipeline. The two
describe one mechanic at two levels and must not contradict each other.

Bank Ledger records **movements**, not inventory. It never stores "what is in your bank"; it stores
"what crossed the line between your bags and a bank, when, and which way".

WoW fires no "you deposited this" event, so a movement has to be derived. The addon keeps a snapshot
of the bags plus the contents of every store the open frame can reach. Each time the client reports
a change it takes a fresh snapshot and diffs the two, **per store**:

1. An item whose count **fell in the bags** and **rose in the store** is a **deposit**.
2. The reverse is a **withdrawal**.
3. A change on only one side (loot landing in the bags, a stack destroyed) is deliberately **not** a
   movement, so ordinary play never pollutes the ledger.
4. Gold is diffed the same way, and under the **same corroboration rule**, at the two stores that
   hold gold — the guild bank and the warband bank (Retail only: WoW Forever has no warband bank,
   so there the guild bank is the one gold store, `L.MONEY_STORES`). A character-bank money change
   came from somewhere else entirely.

The corroboration in rule 4 is the whole of it: a gold row requires the player's purse **and the
store's own coin balance** to move by the same amount in opposite directions. The purse alone proves
nothing, because `BANK_FRAME` reaches the warband bank — so buying a bank tab, repairing, or a mail
COD landing mid-visit would otherwise each be recorded as a warband deposit. A store whose balance
cannot be read on both snapshots contributes no money movement at all.

`Compat.GetStoreMoney(store)` is the reader, and it returns `nil` rather than a number whenever it
cannot answer honestly. That matters more than it looks: `GetGuildBankMoney()` returns **0**, not
`nil`, when the guild bank frame is closed, so the guild read is gated on
`Compat.IsGuildBankVisible()`. The warband balance comes from
`C_Bank.FetchDepositedMoney(Enum.BankType.Account)`, which is not frame-bound.

#### Bonus IDs survive the scan

A snapshot's counts are keyed by `itemID` — that is all the diff needs, and all it sees. But an id is
not an item variant: item level, tertiaries and sockets live in a link's **bonus IDs**, and
`GetItemInfo(itemID)` can only ever answer with the base item. So the scan keeps a side table,
`snapshot.links = { [itemID] = hyperlink }` (the first link seen for an id), the diff passes it
through onto the movement as `move.link`, and `BuildEntry` prefers it over the derived link.

Two consequences worth knowing: the counts map keeps its plain `{ [itemID] = count }` shape, so the
diff and the settle check are untouched; and the link is per id per snapshot, one `links` table
shared across every store and the bags. Stackables carry no bonuses, so for them that is exact. Gear
does not stack, but two variants of one gear id present at once (an upgraded copy and a base copy)
still resolve to the first link seen, so a movement of either records that one link; see
`docs/ARCHITECTURE.md` → `## Known Limitations`.

This is what lets the ledger CSV's `wowhead` column point at the variant that actually moved rather
than at the base item, on the client's own Wowhead base (`https://www.wowhead.com/item=` on Retail,
`https://www.wowhead.com/forever/item=` on WoW Forever, `Util.WOWHEAD_ITEM_URL_BY_CLIENT`).

Capture is completely inert outside an open storage frame. That single gate is what keeps a vendor
sale or a quest turn-in out of the ledger.

#### Frames, not stores

The unit the addon tracks is the open **frame**, not the open store, and the distinction is
load-bearing. The retail bank window hosts the character bank **and** the warband
tabs behind a single `BANKFRAME_OPENED`, and switching between those tabs fires no event at all — so
an addon simply cannot know which tab you are looking at.

It does not need to. `L.CONTEXT_STORES` maps each frame to every store it can reach, a snapshot
measures all of them together, and each pass diffs the bags against each one in turn. The
"both sides must change" rule then decides which store you actually used: the ones you didn't touch
show no change on their side and produce no row. Tab switching becomes a non-event, because every
tab was already measured.

An earlier model picked one store from the open *event* and diffed only that. It could never see a
warband movement, because no event announces one.

On WoW Forever the bank frame reaches the character bank alone (`L.CONTEXT_STORES[BANK_FRAME]` is
`{ BANK }`): the warband bank is Retail's (`C.FEATURE.warbandBank`), and nothing scans the account
tabs 15..23 the enum still names. Its character bank is `CharacterBankTab_1..9` (6..14), tab 1 the
base bank and tabs 2..9 bags socketed into the bank, and its bags group adds the keyring (-1), so a
key moved into the bank is a deposit. Both are matched by member name, per client
([forever-quirks.md](forever-quirks.md)).

| Event | Handler |
|---|---|
| `PLAYER_ENTERING_WORLD` | Deferred one-shot retention prune, then the login backfill (`modules/Backfill.lua`) |
| `GET_ITEM_INFO_RECEIVED` | Registered only while the login backfill waits: fills the answered id's rows (nil fields only); the pass ends when every id has answered or after 10s, with one `LedgerChanged` if a row changed |
| `PLAYER_REGEN_DISABLED`, `PLAYER_REGEN_ENABLED` | Re-evaluate **General visibility** at each combat edge (`addon:OnCombatChanged` → `NS.Util.ApplyVisibility(entering)`). The combat state comes from the event, not `InCombatLockdown()`, which still reads false inside `PLAYER_REGEN_DISABLED`'s handler (events-frames-taint-§2, "The combat-start edge"; BLS-2). `PLAYER_REGEN_DISABLED` first ends test mode (`LT:SetTestMode(false)`, no window opened, one chat line). Outside the capture pipeline entirely — no snapshot, no diff, no row |
| `BANKFRAME_OPENED` | Arm the differ with a baseline snapshot of every store that frame reaches. The guild bank has no open event — see below |
| `BANKFRAME_CLOSED` | Final reconcile, then disarm. The guild bank has no close event — see below |
| `BAG_UPDATE_DELAYED`, `PLAYERBANKSLOTS_CHANGED`, `BAG_CONTAINER_UPDATE`, `BANK_TABS_CHANGED`, `PLAYER_MONEY` | Schedule a debounced re-snapshot, then record what moved. A bank that is still loading (a bank container that had slots on the last ready read now reads 0) is never diffed: no baseline at the open, the held baseline mid-visit, and a re-read on these cues; past `L.READY_TIMEOUT_SECONDS` its shape is accepted with no diff (R8). At a warband-only banker (`CanViewBank(Character)` false) the character bank is not read |
| `GUILDBANKBAGSLOTS_CHANGED` | Schedules the same debounced pass. It also **arms** the guild-bank context, but only when the guild-bank window reports itself explicitly visible — data alone is not proof of a visit, see below |
| `ADDON_LOADED` | Installs `GuildBankFrame`'s `OnShow`/`OnHide` hooks when the load-on-demand `Blizzard_GuildBankUI` arrives. Those hooks are the guild bank's open and close — see below |
| `GUILDBANK_FRAME_SHOWN` *(pseudo-event)* | Never registered with the client: `GuildBankFrame`'s `OnShow` hook dispatches it. Arms the guild-bank context unless another frame's context is open |
| `GUILDBANK_FRAME_HIDDEN` *(pseudo-event)* | Never registered with the client: `GuildBankFrame`'s `OnHide` hook dispatches it. Final reconcile and disarm, for the guild bank's own context only |
| `PLAYER_LOGOUT` | Flush each window's geometry to SavedVariables (`modules/Browser.lua`, `modules/SessionWindow.lua`) |

Every capture row above, `BANKFRAME_OPENED` through the two pseudo-events, is one entry of
`Ledger.HANDLERS`, and all of them run through one entry point, `Ledger:Dispatch(event, ...)`. The
nine client events (`Ledger.CLIENT_EVENTS`) are registered as `function(e, ...) Ledger:Dispatch(e, ...) end`, and
the two guild-bank hooks dispatch their pseudo-events after their stand-down check. The
pseudo-events are never registered with the client, so they never reach `NS.EventRecord` or
`/bl debug scan`. `Dispatch` answers `0`
while the Ledger is not enabled or for an event with no handler, and `1` after running the handler.
It is the one call a simulator delivers through.

#### Where a movement is written

`Database:Add` appends to the **write sink**, `Database:Sink()`: the saved `db.global.ledger`, or, while
a simulator runs, the session-only `NS.State.simLog`, which is never saved (each row stamped
`sim = true`). Nothing else on the capture path writes. The read path (`Database:ActiveLedger`) puts
sim ahead of the `/bl test` sample ahead of the live ledger, and `Database:DatasetKind()` names which
one is on screen. The session window follows the sink, not the read path: `SW:PruneMissing` keeps a
session row while it is still in `Database:Sink()`, so a test-mode sample on screen never prunes a
real visit's rows, and a simulated visit's rows survive a `LedgerChanged`.

#### A simulated visit

The simulator (BankLedger#24) feeds this same pipeline from the other end. A scenario step
(`modules/SimScenario.lua`) is one **driver** call (`modules/SimDrivers.lua`): the driver edits the
simulated world (`modules/SimWorld.lua`) and then fires the client's events for that action through
`NS.Sim:Fire`, which delivers them to `Ledger:Dispatch` exactly as a client registration does. From
there the **real engine** runs unchanged: the snapshot reads `NS.Compat`, whose members the seam
(`core/SimSetup.lua`) answers from the simulated world; the debounce, the held baseline and the
capture gate decide every row; nothing in the simulator writes one. Each row the engine records goes
to the **sink**, which during a session is `NS.State.simLog`, so it reaches the ledger window and the
session window and never `db.global.ledger`. The host's gate (`modules/Sim.lua`) holds the next step
until the engine has settled (no lagged half to land, no held baseline, no pending pass), so a typed
`step`, `run` and the panel's click-ahead each wait for the real engine rather than racing it.

A stop runs in two phases. While the seam still answers, `Ledger:DropContext()` drops the simulated
context, its pending pass and its settle window with **no** final `Reconcile`; then, with the seam
off, the session log is released and the window reads the saved ledger again. A real bank or
guild-bank frame opening or closing stops the session inside `Ledger:Dispatch`, before the real
handler runs, so the real visit's baseline is the real world. The real `BAG_UPDATE_DELAYED`,
`PLAYER_MONEY` and `GUILDBANKBAGSLOTS_CHANGED` do not stop it: with a simulated frame open they
only cue a re-diff of the simulated world.

The addon asks for no event Midnight has retired. That is not a standing guarantee — Blizzard
retires names between expansions, and modern retail **raises** on an unknown one rather than
ignoring it, so registration is isolated per event (below) and a name that goes away is recorded and
survived rather than fatal.

Change events are **debounced** into one reconcile pass per user action (`Ledger.DEBOUNCE_SECONDS`,
0.35s). A single deposit reports itself through several events that do not arrive together — the
bags update on `BAG_UPDATE_DELAYED`, the warband tabs on their own beat — so reconciling per event
split one movement across two passes and the "both sides must change" rule rejected both halves.
Debouncing lines passes up with user actions and collapses several full container scans per action
into one, but it cannot cover a gap of *seconds* — the live warband tab took over a second to catch
up after the bags. So the baseline is additionally **held whenever a pass sees a one-sided change**
(`SETTLE_TIMEOUT_SECONDS`): the pass keeps the old baseline so the half that already happened is
still visible when the other half lands. The hold is **per item id and per gold pair**, not
wholesale (`Ledger.HeldBaseline`, BLS-1): an id a movement completed in the pass, or one that did not
change, advances to the new snapshot, and only the ids with an unbalanced delta keep the old counts.
A wholesale advance on any completed movement wiped another item's lagged half, so two overlapping
moves (one store half late, the other move complete) recorded one row. The wait is **event-driven, not polled** — a warband tab is
a container, so the client updating it fires `BAG_UPDATE_DELAYED` and drives the re-check by itself;
the timer is only a give-up deadline, re-armed on the remaining window so event traffic cannot push
it out. If it never balances — an item
looted into the bags while the bank happened to be open — the baseline re-anchors after the timeout,
so a stale delta cannot later pair with something unrelated. A movement the capture gate refuses
(the blacklist, a quality threshold, an excluded store, a Track toggle) is complete, both halves
seen, so it settles the pass like a recorded one and holds nothing (BL-11). Closing a frame runs the
pending pass immediately rather than waiting out the window.

Event registration is **isolated per event** (`NS.RegisterEventSafely`, over `LibKa0s-Core-1.0`'s
`SafeRegisterEvent`, front-gated on `C_EventUtils.IsEventValid`). Modern retail raises
on an unknown event name rather than ignoring it, so a bare registration loop turns one retired
event into a silently deaf addon — every event after the throw goes unbound, with no visible error
unless the player has script errors switched on. Names this build rejected are recorded in
`NS.EventRecord.unavailable` and reported by `/bl debug scan`.

The guild bank is the one store with **no usable open event, and no usable close event either**.
`GUILDBANKFRAME_OPENED` is a valid name that registers without complaint and never fires on 12.0.7,
and `GUILDBANKFRAME_CLOSED` is the same story, so neither is registered. Both ends therefore hang
off the frame's own scripts:

- **`GuildBankFrame`'s own `OnShow`** (`Ledger:HookGuildBankFrame`, dispatching
  `GUILDBANK_FRAME_SHOWN`) is the open path. It fires when
  the player is demonstrably looking at the vault, which is exactly when the baseline wants taking,
  and it never steals the context from an already-open bank frame.
- **`GuildBankFrame`'s own `OnHide`** (dispatching `GUILDBANK_FRAME_HIDDEN`) is the close path. It is the one notice the client gives, and
  it has to be a hook rather than a check inside `Reconcile`, because closing the window changes no
  container and moves no money — so no event fires and no reconcile pass runs. The hook only ends
  the guild bank's *own* context (the frame also hides whenever it is simply not the panel on
  screen).

`GuildBankFrame` lives in `Blizzard_GuildBankUI`, loaded on demand, so there is no frame to hook
until the player opens a guild bank for the first time in a session — and that first open is the one
whose `OnShow` would otherwise be missed. `Ledger:OnAddonLoaded` therefore installs both hooks the
moment that addon lands, `Ledger:Enable` tries once in case it is already loaded, and
`OnGuildBankData` tries again on every data event. All three are idempotent; a hook cannot be
removed, so it goes on once.

Tab **data** arriving (`GUILDBANKBAGSLOTS_CHANGED`) used to be the open signal, and it was wrong:
the server pushes tab contents on reload sync and whenever *another guild member* moves something,
so a banking session opened in the middle of a field and — with no frame in existence to report
itself hidden — could not end (issue #12). Data now arms only when
`Compat.IsGuildBankVisible() == true`, a backstop for a build whose `OnShow` never fires. Its
reconcile role is unchanged, and that is the half that matters: tab contents arriving mid-visit is
still the only way the guild side of a deposit is ever seen.

The close is caught a second way as well:
- **`Compat.IsGuildBankVisible() == false`, checked in `disarmGuildBankIfGone`** (a file-local in
  `modules/Ledger.lua` that `Reconcile` calls on every pass), is the backstop for a frame
  that went away without hiding, and stops the addon rescanning six 98-slot tabs on every bag update.
  That check is three-valued: `nil` means "this build cannot tell" and deliberately does not disarm.

`/bl debug scan` reports whether the frame hooks are installed — a `NOT INSTALLED` there is the
explanation for a guild session that never starts, or never ends.

The guild bank also has a prerequisite the container stores do not: a tab holds **no data until it
has been queried** (`QueryGuildBankTab`), so only the tab the player is looking at is readable for
free. Arming queries every tab; the replies arrive asynchronously and reconcile like any other
change.

## Event subscriptions

Fourteen registrations **while the addon is enabled** as counted on 2026-12-08 (the nine names of
`Ledger.CLIENT_EVENTS` and the five named below), plus four transient ones: one for the few
seconds the login backfill waits, one while the first-run skin picker waits out combat, the
probe's while a probe runs, and the row menu's while it shows (below); **none** while it is disabled (see
[ARCHITECTURE.md → The stand-down](ARCHITECTURE.md#the-stand-down--what-disabled-means)). **All of
them** go through one helper, `NS.RegisterEventSafely(target, event, handler)` in `core/CoreSetup.lua`, over `LibKa0s-Core-1.0`'s `SafeRegisterEvent`
(`events-frames-taint-§1`, standard v2.65.0). Modern retail **raises** on an unknown event name, so a
bare registration turns one retired name into an aborted block: a silently deaf capture loop, or a
stand-up that never reaches the module Enables after it. The helper asks
`C_EventUtils.IsEventValid` first, so a name the client refuses never reaches `RegisterEvent` at all,
and `pcall`s what gets past that gate; without the library its degraded arm keeps the `pcall` alone.
Every outcome lands in one record, `NS.EventRecord` (`registered` / `unavailable`), which
`/bl debug scan` prints as `events registered` / `events UNAVAILABLE` and `NS.StandDown` empties
(see **[debug.md](debug.md)**).

**Nine** are the capture engine's (`modules/Ledger.lua`, `L:Enable`), the same on both clients: the
bank cues `BAG_CONTAINER_UPDATE` and `BANK_TABS_CHANGED` (the readiness guard's re-read, R8) are
documented on Retail and WoW Forever alike. The other five sit outside the
engine: `PLAYER_ENTERING_WORLD` on the AceEvent addon object (`NS.StandUp` in `core/BankLedger.lua`,
the one-shot retention prune), the combat pair `PLAYER_REGEN_DISABLED` / `PLAYER_REGEN_ENABLED` on the
same object (also `NS.StandUp`)
→ `addon:OnCombatChanged` → `NS.Util.ApplyVisibility`, the two edges the **General visibility** rule
answers on — without them a window opened out of combat would simply stay up through a pull; the
`PLAYER_REGEN_DISABLED` edge also ends test mode first, through `LT:SetTestMode(false)`, which opens
no window, per `options-ui-§15`), and
`PLAYER_LOGOUT` on each window's private bus target, the one `NS.NewBusTarget()` hands out
(`B.__ev` in `B:Enable`, `modules/Browser.lua`; `SW.__ev` in `SW:Enable`,
`modules/SessionWindow.lua`; geometry flush).

**One registration is transient.** The login backfill (`modules/Backfill.lua`, BankLedger#2) runs once
per session, right after the retention prune, and registers `GET_ITEM_INFO_RECEIVED` on the addon
object only while it waits for the client to answer about the item ids it asked to load: it lets go
when every id has answered or after `C.BACKFILL_TIMEOUT` (10s), and drops the name from
`NS.EventRecord` again. Being on the addon object, the stand-down's `UnregisterAllEvents` reaches
it, and the module's `CancelPending` drops the pass.

**So is the skin picker's.** A first-run skin picker due in combat (`NS.MaybeShowSkinPicker`,
`core/SkinSetup.lua`) registers `PLAYER_REGEN_ENABLED` on a private bus target of its own
(`NS.NewBusTarget()`, through `NS.RegisterEventSafely`) and drops it on the first edge, before it
shows the picker. `NS.HideSkinPicker` drops it too, and the stand-down calls that, so a disabled
addon still keeps no registration. The login delay before it is an AceTimer handle on the addon
object, which `NS.StandDown`'s `CancelAllTimers` cancels.

**So are the probe's.** A started probe (`/bl probe start`, `modules/Probe.lua`, ruling R4)
registers `BANKFRAME_OPENED`, `GUILDBANKFRAME_OPENED`, `BAG_CONTAINER_UPDATE`, `BANK_TABS_CHANGED` and
`PLAYER_INTERACTION_MANAGER_FRAME_SHOW` on its own AceEvent target, never the addon object, so it can
never take an event from the capture engine. `/bl probe stop` and the stand-down drop them,
and `NS.StandUp` re-arms a probe whose stored record is still active.

**And the row menu's.** The ledger's right-click menu (`LT:ShowRowMenu`, `modules/LedgerTable.lua`)
registers `GLOBAL_MOUSE_DOWN` on its own frame each time it shows, through `NS.RegisterEventSafely`
(BLS-10), so an outside press closes it; its `OnHide` unregisters the name and drops it from
`NS.EventRecord.registered` again. The window's hide and the stand-down's window close both hide
the menu.
