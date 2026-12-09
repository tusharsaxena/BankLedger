-- tests/test_ledger_settling.lua — WHEN a reconcile actually runs: registration resilience against
-- a retired event name, the debounce, the settle wait for halves that arrive seconds apart, and the
-- guarantee that the wait does not poll.
--
-- Peeled out of tests/test_ledger.lua, which had reached 1539 lines against layout-§1's 1500-line
-- cap. These four sections are one subject and nothing outside them reads their helpers — `reEnable`
-- and `listHas` are used by these cases alone and came across whole. Not one assertion changed.

local T = _G.BL_TEST
local NS = T.NS
local mocks = T.mocks
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse

local S = dofile("tests/ledger_support.lua")
local withContainers = S.withContainers
local BAG_ID, BANK_ID, WARBAND_ID = S.BAG_ID, S.BANK_ID, S.WARBAND_ID
-- The warband-lag repros below are Retail's alone: the Warband Bank is absent on WoW Forever.
local WARBAND_ONLY = T.WARBAND_ONLY

-- ── Event registration resilience ──────────────────────────────────────────────
-- The second fault behind "nothing is tracked": on modern retail RegisterEvent RAISES on a retired
-- event name, so a bare registration loop aborts and leaves every later event unbound. The addon
-- then hears one event and goes deaf, with no error unless script errors are switched on.

-- Unregisters the LEDGER'S events first, and only those. The kit (revision 17) raises for a name in
-- __badEvents where the client raises: from AceEvent's OnUsed, which runs only for an event's FIRST
-- registrant. The runner's own NS.Ledger:Enable() has already registered every capture event on
-- NS.addon, so a re-registration would not raise, and the retired-event cases would pass a build
-- that never refused anything. Clearing the Ledger's events makes each registration below a first
-- one again.
--
-- Not UnregisterAllEvents: that also strips the addon's own PLAYER_ENTERING_WORLD and PLAYER_REGEN_*
-- registrations from OnEnable, which nothing here re-registers, so every later case would run
-- against a deaf addon object. The record is ONE list for the whole addon now (NS.EventRecord, BL-06),
-- so the addon's own three names are skipped by name and kept in the record; everything else in it
-- is the Ledger's. Both lists are walked, because a refused registration that reached RegisterEvent
-- still leaves its callback behind (CallbackHandler stores it before OnUsed raises), and a leftover
-- would turn the next refusal of that name into a silent re-registration.
local OWN_EVENTS = {
  PLAYER_ENTERING_WORLD = true, PLAYER_REGEN_DISABLED = true, PLAYER_REGEN_ENABLED = true,
}

