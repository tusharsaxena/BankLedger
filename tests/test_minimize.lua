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
-- `paint`: the kit's paint recorder installed first, so text colors and anchors can be read back.
local function fresh(profile, paint)
  local m = T.makeMocks()
  if paint then dofile("tests/_kit/mock_paint.lua")(m) end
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
  assertTrue(f.fold:MarkerShown(), "a folded window in test mode carries no marker in its title bar")
  assertEqual(f.fold:Marker():GetText(), "TEST MODE")
  ns.Browser:UpdateTestStrip()   -- a dataset change while folded keeps the strip down
  assertTrue(not f.testStrip:IsShown(), "a dataset change re-showed the strip while folded")
  f.minimizeButton:__fire("OnClick", "LeftButton")
  assertTrue(f.testStrip:IsShown(), "the strip is not back after the expand")
  assertTrue(not f.fold:MarkerShown(), "the badge stays beside the strip")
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
  assertTrue(f.fold:MarkerShown(), "a folded preview carries no marker in its title bar")
  assertEqual(f.fold:Marker():GetText(), "SAMPLE")
  f.minimizeButton:__fire("OnClick", "LeftButton")
  assertTrue(f.testStrip:IsShown(), "the preview strip is not back after the expand")
  assertTrue(not f.fold:MarkerShown(), "the badge stays beside the strip")
  SW:TogglePreview()
end)

-- ── the modes through the fold (docs/test-sim/2026-12-14/, TS-1 to TS-4 and TS-7) ─────────────────
--
-- The fold draws no data of its own: it hides the body that draws the test, preview and simulation
-- data and moves the mode's marker into the title bar. So no fold state word or sim step exists (one
-- would write the profile's fold keys from a mode that must save nothing); these cases run every
-- existing mode through a fold instead, by the route the player takes. The simulation cases run the
-- addon's own NS.Sim in the shared environment (tests/sim_support.lua: one seam binds one session for
-- good), and put both shared windows back expanded whatever happens.

local S = dofile("tests/sim_support.lua")
local SHARED = T.NS

local function click(f) f.minimizeButton:__fire("OnClick", "LeftButton") end

--- Runs fn, then lays both shared windows back expanded and their profile keys back to false.
local function sharedFold(fn)
  local ok, err = pcall(fn)
  for _, owner in ipairs({ SHARED.Browser, SHARED.SessionWindow }) do
    local f = owner:GetWindow()
    if f and f.fold and f.fold:IsFolded() then click(f) end
  end
  local s = SHARED.db.profile.settings
  s.windowMinimized, s.sessionWindowMinimized = false, false
  if SHARED.SessionWindow:IsShown() then SHARED.SessionWindow:Hide() end
  if not ok then error(err, 0) end
end

test("minimize: a simulation on a folded ledger window says SIM in the title bar, the expand brings its strip back, and the stop clears the word (TS-1)",
  function()
    -- red under: the ledger fold's marker `mode` narrowed to test mode (modules/Browser.lua,
    -- B.FoldMarker's mode in EnsureFrame), so a folded window under a simulation carries no marker.
    sharedFold(function()
      S.withSession(nil, function(sim)
        local B = SHARED.Browser
        B:Show()
        local f = B:GetWindow()
        click(f)
        assertTrue(B:IsMinimized(), "the premise: the ledger window folded")
        assertTrue(not f.fold:MarkerShown(), "a live folded window carries a mode word")
        S.chat(function() assert(sim:Start{ scenario = "bank" }, "the simulation did not start") end)
        assertTrue(not f.simStrip:IsShown(), "the simulation strip shows over a folded window")
        assertTrue(f.fold:MarkerShown(), "a folded window under a simulation carries no marker")
        assertEqual(f.fold:Marker():GetText(), SHARED.L["SIM"])
        click(f)
        assertTrue(f.simStrip:IsShown(), "the expand did not bring the simulation strip back")
        assertEqual(f.simStrip.text:GetText(), SHARED.SimHost.MarkerText(), "the strip's line")
        assertTrue(not f.fold:MarkerShown(), "the SIM word stays beside the strip")
        click(f)
        S.chat(function() sim:Stop("stop") end)
        assertTrue(not f.fold:MarkerShown(), "the SIM word outlived the simulation")
        click(f)
        assertTrue(not f.simStrip:IsShown(), "the expand after the stop showed a simulation strip")
        assertTrue(not f.testStrip:IsShown(), "the expand after the stop showed the test strip")
      end)
    end)
  end)

