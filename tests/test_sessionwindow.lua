local T = _G.BL_TEST
local NS = T.NS
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse

local SW = NS.SessionWindow
local NOW = 1770000000

local function e(over)
  local x = {
    ts = NOW, char = "Mock-Realm", classFile = "MAGE",
    kind = "ITEM", direction = "DEPOSIT", store = "BANK",
    itemID = 2589, itemName = "Linen Cloth", quality = 1,
    itemType = "Tradegoods", itemSubType = "Cloth", quantity = 10,
  }
  for k, v in pairs(over or {}) do x[k] = v end
  return x
end

-- Put the module back into a known state: no session, no rows, the window setting on.
local function reset()
  NS.db.global.ledger = {}
  NS.db.profile.settings.showSessionWindow = true
  NS.State.sessionEntries = {}
  NS.State.sessionActive = false
  SW.previewSession = false
end

-- ── Column model ───────────────────────────────────────────────────────────────

test("SessionWindow drops the Date, Time and Character columns", function()
  local present = {}
  for _, key in ipairs(SW.COLUMN_KEYS) do present[key] = true end
  assertFalse(present.date, "Date column must not appear in the session view")
  assertFalse(present.time, "Time column must not appear in the session view")
  assertFalse(present.char, "Character column must not appear in the session view")
end)

test("SessionWindow keeps the seven data columns, in table order", function()
  assertEqual(table.concat(SW.COLUMN_KEYS, ","),
    "direction,store,item,qty,quality,type,subtype")
end)

