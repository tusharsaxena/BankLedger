-- tests/test_grip_lock.lua — a locked window hides its resize grip (R8B-GRIP; the owner's ruling of
-- 2026-12-16; WowAddonStandards v2.134.0, standalone-windows *Locking*, anti-pattern #135; LibKa0s
-- v1.135.0, Core minor 22's MakeResizable `isLocked`).
--
-- Both resizable windows, the ledger window and the Current Banking Session window, move under the
-- one Lock frame row (settings.locked). Before this change Lock frame stopped the drag only: the
-- grip stayed in the corner and still resized the window. Now each grip is built with
-- `isLocked = NS.Util.IsFrameLocked` (the read the drag's SetMovable takes too) and re-synced in
-- NS.Util.ApplyMasterFrame, which every lock route reaches: the ledger window's lock mark,
-- `/bl lock` and `/bl unlock` (and the launcher's Locked entry, which runs them), the Lock frame
-- checkbox's onChange, and a profile switch, copy or reset. The export modal is not resizable.

local T = _G.BL_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

-- A fresh, fully loaded addon, so a lock left on by one case never leaks into the shared NS.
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

local WINDOWS = {
  { name = "ledger", owner = function(ns) return ns.Browser end },
  { name = "session", owner = function(ns) return ns.SessionWindow end },
}

local function open(ns, w)
  w.owner(ns):Show()
  return w.owner(ns):GetWindow()
end

-- Press the grip and report whether the window started sizing.
local function pressSizes(f)
  local started = false
  local saved = rawget(f, "StartSizing")
  f.StartSizing = function() started = true end
  f.resizeGrip:__fire("OnMouseDown", "LeftButton")
  f.resizeGrip:__fire("OnMouseUp", "LeftButton")
  f.StartSizing = saved
  return started
end

local function lock(ns, on) ns.Slash:CliLocked(on) end

test("grip lock (characterization): unlocked, each window's grip shows and a press sizes", function()
  local ns = fresh()
  for _, w in ipairs(WINDOWS) do
    local f = open(ns, w)
    assertTrue(f.resizeGrip ~= nil and f.resizeGrip:IsShown(), w.name .. ": the grip does not show")
    assertTrue(pressSizes(f), w.name .. ": a press on the unlocked grip did not size")
  end
end)

test("grip lock: Lock frame hides each window's grip and refuses a press", function()
  -- red under: the pre-R8B code, where the lock only set SetMovable(false) and the grip stayed
  -- shown and kept sizing.
  local ns = fresh()
  for _, w in ipairs(WINDOWS) do
    local f = open(ns, w)
    lock(ns, true)
    assertTrue(not f.resizeGrip:IsShown(), w.name .. ": the grip still shows while locked")
    assertTrue(not pressSizes(f), w.name .. ": a press on the locked grip still sized the window")
    assertTrue(f.resizeGrip:IsLocked(), w.name .. ": the grip does not read the lock")
    lock(ns, false)
  end
end)

test("grip lock: unlocking gives each window's grip back, and a press sizes again", function()
  -- Green before and after: it pins that the unlock leaves the grip as the unlocked window had it.
  local ns = fresh()
  for _, w in ipairs(WINDOWS) do
    local f = open(ns, w)
    lock(ns, true)
    lock(ns, false)
    assertTrue(f.resizeGrip:IsShown(), w.name .. ": the grip is not back after unlock")
    assertTrue(not f.resizeGrip:IsLocked(), w.name .. ": the grip still reads locked")
    assertTrue(pressSizes(f), w.name .. ": a press after unlock did not size")
  end
end)

test("grip lock: fold and expand while locked keeps each window's grip hidden", function()
  -- red under: the pre-R8B code, where the fold's expand showed the grip back whatever the lock.
  local ns = fresh()
  for _, w in ipairs(WINDOWS) do
    local f = open(ns, w)
    lock(ns, true)
    f.minimizeButton:__fire("OnClick", "LeftButton")
    assertTrue(not f.resizeGrip:IsShown(), w.name .. ": the grip shows folded")
    f.minimizeButton:__fire("OnClick", "LeftButton")
    assertTrue(not f.resizeGrip:IsShown(), w.name .. ": the expand showed the locked grip")
    lock(ns, false)
    assertTrue(f.resizeGrip:IsShown(), w.name .. ": the grip is not back after unlock, expanded")
  end
end)

test("grip lock: locked while the window is closed, the grip stays hidden when it opens", function()
  -- red under: the pre-R8B code, where the grip showed on every open.
  local ns = fresh()
  for _, w in ipairs(WINDOWS) do
    local f = open(ns, w)
    f:Hide()
    lock(ns, true)
    f = open(ns, w)
    assertTrue(f:IsShown(), w.name .. ": the window did not open")
    assertTrue(not f.resizeGrip:IsShown(), w.name .. ": the grip shows on an open while locked")
    lock(ns, false)
  end
end)

test("grip lock: a window first built while locked has no grip showing", function()
  -- red under: the pre-R8B code, where MakeResizable showed the grip at build.
  local ns = fresh(function(s) s.locked = true end)
  for _, w in ipairs(WINDOWS) do
    local f = open(ns, w)
    assertTrue(not f.resizeGrip:IsShown(), w.name .. ": the grip shows on a locked build")
    assertTrue(not pressSizes(f), w.name .. ": a press on a locked build sized the window")
  end
end)

test("grip lock: every lock route moves the grip (the mark, the checkbox, a profile switch)", function()
  -- red under: the pre-R8B code, on every route.
  local ns = fresh()
  local ledger = open(ns, WINDOWS[1])
  local session = open(ns, WINDOWS[2])
  local function both(shown, why)
    assertEqual(ledger.resizeGrip:IsShown() and true or false, shown, "ledger: " .. why)
    assertEqual(session.resizeGrip:IsShown() and true or false, shown, "session: " .. why)
  end
  -- The ledger window's lock mark (Sl:ToggleLock through the header extra).
  local mark = ledger.headerButtons.extras.lock
  mark:__fire("OnClick", "LeftButton")
  both(false, "the lock mark did not hide the grip")
  mark:__fire("OnClick", "LeftButton")
  both(true, "the lock mark did not give the grip back")
  -- The Lock frame checkbox: its write runs the row's onChange (NS.Util.ApplyMasterChrome).
  local row = ns.Schema:FindRow("settings.locked")
  ns.Schema:Set("settings.locked", true)
  if row and type(row.onChange) == "function" then row.onChange(true) end
  both(false, "the checkbox did not hide the grip")
  ns.Schema:Set("settings.locked", false)
  if row and type(row.onChange) == "function" then row.onChange(false) end
  both(true, "the checkbox did not give the grip back")
  -- A profile switch to a locked profile: the adopt path re-applies the master chrome.
  ns.db.profile.settings.locked = true
  ns.OnProfileEvent("OnProfileChanged", "Default")
  both(false, "a profile switch to a locked profile left the grip showing")
  ns.db.profile.settings.locked = false
  ns.OnProfileEvent("OnProfileChanged", "Default")
  both(true, "a profile switch to an unlocked profile did not give the grip back")
end)

test("grip lock: the grip reads the same lock state the drag does", function()
  -- red under: the pre-R8B code, which had no NS.Util.IsFrameLocked and passed no isLocked.
  local ns = fresh()
  for _, w in ipairs(WINDOWS) do
    local f = open(ns, w)
    local movable
    rawset(f, "SetMovable", function(_, v) movable = v end)   -- the mock does not track it
    lock(ns, true)
    assertEqual(ns.Util.IsFrameLocked(), true)
    assertEqual(movable, false, w.name .. ": the drag is not locked")
    assertTrue(f.resizeGrip:IsLocked(), w.name .. ": the grip disagrees with the drag")
    lock(ns, false)
    assertEqual(ns.Util.IsFrameLocked(), false)
    assertTrue(movable == true and not f.resizeGrip:IsLocked(), w.name .. ": the two disagree unlocked")
    rawset(f, "SetMovable", nil)
  end
end)
