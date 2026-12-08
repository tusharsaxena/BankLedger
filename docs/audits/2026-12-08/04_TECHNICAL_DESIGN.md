# 04 · Technical design — Ka0s Bank Ledger — 2026-12-08

The remediation for the nine roots in `02_DEVIATIONS.md`. Every change is local to this repo, and
none needs a re-vendor or an upstream change. The Info-table note on `clients-§3` / #117 /
`options-ui-§1` is a standards-harvest item and is not designed here.

## BL-54 · Make the skin-notice retry cancelable

**Files:** `core/SkinSetup.lua` (`NS.MaybeShowSkinNotice`), `core/BankLedger.lua` (`cancelTimers`),
`tests/test_disabled.lua`.

**Shape.** Replace the bare `_G.C_Timer.After(NOTICE_RETRY, …)` with a handle the stand-down owns. Two
equivalent options; the first matches the rest of the file:

1. **AceTimer on the addon object** (preferred). Arm it with
   `NS.addon:ScheduleTimer(fn, NOTICE_RETRY)` and keep the handle in `NS.State.noticePending`. `cancelTimers`
   already runs `ad:CancelAllTimers()`, so the timer goes with it. Then drop the handle and reset the wait
   flag, so the next stand-up can arm again: add `NS.State.noticePending = nil` beside the existing
   `cleanupPending, pickerPending` reset, and have `NS.HideSkinPicker` (already called from `hideWindows`)
   reset `noticeWaiting`. Alternatively, expose `NS.CancelSkinNotice()` and add it to the stand-down.
2. `C_Timer.NewTimer` with an explicit `:Cancel()` in the stand-down. This works too, but it adds a
   second timer family to a file that otherwise uses AceTimer.

`noticeWaiting` is file-local today, so keep the reset inside `core/SkinSetup.lua` behind a function the
stand-down calls. Do not reach into it from `core/BankLedger.lua`.

**Risk.** Low. The notice path runs at most once per session. The stand-down already calls
`NS.HideSkinPicker`, so the reset has an existing hook. Keep the stood-down branch of
`MaybeShowSkinNotice`: it is the documented "a seen record still silences the rest" behavior. It is now
reachable only from login and profile events, which `NS.StandDown` has already unregistered.