test("SessionWindow resolves every column key against the shared LedgerTable spec", function()
  local cols = SW:Columns()
  assertEqual(#cols, #SW.COLUMN_KEYS, "every key must resolve to a real column")
  for _, col in ipairs(cols) do
    assertTrue(type(col.valueFn) == "function", "column " .. col.key .. " needs a valueFn")
  end
end)

test("SessionWindow:MinFrameWidth covers every column plus the gutter and margins", function()
  -- Fixed columns at full width + the Item column at its 150px minimum + one 8px gap each
  -- + a 24px scrollbar gutter + 12px of pane margin.
  local expected = 0
  for _, col in ipairs(SW:Columns()) do
    expected = expected + (col.flex and 150 or col.width) + 8
  end
  expected = math.ceil(expected + 24 + 12)
  assertEqual(SW:MinFrameWidth(), expected)
  -- It is narrower than the History window, which carries four more columns and a toolbar.
  assertTrue(SW:MinFrameWidth() < NS.Browser:MinWidth(),
    "the session window should be narrower than the full ledger window")
end)

test("SessionWindow:ColumnLayout lays columns left to right with the Item column flexing", function()
  local slots = SW:ColumnLayout()
  assertEqual(#slots, #SW.COLUMN_KEYS)
  assertEqual(slots[1].x, 0, "the first column starts at the left margin")
  for i = 2, #slots do
    assertTrue(slots[i].x > slots[i - 1].x, "columns must advance left to right")
  end
  for _, slot in ipairs(slots) do
    if slot.col.flex then
      assertTrue(slot.width >= 150, "the flex column never drops below its minimum")
    else
      assertEqual(slot.width, slot.col.width, "a fixed column keeps its declared width")
    end
  end
end)

-- ── Session lifecycle ──────────────────────────────────────────────────────────

test("SessionWindow:StartSession arms the session and clears the previous visit", function()
  reset()
  NS.State.sessionEntries = { e() }
  SW:StartSession("BANK_FRAME")
  assertTrue(NS.State.sessionActive, "the session must be active")
  assertEqual(#SW:Entries(), 0, "a new visit starts with an empty table")
  SW:EndSession()
end)

test("SessionWindow:EndSession disarms and drops the rows", function()
  reset()
  SW:StartSession("BANK_FRAME")
  SW:OnEntryAdded(e())
  assertEqual(#SW:Entries(), 1)
  SW:EndSession()
  assertFalse(NS.State.sessionActive, "the session must be closed")
  assertEqual(#SW:Entries(), 0, "session rows are dropped, never persisted")
  assertFalse(SW:IsShown(), "the window closes with the bank frame")
end)

test("SessionWindow collects movements only while a session is open", function()
  reset()
  SW:OnEntryAdded(e())
  assertEqual(#SW:Entries(), 0, "a movement outside a session is not a session movement")
  SW:StartSession("BANK_FRAME")
  SW:OnEntryAdded(e())
  SW:OnEntryAdded(e({ direction = "WITHDRAW" }))
  assertEqual(#SW:Entries(), 2)
  SW:EndSession()
  SW:OnEntryAdded(e())
  assertEqual(#SW:Entries(), 0, "nothing is collected after the frame closes")
end)

test("SessionWindow shows newest movement first", function()
  reset()
  SW:StartSession("BANK_FRAME")
  SW:OnEntryAdded(e({ itemName = "First" }))
  SW:OnEntryAdded(e({ itemName = "Second" }))
  SW:OnEntryAdded(e({ itemName = "Third" }))
  local list = SW:DisplayList()
  assertEqual(list[1].itemName, "Third")
  assertEqual(list[3].itemName, "First")
  SW:EndSession()
end)

test("SessionWindow:DisplayList never reorders the session list in place", function()
  reset()
  SW:StartSession("BANK_FRAME")
  SW:OnEntryAdded(e({ itemName = "First" }))
  SW:OnEntryAdded(e({ itemName = "Second" }))
  SW:DisplayList()
  assertEqual(SW:Entries()[1].itemName, "First", "capture order is preserved")
  SW:EndSession()
end)

-- ── The bus wiring (the real seam Ledger fires) ────────────────────────────────

test("SessionChanged from the Ledger opens and closes a session", function()
  reset()
  NS.bus:SendMessage(NS.MSG.SESSION_CHANGED, true, "BANK_FRAME")
  assertTrue(NS.State.sessionActive, "an open frame starts a session")
  NS.bus:SendMessage(NS.MSG.SESSION_CHANGED, false, "BANK_FRAME")
  assertFalse(NS.State.sessionActive, "a closed frame ends it")
end)

test("Ledger:OpenContext and CloseContext drive the session window", function()
  reset()
  NS.Ledger:OpenContext("BANK_FRAME")
  assertTrue(NS.State.sessionActive, "arming the differ starts a banking session")
  NS.Ledger:CloseContext()
  assertFalse(NS.State.sessionActive, "disarming ends it")
end)

test("closing the guild bank closes the session window", function()
  -- The guild bank gets no close event at all, so its session has to end on the frame going away.
  reset()
  NS.State.openContext, NS.State.lastSnapshot = nil, nil
  NS.Ledger:OnGuildBankData()
  assertTrue(NS.State.sessionActive, "guild-bank data arriving starts a session")
  assertTrue(SW:IsShown())
  T.mocks.__closeGuildBank()
  assertFalse(NS.State.sessionActive, "and the window going away ends it")
  assertFalse(SW:IsShown(), "the session window closes with the guild bank")
  T.mocks.__guildVisible = true
  NS.State.openContext, NS.State.lastSnapshot = nil, nil
end)

test("a recorded movement reaches the session window through EntryAdded", function()
  reset()
  NS.Ledger:OpenContext("BANK_FRAME")
  NS.Database:Add(e())
  assertEqual(#SW:Entries(), 1, "the live capture path feeds the session view")
  NS.Ledger:CloseContext()
end)

-- ── The setting ────────────────────────────────────────────────────────────────

test("the disable setting suppresses the window without suppressing collection", function()
  reset()
  NS.Schema:Set("settings.showSessionWindow", false)
  assertFalse(SW:Enabled())
  SW:StartSession("BANK_FRAME")
  assertFalse(SW:IsShown(), "the window stays closed")
  SW:OnEntryAdded(e())
  assertEqual(#SW:Entries(), 1, "capture and collection are untouched by a display setting")
  SW:EndSession()
  NS.Schema:Set("settings.showSessionWindow", true)
  assertTrue(SW:Enabled())
end)

test("the window stays shut while capture itself is off", function()
  -- With capture off nothing can ever be recorded, so a live window is guaranteed to stay empty for
  -- the whole visit — which reads as broken rather than as switched off.
  reset()
  NS.Schema:Set("settings.enabled", false)
  assertFalse(SW:Enabled())
  SW:StartSession("BANK_FRAME")
  assertFalse(SW:IsShown())
  SW:EndSession()
  NS.Schema:Set("settings.enabled", true)
  assertTrue(SW:Enabled())
end)

test("settings.showSessionWindow defaults to enabled", function()
  assertEqual(NS.Schema:Default("settings.showSessionWindow"), true)
end)

test("turning the setting off closes an open session window", function()
  reset()
  SW:StartSession("BANK_FRAME")
  assertTrue(SW:IsShown(), "a session opens the window while the setting is on")
  NS.Schema:Set("settings.showSessionWindow", false)
  assertFalse(SW:IsShown(), "the SettingsChanged reaction closes it immediately")
  NS.Schema:Set("settings.showSessionWindow", true)
  SW:EndSession()
end)

-- ── Pruning ────────────────────────────────────────────────────────────────────

test("SessionWindow:PruneMissing drops rows deleted from the ledger", function()
  reset()
  NS.Ledger:OpenContext("BANK_FRAME")
  local keep = e({ itemName = "Kept" })
  local gone = e({ itemName = "Deleted" })
  NS.Database:Add(keep)
  NS.Database:Add(gone)
  assertEqual(#SW:Entries(), 2)
  NS.Database:Delete(function(r) return r == gone end)
  assertEqual(#SW:Entries(), 1, "a deleted movement cannot stay on screen")
  assertEqual(SW:Entries()[1].itemName, "Kept")
  NS.Ledger:CloseContext()
end)

test("a purge empties the session view", function()
  reset()
  NS.Ledger:OpenContext("BANK_FRAME")
  NS.Database:Add(e())
  NS.Database:Purge()
  assertEqual(#SW:Entries(), 0)
  NS.Ledger:CloseContext()
end)

-- PruneMissing walks the WRITE sink (Database:Sink), not the read path: under a simulator the
-- session's rows live in the session sim log, and under test mode the read path is the sample
-- while a real session still writes the real ledger.
test("a LedgerChanged under a simulator keeps the session rows that live in the sim log", function()
  reset()
  local saved = NS.State.simLog
  NS.State.simLog = {}
  local ok, err = pcall(function()
    NS.Ledger:OpenContext("BANK_FRAME")
    NS.Database:Add(e({ itemName = "Simulated" }))
    assertEqual(#SW:Entries(), 1)
    NS.Database:FireLedgerChanged()
    assertEqual(#SW:Entries(), 1, "a sim row is present in the sink and must survive")
    NS.Ledger:CloseContext()
  end)
  NS.State.simLog = saved
  if not ok then error(err, 0) end
end)

test("under test mode PruneMissing still walks the real ledger", function()
  reset()
  local saved = NS.State.testRecords
  NS.State.testRecords = { e({ itemName = "Sample" }) }
  local ok, err = pcall(function()
    SW:StartSession("BANK_FRAME")
    local real = e({ itemName = "Real" })
    NS.db.global.ledger[1] = real
    SW:OnEntryAdded(real)
    assertEqual(SW:PruneMissing(), 0, "the real row is in the real ledger")
    NS.db.global.ledger = {}
    assertEqual(SW:PruneMissing(), 1, "and goes when the real ledger loses it")
    SW:EndSession()
  end)
  NS.State.testRecords = saved
  if not ok then error(err, 0) end
end)

-- ── Preview session (preview-mode) ─────────────────────────────────────────────

test("SessionWindow:TogglePreview shows placeholder rows through the real render path", function()
  reset()
  assertTrue(SW:TogglePreview(), "the first toggle turns the sample on")
  assertTrue(#SW:Entries() > 0, "the sample session has rows")
  assertTrue(SW:IsShown(), "and the window is on screen to be positioned")
  assertFalse(SW:TogglePreview(), "the second toggle turns it off")
  assertEqual(#SW:Entries(), 0)
  assertFalse(SW:IsShown())
end)

-- TS-1 (docs/test-sim/2026-12-09/): the preview names real items of the running client, from the
-- same table test mode draws (modules/SampleItems.lua), with that table's name, type and quality.
-- red under: 194863 or 171276 (Retail expansion items WoW Forever cannot resolve), or any id the
-- running client's table does not hold.
test("SessionWindow: the preview's items are the running client's own (TS-1)", function()
  local items = 0
  for _, x in ipairs(SW:BuildPreviewSession()) do
    if x.kind == "ITEM" then
      items = items + 1
      local row = NS.SampleItems.ByID(x.itemID)
      assertTrue(row ~= nil, tostring(x.itemID) .. " is not this client's sample item")
      assertEqual(x.itemName, row.name, x.itemID .. "'s name")
      assertEqual(x.quality, row.quality, x.itemID .. "'s quality")
      assertEqual(x.itemType, row.itemType, x.itemID .. "'s type")
    end
  end
  assertTrue(items >= 5, "the preview's item rows")
end)

-- TS-7 (docs/test-sim/2026-12-09/): the preview holds more rows than the window shows at its default
-- height (320 px: about thirteen rows under the title bar, the strip and the column header), so the
-- list scrolls and an overflowing visit can be judged before one happens. Read through what the
-- window hands the scroll frame: more items than visible rows.
-- red under: the six-row preview.
test("SessionWindow: the preview overflows the window's default height (TS-7)", function()
  reset()
  local mocks = T.mocks
  local saved, seen = mocks.FauxScrollFrame_Update, nil
  mocks.FauxScrollFrame_Update = function(_, n, visible) seen = { n = n, visible = visible } end
  local ok, err = pcall(function()
    assertTrue(SW:TogglePreview(), "the preview did not start")
    assertTrue(seen ~= nil, "the window bound no list")
    assertEqual(seen.n, #SW:Entries(), "the list bound is the preview's")
    assertTrue(seen.n > seen.visible, "the preview's " .. tostring(seen.n) .. " rows fit the "
      .. tostring(seen.visible) .. " visible: nothing overflows")
    assertTrue(seen.n > 13, "the preview must overflow thirteen rows, the default height's")
  end)
  mocks.FauxScrollFrame_Update = saved
  if SW.previewSession then SW:TogglePreview() end
  if not ok then error(err, 0) end
end)

-- LibKa0s#138 (Sim minor 9): the preview's rows stand for the player as the sample "you", its name
-- and realm with the player's real class, so a capture of the window never names the real character.
-- red under: char = NS.Util.PlayerKey() (the real "Name-Realm" / "First Surname").
test("SessionWindow: the preview names the sample you with the real class, never the player (LibKa0s#138)", function()
  reset()
  local you = T.mocks.LibStub("LibKa0s-Sim-1.0", true).SampleYou(NS.SAMPLE_CLIENT)
  T.assertNoRealName(T.mocks, function(guard)
    for _, x in ipairs(SW:BuildPreviewSession()) do
      guard:note("preview row", tostring(x.char))
      assertEqual(x.char, you.fullName, "a preview row's character")
      assertEqual(x.classFile, NS.Compat.PlayerClass(), "the player's real class is kept")
    end
  end)
end)

test("SessionWindow:TogglePreview refuses to overwrite a real session", function()
  reset()
  SW:StartSession("BANK_FRAME")
  SW:OnEntryAdded(e())
  assertEqual(SW:TogglePreview(), nil, "a real visit's data is never replaced by placeholders")
  assertEqual(#SW:Entries(), 1)
  SW:EndSession()
end)

test("a preview session is never pruned against the live ledger", function()
  reset()
  SW:TogglePreview()
  local n = #SW:Entries()
  assertEqual(SW:PruneMissing(), 0, "synthetic rows are not in the ledger and must survive")
  assertEqual(#SW:Entries(), n)
  SW:TogglePreview()
end)

test("a real session replaces a preview session's rows", function()
  reset()
  SW:TogglePreview()
  assertTrue(#SW:Entries() > 0)
  SW:StartSession("BANK_FRAME")
  assertEqual(#SW:Entries(), 0)
  assertFalse(SW.previewSession, "the sample flag clears when a real visit starts")
  SW:EndSession()
end)

-- ── Geometry persistence ───────────────────────────────────────────────────────

-- Surviving a BANKING session proves nothing about persistence: the frame object outlives every
-- Hide/Show, so the geometry would look right even if nothing was ever written to SavedVariables.
-- A GAME session is the real test — the frame is destroyed and rebuilt from the saved table alone.

test("SessionWindow:SaveGeometry writes the live position and size", function()
  reset()
  NS.db.profile.settings.sessionWindow = {}
  SW:Show()
  local f = SW:GetWindow()
  f:ClearAllPoints()
  f:SetPoint("TOPLEFT", T.mocks.UIParent, "TOPLEFT", 123, -456)
  f:SetSize(900, 400)
  SW:SaveGeometry()
  local saved = NS.db.profile.settings.sessionWindow
  assertEqual(saved.point, "TOPLEFT")
  assertEqual(saved.x, 123)
  assertEqual(saved.y, -456)
  assertEqual(saved.w, 900)
  assertEqual(saved.h, 400)
  SW:Hide()
end)

test("SessionWindow:ApplyGeometry restores a saved position and size", function()
  reset()
  NS.db.profile.settings.sessionWindow = { point = "BOTTOMRIGHT", x = -80, y = 60, w = 880, h = 360 }
  SW:Show()
  local f = SW:GetWindow()
  -- Stand in for a fresh login: the frame has no anchors and no size until the saved table is read.
  f:ClearAllPoints()
  f:SetSize(0, 0)
  SW:ApplyGeometry()
  local point, _, _, x, y = f:GetPoint(1)
  assertEqual(point, "BOTTOMRIGHT")
  assertEqual(x, -80)
  assertEqual(y, 60)
  assertEqual(f:GetWidth(), 880)
  assertEqual(f:GetHeight(), 360)
  SW:Hide()
end)

test("SessionWindow:ApplyGeometry never restores a size below the column minimum", function()
  reset()
  NS.db.profile.settings.sessionWindow = { point = "CENTER", x = 0, y = 0, w = 100, h = 20 }
  SW:Show()
  local f = SW:GetWindow()
  SW:ApplyGeometry()
  assertEqual(f:GetWidth(), SW:MinFrameWidth(), "a too-narrow saved width clamps to the floor")
  assertTrue(f:GetHeight() >= 200, "and a too-short saved height clamps too")
  SW:Hide()
end)

test("the session window saves its geometry when it hides", function()
  -- The drag and resize handlers fire at the END of an interaction, which is exactly the moment
  -- that can be missed — releasing the resize grip off the edge of a 16px button being the classic
  -- case. Hiding is guaranteed and happens on every single bank close, so that is where the save
  -- has to be anchored. Without this, geometry survives every banking session and is lost on the
  -- first /reload.
  reset()
  NS.db.profile.settings.sessionWindow = {}
  SW:StartSession("BANK_FRAME")
  local f = SW:GetWindow()
  f:ClearAllPoints()
  f:SetPoint("TOPLEFT", T.mocks.UIParent, "TOPLEFT", 321, -654)
  f:SetSize(850, 300)
  SW:EndSession()   -- closing the bank hides the window
  local saved = NS.db.profile.settings.sessionWindow
  assertEqual(saved.point, "TOPLEFT", "closing the bank persisted the position")
  assertEqual(saved.x, 321)
  assertEqual(saved.w, 850)
end)

test("the session window saves its geometry at logout", function()
  -- A /reload with the window on screen never runs OnHide, so the last belt is PLAYER_LOGOUT.
  reset()
  NS.db.profile.settings.sessionWindow = {}
  SW:Show()
  local f = SW:GetWindow()
  f:ClearAllPoints()
  f:SetPoint("CENTER", T.mocks.UIParent, "CENTER", 42, 24)
  f:SetSize(800, 280)
  SW:OnLogout()
  assertEqual(NS.db.profile.settings.sessionWindow.x, 42)
  assertEqual(NS.db.profile.settings.sessionWindow.y, 24)
  SW:Hide()
end)

test("a full save/reload round trip lands the window back where it was", function()
  reset()
  NS.db.profile.settings.sessionWindow = {}
  SW:Show()
  local f = SW:GetWindow()
  f:ClearAllPoints()
  f:SetPoint("TOPLEFT", T.mocks.UIParent, "TOPLEFT", 200, -300)
  f:SetSize(820, 340)
  SW:Hide()                       -- persist
  f:ClearAllPoints()              -- the reload: nothing left in memory
  f:SetSize(0, 0)
  SW:ApplyGeometry()              -- what ensureFrame does on the next login
  local point, _, _, x, y = f:GetPoint(1)
  assertEqual(point, "TOPLEFT")
  assertEqual(x, 200)
  assertEqual(y, -300)
  assertEqual(f:GetWidth(), 820)
  assertEqual(f:GetHeight(), 340)
end)

test("SessionWindow:ResetWindow clears the persisted geometry carve-out", function()
  reset()
  NS.db.profile.settings.sessionWindow = { point = "TOPLEFT", x = 11, y = 22, w = 900, h = 700 }
  SW:ResetWindow()
  assertEqual(next(NS.db.profile.settings.sessionWindow), nil,
    "the geometry carve-out resets to empty")
end)

test("the session window's geometry is a separate carve-out from the main window's", function()
  reset()
  NS.db.profile.settings.window = { point = "CENTER", x = 1, y = 2 }
  NS.db.profile.settings.sessionWindow = { point = "TOPLEFT", x = 3, y = 4 }
  SW:ResetWindow()
  assertEqual(NS.db.profile.settings.window.x, 1, "resetting one window must not move the other")
end)

-- ── The resize grip (BankLedger#21) ───────────────────────────────────────────────
-- The same contract tests/test_browser.lua pins for the ledger window: sizing from the bottom-right,
-- the window's floor as its minimum, and geometry written once, on the grip's release, never on a
-- size change that is not one. The mock's SetSize never fires OnSizeChanged, so the cases fire it.

local MIN_H = 200   -- modules/SessionWindow.lua's file-local floor, restated so a change is seen

-- Count calls to `owner[key]` while `fn` runs, calling through, and put the real one back.
local function counting(owner, key, fn)
  local real, n = owner[key], 0
  owner[key] = function(...) n = n + 1; return real(...) end
  local ok, err = pcall(fn)
  owner[key] = real
  if not ok then error(err, 0) end
  return n
end

test("the session window's grip sizes from BOTTOMRIGHT and saves geometry on release", function()
  reset()
  NS.db.profile.settings.sessionWindow = {}
  SW:Show()
  local f = SW:GetWindow()
  local grip = f.resizeGrip
  assertTrue(grip ~= nil, "the session window has no resize grip")
  local sizedFrom = {}
  f.StartSizing = function(_, point) sizedFrom[#sizedFrom + 1] = point end
  local saves, refreshes
  local ok, err = pcall(function()
    refreshes = counting(SW, "Refresh", function()
      saves = counting(SW, "SaveGeometry", function()
        f:ClearAllPoints()
        f:SetPoint("CENTER", T.mocks.UIParent, "CENTER", 420, 0)
        grip:__fire("OnMouseDown", "LeftButton")
        f:SetSize(900, 400)
        grip:__fire("OnMouseUp", "LeftButton")
      end)
    end)
  end)
  f.StartSizing = nil
  if not ok then error(err, 0) end
  assertEqual(table.concat(sizedFrom, ","), "BOTTOMRIGHT", "one sizing, from the bottom-right")
  assertEqual(saves, 1, "the release saves geometry exactly once")
  assertEqual(NS.db.profile.settings.sessionWindow.w, 900)
  assertEqual(NS.db.profile.settings.sessionWindow.h, 400)
  assertEqual(refreshes, 1, "the release refreshes the rows exactly once")
  SW:Hide()
end)

test("the session window is resizable with its floor as the minimum bound", function()
  -- A fresh, fully loaded addon, because the shared NS built this window long ago and the bounds
  -- are set once, at construction.
  local m = T.makeMocks()
  local seen = {}
  local realCreateFrame = m.CreateFrame
  m.CreateFrame = function(kind, name, ...)
    local f = realCreateFrame(kind, name, ...)
    if name == "BankLedgerSessionWindow" then
      f.SetResizable = function(self, v) seen.resizable = v; return self end
      f.SetResizeBounds = function(self, ...) seen.bounds = { ... }; return self end
    end
    return f
  end
  local ns = {}
  T.Loader.loadAll(T.libka0sFiles, ns, m)
  T.Loader.loadAll(T.Loader.tocFiles("BankLedger.toc"), ns, m)
  ns:InitDB()
  ns.Schema:Register()
  ns.Ledger:Enable()
  ns.SessionWindow:Show()
  assertTrue(ns.SessionWindow:GetWindow() ~= nil, "the session window was not built")
  assertTrue(seen.resizable == true, "the session window was never made resizable")
  assertTrue(seen.bounds ~= nil, "the session window was never bounded")
  -- Only the first two: the minimum is this window's, and a maximum is whatever the grip adds.
  assertEqual(seen.bounds[1], ns.SessionWindow:MinFrameWidth())
  assertEqual(seen.bounds[2], MIN_H)
  ns.SessionWindow:Hide()
end)

test("a size change outside the grip writes no geometry", function()
  reset()
  SW:Show()
  local f = SW:GetWindow()
  NS.db.profile.settings.sessionWindow = {}
  local saves = counting(SW, "SaveGeometry", function()
    SW:ResetWindow()
    f:__fire("OnSizeChanged", 900, 400)
  end)
  assertEqual(saves, 0, "a size change wrote geometry")
  assertEqual(next(NS.db.profile.settings.sessionWindow), nil,
    "Reset position left geometry behind")
  SW:Hide()
end)

-- ── The simulation strip (BankLedger#24, preview-mode; LibKa0s-Sim-1.0 host contract H8) ──────
--
-- The session window draws a simulation's rows, so it wears the ledger window's marker while one
-- runs: its own W.TestStrip in the simulation flavor (kind "sim", f.simStrip), docked directly under
-- the title bar (dock = "title", AD-88-BL; it was hand-anchored 5 px in and 2 px down), the same
-- line, and the rows moved down by the strip's strip:BodyOffset(), its height (18; the host reserve
-- of HEIGHT + 4 is gone). Both windows read Database:DatasetKind(). Test mode never marks this window.

do
  local SS = dofile("tests/sim_support.lua")

  local function paneTop()
    local point, _, _, _, y = SW.pane:GetPoint(1)
    assertEqual(point, "TOPLEFT")
    return y
  end

  test("SessionWindow: a simulation's visit shows the strip under the title bar and moves the rows",
  function()
    local base
    SS.withSession("guild", function(sim)
      SS.chat(function() sim:Step() end)   -- guild data while away: no session
      SS.chat(function() sim:Step() end)   -- open the guild bank: the window opens
      SS.drain()
      local f = SW:GetWindow()
      assertTrue(f ~= nil and f:IsShown(), "the session window did not open on the simulated visit")
      local strip = f.simStrip
      assertTrue(strip ~= nil and strip:IsShown(), "no simulation strip on the session window")
      assertEqual(strip.kind, "sim", "the session window's strip is not the simulation flavor")
      assertEqual(strip.text:GetText(),
        NS.L["SIM: %s. Nothing here is saved. /bl sim stop ends it."]:format(NS.L["Guild bank"]))
      local p1, rel1, rp1, x1, y1 = strip:GetPoint(1)
      local p2, rel2, rp2, x2, y2 = strip:GetPoint(2)
      assertEqual(p1 .. ">" .. rp1, "TOPLEFT>BOTTOMLEFT")
      assertEqual(p2 .. ">" .. rp2, "TOPRIGHT>BOTTOMRIGHT")
      assertTrue(rel1 == f.titleBar and rel2 == f.titleBar, "the strip is not docked under the title bar")
      assertTrue(x1 == 0 and y1 == 0 and x2 == 0 and y2 == 0, "the strip is not flush under the bar: "
        .. table.concat({ x1, y1, x2, y2 }, ","))
      assertTrue(type(strip.BodyOffset) == "function", "the library did not dock the strip")
      assertEqual(strip:BodyOffset(), 18, "the strip's body offset is not its height")
      base = f._paneTop
      assertEqual(paneTop(), -(base + 18), "the rows did not move down by the strip's body offset")
    end)
    local f = SW:GetWindow()
    assertFalse(f.simStrip:IsShown(), "the strip outlived the simulation")
    assertEqual(paneTop(), -base, "the rows did not move back")
  end)

  -- TS-5 (docs/test-sim/2026-12-09/): `/bl session`'s preview fills the window with placeholder rows,
  -- so it wears the amber test strip (kind "test", f.testStrip) docked under the title bar, with its
  -- own line, and the rows move down by its body offset; turning the preview off takes it away.
  -- red under: no test strip on the session window while the preview shows.
  test("SessionWindow: the preview session carries the amber test strip, and turning it off hides it (TS-5)",
  function()
    reset()
    assertTrue(SW:TogglePreview(), "the preview did not start")
    local f = SW:GetWindow()
    local strip = f and f.testStrip
    local ok, err = pcall(function()
      assertTrue(strip ~= nil and strip:IsShown(), "no test strip on the preview session")
      assertEqual(strip.kind, "test", "the preview's strip is not the test flavor")
      assertEqual(strip.text:GetText(), NS.L["SAMPLE: a placeholder banking session, not a real visit."])
      local p1, rel1, rp1 = strip:GetPoint(1)
      assertEqual(p1 .. ">" .. rp1, "TOPLEFT>BOTTOMLEFT")
      assertTrue(rel1 == f.titleBar, "the strip is not docked under the title bar")
      assertEqual(paneTop(), -(f._paneTop + strip:BodyOffset()), "the rows did not make room")
      assertFalse(f.simStrip ~= nil and f.simStrip:IsShown(), "the simulation strip shows too")
    end)
    SW:TogglePreview()
    if not ok then error(err, 0) end
    assertFalse(strip:IsShown(), "the test strip outlived the preview")
    assertEqual(paneTop(), -f._paneTop, "the rows did not move back")
  end)

  test("SessionWindow: test mode puts no strip on the session window", function()
    NS.State.testRecords = {}
    SW:UpdateTestStrip()
    local f = SW:GetWindow()
    local shown = f and f.simStrip and f.simStrip:IsShown()
    NS.State.testRecords = nil
    SW:UpdateTestStrip()
    assertFalse(shown, "test mode marked the session window")
  end)
end
-- WT-BL (owner, 2026-12-18): the session window's title is the bare name and its view, no brand.
-- BL-63: the two are joined by a middle dot (standalone-windows, Title text).
test("SessionWindow: the title bar reads Bank Ledger \194\183 Current Banking Session, never the Ka0s brand",
function()
  reset()
  SW:StartSession("BANK_FRAME")
  local f = SW:GetWindow()
  local text = f and f.title:GetText()
  SW:EndSession()
  assertEqual(text, "Bank Ledger \194\183 Current Banking Session")
end)