test("minimize: a simulation opens the session window folded when the player left it folded, says SIM, and the stop clears the word (TS-2)",
  function()
    -- red under: the session fold's marker `mode` ignoring the simulation (modules/SessionWindow.lua,
    -- ensureFrame), so only the preview's SAMPLE word reaches a folded title bar.
    sharedFold(function()
      local SW = SHARED.SessionWindow
      -- The player's own fold, then the close: the window and the profile both remember it.
      SW:Show()
      local f = SW:GetWindow()
      click(f)
      SW:Hide()
      assertEqual(SHARED.db.profile.settings.sessionWindowMinimized, true, "the premise: a folded profile")
      S.withSession("bank", function(sim)
        assertTrue(not SW:IsShown(), "the premise: the session window is closed")
        S.chat(function() assertTrue(sim:Step() ~= nil, "the OpenBank step did not play") end)
        S.drain()
        assertTrue(SW:IsShown(), "the simulated bank visit did not open the session window")
        assertTrue(SW:IsMinimized(), "the session window opened expanded on a folded profile")
        assertEqual(f:GetHeight(), HEADER_H, "the session window opened at more than its title bar")
        assertTrue(not f.simStrip:IsShown(), "the simulation strip shows over a folded window")
        assertTrue(f.fold:MarkerShown(), "a folded window under a simulation carries no marker")
        assertEqual(f.fold:Marker():GetText(), SHARED.L["SIM"])
        click(f)
        assertTrue(f.simStrip:IsShown(), "the expand did not bring the simulation strip back")
        assertEqual(f.simStrip.text:GetText(), SHARED.SimHost.MarkerText(), "the strip's line")
        assertTrue(not f.fold:MarkerShown(), "the SIM word stays beside the strip")
        click(f)
        S.chat(function() sim:Stop("stop") end)
        assertTrue(not f.fold:MarkerShown(), "the SIM word outlived the simulation")
      end)
    end)
  end)

test("minimize: test mode turned on and off while the ledger window is folded moves only the title-bar word (TS-3)",
  function()
    -- red under: B:OnDatasetChanged no longer repainting the marker (modules/Browser_Views.lua), the
    -- one call LT:SetTestMode's every route reaches.
    local ns = fresh()
    local f = ledger(ns)
    click(f)
    assertTrue(not f.fold:MarkerShown(), "a live folded window carries a mode word")
    ns.LedgerTable:SetTestMode(true)
    assertTrue(f.fold:MarkerShown(), "test mode turned on while folded put no word in the title bar")
    assertEqual(f.fold:Marker():GetText(), "TEST MODE")
    assertTrue(not f.testStrip:IsShown(), "test mode turned on while folded showed its strip")
    ns.LedgerTable:SetTestMode(false)
    assertTrue(not f.fold:MarkerShown(), "the TEST MODE word outlived test mode")
    click(f)
    assertTrue(not f.testStrip:IsShown(), "the expand after test mode ended showed its strip")
  end)

test("minimize: the session preview opened on a folded profile opens folded and says SAMPLE (TS-3)", function()
  -- red under: the session fold's marker `mode` ignoring the preview (modules/SessionWindow.lua,
  -- ensureFrame), so the `/bl session` preview opened folded carries no marker.
  local ns = fresh(function(s) s.sessionWindowMinimized = true end)
  local SW = ns.SessionWindow
  assertTrue(SW:TogglePreview(), "the preview did not start")
  local f = SW:GetWindow()
  assertTrue(SW:IsShown(), "the preview did not open the window")
  assertTrue(SW:IsMinimized(), "the preview opened the window expanded on a folded profile")
  assertEqual(f:GetHeight(), HEADER_H, "the preview opened at more than the title bar")
  assertTrue(not f.testStrip:IsShown(), "the preview's strip shows over a folded window")
  assertTrue(f.fold:MarkerShown(), "a folded preview carries no marker in its title bar")
  assertEqual(f.fold:Marker():GetText(), "SAMPLE")
  assertTrue(not SW:TogglePreview(), "the second toggle did not end the preview")
  assertTrue(not SW:IsShown(), "the window outlived the preview")
  assertTrue(not f.fold:MarkerShown(), "the SAMPLE word outlived the preview")
end)

