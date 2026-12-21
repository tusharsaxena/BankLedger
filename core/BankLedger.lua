local addonName, NS = ...

local AceAddon = LibStub("AceAddon-3.0")
local addon = AceAddon:NewAddon(NS, addonName, "AceEvent-3.0", "AceTimer-3.0", "AceConsole-3.0")
NS.addon = addon
NS.bus = addon   -- closed message bus: SendMessage / RegisterMessage (architecture-§4)

-- Reclaim NS.Print from AceConsole. NewAddon(NS, …, "AceConsole-3.0") embeds AceConsole's mixins
-- directly onto NS, and its :Print method OVERWRITES the secret-safe, cyan-[BL]-prefixed NS.Print
-- defined in core/Util.lua — after which every `local print = NS.Print` call site would render
-- AceConsole's green "|cff33ff99<msg>|r:" form (no tag, trailing colon) and lose secret-safety. The
-- embed never touches NS.Util.print, so restore the real printer from it (architecture-§2).
if NS.Util and NS.Util.print then NS.Print = NS.Util.print end

-- Bus-receiver factory. A module that CONSUMES Ka0s_BankLedger_* messages must register on its OWN
-- AceEvent target, never on the shared bus-as-self: CallbackHandler keys callbacks by
-- (message, target), so two consumers that share a target silently clobber each other — only the
-- last registrant of a given message ever receives it. Each call returns a fresh AceEvent-embedded
-- table (nil if AceEvent is unavailable); SendMessage on NS.bus still fans out to every target.
function NS.NewBusTarget()
  local AceEvent = LibStub and LibStub("AceEvent-3.0", true)
  if not AceEvent then return nil end
  local t = {}
  AceEvent:Embed(t)
  return t
end

-- NO LibSharedMedia REGISTRATION HERE ANY MORE. This used to open with
--   `LSM:Register("font", "JetBrains Mono", NS.Constants.FONT_MONO)`
-- against this addon's own copy of the face. LibKa0s-Media-1.0 owns that registration now and
-- makes it once, at file load, from core/MediaSetup.lua — see the note there. Two registrations
-- of ONE name against TWO paths is exactly the collision the library exists to end, and doing it
-- here as well would also be doing it LATER: OnInitialize runs after every file that names a
-- face at load time.
function addon:OnInitialize()
  NS:InitDB()
  -- The fade's config (FF-2, LibKa0s#98): the fader reads this profile's Window tab keys from here on.
  if NS.Util and NS.Util.RegisterFadeConfig then NS.Util.RegisterFadeConfig() end
  -- The skin the active profile names (core/SkinSetup.lua), right after the store exists: the
  -- owner registered at file load, before AceDB, and has worn Ka0s Default since. Before any page
  -- or window is built, so the first paint is already the profile's skin.
  if NS.ApplySkinChoice then NS.ApplySkinChoice() end
  if NS.Schema and NS.Schema.Register then NS.Schema:Register() end
  if NS.Slash and NS.Slash.Register then NS.Slash:Register() end
  -- Eager settings-category registration (options-ui-§1): the entry is present in the Blizzard
  -- options list from load, even though each panel BODY is built lazily on its first OnShow.
  if NS.Panel and NS.Panel.Register then NS.Panel:Register() end
end

