-- tests/test_fade.lua — the window fade on this addon's own windows (FF-2 of Ka0sAddonsCommonTasks
-- docs/2026-12-15-FADE_AND_FOLDED_MARKER, calls C1-C5 and C8; LibKa0s#98; standalone-windows,
-- WowAddonStandards v2.133.0).
--
-- Three standalone windows are this addon's own: the ledger window, the Current Banking Session
-- window and the Export modal. Each shows and hides through LibKa0s-Widgets-1.0's fader, so it fades
-- in on show and out on hide, a second press during a fade-out reverses it (a toggle reads the
-- LOGICAL state), the resting alpha is Master alpha, and the General > Window tab's three fade rows
-- (`settings.fade`, `settings.fadeIn`, `settings.fadeOut`) are what the fader reads for this owner. Its
-- fourth row, Tool window scale (`settings.toolScale`, LibKa0s#167), sizes the library's own windows.
-- The library's windows (the debug console, its copy box, the sim step panel) fade from the
-- re-vendor alone and are the library's to test.
--
-- The kit runs every fade instantly (LIBKA0S_FADE_MODE = "instant"); the cases that watch the ramp
-- switch the fader to "live", step it with W.FadeStep and put the mode back with W.FadeMode(nil).
-- Each case carries the change it is red under.

local T = _G.BL_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

-- The paint recorder (kit revision 43) is installed before the addon loads, so every window frame
-- remembers its alpha: the base mock's SetAlpha stores nothing.
local function fresh(profile)
  local m = T.makeMocks()
  dofile("tests/_kit/mock_paint.lua")(m)
  local ns = {}
  T.Loader.loadAll(T.libka0sFiles, ns, m)
  T.Loader.loadAll(T.Loader.tocFiles("BankLedger.toc"), ns, m)
  ns:InitDB()
  ns.Util.RegisterFadeConfig()   -- addon:OnInitialize's call, right after InitDB
  ns.Schema:Register()
  ns.Ledger:Enable()
  if type(profile) == "function" then profile(ns.db.profile.settings) end
  return ns, m, m.LibStub("LibKa0s-Widgets-1.0")
end

--- Run `fn(ns, m, W)` with the fader in live mode, restoring the mode afterwards even on a failure.
local function live(profile, fn)
  local ns, m, W = fresh(profile)
  W.FadeMode("live")
  local ok, err = pcall(fn, ns, m, W)
  W.FadeFinish()
  W.FadeMode(nil)
  if not ok then error(err, 0) end
end

-- The three windows, each with how it opens, how it closes and how it toggles (nil: no toggle).
local WINDOWS = {
  { name = "ledger",
    open   = function(ns) ns.Browser:Show(); return ns.Browser:GetWindow() end,
    close  = function(ns) ns.Browser:Hide() end,
    toggle = function(ns) ns.Browser:Toggle() end },
  { name = "session",
    open   = function(ns) ns.SessionWindow:Show(); return ns.SessionWindow:GetWindow() end,
    close  = function(ns) ns.SessionWindow:Hide() end,
    toggle = function(ns) ns.SessionWindow:Toggle() end },
  { name = "export",
    open   = function(ns) return ns.Export:Open({}) end,
    close  = function(ns) ns.Export:GetWindow().closeButton:__fire("OnClick", "LeftButton") end },
}

local function near(a, b) return math.abs((a or -1) - b) < 1e-6 end

-- ── the setting ──────────────────────────────────────────────────────────────────────────────────

test("fade: the General page's Window tab carries the library's rows, after History, before Skin", function()
  -- red under: no O.FadeRows splice (settings/Schema.lua S:ComposeWindow), or a splice at the tail
  -- that puts the tab after Skin's group.
  local ns = fresh()
  local S = ns.Schema
  local rows, order, seen = {}, {}, {}
  for _, row in ipairs(S:PageRows()) do
    if row.group == "Window" then rows[#rows + 1] = row end
    if row.group and not seen[row.group] then seen[row.group] = true; order[#order + 1] = row.group end
  end
  assertEqual(#rows, 4, "the Window tab's rows")
  assertEqual(rows[1].path, "settings.fade", "row 1")
  assertEqual(rows[2].path, "settings.fadeIn", "row 2")
  assertEqual(rows[3].path, "settings.fadeOut", "row 3")
  assertEqual(rows[1].label, "Fade windows and displays", "row 1's label")
  assertEqual(rows[2].label, "Fade-in duration (s)", "row 2's label")
  assertEqual(rows[3].label, "Fade-out duration (s)", "row 3's label")
  assertEqual(table.concat(order, ","), "Master controls,Capture,Filters,Interface,History,Window,Appearance",
    "the tab order")
end)

test("fade: the defaults are on, 0.2 s in, 0.2 s out, profile-scoped, and the fader reads them for this owner",
  function()
    -- red under: no defaults in defaults/Profile.lua, or no W.RegisterFade for the folder name.
    local ns, _, W = fresh()
    local s = ns.db.profile.settings
    assertEqual(s.fade, true, "settings.fade")
    assertEqual(s.fadeIn, 0.2, "settings.fadeIn")
    assertEqual(s.fadeOut, 0.2, "settings.fadeOut")
    ns.Schema:Set("settings.fadeIn", 0.5)
    ns.Schema:Set("settings.fade", false)
    local on, fin, fout = W.FadeConfig("BankLedger")
    assertEqual(on, false, "the fader reads the stored switch")
    assertEqual(fin, 0.5, "the fader reads the stored fade-in")
    assertEqual(fout, 0.2, "the fader reads the stored fade-out")
  end)

-- RV-BL (LibKa0s#167, v1.148.0): FadeRows' opt-in fourth row.
test("window tab: Tool window scale is the fourth row, 0.5 to 2, default 1", function()
  -- red under: FadeRows without `toolScale` (three rows), or a profile default without the key.
  local ns, _, W = fresh()
  local rows = {}
  for _, row in ipairs(ns.Schema:PageRows()) do
    if row.group == "Window" then rows[#rows + 1] = row end
  end
  assertEqual(#rows, 4)
  local row = rows[4]
  assertEqual(row.path, "settings.toolScale")
  assertEqual(row.type, "number")
  assertEqual(row.label, "Tool window scale")
  assertEqual(row.default, 1)
  assertEqual(row.min, 0.5)
  assertEqual(row.max, 2)
  assertEqual(row.step, 0.05)
  assertEqual(row.fmt, "%.2f", "a factor, no unit")
  assertTrue(row.disabledIf == nil, "the fade switch does not dim it")
  assertEqual(ns.Schema:Get("settings.toolScale"), 1, "the profile default")
  assertEqual(ns.db.profile.settings.toolScale, 1, "stored in the profile")
  ns.Schema:Set("settings.toolScale", 1.5)
  assertEqual(W.ToolScale("BankLedger"), 1.5, "the fade source answers it")
end)

-- R2-BL (LibKa0s#179, v1.149.0): the tooltip is composed from the windows settings/Schema.lua names. Bank
-- Ledger opens five of the library's seven, and its Master controls hold a Master scale row.
test("window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale", function()
  -- red under: `toolScale = true` (no window named), a window this addon cannot open named, one it
  -- opens left out, or masterScale left out.
  local ns = fresh()
  local byPath = {}
  for _, row in ipairs(ns.Schema:PageRows()) do if row.path then byPath[row.path] = row end end
  local tip = byPath["settings.toolScale"].tooltip
  for word, here in pairs({ ["debug console"] = true, copy = true, export = true, simulator = true,
    ["skin picker"] = true, performance = false, icon = false }) do
    assertEqual(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
  end
  assertEqual(byPath["settings.windowScale"].label, "Master scale", "the row the last sentence speaks of")
  assertEqual(tip, "Scales this addon's debug console, copy, export, simulator and skin picker windows. " ..
    "Separate from Master scale.")
end)

test("window tab: a new Tool window scale reaches the open debug console at once", function()
  -- red under: a host onChange in place of the library's (the console keeps its size until reopened).
  local ns = fresh()
  ns.DebugLog:Show()
  local f = ns.DebugLog._frameForTest
  assertTrue(f ~= nil and f:IsShown(), "the console is open")
  local got = {}
  f.SetScale = function(_, s) got[#got + 1] = s end
  f.GetScale = function() return got[#got] or 1 end
  ns.Schema:Set("settings.toolScale", 1.5)
  assertEqual(#got, 1, "resized while open")
  assertTrue(near(got[1], 1.5), "the new scale")
  ns.Schema:Set("settings.toolScale", 1)
  assertEqual(#got, 2, "and back")
  assertTrue(near(got[2], 1), "the default")
end)

test("fade: addon:OnInitialize registers the config, right after the store exists", function()
  -- red under: the RegisterFadeConfig call dropped from core/BankLedger.lua's OnInitialize (the
  -- fader then reads the library defaults, and the two sliders never gray).
  local fh = assert(io.open("core/BankLedger.lua", "rb"))
  local src = fh:read("*a")
  fh:close()
  local body = src:match("function addon:OnInitialize%(%)(.-)\nend")
  assertTrue(body ~= nil, "no addon:OnInitialize")
  local db, reg = body:find("NS:InitDB%(%)"), body:find("NS%.Util%.RegisterFadeConfig%(%)")
  assertTrue(reg ~= nil, "OnInitialize does not register the fade config")
  assertTrue(db ~= nil and db < reg, "the registration runs before the store exists")
end)

-- ── each window, end states (instant mode) ───────────────────────────────────────────────────────

test("fade: each window shows at its resting alpha (Master alpha) and hides through the fader", function()
  -- red under: a window's Show or Hide calling the frame directly (no fader is ever attached).
  local ns, _, W = fresh(function(s) s.alpha = 0.8 end)
  for _, w in ipairs(WINDOWS) do
    local f = w.open(ns)
    assertTrue(W.FaderOf(f) ~= nil, w.name .. ": no fader on the window")
    assertTrue(f:IsShown(), w.name .. ": shown")
    assertTrue(near(f:GetAlpha(), 0.8), w.name .. ": not at Master alpha, got " .. tostring(f:GetAlpha()))
    w.close(ns)
    assertTrue(not f:IsShown(), w.name .. ": still shown after the hide")
    assertTrue(near(f:GetAlpha(), 0.8), w.name .. ": the resting alpha did not come back after the hide")
  end
end)

-- ── the ramp (live mode) ─────────────────────────────────────────────────────────────────────────

test("fade: each window fades in from 0 to Master alpha over the fade-in time", function()
  -- red under: a plain frame:Show() in the window's Show (the alpha is the resting one at once).
  live(function(s) s.alpha = 0.8 end, function(ns, _, W)
    for _, w in ipairs(WINDOWS) do
      local f = w.open(ns)
      assertTrue(f:IsShown(), w.name .. ": the real Show runs at once")
      assertTrue(near(f:GetAlpha(), 0), w.name .. ": a fade-in starts at 0")
      assertEqual(W.FadeIsFading(f), "in", w.name .. ": fading in")
      W.FadeStep(0.1)
      assertTrue(near(f:GetAlpha(), 0.4), w.name .. ": half way at half the time, got " .. tostring(f:GetAlpha()))
      W.FadeStep(0.2)
      assertTrue(near(f:GetAlpha(), 0.8), w.name .. ": ends at Master alpha")
      assertEqual(W.FadeIsFading(f), nil, w.name .. ": the fade is over")
    end
  end)
end)

test("fade: each window fades out and only then hides, its resting alpha put back", function()
  -- red under: a plain frame:Hide() in the window's Hide (hidden at once, no fade-out).
  live(nil, function(ns, _, W)
    for _, w in ipairs(WINDOWS) do
      local f = w.open(ns)
      W.FadeFinish()
      w.close(ns)
      assertTrue(f:IsShown(), w.name .. ": hidden before the fade-out ran")
      assertEqual(W.FadeIsFading(f), "out", w.name .. ": fading out")
      assertTrue(not W.FadeShown(f), w.name .. ": logically hidden from the start of the fade-out")
      W.FadeStep(0.3)
      assertTrue(not f:IsShown(), w.name .. ": still shown after the fade-out")
      assertTrue(near(f:GetAlpha(), 1), w.name .. ": the resting alpha is not back")
    end
  end)
end)

test("fade: a second press during a fade-out reverses it rather than re-hiding (the toggle reads the logical state)",
  function()
    -- red under: Toggle reading frame:IsShown(), which stays true until the real Hide, so the second
    -- press hides again and the window goes.
    live(nil, function(ns, _, W)
      for _, w in ipairs(WINDOWS) do
        if w.toggle then
          local f = w.open(ns)
          W.FadeFinish()
          w.toggle(ns)
          W.FadeStep(0.1)
          assertEqual(W.FadeIsFading(f), "out", w.name .. ": the first press fades out")
          w.toggle(ns)
          assertEqual(W.FadeIsFading(f), "in", w.name .. ": the second press reverses it")
          W.FadeStep(0.3)
          assertTrue(f:IsShown() and near(f:GetAlpha(), 1), w.name .. ": back at full, still shown")
        end
      end
    end)
  end)

test("fade: 0 s is instant and the switch off is instant, both ways", function()
  -- red under: the window's show not reading this owner's config (the defaults would fade).
  -- Hoisted out of the `for` header: lizard 1.24.0 drops a function literal that opens a multi-line
  -- table inside a `for ... in` header, and the complexity suite counts that file blind.
  local profiles = {
    function(s) s.fadeIn, s.fadeOut = 0, 0 end,
    function(s) s.fade = false end,
  }
  for _, profile in ipairs(profiles) do
    live(profile, function(ns, _, W)
      for _, w in ipairs(WINDOWS) do
        local f = w.open(ns)
        assertEqual(W.FadeIsFading(f), nil, w.name .. ": a fade-in ran")
        assertTrue(f:IsShown() and near(f:GetAlpha(), 1), w.name .. ": not shown at full at once")
        w.close(ns)
        assertTrue(not f:IsShown(), w.name .. ": not hidden at once")
      end
    end)
  end
end)

test("fade: a Master alpha change while shown moves the resting alpha the next fade ends at", function()
  -- red under: Util.ApplyMasterFrame's bare SetAlpha with no fader told, so the next fade-in ends at
  -- the stale alpha.
  live(function(s) s.alpha = 1 end, function(ns, _, W)
    local f = WINDOWS[1].open(ns)
    W.FadeFinish()
    ns.Schema:Set("settings.alpha", 0.6)
    assertTrue(near(f:GetAlpha(), 0.6), "the shown window takes the new alpha")
    ns.Browser:Hide()
    W.FadeFinish()
    ns.Browser:Show()
    W.FadeFinish()
    assertTrue(near(f:GetAlpha(), 0.6), "the next fade-in ends at the new alpha, got " .. tostring(f:GetAlpha()))
  end)
end)

test("fade: General visibility hides a fading window by the logical state and re-shows only what it took", function()
  -- red under: Util.ApplyVisibility reading frame:IsShown(), which remembers a window already fading
  -- out (closed by the player) and re-opens it on the transition back.
  live(nil, function(ns, _, W)
    local f = WINDOWS[1].open(ns)
    W.FadeFinish()
    ns.Browser:Hide()                      -- the player closes it; the fade-out is under way
    ns.db.profile.settings.visibility = "never"
    ns.Util.ApplyVisibility()
    ns.db.profile.settings.visibility = "always"
    ns.Util.ApplyVisibility()
    W.FadeFinish()
    assertTrue(not f:IsShown(), "the rule re-opened a window the player had closed")
  end)
end)

test("fade: the library's debug console follows this addon's Window tab (the registered config)", function()
  -- red under: no W.RegisterFade for this folder name (the console fades at the library defaults
  -- whatever the player set).
  for _, case in ipairs({ { on = true, active = 1 }, { on = false, active = 0 } }) do
    live(function(s) s.fade = case.on end, function(ns, _, W)
      ns.DebugLog:Show()
      assertEqual(W.FadeActive(), case.active, "fade " .. tostring(case.on) .. ": fades running after the console's show")
      assertTrue(ns.DebugLog:IsShown(), "the console is up")
      ns.DebugLog:Hide()
      assertTrue(not ns.DebugLog:IsShown(), "the console reads hidden from the start of its hide")
    end)
  end
end)

-- ── the modes' routes into the fader (TS-1, docs/test-sim/2026-12-16/) ──────────────────────────
--
-- Test mode and the skin picker's preview open and close the ledger window through B:Show and
-- B:Hide, so they fade like every other route, and the preview reads the LOGICAL state when it
-- decides whether it opened the window it must close again.

test("fade: test mode turned on fades a closed ledger window in, and turned off leaves it up", function()
  -- red under: LT:SetTestMode opening the window with a bare frame:Show()
  -- (modules/LedgerTable_TestMode.lua's NS.Browser:Show call), so the window pops in at full alpha.
  live(function(s) s.alpha = 0.8 end, function(ns, _, W)
    local LT = ns.LedgerTable
    local before = ns.Browser:GetWindow()
    assertTrue(before == nil or not before:IsShown(), "the premise: the ledger window is closed")
    local on, refusal = LT:SetTestMode(true)
    assertTrue(on, "test mode refused: " .. tostring(refusal))
    local f = ns.Browser:GetWindow()
    assertTrue(f ~= nil and f:IsShown(), "test mode did not open the ledger window")
    assertEqual(W.FadeIsFading(f), "in", "test mode's open does not fade in")
    assertTrue(near(f:GetAlpha(), 0), "a fade-in starts at 0, got " .. tostring(f:GetAlpha()))
    W.FadeStep(0.3)
    assertTrue(f:IsShown() and near(f:GetAlpha(), 0.8), "not at Master alpha after the fade-in, got "
      .. tostring(f:GetAlpha()))
    LT:SetTestMode(false)
    assertTrue(not LT:IsTestMode(), "test mode still on")
    assertTrue(f:IsShown(), "turning test mode off closed the window")
    assertEqual(W.FadeIsFading(f), nil, "turning test mode off started a fade")
  end)
end)

test("fade: the skin picker's preview entered during the ledger window's fade-out treats it as closed and its exit closes it",
  function()
    -- red under: previewShown reading frame:IsShown() (core/SkinSetup.lua), which counts the window
    -- fading out as open, so the enter does not note that it opened the window and the exit leaves
    -- it up.
    live(nil, function(ns, _, W)
      ns.Browser:Show()
      W.FadeFinish()
      local f = ns.Browser:GetWindow()
      ns.Browser:Hide()                      -- the player closes it; the fade-out is under way
      assertEqual(W.FadeIsFading(f), "out", "the premise: the window is fading out")
      local h = ns.SkinPickerSpec().preview
      assertTrue(not h.isShown(), "the preview counts a window fading out as shown")
      assertTrue(h.enter("eye"), "the preview's enter refused")
      assertTrue(ns.LedgerTable:IsTestMode(), "the enter did not turn test mode on")
      assertEqual(W.FadeIsFading(f), "in", "the enter did not reverse the fade-out")
      W.FadeStep(0.3)
      assertTrue(f:IsShown() and near(f:GetAlpha(), 1), "not back at full after the enter")
      h.exit("eye")
      assertTrue(not ns.LedgerTable:IsTestMode(), "the exit left test mode on")
      assertEqual(W.FadeIsFading(f), "out", "the exit did not fade the window it opened out")
      W.FadeStep(0.3)
      assertTrue(not f:IsShown(), "the exit left up a window the preview opened")
    end)
  end)
