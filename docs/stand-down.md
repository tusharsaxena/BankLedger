# The stand-down: what *disabled* means

What happens to every part of the addon when the player switches it off. The events themselves are in
[data-flow.md](data-flow.md#event-subscriptions).

**Disabled means the addon is not running.** Not hidden, not quiet, not skipping a repaint
(`slash-commands-§7`). A player who unticks *Enable Bank Ledger* has asked for the same outcome they
would get by unticking the addon in Blizzard's own AddOns list, minus the `/reload`.

**This addon used to ship the draw gate** (anti-pattern #85), and the correction is recent.
`settings.enabled` was one rung of the show ladder and one rung of `Ledger:GateReason`: the windows
went away, every one of its event registrations stayed registered, and the client went on walking
that list and entering Lua on each bag update to run the comparison that decided to leave. An early
return is not a stand-down — the addon did not stop watching, it stopped **reacting**, and it still
paid the dispatch, which is precisely the cost a player switching it off is trying to stop paying.

## One latch, named holds

`core/LifecycleSetup.lua` builds a single `LibKa0s-Lifecycle-1.0` instance. The addon is stood down
whenever **at least one hold** is taken and stood up only when the **last** one is released, so
releasing one hold can never resurrect an addon another is still holding down. There is deliberately
no `:StandUp()` member to call: the only route out is releasing the hold that put it down.

| Hold | Taken from | Lifetime |
|---|---|---|
| `disabled` | the stored `settings.enabled` path | persisted — surviving a `/reload` is the whole point of the setting |
| `perf` | `LibKa0s-Perf-1.0`'s suspended arm | session-only — **never taken here**: this addon holds the `performance-§12` no-combat-path exemption and runs no harness |

`NS.SetDisabledHold` is the one entry point. The Master-controls checkbox's `onChange`,
`/bl enable`, `/bl disable`, `/bl set settings.enabled`, the load-time read in `addon:OnEnable` and
AceDB's three profile callbacks all land there, so no surface can drive the teardown by another
route and none of them holds a state of its own.

**Reset all settings re-runs the latch too, and so re-enables a disabled addon.** The global reset
(`Sl:ResetEverything`, behind every reset control) is `db:ResetProfile()`, which restores
`settings.enabled = true` behind the row's `onChange`. AceDB's `OnProfileReset` reaches
`NS.OnProfileEvent`, which runs `NS.ReevaluateEnabled` like every profile event does. That releases
the `disabled` hold only on a real edge: an enabled addon is untouched, a disabled one stands back up,
as a freshly created profile would be (`options-ui-§12`). A profile **switch** to a profile whose
`settings.enabled` is false stands the addon down the same way.

## What stands down, and what survives

`NS.StandDown` in `core/BankLedger.lua` is the **one** teardown body, reached from two arms — the
latch's edge, and AceAddon's own `OnDisable`. Two arms onto one body is not the parallel-lifecycle
anti-pattern; two bodies would be.

| Stood down | How |
|---|---|
| A running simulation, **first** | `NS.Sim:Stop("standDown")` is the body's first line (Sim-1.0 host contract H6): its guarded stop step drops the simulated capture context while the seam still answers, then the session log and the simulated world are released and the ledger window swaps back to the saved dataset (`modules/Sim.lua`, BankLedger#24). A no-op when none runs |
| Every timer | `addon:CancelAllTimers()`, plus each debouncing module's `CancelPending` — the handles are file locals AceTimer's cancel-all cannot reach, and a handle left behind is a debounce that never fires again. The retention prune is the addon object's own AceTimer, so the cancel-all takes it, and `NS.StandDown` drops `NS.State.cleanupPending` so the next `PLAYER_ENTERING_WORLD` re-arms it |
| Every event on the addon object | `addon:UnregisterAllEvents()` — the retention prune and the two combat edges, plus the capture engine's whole set, which is registered there too. Not a list to keep current |
| The four private bus targets | `UnregisterAllMessages` / `UnregisterAllEvents` on each, and the module's `_enabled` latch released with it |
| The capture gate's cached upvalues | `Ledger:RefreshUpvalues()`, before the target that carries the refresh is dropped |
| The capture context — the open context, its baseline snapshot, the settle window and the banking session | `Ledger:DropContext()`, before the bus targets are dropped so the session window still hears `SessionChanged(false)` and ends the session. Every other path that clears these fields (`CloseContext`, the guild-bank disarm) runs off an event the stand-down has just unregistered, so without it the stand-up would diff against a pre-disable baseline. No flush: nothing moved at the moment of disabling is captured |
| Both windows | hidden, and held shut **at the source**: `NS.Util.VisibilityAllows` answers no while the latch is down, and every `Show` in this addon consults it. A hidden frame otherwise comes back on a combat transition or a settings change |

**What survives, because it is setup and not a feature**: the chat command registration, the
dispatcher and `NS.COMMANDS`; the settings category and the panel body, including its own two
live-refresh bus targets; the AceDB handle, the single write seam and the profile callbacks; the
launcher's registration. See [slash-dispatch.md](slash-dispatch.md) for what the command surface
answers while the addon is off — **every reserved verb**, and the bare `/bl` opens the panel.

**The guild-bank frame hooks are the one sanctioned gate.** `HookScript` has no un-hook, so those
two bodies check the latch and return (`modules/Ledger.lua`). The carve-out exists because the API
is one-way and does not generalize to anything with a real unregister.

**No secure work is deferred**, and the absence is a fact about this addon rather than an omission:
it registers no state driver, writes no secure attribute and owns no protected frame, so nothing
here can be refused under combat lockdown. That is also why a disabled Bank Ledger keeps **no**
event registration at all — the `PLAYER_REGEN_ENABLED` a disabled addon is permitted to keep exists
to finish pending secure work, and there is none to finish.

`tests/test_disabled.lua` is the conformance suite (`slash-commands-§7`). Every assertion in it
reads the kit's recording registry — registrations, timers, shown frames, SavedVariables writes,
printed lines — and none reads a handler's return value, because an early return is exactly what a
draw gate does.
