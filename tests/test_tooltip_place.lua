-- tests/test_tooltip_place.lua — where every tooltip this addon places itself opens (AD-92-BL,
-- LibKa0s#92; WowAddonStandards standalone-windows, *Tooltip placement*).
--
-- Each surface is classified once, here and in docs/ARCHITECTURE.md (## Tooltip placement):
--   * BODY (PlaceBeside, the window group as the group): the History table's rows and column
--     headers, the session window's rows and column headers, and every Insights card, bar, bar
--     side, stacked segment, strip column, list row and legend swatch;
--   * CHROME (PlaceAttached on the control): the filter bar's four buttons and both windows' mode
--     strips.
-- The title-bar controls are the library's (AttachTitleTip), pinned in tests/test_title_bar.lua.
--
-- Per surface the case hovers the element through its real OnEnter and asserts: the tooltip is
-- owned at ANCHOR_NONE (never the cursor, never a corner), the right placer ran with the hovered
-- element and, for a body element, the element's window as the group, the content is still there,
-- and leaving hides it. The fake-screen cases drive the real placers through NS.Util's two helpers
-- (right fits, right does not fit, and the fallback when nothing can be read), and a source guard
-- holds the addon's own files to no cursor anchor, no corner anchor and no cursor read.

local T = _G.BL_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local NOW = 1770000000

local function fresh()
  local m = T.makeMocks()
  local ns = {}
  T.Loader.loadAll(T.libka0sFiles, ns, m)
  T.Loader.loadAll(T.Loader.tocFiles("BankLedger.toc"), ns, m)
  ns:InitDB()
  ns.Schema:Register()
  ns.Ledger:Enable()
  return ns, m
end

-- A GameTooltip that records what a hover told it, and the two placers swapped for recorders that
-- answer as the real ones do when they place (so no fallback runs).
local function spy(m)
  local seen = { lines = {}, places = {}, shown = false, hidden = false }
  m.GameTooltip = {
    SetOwner = function(_, owner, anchor) seen.owner, seen.anchor = owner, anchor end,
    AddLine = function(_, text) seen.lines[#seen.lines + 1] = text end,
    AddDoubleLine = function(_, l, r) seen.lines[#seen.lines + 1] = tostring(l) .. "=" .. tostring(r) end,
    SetHyperlink = function(_, link) seen.link = link end,
    SetText = function(_, text) seen.lines[#seen.lines + 1] = text end,
    ClearLines = function() end,
    Show = function() seen.shown = true end,
    Hide = function() seen.hidden = true end,
    IsOwned = function(_, f) return f == seen.owner end,
    ClearAllPoints = function() end,
    SetPoint = function(_, point, rel, relPoint) seen.point, seen.rel, seen.relPoint = point, rel, relPoint end,
  }
  local Tip = m.LibStub("LibKa0s-Tooltip-1.0")
  local realB, realA = Tip.PlaceBeside, Tip.PlaceAttached
  Tip.PlaceBeside = function(tip, el, group)
    seen.places[#seen.places + 1] = { how = "beside", tip = tip, el = el, group = group, shown = seen.shown }
    return "right"
  end
  Tip.PlaceAttached = function(tip, el)
    seen.places[#seen.places + 1] = { how = "attached", tip = tip, el = el, shown = seen.shown }
    return "above"
  end
  seen.restore = function() Tip.PlaceBeside, Tip.PlaceAttached = realB, realA; m.GameTooltip = nil end
  return seen
end

-- Hover `el`, run the assertions, always restore the spies.
local function hover(m, el, check)
  local seen = spy(m)
  local ok, err = pcall(function()
    el:__fire("OnEnter")
    check(seen)
    el:__fire("OnLeave")
    assertTrue(seen.hidden, "leaving did not hide the tooltip")
  end)
  seen.restore()
  if not ok then error(err, 0) end
end

local function assertPlaced(seen, how, el, group, what)
  assertEqual(seen.anchor, "ANCHOR_NONE", what .. ": the tooltip is not owned at ANCHOR_NONE")
  assertTrue(seen.owner == el, what .. ": the tooltip is not owned by the hovered element")
  assertEqual(#seen.places, 1, what .. ": the tooltip was not placed exactly once")
  local p = seen.places[1]
  assertEqual(p.how, how, what .. ": the wrong placer")
  assertTrue(p.el == el, what .. ": placed against something other than the hovered element")
  assertTrue(p.shown, what .. ": placed before Show, so its size was not known")
  if group then assertTrue(p.group == group, what .. ": the group is not the element's window") end
end

local function entry(over)
  local x = { ts = NOW, char = "Mock-Realm", classFile = "MAGE", kind = "ITEM", direction = "DEPOSIT",
    store = "BANK", itemID = 2589, itemName = "Linen Cloth", quality = 1, quantity = 10,
    itemLink = "|cffffffff|Hitem:2589::::::::70:::::|h[Linen Cloth]|h|r" }
  for k, v in pairs(over or {}) do x[k] = v end
  return x
end

-- ── Body: the History table ─────────────────────────────────────────────────────

test("tooltips: a History row's item tooltip opens beside the ledger window, not off its corner", function()
  -- red under: GameTooltip:SetOwner(row, "ANCHOR_RIGHT") in LT:BuildRow's OnEnter.
  local ns, m = fresh()
  ns.Browser:Show()
  local win = ns.Browser:GetWindow()
  local row = ns.LedgerTable:BuildRow()
  row.item = { kind = "row", entry = entry() }
  hover(m, row, function(seen)
    assertPlaced(seen, "beside", row, win, "History item row")
    assertTrue(seen.link ~= nil, "the item tooltip lost its hyperlink")
    assertTrue(seen.lines[1]:find("Shift-click to link", 1, true) ~= nil, "the hint line is gone")
  end)
  row.item = { kind = "row", entry = entry({ kind = "MONEY", itemLink = false, quantity = 12345 }) }
  hover(m, row, function(seen)
    assertPlaced(seen, "beside", row, win, "History money row")
    assertTrue(#seen.lines >= 2, "the money tooltip lost its lines")
  end)
end)

test("tooltips: a History column header is a body element, placed beside the ledger window", function()
  -- red under: GameTooltip:SetOwner(btn, "ANCHOR_BOTTOM") in LT:MakeHeaderButton.
  local ns, m = fresh()
  ns.Browser:Show()
  local btn = ns.LedgerTable:MakeHeaderButton(ns.LedgerTable:Column("item"))
  hover(m, btn, function(seen)
    assertPlaced(seen, "beside", btn, ns.Browser:GetWindow(), "History column header")
    assertTrue(#seen.lines >= 1, "the column tooltip lost its label")
  end)
end)

-- ── Body: the session window ────────────────────────────────────────────────────

test("tooltips: a session row and a session column header open beside the session window", function()
  -- red under: ANCHOR_RIGHT in SW:BuildRow's OnEnter, ANCHOR_BOTTOM in SW:BuildHeaderCells.
  local ns, m = fresh()
  ns.SessionWindow:Show()
  local win = ns.SessionWindow:GetWindow()
  local row = ns.SessionWindow:BuildRow()
  row.entry = entry()
  hover(m, row, function(seen)
    assertPlaced(seen, "beside", row, win, "session item row")
    assertTrue(seen.link ~= nil, "the item tooltip lost its hyperlink")
  end)
  row.entry = entry({ kind = "MONEY", itemLink = false, quantity = 500 })
  hover(m, row, function(seen) assertPlaced(seen, "beside", row, win, "session money row") end)
  local _, cell = next(ns.SessionWindow.headerFrame.cells)
  assertTrue(cell ~= nil, "the session window built no header cell")
  hover(m, cell, function(seen)
    assertPlaced(seen, "beside", cell, win, "session column header")
    assertTrue(#seen.lines >= 1, "the column tooltip lost its label")
  end)
end)

-- ── Body: Insights ──────────────────────────────────────────────────────────────

test("tooltips: every Insights widget's tip opens beside the ledger window, never at the cursor", function()
  -- red under: W.CursorTooltip's GetCursorPosition point, ANCHOR_BOTTOM on the card, ANCHOR_TOP on
  -- the strip column.
  local ns, m = fresh()
  ns.Browser:Show()
  local win = ns.Browser:GetWindow()
  local W = ns.InsightsWidgets
  local parent = m.CreateFrame("Frame", nil, win)
  local card = W.MakeCard(parent); card._tip, card._caption = "card body", "Card"
  local bar = W.MakeBar(parent); bar._tip = "bar tip"
  local split = W.MakeSplitBar(parent); split.left._tip = "left tip"
  local stack = W.MakeStackedBar(parent)
  local strip = W.MakeStripBar(parent); strip._tip = "strip tip"
  local list = W.MakeListRow(parent); list._tip = "list tip"
  local swatch = W.MakeSwatch(parent); swatch._tip = "swatch tip"
  local b2b = W.MakeBackToBackBar(parent); b2b._tip = "b2b tip"; b2b.leftSide._tip = "b2b side tip"
  stack._tip = "stack tip"; stack.segs[1]._tip = "seg tip"
  local els = { card = card, bar = bar, ["split side"] = split.left, strip = strip, list = list, swatch = swatch,
    ["stacked bar"] = stack, ["stacked segment"] = stack.segs[1], ["back-to-back bar"] = b2b,
    ["back-to-back side"] = b2b.leftSide }
  for name, el in pairs(els) do
    hover(m, el, function(seen)
      assertPlaced(seen, "beside", el, win, "Insights " .. name)
      assertTrue(#seen.lines >= 1, "Insights " .. name .. ": the tip lost its text")
    end)
  end
end)

-- ── Chrome: the filter bar and the mode strips ──────────────────────────────────

test("tooltips: a filter-bar button's tip is attached above the button", function()
  -- red under: GameTooltip:SetOwner(b, "ANCHOR_BOTTOM") in makeBarButton.
  local ns, m = fresh()
  ns.Browser:Show()
  local btn = ns.Browser._exportBtn
  hover(m, btn, function(seen)
    assertPlaced(seen, "attached", btn, nil, "filter-bar Export")
    assertTrue((seen.lines[1] or ""):find("Export", 1, true) ~= nil, "the button's words are gone")
  end)
end)

test("tooltips: both windows' mode strips attach their tip above the strip", function()
  -- red under: ANCHOR_BOTTOM in Browser's buildModeStrip and SessionWindow's buildStrip.
  local ns, m = fresh()
  ns.Browser:Show()
  ns.SessionWindow:Show()
  local strips = { ledger = ns.Browser:GetWindow().testStrip, session = ns.SessionWindow:GetWindow().simStrip }
  for name, strip in pairs(strips) do
    assertTrue(strip ~= nil, name .. ": no mode strip was built")
    hover(m, strip, function(seen)
      assertPlaced(seen, "attached", strip, nil, name .. " mode strip")
      assertTrue(#seen.lines >= 2, name .. ": the strip tooltip lost its lines")
    end)
  end
end)

-- ── The helpers on the fake screen ──────────────────────────────────────────────

test("tooltips: Util.TipBeside opens right of the window when it fits, left when it does not, top level with the row",
  function()
    local ns, m = fresh()
    local scr = dofile("tests/_kit/mock_screen.lua")(m, { width = 1920, height = 1080 })
    local ok, err = pcall(function()
      local win = scr.frame{ left = 400, bottom = 300, width = 300, height = 400 }
      local row = scr.frame{ left = 400, bottom = 580, width = 300, height = 20, parent = win }
      local tip = scr.tooltip{ width = 250, height = 90 }
      ns.Util.TipOwn(row, tip)
      assertEqual(ns.Util.TipBeside(tip, row, win), "right")
      local l, _, _, t = scr.rectOf(tip)
      assertEqual(l, 702, "the tooltip's left is not the window's right edge + 2")
      assertEqual(t, 600, "the tooltip's top is not level with the row's top")
      win:__place(1500, 300, 300, 400)
      row:__place(1500, 580, 300, 20)
      assertEqual(ns.Util.TipBeside(tip, row, win), "left")
      local _, _, r, t2 = scr.rectOf(tip)
      assertEqual(r, 1498, "the tooltip's right is not the window's left edge - 2")
      assertEqual(t2, 600, "the tooltip's top is not level with the row's top")
      assertTrue(not scr.ops(tip):find("SetOwner", 1, true) or tip.__log[1].anchor == "ANCHOR_NONE",
        "the tooltip was owned at a client anchor")
    end)
    scr.restore()
    if not ok then error(err, 0) end
  end)

test("tooltips: Util.TipAttached centers the tip 2 px above its control", function()
  local ns, m = fresh()
  local scr = dofile("tests/_kit/mock_screen.lua")(m, { width = 1920, height = 1080 })
  local ok, err = pcall(function()
    local btn = scr.frame{ left = 800, bottom = 500, width = 60, height = 20 }
    local tip = scr.tooltip{ width = 200, height = 40 }
    ns.Util.TipOwn(btn, tip)
    assertEqual(ns.Util.TipAttached(tip, btn), "above")
    local l, b, r = scr.rectOf(tip)
    assertEqual(b, 522, "the tooltip's bottom is not the control's top + 2")
    assertEqual((l + r) / 2, 830, "the tooltip is not centered on the control")
  end)
  scr.restore()
  if not ok then error(err, 0) end
end)

test("tooltips: with geometry it cannot read, a helper attaches above the element, never at the cursor",
  function()
    local ns, m = fresh()
    local seen = spy(m)
    local Tip = m.LibStub("LibKa0s-Tooltip-1.0")
    Tip.PlaceBeside = function() return nil end
    Tip.PlaceAttached = function() return nil end
    local el = m.CreateFrame("Frame", nil, m.UIParent)
    local ok, err = pcall(function()
      local tip = ns.Util.TipOwn(el)
      assertTrue(tip == m.GameTooltip, "TipOwn did not answer GameTooltip")
      assertEqual(seen.anchor, "ANCHOR_NONE")
      for _, place in ipairs({ ns.Util.TipBeside, ns.Util.TipAttached }) do
        seen.point = nil
        -- "attached" is LibKa0s-Tooltip-1.0's PlaceOr answer for its relative fallback (RV124A-BL).
        assertEqual(place(tip, el), "attached", "an unreadable placement answered a side")
        assertTrue(seen.point == "BOTTOM" and seen.rel == el and seen.relPoint == "TOP",
          "the fallback is not above the element")
      end
    end)
    seen.restore()
    if not ok then error(err, 0) end
  end)

-- ── The library's wrappers (Tooltip minor 2, RV124A-BL) ─────────────────────────
-- PlaceOr is the place-or-attach-above rule the helpers wrote themselves, HideFor the leave that
-- hides only a tooltip its own element still owns, FollowGrowth the re-place of an item tooltip
-- whose data arrives after Show. Each degrades to the old path where the library lacks it.

test("tooltips: both helpers place through the library's PlaceOr, so Replace re-runs the whole chain",
  function()
    -- red under: Util calling PlaceBeside / PlaceAttached itself, remembered as those placers.
    local ns, m = fresh()
    local scr = dofile("tests/_kit/mock_screen.lua")(m, { width = 1920, height = 1080 })
    local ok, err = pcall(function()
      local win = scr.frame{ left = 400, bottom = 300, width = 300, height = 400 }
      local row = scr.frame{ left = 400, bottom = 580, width = 300, height = 20, parent = win }
      local tip = scr.tooltip{ width = 250, height = 90 }
      ns.Util.TipOwn(row, tip)
      assertEqual(ns.Util.TipBeside(tip, row, win), "right")
      local last = rawget(tip, "__ka0sTip")
      assertEqual(last and last.kind, "PlaceOr", "TipBeside did not place through PlaceOr")
      assertEqual(last.b, "body", "TipBeside is not the body kind")
      assertTrue(last.c == win, "TipBeside did not pass the window group")
      local btn = scr.frame{ left = 800, bottom = 500, width = 60, height = 20 }
      ns.Util.TipOwn(btn, tip)
      assertEqual(ns.Util.TipAttached(tip, btn), "above")
      last = rawget(tip, "__ka0sTip")
      assertEqual(last.kind, "PlaceOr", "TipAttached did not place through PlaceOr")
      assertEqual(last.b, "chrome", "TipAttached is not the chrome kind")
    end)
    scr.restore()
    if not ok then error(err, 0) end
  end)

test("tooltips: without PlaceOr (Tooltip minor 1) the helpers keep the old placers and the fallback", function()
  local ns, m = fresh()
  local seen = spy(m)
  local Tip = m.LibStub("LibKa0s-Tooltip-1.0")
  local realOr = Tip.PlaceOr
  Tip.PlaceOr = nil
  local ok, err = pcall(function()
    local el = m.CreateFrame("Frame", nil, m.UIParent)
    local tip = ns.Util.TipOwn(el)
    assertEqual(ns.Util.TipBeside(tip, el, "group"), "right")
    assertEqual(seen.places[1].how, "beside")
    assertEqual(ns.Util.TipAttached(tip, el), "above")
    assertEqual(seen.places[2].how, "attached")
    Tip.PlaceBeside = function() return nil end
    Tip.PlaceAttached = function() return nil end
    seen.point = nil
    assertEqual(ns.Util.TipBeside(tip, el), "attached")
    assertTrue(seen.point == "BOTTOM" and seen.rel == el, "the degraded fallback is not above the element")
  end)
  Tip.PlaceOr = realOr
  seen.restore()
  if not ok then error(err, 0) end
end)

-- Every element that hides a tooltip on leave, one per site family.
local function leaveSites(ns, m)
  ns.Browser:Show()
  ns.SessionWindow:Show()
  local win = ns.Browser:GetWindow()
  local W = ns.InsightsWidgets
  local parent = m.CreateFrame("Frame", nil, win)
  local card = W.MakeCard(parent); card._tip, card._caption = "card body", "Card"
  local bar = W.MakeBar(parent); bar._tip = "bar tip"
  local stack = W.MakeStackedBar(parent); stack.segs[1]._tip = "seg tip"
  local list = W.MakeListRow(parent); list._tip = "list tip"
  local row = ns.LedgerTable:BuildRow()
  row.item = { kind = "row", entry = entry() }
  local srow = ns.SessionWindow:BuildRow()
  srow.entry = entry()
  local _, cell = next(ns.SessionWindow.headerFrame.cells)
  return {
    ["History row"] = row,
    ["History header"] = ns.LedgerTable:MakeHeaderButton(ns.LedgerTable:Column("item")),
    ["session row"] = srow,
    ["session header"] = cell,
    ["session strip"] = ns.SessionWindow:GetWindow().simStrip,
    ["ledger strip"] = win.testStrip,
    ["filter-bar Export"] = ns.Browser._exportBtn,
    ["Insights card"] = card, ["Insights bar"] = bar, ["Insights segment"] = stack.segs[1],
    ["Insights list row"] = list,
  }
end

test("tooltips: a leave hides the tooltip only while the element still owns it (HideFor)", function()
  -- red under: the unconditional GameTooltip:Hide() every OnLeave ran, which hid a tooltip another
  -- element or addon had taken over since.
  local ns, m = fresh()
  for name, el in pairs(leaveSites(ns, m)) do
    local seen = spy(m)
    local ok, err = pcall(function()
      el:__fire("OnEnter")
      assertTrue(seen.owner == el, name .. ": the hover did not own the tooltip")
      seen.owner = {}   -- someone else takes the tooltip over
      el:__fire("OnLeave")
      assertTrue(not seen.hidden, name .. ": the leave hid a tooltip it no longer owns")
    end)
    seen.restore()
    if not ok then error(err, 0) end
  end
end)

test("tooltips: without HideFor (Tooltip minor 1) a leave hides the tooltip as before", function()
  local ns, m = fresh()
  local Tip = m.LibStub("LibKa0s-Tooltip-1.0")
  local realHide = Tip.HideFor
  Tip.HideFor = nil
  local seen = spy(m)
  local ok, err = pcall(function()
    local row = ns.LedgerTable:BuildRow()
    row.item = { kind = "row", entry = entry() }
    ns.Browser:Show()
    row:__fire("OnEnter")
    seen.owner = {}
    row:__fire("OnLeave")
    assertTrue(seen.hidden, "the degraded leave did not hide the tooltip")
  end)
  Tip.HideFor = realHide
  seen.restore()
  if not ok then error(err, 0) end
end)

-- The spy, able to be hooked and shown, so FollowGrowth takes it.
local function growSpy(m)
  local seen = spy(m)
  seen.hooks = {}
  m.GameTooltip.HookScript = function(_, script, fn)
    seen.hooks[script] = seen.hooks[script] or {}
    table.insert(seen.hooks[script], fn)
  end
  m.GameTooltip.IsShown = function() return seen.shown and not seen.hidden end
  seen.grow = function()
    for _, fn in ipairs(seen.hooks.OnSizeChanged or {}) do fn(m.GameTooltip) end
  end
  return seen
end

test("tooltips: an item row's tooltip is placed again when it grows after Show (FollowGrowth)", function()
  -- red under: one TipBeside after Show and nothing after, so an uncached item's late lines grew the
  -- tooltip past the screen's bottom edge from a top clamped with the short height.
  local ns, m = fresh()
  ns.Browser:Show()
  ns.SessionWindow:Show()
  local row = ns.LedgerTable:BuildRow()
  row.item = { kind = "row", entry = entry() }
  local srow = ns.SessionWindow:BuildRow()
  srow.entry = entry()
  local groups = { [row] = ns.Browser:GetWindow(), [srow] = ns.SessionWindow:GetWindow() }
  for el, group in pairs(groups) do
    local seen = growSpy(m)
    local ok, err = pcall(function()
      el:__fire("OnEnter")
      assertEqual(#seen.places, 1, "the item tooltip was not placed once on Show")
      seen.grow()
      assertEqual(#seen.places, 2, "the item tooltip was not placed again when it grew")
      assertTrue(seen.places[2].el == el and seen.places[2].group == group,
        "the re-place is not beside the element's window")
      m.__fireTimers()
      assertEqual(#seen.places, 3, "the next-frame pass did not place the item tooltip again")
      seen.owner = {}
      seen.grow()
      assertEqual(#seen.places, 3, "a tooltip taken over by another owner was still re-placed")
    end)
    seen.restore()
    if not ok then error(err, 0) end
  end
end)

test("tooltips: a money row's tooltip, whose lines are all there at Show, does not follow growth", function()
  local ns, m = fresh()
  ns.Browser:Show()
  local row = ns.LedgerTable:BuildRow()
  row.item = { kind = "row", entry = entry({ kind = "MONEY", itemLink = false, quantity = 12345 }) }
  local seen = growSpy(m)
  local ok, err = pcall(function()
    row:__fire("OnEnter")
    seen.grow()
    assertEqual(#seen.places, 1, "the money tooltip was placed again")
  end)
  seen.restore()
  if not ok then error(err, 0) end
end)

-- ── The window group ────────────────────────────────────────────────────────────

test("tooltips: one window-group lookup, the ledger window, serves the table and Insights", function()
  -- red under: the lookup missing from NS.Util, or a copy of it left in the table or the widgets.
  local ns = fresh()
  assertTrue(type(ns.Util.TipWindowGroup) == "function", "NS.Util.TipWindowGroup is missing")
  local win = {}
  local realB = ns.Browser
  ns.Browser = { GetWindow = function() return win end }
  local got = ns.Util.TipWindowGroup()
  ns.Browser = nil
  local none = ns.Util.TipWindowGroup()
  ns.Browser = realB
  assertTrue(got == win, "the group is not the ledger window")
  assertEqual(none, nil, "the group is not nil before the ledger window exists")
  assertEqual(ns.LedgerTable and ns.LedgerTable.WindowGroup, nil, "the table keeps its own copy of the lookup")
  for _, path in ipairs({ "modules/LedgerTable.lua", "modules/InsightsWidgets.lua" }) do
    local src = T.Loader.readFile(path)
    assertTrue(not src:find("Browser:GetWindow", 1, true), path .. " looks the ledger window up itself")
  end
end)

-- ── Source guard ────────────────────────────────────────────────────────────────

-- The files the guard reads: every TOC-listed .lua, plus every .lua and .xml git knows of (tracked
-- or untracked, ignored files left out) outside libs/ and tests/, so a file loaded through an XML
-- include or a Bindings.xml script is guarded too, not only what the TOC names. It fails rather
-- than passes when it cannot look (no io.popen, or git answers nothing).
local function guardedFiles()
  local files, seen = {}, {}
  local function add(f)
    f = f:gsub("\r", ""):gsub("\\", "/")
    if f == "" or seen[f] or f:match("^libs/") or f:match("^tests/") then return end
    if not (f:match("%.lua$") or f:match("%.xml$")) then return end
    seen[f] = true
    files[#files + 1] = f
  end
  for _, f in ipairs(T.Loader.tocFiles("BankLedger.toc")) do add(f) end
  assertTrue(io.popen ~= nil, "the guard cannot list the repo's files: io.popen is unavailable")
  local p = assert(io.popen("git ls-files -co --exclude-standard -- '*.lua' '*.xml' 2>/dev/null"))
  local listed = 0
  for line in p:lines() do listed = listed + 1; add(line) end
  p:close()
  assertTrue(listed > 20, "the guard found too few files in git to be reading the repo")
  return files
end

-- A source with its comments stripped: Lua's block and line comments, and XML's <!-- -->.
local function stripComments(path, src)
  if path:match("%.xml$") then return (src:gsub("<!%-%-.-%-%->", "")) end
  return (src:gsub("%-%-%[%[.-%]%]", ""):gsub("%-%-[^\n]*", ""))
end

test("tooltips: the source guard reads the whole repo, XML includes and Bindings.xml too", function()
  -- red under a guard that reads only the TOC: Bindings.xml is not TOC-listed.
  local seen = {}
  for _, f in ipairs(guardedFiles()) do seen[f] = true end
  assertTrue(seen["Bindings.xml"], "the guard does not read Bindings.xml")
  for _, f in ipairs(T.Loader.tocFiles("BankLedger.toc")) do
    assertTrue(seen[f], "the guard skips the TOC-listed " .. f)
  end
  for f in pairs(seen) do
    assertTrue(not f:match("^libs/") and not f:match("^tests/"), "the guard reads read-only " .. f)
  end
end)

test("tooltips: the addon's own code anchors no tooltip at the cursor or a corner, and reads no cursor", function()
  -- red under: any ANCHOR_* literal other than ANCHOR_NONE, a GetCursorPosition call, or a
  -- GameTooltip:SetOwner outside core/Util.lua's TipOwn. Comments are stripped first.
  for _, path in ipairs(guardedFiles()) do
    local fh = assert(io.open(path, "rb"))
    local src = fh:read("*a"); fh:close()
    src = stripComments(path, src)
    for anchor in src:gmatch("ANCHOR_[%u_]+") do
      assertEqual(anchor, "ANCHOR_NONE", path .. " anchors a tooltip at " .. anchor)
    end
    assertTrue(not src:find("GetCursorPosition", 1, true), path .. " places by the cursor")
    if path ~= "core/Util.lua" then
      assertTrue(not src:find("GameTooltip:SetOwner", 1, true), path .. " owns GameTooltip itself, past Util.TipOwn")
    end
  end
end)
