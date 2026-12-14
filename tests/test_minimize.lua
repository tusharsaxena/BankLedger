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
