-- tests/test_minimize.lua — the minimize mark and the fold on this addon's two windows (MIN-BL of
-- Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md; standalone-windows,
-- *The minimize mark*, WowAddonStandards v2.132.0; LibKa0s#137 and #139).
--
-- The ledger window and the Current Banking Session window are standalone titled windows, so each
-- carries the library's stock minimize mark (HeaderButtons' `spec.minimize`) and folds through one
-- `W.Fold` to its title bar. The Export modal and the copy window are carved out (ruling D7).
--
-- CHARACTERIZATION FIRST. The cases under "before the fold" were committed green before the change:
-- they pin what an expanded window draws (its body, its resize grip, its saved geometry), which the
-- fold must give back unchanged.

local T = _G.BL_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

-- A fresh, fully loaded addon (the shared NS built these windows long ago), with `m` its mocks.
local function fresh(profile)
  local m = T.makeMocks()
  local ns = {}
  T.Loader.loadAll(T.libka0sFiles, ns, m)
  T.Loader.loadAll(T.Loader.tocFiles("BankLedger.toc"), ns, m)
  ns:InitDB()
  ns.Schema:Register()
  ns.Ledger:Enable()
  if type(profile) == "function" then profile(ns.db.profile.settings) end
  return ns, m
end

local function ledger(ns)
  ns.Browser:Show()
  return ns.Browser:GetWindow()
end

local function session(ns)
  ns.SessionWindow:Show()
  return ns.SessionWindow:GetWindow()
end

-- ── before the fold (characterization) ───────────────────────────────────────────────────────────

test("minimize (characterization): the ledger window opens with its chrome, panes and grip shown", function()
  local ns = fresh()
  local f = ledger(ns)
  assertTrue(f:IsShown(), "the window shows")
  assertTrue(f.tabStrip:IsShown(), "the tab strip shows")
  assertTrue(f.filterHost:IsShown(), "the filter bar shows")
  assertTrue(f.footer:IsShown(), "the footer shows")
  assertTrue(f.resizeGrip ~= nil and f.resizeGrip:IsShown(), "the resize grip shows")
  assertTrue(f.panes.History:IsShown(), "the active tab's pane shows")
  assertTrue(not f.panes.Insights:IsShown(), "the other tab's pane stays hidden")
end)

test("minimize (characterization): the session window opens with its pane and grip shown", function()
  local ns = fresh()
  local f = session(ns)
  assertTrue(f:IsShown(), "the window shows")
  assertTrue(ns.SessionWindow.pane:IsShown(), "the rows' pane shows")
  assertTrue(f.resizeGrip ~= nil and f.resizeGrip:IsShown(), "the resize grip shows")
end)

test("minimize (characterization): each window saves the size and point it stands at", function()
  local ns, m = fresh()
  for _, w in ipairs({ { ns.Browser, ledger(ns), "window" }, { ns.SessionWindow, session(ns), "sessionWindow" } }) do
    local owner, f, key = w[1], w[2], w[3]
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", m.UIParent, "TOPLEFT", 120, -80)
    f:SetSize(1100, 700)
    owner:SaveGeometry()
    local g = ns.db.profile.settings[key]
    assertEqual(g.point, "TOPLEFT", key .. ": point")
    assertEqual(g.x, 120, key .. ": x")
    assertEqual(g.y, -80, key .. ": y")
    assertEqual(g.w, 1100, key .. ": width")
    assertEqual(g.h, 700, key .. ": height")
  end
end)

test("minimize (characterization): the session preview's test strip shows under the title bar and goes with the preview",
  function()
    local ns = fresh()
    local SW = ns.SessionWindow
    assertTrue(SW:TogglePreview(), "the preview starts")
    local f = SW:GetWindow()
    assertTrue(f.testStrip ~= nil and f.testStrip:IsShown(), "the preview's strip shows")
    SW:TogglePreview()
    assertTrue(not f.testStrip:IsShown(), "and hides when the preview ends")
  end)