test("minimize: combat start ends test mode on a folded ledger window and the title-bar word goes with it (TS-4)",
  function()
    -- red under: the combat path ending test mode without a repaint (core/BankLedger.lua,
    -- addon:OnCombatChanged, through LT:SetTestMode and B:OnDatasetChanged).
    local ns = fresh()
    ns.LedgerTable:SetTestMode(true)
    local f = ledger(ns)
    click(f)
    assertTrue(f.fold:MarkerShown(), "the premise: TEST MODE in the folded title bar")
    ns.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")
    assertTrue(not ns.LedgerTable:IsTestMode(), "combat did not end test mode")
    assertTrue(not f.fold:MarkerShown(), "the TEST MODE word outlived the combat ending")
    ns.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
    click(f)
    assertTrue(not f.testStrip:IsShown(), "the expand after combat showed the test strip")
  end)

-- ── the marker is the fold's (FF-3, call C6; WidgetsHeader minor 6) ──────────────────────────────

-- R8-BL1 (Ka0sAddonsCommonTasks docs/2026-12-15-OWNER_FEEDBACK_ROUND8): the word is in the title's
-- own font and size, never the larger GameFontNormalLarge it was built in. red under: B.FoldMarker
-- naming a font template, which the fold builds the word in instead of copying the title's.
local function assertSameFont(word, title, which)
  assertTrue(word.__template ~= "GameFontNormalLarge", which .. " word is in the large face")
  local tPath, tSize = title:GetFont()
  local wPath, wSize = word:GetFont()
  assertEqual(wPath, tPath, which .. " word is not in the title's face")
  assertEqual(wSize, tSize, which .. " word is not the title's size")
end

test("minimize: the folded mode word is the fold's marker, in the strip's color, and no hand-built word is left", function()
  -- red under: a hand-built title FontString restored for the folded word (the ledger's testBadge
  -- shown while folded, or a session `modeBadge`), or B.FoldMarker dropped from either fold.
  local ns = fresh(nil, true)
  ns.LedgerTable:SetTestMode(true)
  local f = ledger(ns)
  click(f)
  assertTrue(f.fold.spec.marker ~= nil, "the ledger fold carries no marker spec")
  assertTrue(f.fold:MarkerShown(), "no fold marker on the folded ledger window in test mode")
  assertTrue(not f.testBadge:IsShown(), "the degraded badge shows beside the fold's marker")
  local r, g, b = f.fold:Marker():GetTextColor()
  assertTrue(r > 0.9 and g > 0.5 and g < 0.8 and b < 0.3, "the TEST MODE word is not the amber strip color")
  local mp, anchor, rp, gap = f.fold:Marker():GetPoint(1)
  assertTrue(mp == "LEFT" and anchor == f.title and rp == "RIGHT" and gap == 10, "the word after the title, 10 px")
  assertSameFont(f.fold:Marker(), f.title, "the ledger's")
  click(f)
  ns.LedgerTable:SetTestMode(false)
  local SW = ns.SessionWindow
  SW:TogglePreview()
  local s = SW:GetWindow()
  assertTrue(rawget(s, "modeBadge") == nil, "the session window still builds its own mode badge")
  click(s)
  assertTrue(s.fold:MarkerShown(), "no fold marker on the folded session preview")
  assertEqual(s.fold:Marker():GetText(), "SAMPLE", "the preview's flavor word")
  assertSameFont(s.fold:Marker(), s.title, "the session window's")
  click(s)
  SW:TogglePreview()
end)

test("minimize: a secret geometry read never reaches the fold's arithmetic (TS-7)", function()
  -- red under: `coord` losing its IsSecret check (modules/Browser_Chrome.lua). With the secret's
  -- type answered as the client answers it (Kit.installSecretType), only that check keeps the
  -- wrapper out of `bt > bb` and `l - ul * ratio`, where the kit traps it. The window never reads a
  -- secret in practice (stored rows only); this pins the guard client-quirks' secret geometry entry
  -- asks for.
  local ns, m = fresh()
  local restoreValue = T.installSecretValue(m)
  local restoreType = T.installSecretType(m)
  local ok, err = pcall(function()
    local secret = T.secret
    local bar = { GetTop = function() return secret(500) end, GetBottom = function() return secret(470) end }
    local frame = { titleBar = bar, GetTop = function() return secret(501) end }
    assertEqual(ns.Browser.FoldedHeight(frame), HEADER_H, "a secret read did not fall back to the 32 px fold")
    local moved = false
    local pinned = {
      GetPoint = function() return "CENTER" end,
      GetLeft = function() return secret(100) end, GetTop = function() return secret(600) end,
      GetEffectiveScale = function() return 1 end,
      ClearAllPoints = function() moved = true end, SetPoint = function() moved = true end,
    }
    ns.Browser.PinTop(pinned)
    assertTrue(not moved, "a secret position re-anchored the window")
  end)
  restoreType()
  restoreValue()
  if not ok then error(err, 0) end
end)