local function reEnable(badEvents)
  local rec = NS.EventRecord
  local kept = {}
  for _, list in ipairs({ rec.registered, rec.unavailable }) do
    for _, event in ipairs(list) do
      if OWN_EVENTS[event] then
        if list == rec.registered then kept[#kept + 1] = event end
      else
        NS.addon:UnregisterEvent(event)
      end
    end
  end
  rec.registered, rec.unavailable = kept, {}
  mocks.__badEvents = badEvents or {}
  NS.Ledger._enabled = nil
  NS.Ledger:Enable()
  mocks.__badEvents = {}
end

local function listHas(list, value)
  for _, v in ipairs(list) do if v == value then return true end end
  return false
end

-- The helper's own guard rail. reEnable used to clear EVERY event on NS.addon, which took the
-- addon's own OnEnable registrations with it and left each later case running against an addon
-- that no longer heard a zone change or a combat transition. The runner's lifecycle kick enables the
-- Ledger alone, so those registrations exist only once a case has run addon:OnEnable: the leak was
-- latent in today's suite order, and bit whichever case came after one. So the case arms them
-- itself, through the real OnEnable with the two window arms held off (the Ledger's own guard makes
-- its arm a no-op), and hands the build back as it found it. Asserted both ways: the registrations
-- are still recorded, and the kit's dispatch still reaches the method they name.
test("reEnable leaves the addon's own event registrations standing", function()
  local own = {
    PLAYER_ENTERING_WORLD = "OnEnterWorld",
    PLAYER_REGEN_DISABLED = "OnCombatChanged",
    PLAYER_REGEN_ENABLED  = "OnCombatChanged",
  }
  local before = {}
  for event in pairs(own) do before[event] = NS.addon.__events[event] end
  local browserEnable, sessionEnable = NS.Browser.Enable, NS.SessionWindow.Enable
  NS.Browser.Enable, NS.SessionWindow.Enable = nil, nil
  local armed, armErr = pcall(NS.addon.OnEnable, NS.addon)
  NS.Browser.Enable, NS.SessionWindow.Enable = browserEnable, sessionEnable
  assertTrue(armed, armErr)
  for event, method in pairs(own) do
    assertEqual(NS.addon.__events[event], method, event .. " was not registered before reEnable")
  end

  reEnable({ PLAYERBANKSLOTS_CHANGED = true })
  reEnable(nil)

  local survived = {}
  for event in pairs(own) do survived[event] = NS.addon.__events[event] end
  local original, calls = NS.addon.OnCombatChanged, 0
  NS.addon.OnCombatChanged = function() calls = calls + 1 end
  local ok, err = pcall(mocks.__fireEvent, "PLAYER_REGEN_DISABLED")
  NS.addon.OnCombatChanged = original
  for event in pairs(own) do
    if before[event] == nil then NS.addon:UnregisterEvent(event) end
  end

  assertTrue(ok, err)
  for event, method in pairs(own) do
    assertEqual(survived[event], method, event .. " did not survive reEnable")
  end
  assertEqual(calls, 1, "PLAYER_REGEN_DISABLED no longer reaches the addon after reEnable")
end)

test("Ledger:Enable registers every event on a build that has them all", function()
  reEnable(nil)
  assertEqual(#NS.EventRecord.unavailable, 0, "nothing rejected")
  assertTrue(listHas(NS.EventRecord.registered, "BAG_UPDATE_DELAYED"))
  assertTrue(listHas(NS.EventRecord.registered, "BANKFRAME_OPENED"))
end)

test("Ledger:Enable survives a retired event and still binds the rest", function()
  -- The regression, in its general form: Blizzard retires an event name the addon still asks for,
  -- and modern retail RAISES on the unknown name instead of ignoring it. Before this fix that abort
  -- took the rest of the loop with it — BAG_UPDATE_DELAYED never bound, so no bag change ever
  -- reached Reconcile and not one movement was recorded. (The original offender was the reagent
  -- bank's own event, retired with the reagent bank itself; any name can be next.)
  reEnable({ PLAYERBANKSLOTS_CHANGED = true })
  assertTrue(listHas(NS.EventRecord.unavailable, "PLAYERBANKSLOTS_CHANGED"),
    "the retired event is recorded, not fatal")
  assertTrue(listHas(NS.EventRecord.registered, "BAG_UPDATE_DELAYED"),
    "the event capture actually depends on still bound")
end)

test("Ledger:Enable binds the capture events even when several are retired", function()
  reEnable({
    PLAYERBANKSLOTS_CHANGED = true,
    GUILDBANKBAGSLOTS_CHANGED = true,
    BANKFRAME_CLOSED = true,
  })
  assertEqual(#NS.EventRecord.unavailable, 3)
  assertTrue(listHas(NS.EventRecord.registered, "BAG_UPDATE_DELAYED"))
  assertTrue(listHas(NS.EventRecord.registered, "PLAYER_MONEY"))
  assertTrue(listHas(NS.EventRecord.registered, "BANKFRAME_OPENED"))
end)

test("Ledger:Enable never lets a rejected open event silence the others", function()
  -- Re-pinned from GUILDBANKFRAME_OPENED (BL-07): that name is no longer asked for at all, so the
  -- open event that still ships stands in for it.
  reEnable({ BANKFRAME_OPENED = true })
  assertTrue(listHas(NS.EventRecord.unavailable, "BANKFRAME_OPENED"))
  assertTrue(listHas(NS.EventRecord.registered, "BANKFRAME_CLOSED"))
  assertTrue(listHas(NS.EventRecord.registered, "BAG_UPDATE_DELAYED"))
end)

test("Ledger:Enable registers no GUILDBANKFRAME_* event", function()
  -- Both names register without complaint and never fire on 12.0.7; the guild bank's open and close
  -- are GuildBankFrame's OnShow/OnHide hooks. Asking for them only inflated /bl debug scan.
  reEnable(nil)
  assertFalse(listHas(NS.EventRecord.registered, "GUILDBANKFRAME_OPENED"))
  assertFalse(listHas(NS.EventRecord.registered, "GUILDBANKFRAME_CLOSED"))
end)

test("NS.RegisterEventSafely reports whether the binding took", function()
  mocks.__badEvents = { NONESUCH_EVENT = true }
  assertTrue(NS.RegisterEventSafely(NS.addon, "BAG_UPDATE_DELAYED", function() end))
  assertFalse(NS.RegisterEventSafely(NS.addon, "NONESUCH_EVENT", function() end))
  mocks.__badEvents = {}
  assertTrue(listHas(NS.EventRecord.registered, "BAG_UPDATE_DELAYED"), "the bound name is recorded")
  assertTrue(listHas(NS.EventRecord.unavailable, "NONESUCH_EVENT"), "the refused name is recorded")
  reEnable(nil)
end)

test("Ledger:Diagnose names the events this build rejected", function()
  reEnable({ PLAYERBANKSLOTS_CHANGED = true })
  local text = table.concat(NS.Ledger:Diagnose(), "\n")
  assertTrue(text:find("events UNAVAILABLE (1)", 1, true) ~= nil)
  assertTrue(text:find("PLAYERBANKSLOTS_CHANGED", 1, true) ~= nil)
  reEnable(nil)
end)

-- ── Debounced reconcile ────────────────────────────────────────────────────────
-- The third fault behind "warband movements are never recorded": one deposit reports itself through
-- several events that do NOT arrive together. Reconciling per event split a single movement across
-- two passes — the first saw bags -1 with the store unchanged, the second saw store +1 with the bags
-- unchanged — and the "both sides must change" rule correctly rejected both halves.

test("Ledger:ScheduleReconcile coalesces a burst of events into ONE pass", function()
  withContainers({
    [BAG_ID]     = { slots = 1, [1] = { itemID = 171276, count = 1 } },
    [WARBAND_ID] = { slots = 1 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__timers = {}
    NS.Ledger:ScheduleReconcile()
    NS.Ledger:ScheduleReconcile()
    NS.Ledger:ScheduleReconcile()
    assertEqual(mocks.__fireTimers(), 1, "three events, one reconcile pass")
  end)
end)

test("Ledger: a movement whose halves arrive in separate events is still recorded", function()
  -- The exact live repro: BAG_UPDATE_DELAYED lands with the bags already changed while the warband
  -- tabs are still stale, and the warband update follows on its own beat. Both must land in one pass.
  local before = NS.Database:Count()
  withContainers({
    [BAG_ID]     = { slots = 1, [1] = { itemID = 171276, count = 6 } },
    [WARBAND_ID] = { slots = 1 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__timers = {}

    -- Event 1: the bags have dropped the stack; the warband tab has not caught up yet.
    mocks.__containers[BAG_ID][1] = nil
    NS.Ledger:ScheduleReconcile()

    -- Event 2, moments later: the warband tab now shows it.
    mocks.__containers[WARBAND_ID][1] = { itemID = 171276, count = 6 }
    NS.Ledger:ScheduleReconcile()

    mocks.__fireTimers()
    assertEqual(NS.Database:Count(), before + 1, "one warband row, not zero")
    local e = NS.Database:Ledger()[NS.Database:Count()]
    assertEqual(e.store, "WARBAND_BANK")
    assertEqual(e.direction, "DEPOSIT")
    assertEqual(e.quantity, 6)
  end)
  NS.Database:Delete(function(e) return e.itemID == 171276 end)
  assertEqual(NS.Database:Count(), before)
end, WARBAND_ONLY)

test("Ledger: a withdrawal whose halves arrive separately is also recorded", function()
  local before = NS.Database:Count()
  withContainers({
    [BAG_ID]     = { slots = 1 },
    [WARBAND_ID] = { slots = 1, [1] = { itemID = 171276, count = 2 } },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__timers = {}
    mocks.__containers[WARBAND_ID][1] = nil
    NS.Ledger:ScheduleReconcile()
    mocks.__containers[BAG_ID][1] = { itemID = 171276, count = 2 }
    NS.Ledger:ScheduleReconcile()
    mocks.__fireTimers()
    assertEqual(NS.Database:Ledger()[NS.Database:Count()].direction, "WITHDRAW")
  end)
  NS.Database:Delete(function(e) return e.itemID == 171276 end)
  assertEqual(NS.Database:Count(), before)
end, WARBAND_ONLY)

test("Ledger: two separate actions stay two separate rows", function()
  -- Debouncing must group by user action, not merge everything: a second deposit after the first
  -- pass has settled is its own movement.
  local before = NS.Database:Count()
  withContainers({
    [BAG_ID]  = { slots = 2, [1] = { itemID = 171276, count = 1 },
                             [2] = { itemID = 2589, count = 1 } },
    [BANK_ID] = { slots = 2 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__timers = {}
    mocks.__containers[BAG_ID][1] = nil
    mocks.__containers[BANK_ID][1] = { itemID = 171276, count = 1 }
    NS.Ledger:ScheduleReconcile()
    mocks.__fireTimers()

    mocks.__containers[BAG_ID][2] = nil
    mocks.__containers[BANK_ID][2] = { itemID = 2589, count = 1 }
    NS.Ledger:ScheduleReconcile()
    mocks.__fireTimers()
    assertEqual(NS.Database:Count(), before + 2)
  end)
  NS.Database:Delete(function(e) return e.itemID == 171276 or e.itemID == 2589 end)
  assertEqual(NS.Database:Count(), before)
end)

test("Ledger:ScheduleReconcile does nothing when no frame is open", function()
  NS.Ledger:CancelPendingReconcile()
  NS.State.openContext, NS.State.lastSnapshot = nil, nil
  mocks.__timers = {}
  NS.Ledger:ScheduleReconcile()
  assertEqual(#mocks.__timers, 0, "no timer armed outside a bank")
end)

test("Ledger:CloseContext runs the pending pass instead of waiting out the debounce", function()
  local before = NS.Database:Count()
  withContainers({
    [BAG_ID]  = { slots = 1, [1] = { itemID = 171276, count = 1 } },
    [BANK_ID] = { slots = 1 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__timers = {}
    mocks.__containers[BAG_ID][1] = nil
    mocks.__containers[BANK_ID][1] = { itemID = 171276, count = 1 }
    NS.Ledger:ScheduleReconcile()
    NS.Ledger:CloseContext()   -- the frame closes before the timer would have fired
    assertEqual(NS.Database:Count(), before + 1, "the in-flight movement was not lost")
    assertEqual(mocks.__fireTimers(), 0, "and the pending timer was canceled, not left to double-fire")
  end)
  NS.Database:Delete(function(e) return e.itemID == 171276 end)
end)

-- ── Settling: halves that arrive SECONDS apart ─────────────────────────────────
-- Debouncing groups events that arrive together. It cannot help when the two sides of one movement
-- are a server round-trip apart — the live warband bank took over a second. So the baseline is held
-- whenever a pass sees a one-sided change, instead of advancing past a transaction still in flight.

test("Ledger.SnapshotsDiffer spots a change on any side", function()
  local base = { bags = { [1] = 1 }, stores = { BANK = { [2] = 1 } }, money = 5 }
  assertFalse(NS.Ledger.SnapshotsDiffer(base, base), "identical")
  assertTrue(NS.Ledger.SnapshotsDiffer(base,
    { bags = {}, stores = { BANK = { [2] = 1 } }, money = 5 }), "bags changed")
  assertTrue(NS.Ledger.SnapshotsDiffer(base,
    { bags = { [1] = 1 }, stores = { BANK = {} }, money = 5 }), "a store changed")
  assertTrue(NS.Ledger.SnapshotsDiffer(base,
    { bags = { [1] = 1 }, stores = { BANK = { [2] = 1 } }, money = 9 }), "money changed")
end)

test("Ledger.HeldBaseline holds exactly the ids that changed on any side and did not settle", function()
  -- red under: an idChanged that misses a change in a store only one snapshot carries, or reads an
  -- absent count as anything but 0, or a held baseline that keeps a settled or unchanged id back.
  local HB = NS.Ledger.HeldBaseline
  local before = { bags = { [1] = 2, [3] = 1 }, stores = { BANK = { [4] = 5 }, GONE = { [6] = 1 } }, money = 7 }
  local after = { bags = { [1] = 2, [3] = 4 }, stores = { BANK = { [4] = 5 }, NEW = { [8] = 2 } }, money = 7 }
  assertEqual(HB(before, before, { items = {} }), nil, "nothing changed: nothing held")
  assertEqual(HB(before, after, { items = {} }), before, "nothing settled: before itself is held")
  local held = HB(before, after, { items = { [3] = true } })
  assertTrue(held ~= nil and held ~= before, "a partial settle builds a merged baseline")
  assertEqual(held.bags[3], 4, "the settled bag id advances to after's count")
  assertEqual(held.bags[1], 2, "an unchanged bag id keeps its count")
  assertEqual(held.stores.BANK[4], 5, "an unchanged store id keeps its count")
  assertEqual(held.stores.NEW[8], nil, "an id only after's new store carries is held back to before's (absent) count")
  assertEqual(held.stores.GONE, nil, "a store only before carried is not restored")
  assertEqual(held.money, 7, "the unchanged purse is not held")
  assertEqual(HB({ bags = {}, stores = { BANK = {} } }, { bags = {}, stores = { BANK = { [9] = 0 } } },
    { items = {} }), nil, "an absent id and a zero count are the same count")
end)

test("Ledger: a movement whose halves are SECONDS apart is still recorded", function()
  -- The live repro that debouncing alone could not reach: the bags update, a whole second passes
  -- with several reconcile passes in between, and only then does the warband tab catch up.
  local before = NS.Database:Count()
  withContainers({
    [BAG_ID]     = { slots = 1, [1] = { itemID = 171276, count = 9 } },
    [WARBAND_ID] = { slots = 1 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")

    -- The bags drop the stack. Several passes fire while the warband tab is still stale.
    mocks.__containers[BAG_ID][1] = nil
    NS.Ledger:Reconcile()
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before, "nothing recorded yet — only one side has moved")

    -- A second later the warband tab reflects it.
    mocks.__now = mocks.__now + 1
    mocks.__containers[WARBAND_ID][1] = { itemID = 171276, count = 9 }
    NS.Ledger:Reconcile()

    assertEqual(NS.Database:Count(), before + 1, "the held baseline still saw the bags half")
    local e = NS.Database:Ledger()[NS.Database:Count()]
    assertEqual(e.store, "WARBAND_BANK")
    assertEqual(e.direction, "DEPOSIT")
    assertEqual(e.quantity, 9)
  end)
  NS.Database:Delete(function(e) return e.itemID == 171276 end)
  assertEqual(NS.Database:Count(), before)
end, WARBAND_ONLY)

-- Money end-to-end, through the real reconcile path. The Diff tests prove the rule; these two prove
-- the rule survives the settle machinery, which is where a corroborated movement could still be
-- lost (the store's balance lands a pass later than the purse).

test("Ledger: gold spent at the bank window is not recorded as a warband deposit", function()
  -- F-001, end to end: buying a bank tab. The purse falls by 1000g and the warband bank receives
  -- nothing. Before C-001 this wrote a permanent "1000g deposited to the Warband Bank" row.
  local before = NS.Database:Count()
  local savedMoney, savedWarband = mocks.__money, mocks.__warbandMoney
  withContainers({ [BAG_ID] = { slots = 1 }, [WARBAND_ID] = { slots = 1 } }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__money = mocks.__money - 10000000
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before, "the purse moved alone — nothing is provable")

    -- And it must not sit in the held baseline waiting to pair with something later either.
    mocks.__now = mocks.__now + NS.Ledger.SETTLE_TIMEOUT_SECONDS + 1
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before, "still no phantom row after the baseline re-anchors")
  end)
  mocks.__money, mocks.__warbandMoney = savedMoney, savedWarband
end)

test("Ledger: a real gold deposit still records when the store balance lands a pass later", function()
  -- The corroboration must not cost real rows. The purse updates on PLAYER_MONEY; the store's own
  -- balance can lag. The held baseline is what carries the purse half across to the pass that sees
  -- the other half — the same mechanism the item path already relies on.
  local before = NS.Database:Count()
  local savedMoney, savedWarband = mocks.__money, mocks.__warbandMoney
  withContainers({ [BAG_ID] = { slots = 1 }, [WARBAND_ID] = { slots = 1 } }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__money = mocks.__money - 500000
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before, "nothing recorded yet — the balance has not landed")

    mocks.__now = mocks.__now + 1
    mocks.__warbandMoney = mocks.__warbandMoney + 500000
    NS.Ledger:Reconcile()

    assertEqual(NS.Database:Count(), before + 1, "the held baseline still saw the purse half")
    local e = NS.Database:Ledger()[NS.Database:Count()]
    assertEqual(e.kind, "MONEY")
    assertEqual(e.store, "WARBAND_BANK")
    assertEqual(e.direction, "DEPOSIT")
    assertEqual(e.quantity, 500000)
  end)
  mocks.__money, mocks.__warbandMoney = savedMoney, savedWarband
  NS.Database:Delete(function(e) return e.kind == "MONEY" and e.quantity == 500000 end)
  assertEqual(NS.Database:Count(), before)
end, WARBAND_ONLY)

-- ── The settle wait through the stores both clients have (BL-REV; clients-§6) ─────
-- The warband repros above skip on WoW Forever, so the held baseline is driven here through the
-- character bank and the guild bank, the stores WoW Forever actually has. Every case runs on both
-- kit profiles.

-- The newest row, asserted field by field.
local function assertLastRow(store, direction, quantity, kind)
  local e = NS.Database:Ledger()[NS.Database:Count()]
  assertEqual(e.store, store)
  assertEqual(e.direction, direction)
  assertEqual(e.quantity, quantity)
  if kind then assertEqual(e.kind, kind) end
end

test("Ledger: a character-bank deposit whose halves arrive in separate events is recorded", function()
  local before = NS.Database:Count()
  withContainers({
    [BAG_ID]  = { slots = 1, [1] = { itemID = 171276, count = 6 } },
    [BANK_ID] = { slots = 1 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__timers = {}
    mocks.__containers[BAG_ID][1] = nil
    NS.Ledger:ScheduleReconcile()
    mocks.__containers[BANK_ID][1] = { itemID = 171276, count = 6 }
    NS.Ledger:ScheduleReconcile()
    mocks.__fireTimers()
    assertEqual(NS.Database:Count(), before + 1, "one character-bank row")
    assertLastRow("BANK", "DEPOSIT", 6)
  end)
  NS.Database:Delete(function(e) return e.itemID == 171276 end)
end)

test("Ledger: a character-bank withdrawal whose halves arrive separately is recorded", function()
  local before = NS.Database:Count()
  withContainers({
    [BAG_ID]  = { slots = 1 },
    [BANK_ID] = { slots = 1, [1] = { itemID = 171276, count = 2 } },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__timers = {}
    mocks.__containers[BANK_ID][1] = nil
    NS.Ledger:ScheduleReconcile()
    mocks.__containers[BAG_ID][1] = { itemID = 171276, count = 2 }
    NS.Ledger:ScheduleReconcile()
    mocks.__fireTimers()
    assertEqual(NS.Database:Count(), before + 1)
    assertLastRow("BANK", "WITHDRAW", 2)
  end)
  NS.Database:Delete(function(e) return e.itemID == 171276 end)
end)

test("Ledger: a character-bank deposit whose halves are SECONDS apart is recorded", function()
  local before = NS.Database:Count()
  withContainers({
    [BAG_ID]  = { slots = 1, [1] = { itemID = 171276, count = 9 } },
    [BANK_ID] = { slots = 1 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__containers[BAG_ID][1] = nil
    NS.Ledger:Reconcile()
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before, "only one side has moved")
    mocks.__now = mocks.__now + 1
    mocks.__containers[BANK_ID][1] = { itemID = 171276, count = 9 }
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before + 1, "the held baseline still saw the bags half")
    assertLastRow("BANK", "DEPOSIT", 9)
  end)
  NS.Database:Delete(function(e) return e.itemID == 171276 end)
end)

test("Ledger: a guild-bank gold deposit records when the vault's balance lands a pass later", function()
  -- WoW Forever's only coin store. The purse falls on PLAYER_MONEY; GetGuildBankMoney catches up a
  -- pass later, and the held baseline carries the purse half across to it.
  local before = NS.Database:Count()
  local savedMoney, savedVault, savedTabs = mocks.__money, mocks.__guildBankMoney, mocks.__guildTabs
  local savedVisible = mocks.__guildVisible
  mocks.__guildTabs, mocks.__guildQueried, mocks.__guildVisible = { [1] = {} }, {}, true
  local ok, err = pcall(withContainers, { [BAG_ID] = { slots = 1 } }, function()
    NS.Ledger:OpenContext("GUILD_BANK")
    mocks.__money = mocks.__money - 500000
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before, "the vault's balance has not landed")
    mocks.__now = mocks.__now + 1
    mocks.__guildBankMoney = mocks.__guildBankMoney + 500000
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before + 1, "the held baseline still saw the purse half")
    assertLastRow("GUILD_BANK", "DEPOSIT", 500000, "MONEY")
  end)
  mocks.__money, mocks.__guildBankMoney, mocks.__guildTabs = savedMoney, savedVault, savedTabs
  mocks.__guildVisible = savedVisible
  NS.Database:Delete(function(e) return e.kind == "MONEY" and e.quantity == 500000 end)
  if not ok then error(err, 0) end
end)

test("Ledger: a one-sided change that never completes re-anchors after the timeout", function()
  -- Loot landing in the bags while the bank is open never balances. The baseline must not stay
  -- pinned for the rest of the session, or a stale delta would eventually pair with something
  -- unrelated and invent a movement.
  local before = NS.Database:Count()
  withContainers({
    [BAG_ID]  = { slots = 1 },
    [BANK_ID] = { slots = 1 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__containers[BAG_ID][1] = { itemID = 19019, count = 1 }   -- looted, not withdrawn
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before, "not a movement")

    mocks.__now = mocks.__now + NS.Ledger.SETTLE_TIMEOUT_SECONDS + 1
    NS.Ledger:Reconcile()

    -- The baseline has re-anchored, so the loot is now part of the accepted state.
    assertFalse(NS.Ledger.SnapshotsDiffer(NS.State.lastSnapshot,
      NS.Ledger:Snapshot("BANK_FRAME")), "baseline caught up")
    assertEqual(NS.Database:Count(), before, "and still no phantom row")
  end)
end)

-- ── Overlapping movements: the held baseline settles per item, not wholesale (BLS-1) ──
-- One completed movement must not advance the WHOLE baseline: another item's lagged half is still
-- in flight, and advancing past it leaves only the late half for the next pass, a one-sided change
-- the diff rightly refuses. The row is lost for good.
-- red under: wholesale baseline advance (settleBaseline taking `after` whenever found > 0)

-- Item A (171276 x9) leaves the bags and its store half lags; meanwhile item B (2589 x5) moves
-- bags -> store in one pass; then A lands. Two rows, not one.
local function overlappingItemMoves(storeID, storeName)
  local before = NS.Database:Count()
  withContainers({
    [BAG_ID]  = { slots = 2, [1] = { itemID = 171276, count = 9 }, [2] = { itemID = 2589, count = 5 } },
    [storeID] = { slots = 2 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__containers[BAG_ID][1] = nil
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before, "A's store half has not landed")

    mocks.__now = mocks.__now + 1
    mocks.__containers[BAG_ID][2] = nil
    mocks.__containers[storeID][2] = { itemID = 2589, count = 5 }
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before + 1, "B's completed move is recorded")

    mocks.__now = mocks.__now + 1
    mocks.__containers[storeID][1] = { itemID = 171276, count = 9 }
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before + 2, "A's lagged half survived B's settle")
    assertLastRow(storeName, "DEPOSIT", 9)
  end)
  NS.Database:Delete(function(e) return e.itemID == 171276 or e.itemID == 2589 end)
  assertEqual(NS.Database:Count(), before)
end

test("Ledger: a completed move does not wipe another item's lagged warband half", function()
  overlappingItemMoves(WARBAND_ID, "WARBAND_BANK")
end, WARBAND_ONLY)

test("Ledger: a completed move does not wipe another item's lagged character-bank half", function()
  overlappingItemMoves(BANK_ID, "BANK")
end)

test("Ledger: a completed item move does not wipe a lagged gold half", function()
  local before = NS.Database:Count()
  local savedMoney, savedWarband = mocks.__money, mocks.__warbandMoney
  withContainers({
    [BAG_ID]     = { slots = 1, [1] = { itemID = 2589, count = 5 } },
    [WARBAND_ID] = { slots = 1 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__money = mocks.__money - 500000
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before, "the vault's balance has not landed")

    mocks.__now = mocks.__now + 1
    mocks.__containers[BAG_ID][1] = nil
    mocks.__containers[WARBAND_ID][1] = { itemID = 2589, count = 5 }
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before + 1, "the item move is recorded")

    mocks.__now = mocks.__now + 1
    mocks.__warbandMoney = mocks.__warbandMoney + 500000
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before + 2, "the purse half survived the item's settle")
    assertLastRow("WARBAND_BANK", "DEPOSIT", 500000, "MONEY")
  end)
  mocks.__money, mocks.__warbandMoney = savedMoney, savedWarband
  NS.Database:Delete(function(e)
    return e.itemID == 2589 or (e.kind == "MONEY" and e.quantity == 500000)
  end)
  assertEqual(NS.Database:Count(), before)
end, WARBAND_ONLY)

test("Ledger: a re-anchored loot does not pair with a later unrelated deposit", function()
  local before = NS.Database:Count()
  withContainers({
    [BAG_ID]  = { slots = 2, [1] = { itemID = 2589, count = 1 } },
    [BANK_ID] = { slots = 2 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    -- Loot arrives in the bags and never balances; let it time out.
    mocks.__containers[BAG_ID][2] = { itemID = 19019, count = 1 }
    NS.Ledger:Reconcile()
    mocks.__now = mocks.__now + NS.Ledger.SETTLE_TIMEOUT_SECONDS + 1
    NS.Ledger:Reconcile()

    -- Now genuinely deposit the OTHER item.
    mocks.__containers[BAG_ID][1] = nil
    mocks.__containers[BANK_ID][1] = { itemID = 2589, count = 1 }
    NS.Ledger:Reconcile()

    assertEqual(NS.Database:Count(), before + 1, "exactly one row, for the real deposit")
    assertEqual(NS.Database:Ledger()[NS.Database:Count()].itemID, 2589)
  end)
  NS.Database:Delete(function(e) return e.itemID == 2589 end)
  assertEqual(NS.Database:Count(), before)
end)

test("Ledger: an unchanged world advances the baseline without waiting", function()
  withContainers({ [BAG_ID] = { slots = 1 }, [BANK_ID] = { slots = 1 } }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    NS.Ledger:Reconcile()
    assertEqual(NS.Ledger._settleSince, nil, "nothing in flight, nothing to wait for")
  end)
end)

test("Ledger: a completed movement clears the settle wait", function()
  withContainers({
    [BAG_ID]  = { slots = 1, [1] = { itemID = 171276, count = 1 } },
    [BANK_ID] = { slots = 1 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__containers[BAG_ID][1] = nil
    NS.Ledger:Reconcile()                       -- one-sided: starts waiting
    assertTrue(NS.Ledger._settleSince ~= nil, "waiting for the other half")
    mocks.__containers[BANK_ID][1] = { itemID = 171276, count = 1 }
    NS.Ledger:Reconcile()                       -- completes
    assertEqual(NS.Ledger._settleSince, nil, "wait cleared")
  end)
  NS.Database:Delete(function(e) return e.itemID == 171276 end)
end)

-- BL-11: a movement the capture gate refuses (the blacklist here; equally a quality threshold, an
-- uncached item under one, an excluded store or a Track toggle) has BOTH halves, so nothing is in
-- flight and it settles at once. It used to read as "nothing recorded, world changed": the baseline
-- was held as a one-sided change for the whole settle window, which also closed the simulator's
-- gate for ~6 s on a step that moved such an item (the owner's stall, 2026-10-23).
test("Ledger: a movement the capture gate refuses settles without waiting", function()
  local before = NS.Database:Count()
  NS.Filters:AddBlacklist(171276)
  local ok, err = pcall(withContainers, {
    [BAG_ID]  = { slots = 1, [1] = { itemID = 171276, count = 1 } },
    [BANK_ID] = { slots = 1 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__timers = {}
    mocks.__containers[BAG_ID][1] = nil
    mocks.__containers[BANK_ID][1] = { itemID = 171276, count = 1 }
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before, "the blacklisted deposit is not recorded")
    assertEqual(NS.Ledger._settleSince, nil, "a refused movement is complete: no hold")
    assertEqual(#mocks.__timers, 0, "and no settle deadline armed")
    assertFalse(NS.Ledger.SnapshotsDiffer(NS.State.lastSnapshot, NS.Ledger:Snapshot("BANK_FRAME")),
      "the baseline advanced past it")
  end)
  NS.Filters:RemoveBlacklist(171276)
  NS.Ledger:CancelPendingReconcile()
  NS.Ledger._settleSince = nil
  if not ok then error(err, 0) end
end)

-- ── The settle wait must not poll ──────────────────────────────────────────────
-- Deleting an item with the bank open is a one-sided change that will never balance. Waiting it out
-- is correct; rescanning every half-second for the whole window is not — each pass walks the bags,
-- six bank tabs and five warband tabs. The other half of a real movement always arrives with an
-- event, so the timer is a give-up deadline rather than a poll.

test("Ledger: a deletion writes no row and arms ONE deadline, not a poll", function()
  local before = NS.Database:Count()
  withContainers({
    [BAG_ID]  = { slots = 1, [1] = { itemID = 19019, count = 1 } },
    [BANK_ID] = { slots = 1 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__timers = {}
    mocks.__containers[BAG_ID][1] = nil          -- deleted, not deposited
    NS.Ledger:Reconcile()
    assertEqual(NS.Database:Count(), before, "a deletion is not a movement")
    assertEqual(#mocks.__timers, 1, "one deadline armed")
  end)
end)

test("Ledger: the deadline is armed for the REMAINING window, not a fixed retry", function()
  withContainers({
    [BAG_ID]  = { slots = 1, [1] = { itemID = 19019, count = 1 } },
    [BANK_ID] = { slots = 1 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__timers = {}
    mocks.__containers[BAG_ID][1] = nil
    NS.Ledger:Reconcile()
    assertEqual(mocks.__timers[1].delay, NS.Ledger.SETTLE_TIMEOUT_SECONDS,
      "the first wait covers the whole window")

    -- An event arrives partway through and re-checks; the deadline must survive, shortened.
    mocks.__now = mocks.__now + 4
    mocks.__timers = {}
    NS.Ledger:Reconcile()
    assertEqual(mocks.__timers[1].delay, NS.Ledger.SETTLE_TIMEOUT_SECONDS - 4,
      "re-armed on what is left, so the deadline cannot be pushed out forever")
  end)
end)

test("Ledger: the deadline never schedules a near-zero timer", function()
  withContainers({
    [BAG_ID]  = { slots = 1, [1] = { itemID = 19019, count = 1 } },
    [BANK_ID] = { slots = 1 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__containers[BAG_ID][1] = nil
    NS.Ledger:Reconcile()
    mocks.__now = mocks.__now + NS.Ledger.SETTLE_TIMEOUT_SECONDS - 0.1
    mocks.__timers = {}
    NS.Ledger:Reconcile()
    assertTrue(mocks.__timers[1].delay >= NS.Ledger.SETTLE_MIN_RECHECK_SECONDS,
      "floored, got " .. tostring(mocks.__timers[1].delay))
  end)
end)

test("Ledger: firing the deadline re-anchors and stops waiting", function()
  local before = NS.Database:Count()
  withContainers({
    [BAG_ID]  = { slots = 1, [1] = { itemID = 19019, count = 1 } },
    [BANK_ID] = { slots = 1 },
  }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__timers = {}
    mocks.__containers[BAG_ID][1] = nil
    NS.Ledger:Reconcile()

    mocks.__now = mocks.__now + NS.Ledger.SETTLE_TIMEOUT_SECONDS
    mocks.__fireTimers()

    assertEqual(NS.Ledger._settleSince, nil, "no longer waiting")
    assertEqual(NS.Database:Count(), before, "and still no phantom row")
    assertEqual(#mocks.__timers, 0, "nothing left armed")
  end)
end)
