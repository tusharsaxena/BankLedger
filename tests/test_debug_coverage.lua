-- tests/test_debug_coverage.lua — WHAT THE DEBUG CONSOLE SAYS (debug-logging-§8 and §9).
--
-- The other suites pin that the sink is gated, formatted and secret-safe. This one pins its
-- CONTENT: the lines a support read of a pasted log needs to reconstruct what happened, and the
-- silence a repeating path owes the 3000-line buffer when nothing it reports has changed.
--
-- Two kinds of case:
--
--   * DIAGNOSIS LINES (§8). The state edges the addon reacts to (the stand-down and stand-up, the
--     combat edges), deferred work held and flushed (the settle hold, the login prune), refusals
--     that name their guard (a window show, a test-mode start, a guild frame showing over an armed
--     bank), and the dependency tail of the [Init] line. Each case says what it is red under.
--   * QUIET STEADY STATE (§9). A reconcile pass that changes nothing writes nothing, however many
--     times the bank's events drive it. Asserted on the whole buffer, not on a count of lines: the
--     console folds a repeat into `(xN)` on the line before, and a folded repeat is still a line
--     the rule forbids.

local T = _G.BL_TEST
local NS = T.NS
local mocks = T.mocks
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse

local LS = dofile("tests/ledger_support.lua")
local withContainers = LS.withContainers
local BAG_ID, BANK_ID = LS.BAG_ID, LS.BANK_ID

local S = NS.Schema
local ENABLED_PATH = "settings.enabled"

local function muted(fn)
  local saved = mocks.DEFAULT_CHAT_FRAME.AddMessage
  mocks.DEFAULT_CHAT_FRAME.AddMessage = function() end
  local ok, err = pcall(fn)
  mocks.DEFAULT_CHAT_FRAME.AddMessage = saved
  if not ok then error(err, 0) end
end