test("minimize (characterization): test mode shows the ledger window's amber strip", function()
  local ns = fresh()
  ns.LedgerTable:SetTestMode(true)
  local f = ns.Browser:GetWindow()
  assertTrue(f.testStrip ~= nil and f.testStrip:IsShown(), "the test strip shows")
  assertTrue(not f.testBadge:IsShown(), "the title badge is only the degraded marker")
  ns.LedgerTable:SetTestMode(false)
  assertTrue(not f.testStrip:IsShown(), "the strip hides when test mode ends")
end)

-- ── the fold ─────────────────────────────────────────────────────────────────────────────────────

-- The two windows, each with its owner module, its profile keys and what its body is.
local WINDOWS = {
  { name = "ledger", open = ledger, owner = function(ns) return ns.Browser end,
    geo = "window", key = "windowMinimized" },
  { name = "session", open = session, owner = function(ns) return ns.SessionWindow end,
    geo = "sessionWindow", key = "sessionWindowMinimized" },
}

--- The frames the fold hides on `w`'s window, by name.
local function bodyOf(ns, w, f)
  if w.name == "ledger" then
    return { tabStrip = f.tabStrip, filterHost = f.filterHost, footer = f.footer, History = f.panes.History }
  end
  return { pane = ns.SessionWindow.pane }
end

local HEADER_H = 32   -- the 30 px title bar inside the 1 px edges, where the mock cannot measure the band

test("minimize: each window carries the stock mark inward of settings; the export modal carries none (D7)",
  function()
    local ns = fresh()
    local order = { ledger = "lock,minimize,settings,close", session = "minimize,settings,close" }
    for _, w in ipairs(WINDOWS) do
      local f = w.open(ns)
      local hb = f.headerButtons
      assertEqual(table.concat(hb.order, ","), order[w.name], w.name .. ": the marks, left to right")
      assertTrue(hb.minimize ~= nil and f.minimizeButton == hb.minimize, w.name .. ": the mark is not recorded")
      assertTrue(f.fold ~= nil and rawget(f.fold, "__isFold") == true, w.name .. ": no W.Fold controller")
      assertEqual(hb.minimize.__tip, "Minimize window", w.name .. ": the expanded face's tip")
    end
    local export = ns.Export:Open({})
    assertTrue(export.headerButtons == nil or export.headerButtons.minimize == nil,
      "export: a companion modal drew the minimize mark")
  end)

test("minimize: a click folds each window to its title bar, and a second click gives it all back", function()
  local ns = fresh()
  for _, w in ipairs(WINDOWS) do
    local f = w.open(ns)
    f:SetSize(1100, 700)
    local body = bodyOf(ns, w, f)
    f.minimizeButton:__fire("OnClick", "LeftButton")
    assertTrue(f:IsShown(), w.name .. ": a folded window stays on screen")
    assertEqual(f:GetHeight(), HEADER_H, w.name .. ": folded to the title bar's height")
    assertEqual(f:GetWidth(), 1100, w.name .. ": the width is never touched")
    for k, part in pairs(body) do assertTrue(not part:IsShown(), w.name .. ": " .. k .. " still shows folded") end
    assertTrue(not f.resizeGrip:IsShown(), w.name .. ": the resize grip still shows folded")
    assertTrue(f.minimizeButton:GetMinimized(), w.name .. ": the mark wears the expand face")
    assertEqual(f.minimizeButton.__tip, "Expand window", w.name .. ": the folded face's tip")
    assertEqual(ns.db.profile.settings[w.key], true, w.name .. ": the folded state is the profile's")
    f.minimizeButton:__fire("OnClick", "LeftButton")
    assertEqual(f:GetHeight(), 700, w.name .. ": the expand gives the height back")
    for k, part in pairs(body) do assertTrue(part:IsShown(), w.name .. ": " .. k .. " is not back") end
    assertTrue(f.resizeGrip:IsShown(), w.name .. ": the grip is not back")
    assertEqual(ns.db.profile.settings[w.key], false, w.name .. ": the expanded state is the profile's")
  end
  local f = ns.Browser:GetWindow()
  assertTrue(not f.panes.Insights:IsShown(), "ledger: the expand showed the inactive tab's pane too")
end)

