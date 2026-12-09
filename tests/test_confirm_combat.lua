-- tests/test_confirm_combat.lua — a settings-page confirmation refuses in combat (options-ui-§2).
--
-- From LibKa0s v1.130.0 (Options minor 41) the library publishes its combat refusal for an act a host
-- owns and the library cannot see: `O.RefuseInCombat(kind, subject[, subject2])`. A StaticPopup a
-- settings-page control opens sits at DIALOG, above the page's combat cover, so it can be accepted
-- after the pull, and the library's write seam never sees that accept (standard v2.129.0, options-ui-§2
-- "A host confirmation is refused in combat too", anti-pattern #132). The host checks twice: on the
-- press before StaticPopup_Show, and at the top of OnAccept.
--
-- This addon's four confirmations are KA0S_BANKLEDGER_PURGE, _RESETALL, _CLEAR_BLACKLIST and
-- _CLEAR_WHITELIST (settings/Slash.lua). The press half: Purge history… (an O.InlineButtonPair),
-- Reset all settings and both Defaults controls are library-drawn and refused at the library's own
-- button; Clear all… is a plain AceGUI button and asks itself. The accept half asks only when the
-- popup was opened by a settings-page control, which hands it the origin token NS.Slash.FROM_PANEL
-- as the popup's data. `/bl purge` and `/bl resetall` open the same two popups with no data: a slash
-- verb is not the options surface and keeps the addon's own combat rule.

local T = _G.BL_TEST
local NS = T.NS
local mocks = T.mocks
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse

local P = NS.Panel
P:Register()

local S = dofile("tests/panel_support.lua")
local panel     = S.panel
local ctxFor    = S.ctxFor
local renderTab = S.renderTab

local POPUPS = {
  purge = "KA0S_BANKLEDGER_PURGE",
  reset = "KA0S_BANKLEDGER_RESETALL",
  black = "KA0S_BANKLEDGER_CLEAR_BLACKLIST",
  white = "KA0S_BANKLEDGER_CLEAR_WHITELIST",
}

-- The stored state each accept would change: one recorded row, one id on each list, a changed
-- setting. Dated now, so nothing but the act under test could take the row.
local function seed()
  NS.db.global.ledger = {
    { ts = os.time(), kind = "ITEM", direction = "DEPOSIT", store = "BANK", itemID = 2589 },
  }
  NS.db.profile.blacklist = { [2589] = true }
  NS.db.profile.whitelist = { [4306] = true }
  NS.db.profile.settings.qualityThreshold = 4
end