-- ── THE LATCH, AND WHAT SURVIVES IT (slash-commands-§7) ────────────────────────────────────────
--
-- `addon:OnEnable` is now SETUP ONLY. The chat command, the dispatcher, the settings category and
-- the launcher registration come up on load in EITHER state, because the switch has to go both
-- ways: without them `/bl enable` does not exist and the player's only route back is the panel
-- they were trying not to open.
--
-- Everything that is a FEATURE — the capture events, the addon's own three registrations, the four
-- bus targets, the windows — comes up in `NS.StandUp` and goes away in `NS.StandDown`, and the
-- only thing that calls either is the latch in core/LifecycleSetup.lua.
function addon:OnEnable()
  -- The launcher (launcher-§1). SETUP, so it is registered in either state: the minimap button
  -- stays on the minimap and the broker row stays in the display while the addon is off, because
  -- the minimap button's visibility (`minimap.shown`, stored as LibDBIcon's `minimap.hide`) is a
  -- per-installation display preference (launcher-§3) and says nothing about whether the addon is
  -- running. What its clicks reach while disabled is the library's business (Launcher minor 4):
  -- the left click opens the settings panel either way, and the right-click menu grays every
  -- entry but Enabled.
  --
  -- AFTER OnInitialize, which is what makes it work at all: the descriptor answers
  -- `db.global.minimap` through a closure and NS:InitDB is what materializes it. Idempotent by
  -- the library's design.
  if NS.Launcher and NS.Launcher.Register then NS.Launcher:Register() end

  -- Take the `disabled` hold from the stored path. NOT a special case: it is the same call the
  -- checkbox and the two verbs make, and it is how the setting survives a /reload — the latch
  -- itself persists nothing.
  NS.SetDisabledHold(not NS.EnabledStored())
  -- A load in the disabled state IS a latch edge, but it fires while logging is off (the flag is
  -- session-only), so the library's [Lifecycle] line for it is gated off. The resulting STATE is
  -- held for the enable edge instead. Not when logging is already on: then the library's line
  -- landed, and this would be the second line for one edge.
  if NS.IsStoodDown() and not (NS.State and NS.State.debug) then
    local holds = NS.Lifecycle and NS.Lifecycle:Holds() or { NS.HOLD_DISABLED }
    NS.DebugAtEnable("State", "stood down at login (holds: %s)", table.concat(holds, ", "))
  end
  -- The latch is born believing the addon is UP and fires a callback only on an edge, so a load in
  -- the enabled state produces no edge and nothing would be registered. This is the bring-up for
  -- that case, and it is guarded on the hold set rather than on the stored path so it can never
  -- stand up an addon a hold is holding down.
  if not NS.IsStoodDown() then NS.StandUp(true) end
  -- No [Init] line here: the debug flag is session-only and off at login, so a boot-time summary
  -- would always be gated off and never render. It rides the DebugLog:SetEnabled seam instead,
  -- emitted when capture is actually enabled (debug-logging-§5/§8).
end