--- Every debug line `fn` writes, with logging on for it alone and chat muted. `fn` receives a
--- reader for the buffer so far, for a case that compares the buffer at two points.
local function debugLines(fn)
  local savedDebug = NS.State.debug
  NS.State.debug = true
  NS.DebugLog:Clear()
  local function snapshot()
    local out = {}
    for _, line in ipairs(NS.DebugLog.buffer) do out[#out + 1] = line end
    return out
  end
  local ok, err = pcall(muted, function() fn(snapshot) end)
  local out = snapshot()
  NS.DebugLog:Clear()
  NS.State.debug = savedDebug
  if not ok then error(err, 0) end
  return out
end

--- The lines carrying `[tag]`.
local function tagged(lines, tag)
  local out = {}
  for _, line in ipairs(lines) do
    if line:find("[" .. tag .. "]", 1, true) then out[#out + 1] = line end
  end
  return out
end

local function hasLine(lines, text)
  for _, line in ipairs(lines) do
    if line:find(text, 1, true) then return true end
  end
  return false
end

local function withSettings(values, fn)
  local g = NS.db.profile.settings
  local saved = {}
  for k, v in pairs(values) do saved[k] = g[k]; g[k] = v end
  local ok, err = pcall(fn)
  for k in pairs(values) do g[k] = saved[k] end
  if not ok then error(err, 0) end
end

local function withCombat(inCombat, fn)
  local saved = mocks.InCombatLockdown
  mocks.InCombatLockdown = function() return inCombat end
  local ok, err = pcall(fn)
  mocks.InCombatLockdown = saved
  if not ok then error(err, 0) end
end

local function clearContext()
  NS.State.openContext, NS.State.lastSnapshot, NS.Ledger._settleSince = nil, nil, nil
end

-- ── State edges: the stand-down and the stand-up ──────────────────────────────

test("debug: a stand-up writes the event record's one [State] line, and a stand-down none", function()
  -- red under: dropping traceEvents from NS.StandUp (core/BankLedger.lua), or bringing back a host
  -- `stood down` / `stood up` line. The EDGE is the library's `[Lifecycle]` line
  -- (tests/test_debug_library.lua); what only the host knows is how many events the stand-up
  -- registered and which names this client refused, since NS.RegisterEventSafely swallows those.
  local lines = debugLines(function()
    S:Set(ENABLED_PATH, false)
    S:Set(ENABLED_PATH, true)
  end)
  local state = tagged(lines, "State")
  assertEqual(#state, 1, "one line, after the stand-up, got: " .. table.concat(state, " | "))
  assertTrue(state[1]:find("%[State%] events: %d+ registered, 0 unavailable") ~= nil, state[1])
end)

test("debug: a stand-down inside the login prune window says the prune was postponed", function()
  -- red under: dropping the `armed` line from addon:OnEnterWorld, or reading cleanupPending after
  -- step 1 of NS.StandDown clears it. Without both, an armed prune that a stand-down canceled is a
  -- hold with no flush and no word of why.
  local st = NS.State
  local savedDone, savedPending = st.cleanupDone, st.cleanupPending
  st.cleanupDone, st.cleanupPending = false, nil
  local ok, err = pcall(function()
    local lines = debugLines(function()
      NS.addon:OnEnterWorld()
      S:Set(ENABLED_PATH, false)
      S:Set(ENABLED_PATH, true)
    end)
    assertTrue(hasLine(lines, "[Prune] login retention pass armed: runs in 5s"), "no armed line")
    assertTrue(hasLine(lines, "[State] login prune postponed"),
      "the stand-down did not say the prune was postponed")
  end)
  if st.cleanupPending and NS.addon.CancelTimer then NS.addon:CancelTimer(st.cleanupPending) end
  st.cleanupDone, st.cleanupPending = savedDone, savedPending
  if not ok then error(err, 0) end
end)

test("debug: a retention window of Always still writes the prune's one line", function()
  -- red under: PruneOld's early return for `days == 0` staying silent. The login pass's armed line
  -- would then have no flush, and "why was nothing pruned" no answer.
  local saved = NS.db.global.settings.retentionDays
  NS.db.global.settings.retentionDays = 0
  local lines = debugLines(function() NS.Database:PruneOld() end)
  NS.db.global.settings.retentionDays = saved
  assertTrue(hasLine(lines, "[Prune] retention always: nothing pruned"), table.concat(lines, " | "))
end)

-- ── State edges: combat ────────────────────────────────────────────────────────

test("debug: a combat edge under a combat-bound visibility rule writes one [Combat] line", function()
  -- red under: dropping traceCombat from addon:OnCombatChanged. Under `Only out of combat` the pull
  -- is what takes the ledger window, and the log is the only place that can say so.
  -- InCombatLockdown() reads false inside PLAYER_REGEN_DISABLED's handler, as the client has it
  -- (events-frames-taint-§2, "The combat-start edge").
  -- red under: VisibilityAllows reading InCombatLockdown() at the pull (BLS-2).
  NS.Browser:Show()
  local lines
  withCombat(false, function()
    withSettings({ visibility = "outOfCombat" }, function()
      lines = debugLines(function() NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED") end)
    end)
  end)
  local combat = tagged(lines, "Combat")
  assertEqual(#combat, 1, "one line per edge, got: " .. table.concat(combat, " | "))
  assertTrue(combat[1]:find("entered: visibility outOfCombat, hid 1, re-showed 0", 1, true) ~= nil,
    combat[1])
  -- And the way back re-shows what the rule took, on its own line.
  withCombat(false, function()
    withSettings({ visibility = "outOfCombat" }, function()
      lines = debugLines(function() NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED") end)
    end)
  end)
  assertTrue(hasLine(lines, "[Combat] left: visibility outOfCombat, hid 0, re-showed 1"),
    table.concat(lines, " | "))
  NS.Browser:Hide()
end)

test("debug: a combat edge the addon does not react to writes nothing", function()
  -- red under: tracing every PLAYER_REGEN_* edge. Under `always`, with no test mode to end, the
  -- visibility pass is a no-op, and a line per pull is a dungeon's worth of noise in the buffer.
  NS.Browser:Hide()
  local lines
  withCombat(false, function()
    withSettings({ visibility = "always" }, function()
      lines = debugLines(function()
        for _ = 1, 5 do
          NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")
          NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
        end
      end)
    end)
  end)
  assertEqual(#lines, 0, "an unreacted edge was traced: " .. table.concat(lines, " | "))
end)

-- ── Refusals name their guard ──────────────────────────────────────────────────

test("debug: a refused ledger-window show names the visibility guard", function()
  -- red under: Browser:Show's early return staying silent. `/bl show` doing nothing is the report;
  -- the guard is the answer.
  NS.Browser:Hide()
  local lines
  withCombat(false, function()
    withSettings({ visibility = "never" }, function()
      lines = debugLines(function() NS.Browser:Show() end)
    end)
  end)
  assertTrue(hasLine(lines, "[UI] window show refused: visibility never"), table.concat(lines, " | "))
end)

test("debug: a session start with the session window switched off says why it did not show", function()
  -- red under: the [Session] started line losing its guard. A bank visit with no session window is
  -- otherwise indistinguishable from a session that never started.
  local lines
  withSettings({ showSessionWindow = false }, function()
    lines = debugLines(function()
      NS.SessionWindow:StartSession("BANK_FRAME")
      NS.SessionWindow:EndSession()
    end)
  end)
  assertTrue(hasLine(lines, "[Session] started (BANK_FRAME), window not shown: session window off"),
    table.concat(lines, " | "))
end)

test("debug: `/bl session` traces each outcome, naming the guard that holds the window shut", function()
  -- red under: SW:TogglePreview writing no line. A refusal (a real session is open) and a preview
  -- that SW:Show holds shut both print a chat reply while nothing changes on screen, so the trace
  -- must say which guard was the reason.
  local SW = NS.SessionWindow
  local savedActive, savedPreview = NS.State.sessionActive, SW.previewSession
  local lines
  local ok, err = pcall(function()
    NS.State.sessionActive, SW.previewSession = false, false
    withSettings({ showSessionWindow = false }, function()
      lines = debugLines(function()
        SW:TogglePreview()
        SW:TogglePreview()
      end)
    end)
    assertTrue(hasLine(lines, "[Session] preview on, window not shown: session window off"),
      table.concat(lines, " | "))
    assertTrue(hasLine(lines, "[Session] preview off"), table.concat(lines, " | "))
    lines = debugLines(function() SW:TogglePreview(); SW:TogglePreview() end)
    assertFalse(hasLine(lines, "window not shown"), table.concat(lines, " | "))
    assertTrue(hasLine(lines, "[Session] preview on"), table.concat(lines, " | "))
    NS.State.sessionActive = true
    lines = debugLines(function() SW:TogglePreview() end)
    assertTrue(hasLine(lines, "[Session] preview refused: a real session is open"),
      table.concat(lines, " | "))
  end)
  NS.State.sessionActive, SW.previewSession = savedActive, savedPreview
  NS.State.sessionEntries = {}
  SW:Hide()
  if not ok then error(err, 0) end
end)

test("debug: test mode traces its start, its stop and a refused start", function()
  -- red under: LT:SetTestMode writing no line. `/bl test` goes through no write seam, so without
  -- these the log cannot say that the rows a reporter saw were the sample ledger.
  local lines
  local ok, err = pcall(function()
    withCombat(true, function()
      lines = debugLines(function() NS.LedgerTable:SetTestMode(true) end)
    end)
    assertTrue(hasLine(lines, "[Table] test mode start refused: in combat"), table.concat(lines, " | "))
    withCombat(false, function()
      lines = debugLines(function()
        NS.LedgerTable:SetTestMode(true)
        NS.LedgerTable:SetTestMode(false)
      end)
    end)
    assertTrue(hasLine(lines, "[Table] test mode on: "), table.concat(lines, " | "))
    assertTrue(hasLine(lines, "[Table] test mode off"), table.concat(lines, " | "))
  end)
  NS.State.testRecords = nil
  NS.Browser:Hide()
  if not ok then error(err, 0) end
end)

test("debug: the guild frame showing over an armed bank frame says the context was kept", function()
  -- red under: the OnShow hook's refusal staying silent. A guild visit made while the bank frame is
  -- still armed records nothing on the guild side, and this line is why.
  clearContext()
  NS.Ledger._guildHooked = nil
  NS.Ledger:HookGuildBankFrame()
  local lines = debugLines(function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__openGuildBank()
  end)
  clearContext()
  assertTrue(hasLine(lines, "[Store] GUILD_BANK shown while BANK_FRAME is open: context kept"),
    table.concat(lines, " | "))
end)

-- ── Dependencies, once, on the [Init] line ────────────────────────────────────

test("debug: the [Init] summary carries the dependency tail", function()
  -- red under: dropping dependencySummary from NS.InitSummary. The loaded bank-replacing addons are
  -- the first suspect when a visit records nothing, and the line the library writes when logging is
  -- switched on is the one moment "once, at enable" can be read.
  -- The launcher is NOT in the tail any more: its own Register lines land through the console's
  -- at-enable queue right after this one (tests/test_debug_library.lua), so a launcher fact here
  -- would be the second line for one state.
  local s = NS.InitSummary()
  assertTrue(s:find(", bank addons: [^,]+$") ~= nil, s)
  assertEqual(s:find("launcher", 1, true), nil, s)
end)

-- ── Deferred work: the settle hold ─────────────────────────────────────────────

test("debug: a one-sided change writes one hold line, and its settling writes the flush", function()
  -- red under: dropping traceHold from settleBaseline. The hold is the deferred work behind every
  -- warband deposit; without its two lines a movement recorded seconds late, or never, is silent.
  local lines
  withContainers({
    [BAG_ID]  = { slots = 1, [1] = { itemID = 171276, count = 1 } },
    [BANK_ID] = { slots = 1 },
  }, function()
    lines = debugLines(function()
      NS.Ledger:OpenContext("BANK_FRAME")
      mocks.__containers[BAG_ID][1] = nil
      NS.Ledger:Reconcile()   -- one-sided: the hold starts
      NS.Ledger:Reconcile()   -- still one-sided: the same hold, no second line
      mocks.__containers[BANK_ID][1] = { itemID = 171276, count = 1 }
      NS.Ledger:Reconcile()   -- completes
    end)
  end)
  NS.Database:Delete(function(e) return e.itemID == 171276 end)
  local held, settled = 0, 0
  for _, line in ipairs(tagged(lines, "Diff")) do
    if line:find("one-sided change held up to", 1, true) then held = held + 1 end
    if line:find("held change settled after", 1, true) then settled = settled + 1 end
  end
  assertEqual(held, 1, "one hold line per hold: " .. table.concat(lines, " | "))
  assertEqual(settled, 1, "the settle is the hold's flush: " .. table.concat(lines, " | "))
end)

test("debug: a close that drops a held change says so", function()
  -- red under: CloseContext's closed line losing the held flag. A hold line with no end is only
  -- evidence if the close that threw the change away is marked.
  local lines
  withContainers({
    [BAG_ID]  = { slots = 1 },
    [BANK_ID] = { slots = 1 },
  }, function()
    lines = debugLines(function()
      NS.Ledger:OpenContext("BANK_FRAME")
      mocks.__containers[BAG_ID][1] = { itemID = 19019, count = 1 }   -- looted, never balances
      NS.Ledger:Reconcile()
      NS.Ledger:CloseContext()
    end)
  end)
  assertTrue(hasLine(lines, "[Store] BANK_FRAME closed, held change dropped"),
    table.concat(lines, " | "))
end)

-- Every string the addon's own file `path` builds while `fn` runs: the calls of string.format,
-- table.concat and tostring made from it. The logging-off half of debug-logging-§4, where a string
-- built before the gate is a cost paid on every pass whether or not anybody reads the console.
local function stringsBuiltIn(path, fn)
  local real = { format = string.format, concat = table.concat, tostring = tostring }
  local savedMock = rawget(mocks, "tostring")
  local n = 0
  local function counted(call)
    return function(...)
      for level = 2, 3 do
        local info = debug.getinfo(level, "S")
        if info and info.source:find(path, 1, true) then n = n + 1; break end
      end
      return call(...)
    end
  end
  rawset(string, "format", counted(real.format))
  rawset(table, "concat", counted(real.concat))
  rawset(_G, "tostring", counted(real.tostring))
  if savedMock then mocks.tostring = _G.tostring end
  local ok, err = pcall(fn)
  rawset(string, "format", real.format)
  rawset(table, "concat", real.concat)
  rawset(_G, "tostring", real.tostring)
  if savedMock then mocks.tostring = savedMock end
  if not ok then error(err, 0) end
  return n
end

test("debug: with logging off a bank visit builds no text in the capture engine", function()
  -- red under: OpenContext joining one gate key per store before the debug check (DC-1). The visit
  -- also holds a one-sided change, lets it time out and closes on another, so the held lines'
  -- names (DC-2, DC-3) are proven to stay behind the gate too.
  local savedDebug, savedTime = NS.State.debug, mocks.GetTime
  local now, built = 1000, nil
  mocks.GetTime = function() return now end
  NS.State.debug = false
  local ok, err = pcall(withContainers, { [BAG_ID] = { slots = 2 }, [BANK_ID] = { slots = 1 } }, function()
    built = stringsBuiltIn("modules/Ledger", function()
      NS.Ledger:OpenContext("BANK_FRAME")
      mocks.__containers[BAG_ID][1] = { itemID = 19019, count = 1 }
      NS.Ledger:Reconcile()
      now = now + 7
      NS.Ledger:Reconcile()
      mocks.__containers[BAG_ID][2] = { itemID = 19020, count = 1 }
      NS.Ledger:Reconcile()
      NS.Ledger:CloseContext()
    end)
  end)
  mocks.GetTime, NS.State.debug = savedTime, savedDebug
  if not ok then error(err, 0) end
  assertEqual(built, 0, "strings built with logging off")
end)

test("debug: an export's log line is built only while logging is on", function()
  -- red under: onExport (modules/Export.lua) formatting its line before the debug check (DC-1).
  local onExport = NS.Export.__onExport   -- what the window's descriptor hands the library
  local info = { format = "csv", dataset = "allData", rows = 2, chars = 429 }
  local savedDebug = NS.State.debug
  NS.State.debug = false
  local built = stringsBuiltIn("modules/Export", function() onExport(info) end)
  NS.State.debug = savedDebug
  assertEqual(built, 0, "strings built with logging off")
  local lines = debugLines(function() onExport(info) end)
  assertTrue(hasLine(lines, "[UI] export csv: data set=allData, 2 rows, 429 chars"),
    table.concat(lines, " | "))
end)

-- ── What a held or dropped change was about (DC-2) ─────────────────────────────

--- Every line `fn` writes at a bank whose bags and store hold what `setup` says, with a clock the
--- case moves: `fn(later)`, `later(seconds)`.
local function visit(setup, fn)
  local savedTime, now = mocks.GetTime, 1000
  mocks.GetTime = function() return now end
  local lines
  local ok, err = pcall(withContainers, setup, function()
    lines = debugLines(function() fn(function(seconds) now = now + seconds end) end)
  end)
  mocks.GetTime = savedTime
  clearContext()
  if not ok then error(err, 0) end
  return lines
end

test("debug: a held change names the item, and so does its timeout", function()
  -- red under: the hold and re-anchor lines giving no names. "My deposit was not recorded" is the
  -- likeliest report, and a line that names nothing cannot say which item the engine gave up on.
  local lines = visit({ [BAG_ID] = { slots = 2 }, [BANK_ID] = { slots = 1 } }, function(later)
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__containers[BAG_ID][1] = { itemID = 19019, count = 2 }
    for _ = 1, 100 do NS.Ledger:Reconcile() end   -- unchanged: one hold line, not a hundred
    later(7)
    NS.Ledger:Reconcile()
  end)
  local held, dropped = {}, {}
  for _, line in ipairs(tagged(lines, "Diff")) do
    if line:find("held up to", 1, true) then held[#held + 1] = line end
    if line:find("never settled", 1, true) then dropped[#dropped + 1] = line end
  end
  assertEqual(#held, 1, table.concat(lines, " | "))
  assertTrue(held[1]:find("[Diff] one-sided change held up to 6s: 19019 bags +2", 1, true) ~= nil, held[1])
  assertEqual(#dropped, 1, table.concat(lines, " | "))
  assertTrue(dropped[1]:find("one-sided change never settled; baseline re-anchored: 19019 bags +2", 1, true) ~= nil,
    dropped[1])
end)

test("debug: a close names the change it drops", function()
  -- red under: the closed line's held suffix naming nothing. An item that joined a hold already
  -- under way has no hold line of its own, so this is the only place it is named.
  local lines = visit({ [BAG_ID] = { slots = 1 }, [BANK_ID] = { slots = 1 } }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    mocks.__containers[BANK_ID][1] = { itemID = 19020, count = 3 }
    NS.Ledger:Reconcile()
    NS.Ledger:CloseContext()
  end)
  assertTrue(hasLine(lines, "[Store] BANK_FRAME closed, held change dropped: 19020 BANK +3"),
    table.concat(lines, " | "))
end)

test("debug: gold that could not be recorded is named with the reason", function()
  -- red under: the hold and re-anchor lines leaving gold out. A deposit whose store balance cannot
  -- be read is held and dropped like a looted item, and the log must say it was gold and why.
  local savedMoney, savedGuild, savedVisible = mocks.__money, NS.Compat.GetStoreMoney, mocks.__guildVisible
  mocks.__guildVisible = true
  local balance
  NS.Compat.GetStoreMoney = function() return balance end
  local function play()
    return visit({ [BAG_ID] = { slots = 1 } }, function(later)
      mocks.__money = 90000
      NS.Ledger:OpenContext("GUILD_BANK")
      mocks.__money = 85000
      NS.Ledger:Reconcile()
      later(7)
      NS.Ledger:Reconcile()
    end)
  end
  local ok, err = pcall(function()
    local lines = play()
    assertTrue(hasLine(lines, "held up to 6s: gold -5000 (GUILD_BANK balance unreadable)"),
      table.concat(lines, " | "))
    assertTrue(hasLine(lines, "baseline re-anchored: gold -5000 (GUILD_BANK balance unreadable)"),
      table.concat(lines, " | "))
    balance = 700
    lines = play()
    assertTrue(hasLine(lines, "held up to 6s: gold -5000 (GUILD_BANK balance unchanged)"),
      table.concat(lines, " | "))
  end)
  mocks.__money, NS.Compat.GetStoreMoney, mocks.__guildVisible = savedMoney, savedGuild, savedVisible
  if not ok then error(err, 0) end
end)

test("debug: a long held change is cut at ten names", function()
  -- red under: the held summary with no cap. A bank sorted mid-visit can hold a hundred ids.
  local lines = visit({ [BAG_ID] = { slots = 12 }, [BANK_ID] = { slots = 1 } }, function()
    NS.Ledger:OpenContext("BANK_FRAME")
    for i = 1, 12 do mocks.__containers[BAG_ID][i] = { itemID = 50000 + i, count = 1 } end
    NS.Ledger:Reconcile()
  end)
  assertTrue(hasLine(lines, "50010 bags +1, +2 more"), table.concat(lines, " | "))
  assertFalse(hasLine(lines, "50011 bags"), table.concat(lines, " | "))
end)

-- ── One close, one session end (DC-3) ──────────────────────────────────────────

test("debug: a guild bank close writes one [Store] line and one [Session] line", function()
  -- red under: the final pass's self-disarm writing its own line under CloseContext, or
  -- SW:EndSession tracing a session that is no longer active. The second count was always 0.
  local savedTabs, savedQueried, savedVisible = mocks.__guildTabs, mocks.__guildQueried, mocks.__guildVisible
  mocks.__guildTabs, mocks.__guildQueried = { [1] = {} }, {}
  mocks.__guildVisible = true
  local ok, err = pcall(function()
    local lines = visit({
      [BAG_ID] = { slots = 2, [1] = { itemID = 171276, count = 4 } },
    }, function()
      NS.Ledger:OpenContext("GUILD_BANK")
      mocks.__containers[BAG_ID][1] = nil
      mocks.__guildTabs[1][1] = { itemID = 171276, count = 4 }
      NS.Ledger:Reconcile()
      mocks.__containers[BAG_ID][2] = { itemID = 19019, count = 1 }
      NS.Ledger:Reconcile()
      mocks.__guildVisible = false
      NS.Ledger:CloseContext()
    end)
    local store, session = {}, {}
    for _, line in ipairs(tagged(lines, "Store")) do
      if line:find("closed", 1, true) or line:find("disarmed", 1, true) then store[#store + 1] = line end
    end
    for _, line in ipairs(tagged(lines, "Session")) do
      if line:find("ended", 1, true) then session[#session + 1] = line end
    end
    assertEqual(#store, 1, table.concat(lines, " | "))
    assertTrue(store[1]:find("[Store] GUILD_BANK closed, held change dropped: 19019 bags +1", 1, true) ~= nil,
      store[1])
    assertEqual(#session, 1, table.concat(lines, " | "))
    assertTrue(session[1]:find("[Session] ended, 1 movements", 1, true) ~= nil, session[1])
  end)
  NS.Database:Delete(function(e) return e.itemID == 171276 end)
  mocks.__guildTabs, mocks.__guildQueried, mocks.__guildVisible = savedTabs, savedQueried, savedVisible
  if not ok then error(err, 0) end
end)

test("debug: a guild bank window that vanished without a close still says it disarmed", function()
  -- The other half of DC-3: the self-disarm is the only record of a frame that never announced its
  -- close, so its line stays, and names a held change it throws away.
  local savedVisible = mocks.__guildVisible
  mocks.__guildVisible = true
  local ok, err = pcall(function()
    local lines = visit({ [BAG_ID] = { slots = 1 } }, function()
      NS.Ledger:OpenContext("GUILD_BANK")
      mocks.__guildVisible = false
      mocks.__containers[BAG_ID][1] = { itemID = 19019, count = 1 }
      NS.Ledger:Reconcile()
    end)
    assertTrue(hasLine(lines, "[Store] GUILD_BANK disarmed (window gone), held change dropped: 19019 bags +1"),
      table.concat(lines, " | "))
    assertEqual(#tagged(lines, "Session"), 2, "started and ended once: " .. table.concat(lines, " | "))
  end)
  mocks.__guildVisible = savedVisible
  if not ok then error(err, 0) end
end)

-- ── Settings and lists (DC-4, DC-5) ────────────────────────────────────────────

test("debug: the [Set] line of the excluded stores names them", function()
  -- red under: settings/Schema.lua handing the Schema library no `format`. The value is a set, and
  -- its tostring is a table address.
  local PATH = "settings.excludedStores"
  local saved = S:Get(PATH)
  local lines = debugLines(function()
    S:Set(PATH, { GUILD_BANK = true, BANK = true })
    S:Set(PATH, {})
  end)
  S:Set(PATH, saved)
  local set = tagged(lines, "Set")
  assertEqual(#set, 2, table.concat(lines, " | "))
  assertTrue(set[1]:find("[Set] settings.excludedStores = {BANK, GUILD_BANK}", 1, true) ~= nil, set[1])
  assertTrue(set[2]:find("[Set] settings.excludedStores = (none)", 1, true) ~= nil, set[2])
end)

test("debug: with logging off a store write renders no value", function()
  -- red under: rendering the set before the library's own debug check.
  local savedDebug, saved = NS.State.debug, S:Get("settings.excludedStores")
  NS.State.debug = false
  local built = stringsBuiltIn("settings/Schema", function()
    S:Set("settings.excludedStores", { BANK = true })
  end)
  S:Set("settings.excludedStores", saved)
  NS.State.debug = savedDebug
  assertEqual(built, 0, "strings built with logging off")
end)

test("debug: each filter-list change names the item or the list, once", function()
  -- red under: F:_notify writing the two sizes alone. The report shows the lists as they are now;
  -- only the trace can say when an item went on one.
  local F = NS.Filters
  local function play()
    F:AddBlacklist(171277)
    F:AddWhitelist(171277)
    F:RemoveWhitelist(171277)
    F:AddBlacklist(171278)
    F:ClearList("blacklist")
  end
  local got = tagged(debugLines(play), "Filters")
  local want = {
    "171277 added to blacklist (blacklist=1 whitelist=0)",
    "171277 moved to whitelist (blacklist=0 whitelist=1)",
    "171277 removed from whitelist (blacklist=0 whitelist=0)",
    "171278 added to blacklist (blacklist=1 whitelist=0)",
    "blacklist cleared, 1 removed (blacklist=0 whitelist=0)",
  }
  assertEqual(#got, #want, table.concat(got, " | "))
  for i, text in ipairs(want) do
    assertTrue(got[i]:find("[Filters] " .. text, 1, true) ~= nil, got[i])
  end
  local savedDebug = NS.State.debug
  NS.State.debug = false
  local built = stringsBuiltIn("modules/Filters", play)
  NS.State.debug = savedDebug
  assertEqual(built, 0, "strings built with logging off")
end)

-- ── Quiet steady state: the reconcile pass ─────────────────────────────────────

test("debug: reconcile passes that change nothing write nothing after the first", function()
  -- red under: reconcileStore writing its [Diff] line on every pass (the traceDiff change gate
  -- removed). An open bank is driven by BAG_UPDATE_DELAYED, PLAYER_MONEY, a guild member's
  -- deposit and the settle deadline; each unchanged pass used to repeat one line per store.
  -- Compared as the whole buffer, so a repeat the console folds into `(xN)` fails too.
  local first, after
  withContainers({
    [BAG_ID]  = { slots = 1, [1] = { itemID = 2589, count = 5 } },
    [BANK_ID] = { slots = 1 },
  }, function()
    debugLines(function(snapshot)
      NS.Ledger:OpenContext("BANK_FRAME")
      NS.Ledger:Reconcile()
      first = snapshot()
      for _ = 1, 10 do NS.Ledger:Reconcile() end
      after = snapshot()
    end)
    NS.Ledger:CloseContext()
  end)
  assertTrue(#tagged(first, "Diff") >= 1, "the first pass after an open still says what it saw")
  assertEqual(table.concat(after, "\n"), table.concat(first, "\n"),
    "ten unchanged passes changed the buffer")
end)

test("debug: a pass that records a movement still writes its [Diff] and [Move] lines", function()
  -- The other half of the gate: a real change is never silenced. red under: gating the [Diff] line
  -- on the summary alone, which would drop a pass whose kinds count happened to match the last.
  local lines
  withContainers({
    [BAG_ID]  = { slots = 1, [1] = { itemID = 2592, count = 1 } },
    [BANK_ID] = { slots = 1 },
  }, function()
    lines = debugLines(function()
      NS.Ledger:OpenContext("BANK_FRAME")
      NS.Ledger:Reconcile()
      mocks.__containers[BAG_ID][1] = nil
      mocks.__containers[BANK_ID][1] = { itemID = 2592, count = 1 }
      NS.Ledger:Reconcile()
    end)
    clearContext()
  end)
  NS.Database:Delete(function(e) return e.itemID == 2592 end)
  assertTrue(hasLine(lines, "-> 1 moves"), table.concat(lines, " | "))
  assertTrue(hasLine(lines, "[Move] BANK: recorded 1, skipped 0"), table.concat(lines, " | "))
end)

test("debug: a pass that skips several movements writes one [Skip] line naming each", function()
  -- red under: tracing the skip inside Ledger:Record, once per movement (the shape before
  -- DL-BL-02). A deposit of thirty blacklisted stacks was thirty lines on one bag scan; the pass
  -- now writes one, and still names every item and its reason (debug-logging-§9).
  local lines
  NS.Filters:AddBlacklist(2589)
  NS.Filters:AddBlacklist(2592)
  local ok, err = pcall(function()
    withContainers({
      [BAG_ID]  = { slots = 2, [1] = { itemID = 2589, count = 5 }, [2] = { itemID = 2592, count = 3 } },
      [BANK_ID] = { slots = 2 },
    }, function()
      lines = debugLines(function()
        NS.Ledger:OpenContext("BANK_FRAME")
        mocks.__containers[BAG_ID][1], mocks.__containers[BAG_ID][2] = nil, nil
        mocks.__containers[BANK_ID][1] = { itemID = 2589, count = 5 }
        mocks.__containers[BANK_ID][2] = { itemID = 2592, count = 3 }
        NS.Ledger:Reconcile()
      end)
      clearContext()
    end)
  end)
  NS.Filters:RemoveBlacklist(2589)
  NS.Filters:RemoveBlacklist(2592)
  if not ok then error(err, 0) end
  local skip = tagged(lines, "Skip")
  assertEqual(#skip, 1, "one line per pass: " .. table.concat(skip, " | "))
  assertTrue(skip[1]:find("BANK: 2589 DEPOSIT (blacklist), 2592 DEPOSIT (blacklist)", 1, true) ~= nil,
    skip[1])
  assertTrue(hasLine(lines, "[Move] BANK: recorded 0, skipped 2"), table.concat(lines, " | "))
end)

test("debug: the [Diff] gate starts fresh on every open", function()
  -- red under: OpenContext not forgetting its stores' [Diff] gate keys. A second visit that finds the same store as
  -- the first would otherwise open with no [Diff] line at all.
  local count = 0
  withContainers({
    [BAG_ID]  = { slots = 1 },
    [BANK_ID] = { slots = 1 },
  }, function()
    local lines = debugLines(function()
      for _ = 1, 2 do
        NS.Ledger:OpenContext("BANK_FRAME")
        NS.Ledger:Reconcile()
        NS.Ledger:CloseContext()
      end
    end)
    for _, line in ipairs(tagged(lines, "Diff")) do
      if line:find("BANK: ", 1, true) and not line:find("WARBAND", 1, true) then
        count = count + 1
      end
    end
  end)
  assertTrue(count >= 2, "each visit's first pass writes its line, got " .. count)
  assertFalse(NS.State.openContext ~= nil, "the fixture left a context armed")
end)

test("debug: a simulation writes [Sim] lines for a refusal, its start, each event, a guarded query and its stop", function()
  -- red under: a descriptor with no `debug` sink, a refusal that does not name its guard, or a
  -- guarded tab query that leaves no trace (BankLedger#24, Sim-1.0 host contract H8).
  local Sim = dofile("tests/sim_support.lua")
  local lines = debugLines(function()
    Sim.withSession(nil, function()
      NS.State.testRecords = {}
      NS.Sim:Start{ scenario = "bank" }
      NS.State.testRecords = nil
      NS.Sim:Start{ scenario = "bank" }
      NS.SimDrivers.OpenGuild()
      NS.Sim:Stop("stop")
    end)
  end)
  local sim = tagged(lines, "Sim")
  for _, want in ipairs({ "start refused: test mode", "started bank", "world built", "event GUILDBANK_FRAME_SHOWN",
                          "guarded QueryGuildBankTab(1)", "stopped (stop)" }) do
    assertTrue(hasLine(sim, want), "no [Sim] line carrying '" .. want .. "': " .. table.concat(sim, " || "))
  end
end)