local function untouched(what)
  assertEqual(#NS.db.global.ledger, 1, what .. ": the ledger was purged")
  assertEqual(NS.Filters:Count(NS.Filters:Blacklist()), 1, what .. ": the blacklist was cleared")
  assertEqual(NS.Filters:Count(NS.Filters:Whitelist()), 1, what .. ": the whitelist was cleared")
  assertEqual(NS.Schema:Get("settings.qualityThreshold"), 4, what .. ": the profile was reset")
end

local function restore()
  NS.db.global.ledger = {}
  NS.db.profile.blacklist, NS.db.profile.whitelist = {}, {}
  NS.db.profile.settings.qualityThreshold = nil
end

--- Run `fn` with the client in combat or out of it, chat captured, debug logging on and the debug
--- buffer captured. Answers chat lines and debug lines.
local function run(inCombat, fn)
  local savedLock, savedAdd, savedDebug =
    mocks.InCombatLockdown, mocks.DEFAULT_CHAT_FRAME.AddMessage, NS.State.debug
  local chat = {}
  mocks.InCombatLockdown = function() return inCombat end
  mocks.DEFAULT_CHAT_FRAME.AddMessage = function(_, m) chat[#chat + 1] = tostring(m) end
  NS.State.debug = true
  NS.DebugLog:Clear()
  local ok, err = pcall(fn)
  local lines = {}
  for _, line in ipairs(NS.DebugLog.buffer) do lines[#lines + 1] = line end
  NS.DebugLog:Clear()
  mocks.InCombatLockdown, mocks.DEFAULT_CHAT_FRAME.AddMessage, NS.State.debug =
    savedLock, savedAdd, savedDebug
  if not ok then error(err, 0) end
  return chat, lines
end

local function accept(key, data)
  local dialog = mocks.StaticPopupDialogs[POPUPS[key]]
  assertTrue(dialog ~= nil and type(dialog.OnAccept) == "function", POPUPS[key] .. " is not registered")
  dialog.OnAccept(nil, data)
end

local function has(lines, text)
  for _, l in ipairs(lines) do
    if l:find(text, 1, true) then return true end
  end
  return false
end

-- ── the accept half ─────────────────────────────────────────────────────────────────────────────

test("Confirm combat: a settings-page confirmation accepted in combat writes nothing, in the library's words", function()
  -- red under: an OnAccept that runs its act whatever the combat state (the popup outlives the
  -- page's cover), or one that refuses in its own words rather than through O.RefuseInCombat.
  assertTrue(NS.Slash.FROM_PANEL ~= nil, "NS.Slash.FROM_PANEL, the settings-page origin token, is missing")
  local ok, err = pcall(function()
    for _, key in ipairs({ "purge", "reset", "black", "white" }) do
      seed()
      local chat, lines = run(true, function() accept(key, NS.Slash.FROM_PANEL) end)
      untouched(POPUPS[key])
      for _, word in ipairs({ "purged", "cleared", "reset to defaults" }) do
        assertFalse(has(chat, word), POPUPS[key] .. " reported an act it refused: " .. table.concat(chat, " | "))
      end
      assertFalse(has(chat, "combat") and not has(chat, "settings are locked during combat"),
        POPUPS[key] .. " printed a combat sentence of its own: " .. table.concat(chat, " | "))
      local cfg = {}
      for _, l in ipairs(lines) do
        if l:find("[Cfg]", 1, true) and l:find("refused (in combat)", 1, true) then cfg[#cfg + 1] = l end
      end
      assertEqual(#cfg, 1, POPUPS[key] .. ": one library refusal line, got: " .. table.concat(lines, " | "))
    end
  end)
  restore()
  if not ok then error(err, 0) end
end)

test("Confirm combat: out of combat a settings-page confirmation runs its act", function()
  -- Characterization: green before the refusal and after it. red under: a refusal that fires
  -- outside combat, or one keyed on the origin alone.
  local ok, err = pcall(function()
    seed(); run(false, function() accept("black", NS.Slash.FROM_PANEL) end)
    assertEqual(NS.Filters:Count(NS.Filters:Blacklist()), 0, "the blacklist confirm did not clear it")
    seed(); run(false, function() accept("white", NS.Slash.FROM_PANEL) end)
    assertEqual(NS.Filters:Count(NS.Filters:Whitelist()), 0, "the whitelist confirm did not clear it")
    seed(); run(false, function() accept("purge", NS.Slash.FROM_PANEL) end)
    assertEqual(#NS.db.global.ledger, 0, "the purge confirm did not purge")
  end)
  restore()
  if not ok then error(err, 0) end
end)

test("Confirm combat: a confirmation /bl purge or /bl resetall opened keeps the addon's own rule", function()
  -- Characterization: a slash verb is not the options surface (options-ui-§2), so its popup, opened
  -- with no origin data, is not refused by the settings lock. red under: an OnAccept that refuses
  -- every accept in combat, which would print the settings notice over a typed verb.
  local ok, err = pcall(function()
    seed()
    run(true, function() accept("purge", nil) end)
    assertEqual(#NS.db.global.ledger, 0, "/bl purge's confirm was refused by the settings lock")
    seed()
    run(true, function() accept("reset", nil) end)
    assertEqual(NS.Schema:Get("settings.qualityThreshold"), NS.Schema:Default("settings.qualityThreshold"),
      "/bl resetall's confirm was refused by the settings lock")
  end)
  restore()
  if not ok then error(err, 0) end
end)

-- ── the press half ──────────────────────────────────────────────────────────────────────────────

--- Every popup shown during `fn`, as { name, data }.
local function popups(fn)
  local shown = {}
  local saved = mocks.StaticPopup_Show
  mocks.StaticPopup_Show = function(name, _, _, data) shown[#shown + 1] = { name = name, data = data } end
  local ok, err = pcall(fn)
  mocks.StaticPopup_Show = saved
  if not ok then error(err, 0) end
  return shown
end

--- Append every popup shown during `fn` to `into`. The function literal is a plain argument here,
--- never inside a `for` header: lizard 1.24.0 does not list a literal written in
--- `for ... in ipairs(popups(function() ... end))`, and the parity check then reads the file as blind.
local function collect(into, fn)
  local shown = popups(fn)
  for _, s in ipairs(shown) do into[#into + 1] = s end
end

local function filtersTab(listKey)
  local c = ctxFor("General")
  c.activeSubTab = { Filters = listKey }
  return renderTab("General", "Filters"), c
end

local function button(made, text)
  for _, w in ipairs(made) do
    if w.type == "Button" and w.text == text then return w end
  end
  return nil
end

local CLEAR_ALL = "Clear all\226\128\166"
local PURGE = "Purge history\226\128\166"

test("Confirm combat: Clear all… refuses on the press in combat, before any confirm opens", function()
  -- Clear all… is the host's own AceGUI button, so the library's button refusal never sees it.
  -- red under: a press that opens the confirm (or, with no popup API, clears) in combat.
  local ok, err = pcall(function()
    for _, key in ipairs({ "blacklist", "whitelist" }) do
      seed()
      local made, c = filtersTab(key)
      local clear = button(made, CLEAR_ALL)
      assertTrue(clear ~= nil, key .. ": no Clear all… button")
      local shown
      run(true, function() shown = popups(function() clear:__fire("OnClick") end) end)
      assertEqual(#shown, 0, key .. ": a confirm opened in combat")
      run(true, function() clear:__fire("OnClick") end)   -- the no-popup arm clears directly
      untouched(key .. " Clear all…")
      c.activeSubTab = nil
    end
  end)
  restore()
  ctxFor("General").activeTab = S.GENERAL_TABS[1]
  if not ok then error(err, 0) end
end)

test("Confirm combat: every settings-page press hands its confirm the panel origin; the slash verbs hand none", function()
  -- red under: a settings-page press that drops the origin (its accept would then never refuse), or a
  -- slash verb that carries it (its accept would refuse under the settings lock).
  assertTrue(NS.Slash.FROM_PANEL ~= nil, "NS.Slash.FROM_PANEL, the settings-page origin token, is missing")
  local ok, err = pcall(function()
    seed()
    local fromPanel = {}
    for _, key in ipairs({ "blacklist", "whitelist" }) do
      local made, c = filtersTab(key)
      collect(fromPanel, function() button(made, CLEAR_ALL):__fire("OnClick") end)
      c.activeSubTab = nil
    end
    local history = renderTab("General", "History")
    collect(fromPanel, function() button(history, PURGE):__fire("OnClick") end)
    local master = renderTab("General", "Master controls")
    collect(fromPanel, function() button(master, "Reset all settings"):__fire("OnClick") end)
    collect(fromPanel, function() P:RestoreDefaults() end)
    collect(fromPanel, function() rawget(panel("General"), "OnDefault")() end)
    assertEqual(#fromPanel, 6, "six settings-page presses, six confirms")
    local names = {}
    for _, s in ipairs(fromPanel) do
      names[#names + 1] = s.name
      assertEqual(s.data, NS.Slash.FROM_PANEL, s.name .. " opened from the settings page without the origin")
    end
    assertEqual(table.concat(names, ","), table.concat({ POPUPS.black, POPUPS.white, POPUPS.purge,
      POPUPS.reset, POPUPS.reset, POPUPS.reset }, ","))

    local typed = {}
    run(false, function()
      collect(typed, function() NS.Slash:OnSlash("purge") end)
      collect(typed, function() NS.Slash:OnSlash("resetall") end)
    end)
    assertEqual(#typed, 2, "/bl purge and /bl resetall each open their confirm")
    for _, s in ipairs(typed) do assertEqual(s.data, nil, s.name .. " opened by a slash verb carries the origin") end
  end)
  restore()
  ctxFor("General").activeTab = S.GENERAL_TABS[1]
  if not ok then error(err, 0) end
end)

test("Confirm combat: no confirmation asks InCombatLockdown() itself (options-ui-§2)", function()
  -- The refusal is the library's, so neither file the confirmations live in reads the client's lock.
  for _, path in ipairs({ "settings/Slash.lua", "settings/Panel.lua" }) do
    local src = T.Loader.readFile(path)
    assertTrue(src:find("InCombatLockdown", 1, true) == nil, path .. " asks InCombatLockdown() itself")
    assertTrue(src:find("RefuseInCombat", 1, true) ~= nil, path .. " never asks O.RefuseInCombat")
  end
end)