test("minimize: a fold never changes the saved size or position", function()
  local ns, m = fresh()
  for _, w in ipairs(WINDOWS) do
    local f = w.open(ns)
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", m.UIParent, "TOPLEFT", 140, -60)
    f:SetSize(1000, 650)
    w.owner(ns):SaveGeometry()
    f.minimizeButton:__fire("OnClick", "LeftButton")
    w.owner(ns):SaveGeometry()
    local g = ns.db.profile.settings[w.geo]
    assertEqual(g.h, 650, w.name .. ": the folded height was written as the window's size")
    assertEqual(g.w, 1000, w.name .. ": width")
    assertEqual(g.point, "TOPLEFT", w.name .. ": point")
    assertEqual(g.x, 140, w.name .. ": x")
    assertEqual(g.y, -60, w.name .. ": y")
    local point, _, _, x, y = f:GetPoint(1)
    assertTrue(point == "TOPLEFT" and x == 140 and y == -60, w.name .. ": the fold moved the window")
    f:Hide()   -- the OnHide save, while folded
    assertEqual(ns.db.profile.settings[w.geo].h, 650, w.name .. ": the hide saved the folded height")
    w.owner(ns):OnLogout()
    assertEqual(ns.db.profile.settings[w.geo].h, 650, w.name .. ": the logout saved the folded height")
  end
end)

test("minimize: a window comes back folded from the profile, at its saved size once expanded", function()
  local ns = fresh(function(s)
    s.windowMinimized, s.sessionWindowMinimized = true, true
    s.window = { point = "TOPLEFT", x = 10, y = -10, w = 1200, h = 720 }
    s.sessionWindow = { point = "TOPLEFT", x = 20, y = -20, w = 900, h = 420 }
  end)
  local saved = { ledger = 720, session = 420 }
  for _, w in ipairs(WINDOWS) do
    local f = w.open(ns)
    assertEqual(f:GetHeight(), HEADER_H, w.name .. ": did not open folded")
    assertTrue(f.minimizeButton:GetMinimized(), w.name .. ": the mark does not wear the expand face")
    assertTrue(not f.resizeGrip:IsShown(), w.name .. ": the grip shows on a folded load")
    f.minimizeButton:__fire("OnClick", "LeftButton")
    assertEqual(f:GetHeight(), saved[w.name], w.name .. ": the expand did not give back the saved height")
  end
end)

test("minimize: a profile switch lays each window out from the new profile's state", function()
  local ns = fresh()
  for _, w in ipairs(WINDOWS) do
    local f = w.open(ns)
    f:SetSize(1000, 600)
    ns.db.profile.settings[w.geo] = { point = "CENTER", x = 0, y = 0, w = 1000, h = 600 }
    ns.db.profile.settings[w.key] = true
    w.owner(ns):ApplyGeometry()   -- what the profile event runs (core/Database.lua)
    assertEqual(f:GetHeight(), HEADER_H, w.name .. ": the new profile's folded state was not laid")
    ns.db.profile.settings[w.key] = false
    w.owner(ns):ApplyGeometry()
    assertEqual(f:GetHeight(), 600, w.name .. ": the new profile's expanded state was not laid")
  end
end)

test("minimize: an existing profile starts expanded (the defaults are false)", function()
  local ns = fresh()
  assertEqual(ns.db.profile.settings.windowMinimized, false)
  assertEqual(ns.db.profile.settings.sessionWindowMinimized, false)
  for _, w in ipairs(WINDOWS) do
    local f = w.open(ns)
    assertTrue(not f.minimizeButton:GetMinimized(), w.name .. ": opened folded")
  end
end)