**Test.** In `tests/test_disabled.lua` step 4, force `O.SkinNotice` to answer `nil, "combat"` (or set
the kit's lockdown flag), call `NS.MaybeShowSkinNotice()`, then disable. Assert that `mocks.__timers()`
holds no armed entry and that a kit time advance past `NOTICE_RETRY` produces zero SV writes. Add
`-- red under: restoring the bare C_Timer.After`.

## BL-55 · Clamp the row menu

**Files:** `modules/LedgerTable.lua` (`EnsureRowMenu`), `docs/smoke-tests.md`.

**Shape.** Add `rowMenu:SetClampedToScreen(true)` after the strata line in `EnsureRowMenu`. The menu is
anchored `TOPLEFT` under the row, and clamping shifts it on screen with no other change. The dismissal,
the strata, the hide-with-opener paths and the Escape route are already compliant.

**Test.** One case asserting `IsClampedToScreen()` on the built menu, if the kit's frame mock records
it. Otherwise a static check that `EnsureRowMenu` calls `SetClampedToScreen(true)`. Add a smoke line:
right-click the bottom row of a ledger window dragged to the screen's bottom edge; every entry is
visible.

**Order.** This is due before the next release (`frame-layering-§7`), so schedule it in the first
sprint.

## BL-56 · `probe` as a top-level verb, reporting through `D:Report`

**Files:** `settings/Schema.lua` (`NS.COMMANDS`), `modules/Probe.lua`, `docs/forever-probes.md`,
`docs/slash-dispatch.md`, `tests/test_probe*.lua` (or wherever the probe verbs are tested),
`tests/test_disabled.lua` step 7 (the walk picks the new row up automatically, so check its expected
lists).

**Shape.**
- Add `{ "probe", NS.L["In-game client check: start, stop, status, report, clear"], function(rest) if NS.Probe then NS.Probe:RunVerb(rest) end end }` to `NS.COMMANDS`, placed beside `debug`/`diagnostics`. Keep the `debug probe` branch as an alias that calls the same `NS.Probe:RunVerb` (`slash-commands-§2` MAY).
- Decide live-or-refused while disabled. `P:Start` already refuses while stood down, and the rule lets a host list `probe` in `liveVerbs` because it is a diagnostic. Listing it keeps `status`/`report` readable while disabled. Whichever way is chosen, pin it in step 7's `HOST_LIVE_VERBS` or `FEATURE_VERBS`.
- Add a `report` word (or have `status` write the full record) that goes through `NS.DebugLog:Report("Probe", "probe report", function(out) … end)`, one line per entry, with the one chat pointer the library prints. Short acks for `start`/`stop`/`clear` may stay in chat.
- Re-point `docs/forever-probes.md`'s verb table and session text at `/bl probe …`, and mention the alias once. Ask the owner to add the client build to P3's `Result:` line. That edit is the owner's to make, because an agent never fills a result.

**Risk.** Low. The verb count rises to 24, which `docs/slash-dispatch.md` and the landing page list (both
generated from `NS.COMMANDS`). Regenerate `docs/test-cases.md` and the README badge if cases are added.

## BL-57 · Documentation map rows

**Files:** `docs/ARCHITECTURE.md` (`## Documentation map`).

**Shape.** Move the `forever-probes.md` row from `### Addon-specific` to `### Conditional` as
`| forever-probes.md | Present | Clients includes Forever and the port carries unanswered probes (documentation-§3, v2.127.0) |`.
Add `| known-limitations.md | Not applicable | ARCHITECTURE's Known Limitations is under ~60 lines (35 as measured on <date>) |`
and the matching `taint.md` row. Write the measured sizes with their date (documentation-§6).

## BL-58 · Spill Event Subscriptions and shrink the hub

**Files:** `docs/ARCHITECTURE.md`, `docs/data-flow.md`, and a new Tier 3 doc (e.g. `docs/skins.md`).

**Shape.**
- Move the body of `## Event Subscriptions` into `docs/data-flow.md` under an `## Event subscriptions` heading. Leave a summary in the hub (the helper, the record, "none while disabled") and exactly one link.
- Move `## Skins` (178 lines) into a Tier 3 doc and leave a two-line pointer. Register it in `### Addon-specific`. It must link, not copy, `settings-panel.md`'s Skin-tab rows. *Launcher* (85) and *The stand-down* (75) can follow the same way if the hub is still well above ~400.
- Re-run the section-size `awk` (E-07) and confirm every mandated section is under ~60.

**Risk.** Doc-only. Search the repo for anchors into the moved sections first (`grep -rn 'ARCHITECTURE.md#'`, and `ARCHITECTURE ▸ Skins` in code comments) so no pointer dangles. That dangling pointer is the shape `BL-45` keeps recurring as.

## BL-59 · Name `db.global.skinNotice`

**Files:** `docs/schema.md`.

**Shape.** Add `skinNotice` to the `global` scope row, and write one naming paragraph beside the probe
and `bankShape` paragraphs: the key (a number, `lib.SKIN_NOTICE_VERSION` as seen), its owner module
(`core/SkinSetup.lua`), its one writer (`noticeStore.set`, called only by `LibKa0s-Options-1.0`'s
`O.SkinNotice`), account-wide, never reset by a profile reset, and no default. No register row is
needed (`architecture-§5`).

## BL-60 · Route the row menu's registration through the helper

**Files:** `modules/LedgerTable.lua` (`LT:ShowRowMenu`).

**Shape.** Replace `m:RegisterEvent("GLOBAL_MOUSE_DOWN")` with
`NS.RegisterEventSafely(m, "GLOBAL_MOUSE_DOWN")`. Check the helper's handler contract. If it needs a
handler, pass the existing `OnEvent` body or switch to `lib.SafeRegisterEvent(m, "GLOBAL_MOUSE_DOWN", nil, NS.EventRecord.unavailable)`.
Keep the `OnHide` unregister. Note that the helper writes `NS.EventRecord.registered`. Decide whether a
transient UI registration belongs in that record (`/bl debug scan` would list it while the menu is
open). If it does not, call the Core primitive with a local `rejected` table instead.

## BL-61 · Make step 6 assert delivery per event

**Files:** `tests/test_disabled.lua` (step 6).

**Shape.**
```lua
-- red under: a kit __fireUnconditional that returns 0 (dispatches nothing): every write/print/show
-- assertion below would pass against silence.
local reached = {}
for target in pairs(OWNERS) do
  for event in pairs(events) do
    reached[event] = (reached[event] or 0) + mocks.__fireUnconditional(target, event)
  end
end
for event in pairs(events) do
  assertTrue((reached[event] or 0) >= 1, "`" .. event .. "` reached no handler: the fire proves nothing")
end
```
`PLAYER_LOGOUT` is added by hand (`:376`), so confirm a handler exists for it (Browser and SessionWindow
have one). Otherwise drop it from the set.

## BL-45 · Sync sweep

**Files:** `.pkgmeta`, `docs/compat-layer.md`, `docs/ARCHITECTURE.md`.

**Shape.** Rewrite the `.pkgmeta` comment over `.superpowers` so it says the line is optional since
v2.127.0 and kept as a harmless forward declaration, or delete the line and the comment. Restate the
shim counts as the trigger's rule ("three or more shims across the compat family; `cat core/Compat*.lua | grep -cE …` gives 18 as measured on <date>"),
and write the registration count the same way, or name the list instead of counting it.

## Ordering constraints

- `BL-57` and `BL-58` both edit `## Documentation map`. Do them in one change, after the `BL-58` moves, so the new Tier 3 doc gets its row in the same edit.
- `BL-56` adds a verb, so run it before regenerating `docs/test-cases.md`, the README badge and `docs/slash-dispatch.md`.
- `BL-54`, `BL-55`, `BL-60` and `BL-61` are independent code and test changes. Run each through the green gate (both clients plus luacheck).