-- ── WHAT THE HOST ADDS TO THE LIFECYCLE'S TRACE (debug-logging-§8, diagnosis) ────────────────
--
-- THE EDGE LINE IS THE LIBRARY'S. Lifecycle minor 3 writes one `[Lifecycle] stood down: added
-- <key> (holds: <set>)` / `stood up: released <key> (holds: none)` line per edge, through the
-- descriptor's `debug` (core/LifecycleSetup.lua), before the callback below runs. This file used to
-- write its own `[State] stood down (holds: …)` / `stood up: …` line for the same edge; that would
-- now be the second line for one edge (debug-logging-§4, a host MUST NOT duplicate a library line),
-- so what is left here is only what the library cannot know:
--
--   * `[State] events: N registered, M unavailable[: names]` after each stand-up. NS.RegisterEvent-
--     Safely swallows a refused registration by design, and this line is where that caught error
--     reaches the log, once per stand-up rather than once per name. The load-time bring-up in
--     addon:OnEnable is not a latch edge and runs while logging is off, so it goes to the console's
--     at-enable queue as `events at login: …` and lands when the player turns logging on.
--   * `[State] login prune postponed` when a stand-down canceled an armed prune.
local function debugOn() return NS.State and NS.State.debug and NS.Debug end

local function traceEvents(atLogin)
  -- At login the line is a STATE line, built now (the counts are what login registered) and held
  -- by the queue until logging is on; on an edge it is an event, and built only behind the gate.
  if not (atLogin or debugOn()) then return end
  local rec = NS.EventRecord
  local refused = #rec.unavailable > 0 and (": " .. table.concat(rec.unavailable, ", ")) or ""
  local write = atLogin and NS.DebugAtEnable or NS.Debug
  write("State", atLogin and "events at login: %s registered, %s unavailable%s"
    or "events: %s registered, %s unavailable%s",
    tostring(#rec.registered), tostring(#rec.unavailable), refused)
end

local function tracePrunePostponed(prunePostponed)
  if prunePostponed and debugOn() then NS.Debug("State", "login prune postponed") end
end

--- Bring the FEATURES up, from the settings AS THEY ARE NOW.
---
--- Never from a snapshot taken on the way down (performance-§6): a setting can be changed while the
--- addon is disabled, and each module's Enable re-reads what it needs, so the rebuilt registration
--- set reflects the new value rather than the old one.
function NS.StandUp(atLogin)
  local self = NS.addon
  -- Through the one isolating helper (core/CoreSetup.lua), never a bare self:RegisterEvent: these
  -- three run BEFORE the module Enables below, so a raise here would abort all three of them.
  NS.RegisterEventSafely(self, "PLAYER_ENTERING_WORLD", "OnEnterWorld")
  -- The General visibility rule's two transitions (options-ui-§15). `Only in combat` and `Only
  -- out of combat` are answers that CHANGE without anything being clicked, so the setting is
  -- unhonored without these: a window opened out of combat would simply stay up through a pull.
  NS.RegisterEventSafely(self, "PLAYER_REGEN_DISABLED", "OnCombatChanged")
  NS.RegisterEventSafely(self, "PLAYER_REGEN_ENABLED", "OnCombatChanged")
  if NS.Ledger and NS.Ledger.Enable then NS.Ledger:Enable() end
  if NS.Browser and NS.Browser.Enable then NS.Browser:Enable() end
  -- Enabled independently of the Browser: the session window appears on a bank open whether or not
  -- the main ledger window has ever been built.
  if NS.SessionWindow and NS.SessionWindow.Enable then NS.SessionWindow:Enable() end
  -- A probe left active (`/bl debug probe start`, modules/Probe.lua) listens again: it records
  -- across logins and reloads until it is stopped.
  if NS.Probe and NS.Probe.Resume then NS.Probe:Resume() end
  traceEvents(atLogin)
end

-- ── THE STAND-DOWN (slash-commands-§7) ─────────────────────────────────────────────────────────
--
-- ONE teardown body, reached from two arms: the latch's `disabled` hold, and AceAddon's own
-- `OnDisable`. Two arms onto ONE body is not the parallel-lifecycle anti-pattern — two BODIES
-- would be, and that is what this addon used to have, because "disabled" tore nothing down at all.
--
-- Each module gates its Enable behind a private `_enabled` latch, so with nothing to release it a
-- stand-down then stand-up brings all four back inert — no error, no capture, no windows.
--
-- AceAddon does not do this for us. Its AceEvent embed unregisters what was registered on the ADDON
-- object, which is where the Ledger's capture events live, but every module's live-refresh
-- subscription sits on a private target handed out by NS.NewBusTarget() that AceAddon has never
-- seen and cannot reach. Releasing the latch alone would therefore have the next Enable stand a
-- SECOND target up beside a first that is still subscribed, and SessionWindow:OnEntryAdded appends
-- unconditionally (modules/SessionWindow.lua:162-165) — one moved stack, two rows. So the targets
-- go with the latch.
--
-- `_guildHooked` deliberately stays set. It is not part of this cycle: it records a `HookScript`
-- hook installed on GuildBankFrame's OnShow, which nothing here takes off again, so clearing it
-- would let the next stand-up hook the same frame a second time. The hook's own body is gated on
-- the stand-down (modules/Ledger.lua) — the sanctioned shape for a hook that cannot be undone.
local BUS_MODULES = { "Ledger", "Browser", "SessionWindow", "Insights" }

-- Every module that arms a debounce timer, and therefore has a handle to drop. Canceling at the
-- AceTimer level alone is not enough: each module remembers its own handle and refuses to schedule
-- while one is outstanding, so a handle left behind a stand-down is a debounce that never fires
-- again after the stand-up.
local TIMER_MODULES = { "Ledger", "Browser", "Insights", "Backfill", "Export" }

-- 1. EVERY TIMER. AceTimer's own cancel-all takes the handles, and each module drops the handle it
--    remembers so the next stand-up can schedule again. The retention prune's handle is the addon
--    object's own, so it is dropped here: the next PEW after a stand-up re-arms it.
local function cancelTimers(ad)
  if ad and ad.CancelAllTimers then ad:CancelAllTimers() end
  if NS.State then
    NS.State.cleanupPending, NS.State.pickerPending, NS.State.cleanupCombat = nil, nil, nil
  end
  -- The skin notice's combat retry (core/SkinSetup.lua): the cancel-all took its handle, and this
  -- drops the wait with it, so the notice can wait again after the stand-up (BLS-4).
  if NS.CancelSkinNotice then NS.CancelSkinNotice() end
  for _, name in ipairs(TIMER_MODULES) do
    local module = NS[name]
    if module and module.CancelPending then module:CancelPending() end
  end
end

-- 2. EVERY EVENT ON THE ADDON OBJECT — the three this file registers, and the Ledger's entire
--    bank/bag/mail/guild capture set, which is registered there too. UnregisterAllEvents rather
--    than a list to keep current: a list is what goes stale on the first event added to
--    modules/Ledger.lua, and this addon has exactly one AceEvent target of its own.
--    The event record goes with them: `/bl debug scan` on a disabled addon reports nothing bound,
--    and the next stand-up rebuilds it from what actually registers.
local function dropEvents(ad)
  if ad and ad.UnregisterAllEvents then ad:UnregisterAllEvents() end
  NS.EventRecord.registered, NS.EventRecord.unavailable = {}, {}
end

-- 3. THE CAPTURE GATE'S CACHED ANSWER, refreshed before the bus target that carries the refresh
--    is dropped below. The gate is a BELT behind unregistered events rather than the mechanism —
--    it is unreachable once step 2 has run — but a belt reading a cache from before the switch
--    was thrown is a belt that says "capture is on" about an addon that is off.
-- 3b. THE CAPTURE CONTEXT — the open context, its baseline, the settle window and the banking
--    session. Every path that normally clears them is an event step 2 just unregistered, so left
--    alone they outlive the switch and the stand-up diffs against a pre-disable baseline. Before
--    step 4, because SessionWindow's bus target must still be subscribed to hear
--    SessionChanged(false) and end the session. No flush: nothing moved at the moment of
--    disabling is captured.
local function dropCaptureState()
  local ledger = NS.Ledger
  if not ledger then return end
  if ledger.RefreshUpvalues then ledger:RefreshUpvalues() end
  if ledger.DropContext then ledger:DropContext() end
end

-- 4. THE FOUR PRIVATE BUS TARGETS, and the latches that would otherwise refuse to rebuild them.
local function dropBusTarget(module)
  local ev = module.__ev
  if ev then
    if ev.UnregisterAllMessages then ev:UnregisterAllMessages() end
    if ev.UnregisterAllEvents then ev:UnregisterAllEvents() end
    module.__ev = nil
  end
  module._enabled = nil
end

-- 5. THE WINDOWS. Hidden here, but held shut AT THE SOURCE — NS.Util.VisibilityAllows answers no
--    while the latch is down, and every Show in this addon consults it. Hiding imperatively and
--    stopping there is the other half of the draw gate: a hidden frame comes back on a combat
--    transition, a target swap or a settings change, and the addon is then visibly running while
--    it claims to be off.
local function hideWindows()
  -- The first-run skin picker is a frame this addon shows; it goes down unmarked (its pending
  -- preview put back, a held combat start dropped), so it comes back on the next stand-up's login
  -- or profile event while the profile has not seen it.
  if NS.HideSkinPicker then NS.HideSkinPicker() end
  if NS.Browser and NS.Browser.Hide then NS.Browser:Hide() end
  if NS.SessionWindow and NS.SessionWindow.Hide then NS.SessionWindow:Hide() end
end

--- Make the addon INERT. Every registration gone, every timer canceled, every window shut.
---
--- NOT a draw gate (anti-pattern #85). Nothing here sets a flag for a handler to consult: the
--- handlers are unregistered, so the client stops walking this addon's registration list, stops
--- building the argument frame and stops entering Lua — which is the cost the player was trying to
--- stop paying and the only part of it they cannot see.
---
--- WHAT IS NOT TORN DOWN, because it is SETUP and not a feature: the chat command registration, the
--- dispatcher and NS.COMMANDS; the settings category and the panel body with its own live-refresh
--- target; the AceDB handle, the single write seam and the profile callbacks; the launcher's
--- registration.
---
--- NO SECURE WORK IS DEFERRED HERE, and the absence is a fact about this addon rather than an
--- omission: it registers no state driver, writes no secure attribute and owns no protected frame,
--- so there is nothing that combat lockdown could refuse. That is also why it keeps NO event
--- registration at all while disabled — the PLAYER_REGEN_ENABLED a disabled addon is permitted to
--- keep exists to finish pending secure work, and there is none to finish.
---
--- The five steps below run in this order, each in its own helper above, after the simulator's stop:
--- a running simulation ends FIRST (Sim-1.0 host contract H6), while the capture context it armed is
--- still there for its guarded stop step to drop and before any event goes away.
function NS.StandDown()
  if NS.Sim then NS.Sim:Stop("standDown") end
  local ad = NS.addon
  -- Read before step 1 clears it: a login prune armed and then canceled here is deferred work that
  -- is not flushed until the next PLAYER_ENTERING_WORLD, and the stand-down line says so.
  local prunePostponed = NS.State and NS.State.cleanupPending ~= nil
  cancelTimers(ad)
  dropEvents(ad)
  -- The probe's own AceEvent target (modules/Probe.lua), which the addon object's
  -- UnregisterAllEvents above cannot reach. Its stored record keeps its active flag, so the next
  -- stand-up re-arms it.
  if NS.Probe and NS.Probe.Disarm then NS.Probe:Disarm() end
  dropCaptureState()
  for _, name in ipairs(BUS_MODULES) do
    if NS[name] then dropBusTarget(NS[name]) end
  end
  hideWindows()
  tracePrunePostponed(prunePostponed)
end

-- AceAddon's arm onto the same body. It can disable and re-enable an addon at any point in a
-- session, and when it does the addon must end up in exactly the state the latch would produce.
function addon:OnDisable()
  -- Not a latch edge, so the library writes no line for it; this one says which arm ran the body.
  if debugOn() then NS.Debug("State", "stood down: AceAddon OnDisable") end
  NS.StandDown()
end

-- Both combat edges take the same route: NS.Util.ApplyVisibility re-reads the rule and hides or
-- re-shows exactly the windows the rule itself took (core/State.lua's hiddenByVisibility). The edge
-- hands it the combat state from the EVENT, not InCombatLockdown(), which still reads false inside
-- PLAYER_REGEN_DISABLED's handler (events-frames-taint-§2, "The combat-start edge"; BLS-2).
--
-- The pull also ENDS test mode (options-ui-§15, standard v2.47.0): no sample ledger covers real data
-- in a fight. AceEvent hands the event name in, and only PLAYER_REGEN_DISABLED ends it. It goes first,
-- so the visibility pass sees the real dataset, and it goes through LT:SetTestMode(false), which never
-- opens a window and repaints the panel so the Test mode box unticks. One line says where it went.
--
-- The edge is traced when the addon REACTED to it (debug-logging-§8: an edge the addon does not react
-- to needs no line): a visibility pass that hid or re-showed a window, a combat-bound visibility rule
-- (whose answer this edge just changed, even with no window up to move), or test mode ended. Under
-- `always` with nothing to end, the pass is a no-op and a pull writes nothing. Test mode's own
-- `[Table] test mode off` line precedes this one and is not restated here.
local COMBAT_BOUND = { inCombat = true, outOfCombat = true }

local function visibilityMode()
  local s = (NS.db and NS.db.profile and NS.db.profile.settings) or {}
  return s.visibility or "always"
end

local function traceCombat(entering, hid, shown, endedTest)
  if not debugOn() then return end
  local mode = visibilityMode()
  if hid + shown == 0 and not endedTest and not COMBAT_BOUND[mode] then return end
  NS.Debug("Combat", "%s: visibility %s, hid %s, re-showed %s", entering and "entered" or "left",
    tostring(mode), tostring(hid), tostring(shown))
end

function addon:OnCombatChanged(event)
  local LT = NS.LedgerTable
  local entering = event == "PLAYER_REGEN_DISABLED"
  local endedTest = false
  if entering and LT and LT.IsTestMode and LT:IsTestMode() then
    LT:SetTestMode(false)
    NS.Print("test mode off \226\128\148 combat started.")
    endedTest = true
  end
  -- The pull ends a simulation too (BankLedger#24): Sim-1.0 prints its own stop line.
  if entering and NS.Sim then NS.Sim:Stop("combat") end
  local hid, shown = NS.Util.ApplyVisibility(entering)
  traceCombat(entering, hid, shown, endedTest)
  if not entering then self:ResumeCleanup() end
end

-- The login's retention pass (PruneOld, then the backfill) walks and rewrites the stored ledger, so
-- it never runs in combat (performance-§14, PL-R-BankLedger item 9): a timer that falls due in combat
-- marks the pass held and returns, and PLAYER_REGEN_ENABLED arms it again on a short timer, so the
-- walk never lands in the regen frame itself (performance-§13).
local CLEANUP_DELAY, CLEANUP_AFTER_COMBAT = 5, 1

local function runCleanup()
  local st = NS.State
  st.cleanupPending = nil
  if NS.IsStoodDown and NS.IsStoodDown() then return end
  if InCombatLockdown and InCombatLockdown() then
    st.cleanupCombat = true
    if debugOn() then NS.Debug("Prune", "login retention pass held: in combat") end
    return
  end
  st.cleanupDone = true
  if NS.Database and NS.Database.PruneOld then NS.Database:PruneOld() end
  -- After the prune, so it never resolves a row the prune is about to take (BankLedger#2).
  if NS.Backfill and NS.Backfill.Run then NS.Backfill:Run() end
end

--- Arm the held retention pass again once combat has ended (no-op when none is held).
function addon:ResumeCleanup()
  local st = NS.State
  if not (st and st.cleanupCombat) or st.cleanupDone or st.cleanupPending then return end
  if not self.ScheduleTimer then return end
  st.cleanupCombat = nil
  st.cleanupPending = self:ScheduleTimer(runCleanup, CLEANUP_AFTER_COMBAT)
end

-- Retention cleanup and the first-run skin picker's check run once per session, deferred off the
-- login/zone spike.
function addon:OnEnterWorld()
  local st = NS.State
  if not self.ScheduleTimer then return end
  -- The first-run skin picker (core/SkinSetup.lua), once per session, on a profile that has not
  -- closed it: two seconds in, off the login spike, on an AceTimer handle the stand-down cancels
  -- (and drops, so the next PLAYER_ENTERING_WORLD after a stand-up re-arms it). The stored skin was
  -- applied in OnInitialize; in combat it holds for PLAYER_REGEN_ENABLED.
  if not (st.pickerDone or st.pickerPending) then
    st.pickerPending = self:ScheduleTimer(function()
      st.pickerPending = nil
      st.pickerDone = true
      if NS.MaybeShowSkinPicker then NS.MaybeShowSkinPicker() end
    end, 2)
  end
  if st.cleanupDone or st.cleanupPending then return end
  -- An AceTimer handle, so NS.StandDown's CancelAllTimers cancels it (slash-commands-§7: every
  -- timer is canceled, not left armed to find a flag). StandDown also drops the handle, and the
  -- latch is set only when the prune actually runs, so a stand-down inside the five seconds
  -- POSTPONES the prune to the next PLAYER_ENTERING_WORLD rather than skipping it for the session.
  -- PruneOld writes SavedVariables, so the body still checks the latch as a belt behind the cancel.
  -- In combat when it falls due, the pass is held for PLAYER_REGEN_ENABLED (runCleanup, above).
  if st.cleanupCombat then return end
  st.cleanupPending = self:ScheduleTimer(runCleanup, CLEANUP_DELAY)
  -- Deferred work, held (debug-logging-§8). Its flush is PruneOld's own [Prune] line, which it
  -- writes on every run, retention off included; a stand-down inside the window says "postponed".
  if debugOn() then NS.Debug("Prune", "login retention pass armed: runs in 5s") end
end