test("minimize: neither window hosts a secure child, so each folds in combat", function()
  local ns, m = fresh()
  m.InCombatLockdown = function() return true end
  local ok, err = pcall(function()
    for _, w in ipairs(WINDOWS) do
      local f = w.open(ns)
      f:SetSize(1000, 600)
      assertTrue(f.fold.spec.secure ~= true, w.name .. ": declared secure")
      f.minimizeButton:__fire("OnClick", "LeftButton")
      assertEqual(f:GetHeight(), HEADER_H, w.name .. ": refused to fold in combat")
      f.minimizeButton:__fire("OnClick", "LeftButton")
      assertEqual(f:GetHeight(), 600, w.name .. ": refused to expand in combat")
    end
  end)
  m.InCombatLockdown = function() return false end
  if not ok then error(err, 0) end
end)

test("minimize: the ledger window's mode strip hides with the body and the title bar says the mode", function()
  local ns = fresh()
  ns.LedgerTable:SetTestMode(true)
  local f = ns.Browser:GetWindow()
  f.minimizeButton:__fire("OnClick", "LeftButton")
  assertTrue(not f.testStrip:IsShown(), "the test strip shows over a folded window")
  assertTrue(f.testBadge:IsShown(), "a folded window in test mode carries no marker in its title bar")
  assertEqual(f.testBadge:GetText(), "TEST MODE")
  ns.Browser:UpdateTestStrip()   -- a dataset change while folded keeps the strip down
  assertTrue(not f.testStrip:IsShown(), "a dataset change re-showed the strip while folded")
  f.minimizeButton:__fire("OnClick", "LeftButton")
  assertTrue(f.testStrip:IsShown(), "the strip is not back after the expand")
  assertTrue(not f.testBadge:IsShown(), "the badge stays beside the strip")
  ns.LedgerTable:SetTestMode(false)
end)

test("minimize: a tab switch while folded keeps every pane down", function()
  local ns = fresh()
  local f = ledger(ns)
  f.minimizeButton:__fire("OnClick", "LeftButton")
  ns.Browser:SelectTab("Insights")
  assertTrue(not f.panes.Insights:IsShown(), "the switch showed a pane on a folded window")
  ns.Browser:Show()
  assertTrue(not f.panes.Insights:IsShown(), "a re-show showed a pane on a folded window")
  f.minimizeButton:__fire("OnClick", "LeftButton")
  assertTrue(f.panes.Insights:IsShown() and not f.panes.History:IsShown(), "the expand did not show the active tab")
  ns.Browser:SelectTab("History")
end)

test("minimize: an expand repaints the Insights pane, which skips its refreshes while folded", function()
  local ns = fresh()
  local f = ledger(ns)
  ns.Browser:SelectTab("Insights")
  f.minimizeButton:__fire("OnClick", "LeftButton")
  local I, real, calls = ns.Insights, ns.Insights.Refresh, 0
  I.Refresh = function(self, ...) calls = calls + 1; return real(self, ...) end
  local ok, err = pcall(function()
    f.minimizeButton:__fire("OnClick", "LeftButton")
    assertTrue(calls >= 1, "the expand showed a stale Insights pane (no refresh)")
  end)
  I.Refresh = real
  ns.Browser:SelectTab("History")
  if not ok then error(err, 0) end
end)

test("minimize: the session window's preview strip hides with the body and the title bar says SAMPLE", function()
  local ns = fresh()
  local SW = ns.SessionWindow
  SW:TogglePreview()
  local f = SW:GetWindow()
  f.minimizeButton:__fire("OnClick", "LeftButton")
  assertTrue(not f.testStrip:IsShown(), "the preview strip shows over a folded window")
  assertTrue(f.modeBadge ~= nil and f.modeBadge:IsShown(), "a folded preview carries no marker in its title bar")
  assertEqual(f.modeBadge:GetText(), "SAMPLE")
  f.minimizeButton:__fire("OnClick", "LeftButton")
  assertTrue(f.testStrip:IsShown(), "the preview strip is not back after the expand")
  assertTrue(not f.modeBadge:IsShown(), "the badge stays beside the strip")
  SW:TogglePreview()
end)
