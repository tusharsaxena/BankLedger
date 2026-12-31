local T = _G.BL_TEST
local NS = T.NS
local mocks = T.mocks
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse

local S = NS.Schema

test("Schema: every row's path resolves against the defaults table", function()
  -- The boot validator returns the number of unresolved paths; a typo in a path would otherwise
  -- read nil forever, silently.
  assertEqual(S:Register(), 0)
end)

test("Schema: every row declares a label, a widget and a group", function()
  for _, row in ipairs(S.Schema) do
    assertTrue(row.label ~= nil and row.label ~= "", row.path .. " has no label")
    assertTrue(row.widget ~= nil, row.path .. " has no widget")
    assertTrue(row.group ~= nil, row.path .. " has no group")
  end
end)

-- ── Propagation ────────────────────────────────────────────────────────────────

local function rowFor(path)
  for _, row in ipairs(S.Schema) do
    if row.path == path then return row end
  end
  return nil
end

-- ── The stored surface is pinned (item 020, settings layout) ──────────────────────────────────
--
-- The 2026-10-24 layout pass moves, regroups and relabels rows and changes nothing a player has
-- stored: every setting keeps its path, its default, its type and its range, and `/bl list` keeps its
-- order. This table is that surface as it stood before the pass (BankLedger 6ccb991), written out
-- by hand rather than read from the schema, so a layout edit that drifts a key, a default or the
-- CLI order fails here instead of passing against itself. A real setting change edits this table on
-- purpose, in the commit that makes it.
local STORED_SURFACE = {
  -- path, default, type, min, max, step
  { "settings.enabled",           true,     "bool" },
  { "settings.visibility",        "always", "string" },
  { "settings.windowScale",       1,        "number", 0.5, 2, 0.05 },
  { "settings.alpha",             1,        "number", 0.1, 1, 0.05 },
  { "settings.locked",            false,    "bool" },
  { "state.debugConsole",         false,    "bool" },
  { "minimap.shown",              true,     "bool" },
  { "state.testMode",             false,    "bool" },
  -- The Sim mode checkbox (R6-SIM, compose minor 19): session-only, opening the line below Test mode.
  { "state.sim",                  false,    "bool" },
  { "settings.trackItems",        true,     "bool" },
  { "settings.trackMoney",        true,     "bool" },
  { "settings.qualityThreshold",  0,        "number" },
  { "settings.excludedStores",    "{}",     "table" },
  { "settings.showSessionWindow", true,     "bool" },
  { "settings.rowStripeAlpha",    0.08,     "number", 0,   0.3, 0.01 },
  { "settings.rowHoverAlpha",     0.16,     "number", 0,   0.4, 0.01 },
  -- SD-SK-BL.1 (the owner's R-2 of 2026-11-20): each opacity follows the skin through a companion.
  { "settings.rowStripeAlphaFromSkin", true, "bool" },
  { "settings.rowHoverAlphaFromSkin",  true, "bool" },
  -- The settings review of 2026-12-30 (SC-2): the tables' 18 px row, now a setting.
  { "settings.rowHeight",         18,       "number", 14,  28,  1 },
  { "settings.dateFormat",        "dd-mmm-yyyy", "string" },
  { "settings.timeFormat",        "24h",    "string" },
  { "settings.sim.stepDelay",     1,        "number", 0.5, 10,  0.5 },
  { "settings.retentionDays",     90,       "number" },
  -- The General > Window tab's fade (FF-2, LibKa0s#98): the library's three rows (O.FadeRows),
  -- spliced in front of the Appearance rows so the Window tab sits after History and before Skin.
  { "settings.fade",              true,     "bool" },
  { "settings.fadeIn",            0.2,      "number", 0,   1,   0.05 },
  { "settings.fadeOut",           0.2,      "number", 0,   1,   0.05 },
  -- RV-BL (LibKa0s#167, v1.148.0): FadeRows' fourth row, Tool window scale, a new stored path.
  { "settings.toolScale",         1,        "number", 0.5, 2,   0.05 },
  -- The skin choice (skinning-§2, the skinning rollout's BL-01): seven new paths under
  -- settings.appearance, declared last so `/bl list` keeps every earlier row where it was; the
  -- eighth, the Font outline (LibKa0s v1.82.0, BL-01 of the skin fonts run), after the overrides.
  { "settings.appearance.source",      "ka0s", "string" },
  -- The client's default skin (Skin:DefaultSkin, skinning-§2): WoW Forever on the Forever client.
  { "settings.appearance.skin",        NS.Compat.ClientKey() == "forever" and "forever" or "ka0s", "string" },
  { "settings.appearance.ignorePanel", true,   "bool" },
  { "settings.appearance.ignoreFonts", false,  "bool" },
  { "settings.appearance.font",        "",     "string" },
  { "settings.appearance.texture",     "",     "string" },
  { "settings.appearance.outline",     "hud",  "string" },
  { "settings.appearance.pickerSeen",  false,  "bool" },
}

test("Schema: the stored paths, defaults, types, ranges and CLI order are unchanged", function()
  assertEqual(#S.Schema, #STORED_SURFACE, "the set of settings changed")
  for i, want in ipairs(STORED_SURFACE) do
    local row = S.Schema[i]
    local path = want[1]
    assertEqual(row.path, path, "S.Schema row " .. i .. " (the `/bl list` order) moved")
    if want[3] == "table" then
      assertTrue(type(row.default) == "table" and next(row.default) == nil, path .. " default drifted")
    else
      assertEqual(row.default, want[2], path .. " default drifted")
    end
    assertEqual(row.type, want[3], path .. " type drifted")
    assertEqual(row.min, want[4], path .. " min drifted")
    assertEqual(row.max, want[5], path .. " max drifted")
    assertEqual(row.step, want[6], path .. " step drifted")
  end
  -- The value lists the dropdowns and the grid offer are data, not layout.
  assertEqual(#S:FindRow("settings.qualityThreshold").values(), #NS.Constants.QualityOptions())
  assertEqual(#S:FindRow("settings.retentionDays").values, #NS.Constants.RETENTION_OPTIONS)
  assertEqual(#S:FindRow("settings.excludedStores").values, #NS.Constants.STORE_OPTIONS)
  assertTrue(S:FindRow("settings.excludedStores").invert == true, "the store grid's inversion moved")
end)

-- Run `fn` and return the SettingsChanged reasons broadcast while it ran.
local function reasonsFrom(fn)
  local seen = {}
  local target = NS.NewBusTarget()
  target:RegisterMessage(NS.MSG.SETTINGS_CHANGED, function(_, reason)
    seen[#seen + 1] = reason
  end)
  local ok, err = pcall(fn)
  target:UnregisterMessage(NS.MSG.SETTINGS_CHANGED)
  if not ok then error(err, 0) end
  return seen
end

test("Schema: changing the window scale broadcasts it so every window rescales", function()
  -- F-003: the row called Browser:SetScale directly and sent nothing, so SessionWindow — which
  -- already subscribes and already reads windowScale — never heard about it until a /reload.
  local reasons = reasonsFrom(function() rowFor("settings.windowScale").onChange(1.25) end)
  local found = false
  for _, r in ipairs(reasons) do if r == "windowScale" then found = true end end
  assertTrue(found, "windowScale must reach the bus, not just the Browser")
end)

test("Schema: every row declares a default", function()
  for _, row in ipairs(S.Schema) do
    assertTrue(row.default ~= nil, row.path .. " has no default")
  end
end)

test("Schema: dropdown rows carry their option list", function()
  -- TWO shapes, both of which LibKa0s-Options-1.0 reads (OptionsWidgets' dropdown entries): an
  -- ARRAY, whose position IS the order, or a KEY MAP plus an explicit `sorting`. This addon writes
  -- arrays; the Master controls composer emits `visibility` as a key map, which is why the check is
  -- no longer "#values > 0". A key map with no `sorting` is still a failure — the library falls back
  -- to sorted keys, so the four visibility answers would be offered alphabetically by accident.
  -- A `values` FUNCTION is read when the row draws (the library's enumList, which the CLI shares):
  -- Minimum quality's labels follow the skin that way (SD-SK-BL.2), so the list is what it answers.
  for _, row in ipairs(S.Schema) do
    if row.widget == "Dropdown" or row.widget == "MultiCheck" then
      local values = type(row.values) == "function" and row.values() or row.values
      assertTrue(type(values) == "table", row.path .. " has no options")
      if #values == 0 then
        assertTrue(next(values) ~= nil, row.path .. " has no options")
        assertTrue(type(row.sorting) == "table" and #row.sorting > 0,
          row.path .. " is a key map with no `sorting`, so its order is alphabetical by accident")
      end
    end
  end
end)

test("Schema:FindRow finds a declared path and rejects an unknown one", function()
  assertTrue(S:FindRow("settings.enabled") ~= nil)
  assertEqual(S:FindRow("settings.nonesuch"), nil)
end)

test("Schema:Get reads the stored value", function()
  NS.db.profile.settings.qualityThreshold = 3
  assertEqual(S:Get("settings.qualityThreshold"), 3)
  S:Set("settings.qualityThreshold", S:Default("settings.qualityThreshold"))
end)

test("Schema:Set writes through the single seam and reads back", function()
  S:Set("settings.qualityThreshold", 4)
  assertEqual(S:Get("settings.qualityThreshold"), 4)
  S:Set("settings.qualityThreshold", 0)
end)

test("Schema:Set rejects an unknown path with a reason", function()
  local ok, err = S:Set("settings.nonesuch", 1)
  assertFalse(ok)
  assertTrue(err:find("unknown path", 1, true) ~= nil)
end)

test("Schema:Set writes a nested path, creating intermediate tables", function()
  S:Set("settings.windowScale", 1.25)
  assertEqual(NS.db.profile.settings.windowScale, 1.25)
  S:Set("settings.windowScale", 1.0)
end)

test("Schema:Set fires the row's onChange", function()
  local row = S:FindRow("settings.enabled")
  local saved = row.onChange
  local fired = 0
  row.onChange = function() fired = fired + 1 end
  S:Set("settings.enabled", false)
  S:Set("settings.enabled", true)
  row.onChange = saved
  assertEqual(fired, 2)
end)

test("Schema:Set deep-copies a table value so the default can't be aliased", function()
  -- Without the copy, resetting to the default would alias db.global to the SHARED default table,
  -- and any later in-place mutation would poison the default for the rest of the session.
  local def = S:Default("settings.excludedStores")
  S:Set("settings.excludedStores", def)
  NS.db.profile.settings.excludedStores.BANK = true
  assertEqual(S:Default("settings.excludedStores").BANK, nil, "the default is untouched")
  S:Set("settings.excludedStores", {})
end)

test("Schema:Default returns a fresh copy each time", function()
  local a, b = S:Default("settings.excludedStores"), S:Default("settings.excludedStores")
  assertTrue(a ~= b, "two separate tables")
end)

test("Schema: a session-only row never touches SavedVariables", function()
  -- state.debugConsole is the debug console WINDOW's visibility, held in the window, not the DB.
  S:Set("state.debugConsole", true)
  assertEqual(NS.db.global.state, nil, "nothing was written under db.global")
  S:Set("state.debugConsole", false)
end)

test("Schema: the session-only row reads through its own getter", function()
  S:Set("state.debugConsole", true)
  assertEqual(S:Get("state.debugConsole"), NS.DebugLog:IsShown())
  S:Set("state.debugConsole", false)
end)

test("Schema: the debug LOGGING flag is deliberately not a schema row", function()
  -- It is session-only and set through /bl debug on|off, never persisted (debug-logging-§5).
  assertEqual(S:FindRow("state.debug"), nil)
end)

-- ── COMMANDS ───────────────────────────────────────────────────────────────────

-- The entries are POSITIONAL triples — { name, description, handler } — because that is the shape
-- LibKa0s-Slash-1.0 reads (entry[1]/entry[2]/entry[3]). They were keyed until the adoption, and the
-- flip moved every consumer at once: dispatch, the chat help index and the settings landing page.
test("COMMANDS: every entry is a { name, description, handler } triple", function()
  for i, cmd in ipairs(NS.COMMANDS) do
    assertTrue(type(cmd[1]) == "string" and cmd[1] ~= "", "entry " .. i .. " has no name")
    assertTrue(type(cmd[2]) == "string" and cmd[2] ~= "", cmd[1] .. " has no description")
    assertEqual(type(cmd[3]), "function", cmd[1] .. " has no handler")
    -- The keyed shape must not linger alongside the positional one: two truths about one entry is
    -- how a consumer keeps reading the stale half.
    assertTrue(cmd.name == nil and cmd.desc == nil and cmd.fn == nil,
      cmd[1] .. " still carries the old keyed fields")
  end
end)

test("COMMANDS: names are unique, so dispatch can never be ambiguous", function()
  local seen = {}
  for _, cmd in ipairs(NS.COMMANDS) do
    assertFalse(seen[cmd[1]], "duplicate command: " .. cmd[1])
    seen[cmd[1]] = true
  end
end)

test("COMMANDS: the standard's required verbs are all present", function()
  local names = {}
  for _, cmd in ipairs(NS.COMMANDS) do names[cmd[1]] = true end
  for _, required in ipairs({ "get", "set", "list", "reset", "resetall",
                              "config", "version", "debug", "help" }) do
    assertTrue(names[required], "missing the '" .. required .. "' verb")
  end
end)

test("COMMANDS: a test verb exists (test-mode)", function()
  local names = {}
  for _, cmd in ipairs(NS.COMMANDS) do names[cmd[1]] = true end
  assertTrue(names.test)
end)

-- Run `fn` with the chat sink captured, and hand back what reached it.
local function captureChat(fn)
  local out = {}
  local saved = mocks.DEFAULT_CHAT_FRAME.AddMessage
  mocks.DEFAULT_CHAT_FRAME.AddMessage = function(_, msg) out[#out + 1] = msg end
  local ok, err = pcall(fn)
  mocks.DEFAULT_CHAT_FRAME.AddMessage = saved
  if not ok then error(err, 0) end
  return out
end

local function handlerFor(name)
  for _, cmd in ipairs(NS.COMMANDS) do
    if cmd[1] == name then return cmd[3] end
  end
  return nil
end

test("COMMANDS: /bl test says the module is missing rather than reporting it off", function()
  -- BANKLEDGER-R-07. `NS.LedgerTable and NS.LedgerTable.ToggleTestMode and ...()` yields nil for
  -- an absent module and false for a toggle that turned test mode OFF, and the verb used to print
  -- both as "test mode off" -- a confirmation of an act that never ran. ToggleTestMode returns
  -- IsTestMode(), always a boolean, so nil means exactly one thing: nothing to toggle.
  local saved = NS.LedgerTable
  NS.LedgerTable = nil
  local ok, out = pcall(captureChat, handlerFor("test"))
  NS.LedgerTable = saved
  assertTrue(ok, "the verb must refuse, not raise, with the module absent: " .. tostring(out))
  local said = table.concat(out, "\n")
  assertTrue(said:find("test mode off", 1, true) == nil,
    "an absent module reported as a state change: " .. said)
  assertTrue(said:find("not loaded", 1, true) ~= nil,
    "the refusal must name what is missing: " .. said)
end)

-- ── The tab partition (options-ui-§13) ────────────────────────────────────────
--
-- H.RenderTabbedSchema partitions a page's rows by `group`, IN DECLARATION ORDER, and draws one tab
-- per distinct group. So the table below IS the settings panel's strip: page → tab → row count. It
-- is the case that catches a row drifting into the wrong tab, and the one that catches a group's
-- rows losing contiguity — a row filed under a group the page has already left prints that tab a
-- second time further down, which nothing else reports.
--
-- Counts are RENDERED rows plus the skipRender ones, i.e. every row the page files under the tab.
--
-- Read off S:PageRows(), NOT S.Schema, and that is the whole difference the revamp made: the page
-- also draws the item-id Filters tab, whose `group` is declared by a renderer-only row that is
-- deliberately not a setting. S.Schema alone would report four tabs for a five-tab strip. Filters is
-- third, straight after Capture, the order Ka0s Loot History shares (BAN-L-new1, LOO-L08).
local PARTITION = {
  general = {
    { tab = "Master controls", rows = 9 },
    { tab = "Capture",         rows = 4 },
    { tab = "Filters",         rows = 1 },
    { tab = "Interface",       rows = 9 },
    { tab = "History",         rows = 1 },
    { tab = "Window",          rows = 4 },
    { tab = "Appearance",      rows = 8 },
  },
}

-- A tab whose declared rows number fewer than two is not a subject — UNLESS its row sits beside
-- BESPOKE controls that have no path and so cannot be counted here. Two tabs are that case and
-- each is exempt BY NAME: settings/Panel.lua's renderStorage hangs the live storage read-out and the
-- Purge button off History, and buildFiltersTab draws a secondary strip over both id-lists and the
-- selected list's whole body. Widening the rule instead of naming the exception is how the next
-- one-row tab gets waved through.
local THIN_TAB_EXEMPT = {
  History = "the storage read-out and the Purge button",
  Filters = "the secondary strip over both id lists, and the selected list's Clear all and IdList",
}

test("Schema: the page partitions into the designed tabs, in the designed order", function()
  local order, counts = {}, {}
  for _, row in ipairs(S:PageRows()) do
    local g = row.group
    if counts[g] == nil then order[#order + 1] = g; counts[g] = 0 end
    counts[g] = counts[g] + 1
  end

  local want = PARTITION.general
  assertEqual(#order, #want, "the General page draws " .. #want .. " tabs")
  for i, spec in ipairs(want) do
    assertEqual(order[i], spec.tab, "tab " .. i .. " is out of designed order")
    assertEqual(counts[spec.tab], spec.rows, spec.tab .. " holds the wrong number of rows")
  end
end)

test("schema: the live and library-absent row counts, and the composed delta", function()
  -- options-ui-§1 (when the missing content is COMPOSED): without LibKa0s, the OptionsSetup stub's
  -- O.MasterControls is hollow, so S:ComposeMaster adds nothing and the whole Master-controls block
  -- is absent from both S.Schema and S:PageRows(). PageRows carries one row more than the registry
  -- on each arm (the renderer-only Filters row in S.BespokeRows), so the delta is 9 on both (Sim
  -- mode, R6-SIM, the ninth). The
  -- eight Appearance rows (core/SkinSetup.lua's choice) are host rows on both arms.
  --
  -- Red under a composer that stops being hollow, or a host row added or removed.
  local Env = dofile("tests/degraded_env.lua")
  local DS = Env.loadDegraded().Schema
  local live = { schema = #S.Schema, page = #S:PageRows() }
  local degraded = { schema = #DS.Schema, page = #DS:PageRows() }
  assertEqual(live.schema, 35, "live #S.Schema")
  assertEqual(degraded.schema, 22, "library-absent #S.Schema")
  assertEqual(live.page, 36, "live #S:PageRows()")
  assertEqual(degraded.page, 23, "library-absent #S:PageRows()")
  local why = " — the delta is the Master-controls block S:ComposeMaster gets from "
    .. "O.MasterControls and the Window tab's four rows S:ComposeWindow gets from O.FadeRows, "
    .. "both of which compose nothing without the library"
  assertEqual(live.schema - degraded.schema, 13, "S.Schema live minus degraded" .. why)
  assertEqual(live.page - degraded.page, 13, "S:PageRows() live minus degraded" .. why)
end)

test("Schema: Master controls is the FIRST tab, and holds exactly the canonical rows", function()
  -- options-ui-§15. The set is canonical, not a menu: this addon draws three movable frames
  -- (the SetMovable(true) call in each frame builder: EnsureFrame in modules/Browser.lua,
  -- ensureFrame in modules/SessionWindow.lua, EnsureFrame in modules/Export.lua) so it is not
  -- frameless and every frame-only row applies. The ORDER is the standard's table read across then
  -- down, and it must not be reordered, renamed or split.
  --
  -- Dies under: dropping `visibility` from the composer spec, reordering the emitted rows, or
  -- splicing the block anywhere but the head of S.Schema.
  local want = {
    "settings.enabled", "settings.visibility",
    "settings.windowScale", "settings.alpha",
    "settings.locked", "state.debugConsole",
    -- The fourth line, since LibKa0s v1.39.0 (compose minor 7): [Minimap button] [Test mode].
    -- Minimap button takes column 1 because EVERY addon has one and only some have a test mode.
    "minimap.shown", "state.testMode",
    -- The fifth line, since LibKa0s compose minor 19 (R6-SIM): [Sim mode], opening its own line
    -- because Test mode sits in the second column.
    "state.sim",
  }
  local got = {}
  for _, row in ipairs(S:PageRows()) do
    if row.group == "Master controls" then got[#got + 1] = row.path end
  end
  assertEqual(S:PageRows()[1].group, "Master controls", "Master controls must be the FIRST tab")
  assertEqual(#got, #want, "Master controls holds the wrong number of rows")
  for i, path in ipairs(want) do
    assertEqual(got[i], path, "Master controls row #" .. i .. " is out of canonical order")
  end
  -- The stored paths are this addon's own, not the composer's leaf names: `keys` is what preserves
  -- them, and every existing install stores its scale under settings.windowScale.
  assertEqual(S:FindRow("settings.windowScale").label, "Master scale")
  assertEqual(S:FindRow("settings.enabled").label, "Enable Bank Ledger")
end)

test("Schema: every row on every tab of the page carries a group", function()
  -- A page whose rows declare none cannot draw a strip: the library reports it and renders the page
  -- untabbed (options-ui-§13, anti-pattern #69). Over the RENDERED rows, because that is the set
  -- RenderTabbedSchema partitions.
  --
  -- Dies under: deleting `group` from any one row, in either half of PageRows.
  for i, row in ipairs(S:PageRows()) do
    assertTrue(type(row.group) == "string" and row.group ~= "",
      "row #" .. i .. " (" .. tostring(row.path or row.label) .. ") carries no group")
  end
end)

test("Schema: each tab's rows are CONTIGUOUS, so no tab is printed twice", function()
  local seen, last = {}, nil
  for _, row in ipairs(S:PageRows()) do
    if row.group ~= last then
      assertFalse(seen[row.group],
        tostring(row.path or row.label) .. " reopens the '" .. tostring(row.group)
        .. "' tab after the page left it")
      seen[row.group] = true
      last = row.group
    end
  end
end)

test("Schema: no tab holds fewer than two controls unless it is exempt by name", function()
  local counts = {}
  for _, row in ipairs(S:PageRows()) do counts[row.group] = (counts[row.group] or 0) + 1 end
  for tab, n in pairs(counts) do
    if n < 2 then
      assertTrue(THIN_TAB_EXEMPT[tab] ~= nil,
        "the '" .. tab .. "' tab holds " .. n .. " control(s) and is not a subject — merge it into "
        .. "the tab whose subject contains it, or exempt it by name with the bespoke controls that "
        .. "justify it")
    end
  end
end)

test("Schema: two tabs draw a strip at all — a single-group page falls back to sections", function()
  -- The library draws a strip for a one-group page as of OptionsWidgets minor 13, so this is no
  -- longer the difference between a strip and no strip — what it still catches is the page
  -- collapsing to one subject, which would be the revamp undone.
  local groups = {}
  for _, row in ipairs(S:PageRows()) do groups[row.group] = true end
  local n = 0
  for _ in pairs(groups) do n = n + 1 end
  assertTrue(n >= 2, "the General page collapsed to a single subject")
end)

-- ── Row order inside a tab is LAYOUT ──────────────────────────────────────────

-- The rows of one tab IN THE ORDER THE PAGE DRAWS THEM, which is S:PageRows() and not S.Schema:
-- item 020 reorders the panel copy of Capture and leaves S.Schema, so `/bl list` prints as before.
local function pageRowsOf(tab)
  local out = {}
  for _, row in ipairs(S:PageRows()) do
    if row.group == tab then out[#out + 1] = row end
  end
  return out
end

test("Schema: Capture puts the quality gate beside the item toggle, and gold on the line below", function()
  -- The flow engine pairs consecutive non-wide rows two to a line, so the PAGE's order is the
  -- layout: line 1 is Record items | Minimum quality, line 2 is Record gold | -- (BAN-L06). The
  -- quality gate governs items only, so it sits beside the toggle it depends on.
  --
  -- Dies under: reordering S.Schema instead of the panel copy (the stored-surface case goes red), or
  -- marking any of the three solo or wide (the pairing breaks).
  local rows = pageRowsOf("Capture")
  local want = { "settings.trackItems", "settings.qualityThreshold", "settings.trackMoney",
    "settings.excludedStores" }
  assertEqual(#rows, #want, "Capture holds the wrong rows")
  for i, path in ipairs(want) do
    assertEqual(rows[i].path, path, "Capture row #" .. i .. " is out of order on the page")
  end
  for i = 1, 3 do
    assertFalse(rows[i].solo == true, rows[i].path .. " breaks the two-column pairing")
    assertFalse(rows[i].wide == true, rows[i].path .. " breaks the two-column pairing")
  end
  assertEqual(S:FindRow("settings.trackItems").label, "Record items")
  assertEqual(S:FindRow("settings.trackMoney").label, "Record gold")
  assertEqual(S:FindRow("settings.qualityThreshold").label, "Minimum quality")
  -- The gate does nothing with Record items off, so its tooltip names its parent; the parent is on
  -- the same tab, so no location tail (options-ui-§21, settings rework 2026-12-09 D2).
  assertEqual(S:FindRow("settings.qualityThreshold").tooltip,
    "Only record items at or above this quality. Gold is not affected. Items on General > Filters > "
      .. "Whitelist are always recorded. Default: Poor and above. Needs Record items.")
  -- Every Capture row names its default (SR-1 to SR-4 of docs/settings/2026-12-30/).
  for _, row in ipairs(rows) do
    assertTrue(row.tooltip:find("Default: ", 1, true) ~= nil, row.path .. " does not say its default")
  end
end)

test("Schema: Capture's three toggles sit under one Items and gold subsection, ahead of the grid", function()
  -- options-ui-§7 lets only a leading master switch sit unheaded, and none of these is one since
  -- Enable Bank Ledger moved to Master controls (settings rework 2026-12-09, D1). The three stay
  -- contiguous on the page, so the heading draws once.
  -- red under: today's settings/Schema.lua, whose three toggles carry no `subgroup`
  local rows = pageRowsOf("Capture")
  local want = { "Items and gold", "Items and gold", "Items and gold", "Banks to record" }
  for i, sub in ipairs(want) do
    assertEqual(rows[i].subgroup, sub, rows[i].path .. " is under the wrong subsection")
  end
end)

test("Schema: the store grid sits under its own subsection heading, Banks to record", function()
  -- BAN-L07: the skipRender row declares the heading and the flow engine draws it, so no builder
  -- draws one (options-ui-§7). The row keeps its label, which the CLI and `/bl list` read.
  local row = S:FindRow("settings.excludedStores")
  assertEqual(row.subgroup, "Banks to record")
  assertEqual(row.label, "Record movements to and from")
  assertTrue(row.tooltip:find("RECORD", 1, true) == nil, "the tooltip still shouts: " .. row.tooltip)
  local rows = pageRowsOf("Capture")
  assertEqual(rows[#rows].path, "settings.excludedStores", "the grid must be Capture's last row")
end)

test("Schema: rest and hover sit on ONE line, so they are read across and not down", function()
  -- The row tint pair. Reading down a column is one state; reading across a line compares the two,
  -- which is the question someone setting a hover actually has. Consecutive and neither solo nor
  -- wide is what puts them on the same line.
  local order = pageRowsOf("Interface")
  local at
  for i, row in ipairs(order) do
    if row.path == "settings.rowStripeAlpha" then at = i end
  end
  assertTrue(at ~= nil, "settings.rowStripeAlpha is not on the Interface tab")
  assertTrue(order[at + 1] ~= nil and order[at + 1].path == "settings.rowHoverAlpha",
    "the hover slider must follow the rest slider immediately")
  -- An ODD number of PAIRING rows before them in their own subgroup would push the pair onto
  -- separate lines. A subgroup heading flushes the pending line before it draws
  -- (libs/LibKa0s/OptionsFlow.lua, startSubgroup), and so does a `solo` row, which takes a line
  -- of its own -- which is how Show session window shares its subsection with the pair
  -- (BAN-L01) without splitting it. So the count stops at either.
  local since = 0
  for i = at - 1, 1, -1 do
    if order[i].subgroup ~= order[at].subgroup or order[i].solo or order[i].wide then break end
    since = since + 1
  end
  assertEqual(since % 2, 0, "an odd row count above the pair splits it across two lines")
  for _, path in ipairs({ "settings.rowStripeAlpha", "settings.rowHoverAlpha" }) do
    local row = S:FindRow(path)
    assertFalse(row.solo == true, path .. " breaks the pair")
    assertFalse(row.wide == true, path .. " breaks the pair")
  end
end)

test("Schema: the Interface tab opens with the control most players reach for", function()
  -- Master scale led this tab until it was promoted to Master controls (options-ui-§15), where it
  -- has always belonged: modules/Browser.lua and modules/SessionWindow.lua both read that one key,
  -- so it was never the "window scale" of any particular window.
  --
  -- "Hide minimap button" led it after that, and has now gone the same way for the same reason:
  -- launcher-§3 puts the button's visibility on Master controls as the composed "Minimap button"
  -- row, reading the other way round. It was REPLACED, not duplicated -- the path did not move.
  -- What opens the tab now is the one window this addon can switch on, alone on its line so the
  -- tint pair below it still pairs (BAN-L01).
  local first = pageRowsOf("Interface")[1]
  assertEqual(first.path, "settings.showSessionWindow")
  assertEqual(first.label, "Show session window")
  assertTrue(first.solo == true, "the session row must take a line of its own")
  assertEqual(first.tooltip, "Show the Current Banking Session window while you are at a bank, "
    .. "listing what you move. Turning it off never stops recording. Default: on.")
  assertEqual(S:FindRow("minimap.shown").group, "Master controls",
    "the minimap row must not be on the Interface tab as well")
end)

test("Schema: the Interface tab heads each KIND of control it mixes", function()
  -- options-ui-§7: a tab mixing kinds must break them up, and those headings are NOT suppressed the
  -- way the tab's own section heading is. Interface holds two kinds -- how the windows look and
  -- behave (the session window and the table row tints, one subsection since BAN-L01) and
  -- the pace of a playing simulation -- so every row on it carries a `subgroup`, and no subgroup may
  -- repeat the tab's own name.
  --
  -- Dies under: dropping `subgroup` from any Interface row, or naming one "Interface".
  local kinds, order = {}, {}
  for _, row in ipairs(pageRowsOf("Interface")) do
    assertTrue(type(row.subgroup) == "string" and row.subgroup ~= "",
      row.path .. " sits on a mixed tab with no subsection heading")
    assertFalse(row.subgroup == row.group, row.path .. "'s subgroup repeats its tab's name")
    if not kinds[row.subgroup] then kinds[row.subgroup] = true; order[#order + 1] = row.subgroup end
  end
  assertEqual(#order, 2, "Interface should head exactly two kinds of control")
  -- red under: the old name "Windows", one letter from the Window tab two tabs along (SL-1 of
  -- docs/settings/2026-12-30/).
  assertEqual(order[1], "Ledger and session windows")
  assertEqual(order[2], "Simulator")
end)

test("Schema: every Interface row says its default, and both opacities read in percent", function()
  -- SR-5 to SR-8 of docs/settings/2026-12-30/. The stored numbers and the slash read-out are as before.
  -- red under: a row whose tooltip leaves its default out, or an opacity slider without `isPercent`.
  for _, row in ipairs(pageRowsOf("Interface")) do
    assertTrue(row.tooltip:find("Default: ", 1, true) ~= nil, row.path .. " does not say its default")
  end
  for _, path in ipairs({ "settings.rowStripeAlpha", "settings.rowHoverAlpha" }) do
    local row = S:FindRow(path)
    assertEqual(row.isPercent, true, path .. " does not read in percent")
    assertEqual(row.fmt, "%.2f", path .. "'s slash read-out")
    assertTrue(row.tooltip:find("0% turns it off", 1, true) ~= nil, row.tooltip)
  end
end)

test("Schema: the simulator's step delay is a 0.5-10 s slider on Interface, defaulting to 1 s", function()
  -- The owner's 2026-10-23 ask: a playing simulation waits 1 s between steps by default, and a player can change
  -- it. The row's validate is the host's own check (NS.SimHost.ValidStepDelay), so `/bl set` and the
  -- slider refuse exactly the values modules/Sim.lua would not use. Its words are the collection's
  -- family names (options-ui-§21): the unit in the label, the heading exactly Simulator, and
  -- the slash verb in the tooltip's opening, never in the heading.
  local row = S:FindRow("settings.sim.stepDelay")
  assertTrue(row ~= nil, "no settings.sim.stepDelay row")
  assertEqual(row.group, "Interface")
  assertEqual(row.subgroup, "Simulator")
  assertEqual(row.label, "Simulation step delay (seconds)")
  assertEqual(row.tooltip:sub(1, #"Paces /bl sim: "), "Paces /bl sim: ")
  assertEqual(row.fmt, "%.1f s", "the readout is not a label and stays")
  assertEqual(row.widget, "Slider")
  assertEqual(row.type, "number")
  assertEqual(row.default, 1)
  assertEqual(row.min, 0.5)
  assertEqual(row.max, 10)
  assertEqual(row.step, 0.5)
  assertTrue(type(row.validate) == "function", "the row carries no validate")
  assertTrue(row.validate(1.5) and true or false, "1.5 refused")
  assertFalse(row.validate(0.75) and true or false, "an off-grid value accepted")
  assertFalse(row.validate(11) and true or false, "an out-of-range value accepted")
end)

test("Schema: Keep history for says it is account-wide in its opening, and carries no suffix", function()
  -- options-ui-§21's shared family name for an account-wide row (BAN-L10).
  local row = S:FindRow("settings.retentionDays")
  assertEqual(row.label, "Keep history for")
  assertEqual(row.tooltip, "Account-wide: shared by every profile. Movements older than this are "
    .. "deleted automatically. Always keeps everything. Default: 90 days.")
  assertEqual(row.default, 90, "the default the tooltip names")
end)

-- ── The promoted chrome literals (Step 4) ─────────────────────────────────────

test("Schema: each tint slider defaults to Ka0s Default's own alpha, never fainter", function()
  -- SD-SK-BL.1: skinning-§6 forbids a stripe fainter than the library's list.* values, so the
  -- stored fallback a player gets by unticking the companion is Ka0s Default's (D-5), not the
  -- 0.03 and 0.10 literals the sliders were promoted from.
  assertEqual(S:Default("settings.rowStripeAlpha"), 0.08, "Ka0s Default's list.stripe alpha")
  assertEqual(S:Default("settings.rowHoverAlpha"), 0.16, "Ka0s Default's list.hover alpha")
  assertEqual(NS.defaults.profile.settings.rowStripeAlpha, 0.08, "the defaults mirror disagrees")
  assertEqual(NS.defaults.profile.settings.rowHoverAlpha, 0.16, "the defaults mirror disagrees")
end)

test("Schema: each tint opacity follows the skin through a companion defaulting on (SD-SK-BL.1)", function()
  -- R-2 of 2026-11-20 and skinning-§9 *Every option default follows the skin*: the companion is a
  -- bool defaulting true, the slider is disabled while it is on and shows the skin's alpha.
  -- red under: no companion, one defaulting false, or a slider left live under it.
  for _, key in ipairs({ "rowStripeAlpha", "rowHoverAlpha" }) do
    local companion = S:FindRow("settings." .. key .. "FromSkin")
    assertTrue(companion ~= nil, key .. " has no companion")
    assertEqual(companion.type, "bool")
    assertEqual(companion.default, true, key .. "'s companion does not start on the skin")
    assertEqual(NS.defaults.profile.settings[key .. "FromSkin"], true, "the defaults mirror disagrees")
    local slider = S:FindRow("settings." .. key)
    assertEqual(slider.disabledIf, "settings." .. key .. "FromSkin", key .. " stays live under its companion")
    assertTrue(type(slider.skinValue) == "function", key .. " does not show the skin's alpha")
  end
  local order = pageRowsOf("Interface")
  local at
  for i, row in ipairs(order) do
    if row.path == "settings.rowHoverAlpha" then at = i end
  end
  assertEqual(order[at + 1].path, "settings.rowStripeAlphaFromSkin", "the companions follow the slider pair")
  assertEqual(order[at + 2].path, "settings.rowHoverAlphaFromSkin", "the two companions share a line")
end)

-- The skin's alpha for a token, read as Util.ReskinRowTint reads it.
local function skinAlpha(name) return select(4, NS.Skin.Color(name)) end

test("Util.ApplyRowTint draws the skin's alpha while a companion is on, the slider's while it is off", function()
  local g = NS.db.profile.settings
  local savedS, savedH = g.rowStripeAlpha, g.rowHoverAlpha
  local savedSF, savedHF = g.rowStripeAlphaFromSkin, g.rowHoverAlphaFromSkin
  local painted = {}
  local row = {
    stripe   = { SetColorTexture = function(_, _, _, _, a) painted.stripe = a end, SetShown = function() end },
    rowHover = { SetColorTexture = function(_, _, _, _, a) painted.hover = a end },
  }
  local ok, err = pcall(function()
    g.rowStripeAlpha, g.rowHoverAlpha = 0.2, 0.3
    NS.Util.ApplyRowTint(row, true)
    assertEqual(painted.stripe, skinAlpha("list.stripe"), "a stored slider value outranked the skin")
    assertEqual(painted.hover, skinAlpha("list.hover"), "a stored slider value outranked the skin")
    assertEqual(S:FindRow("settings.rowStripeAlpha").skinValue(), skinAlpha("list.stripe"),
      "the disabled slider does not show the skin's alpha")
    g.rowStripeAlphaFromSkin, g.rowHoverAlphaFromSkin = false, false
    NS.Util.ApplyRowTint(row, true)
    assertEqual(painted.stripe, 0.2, "the player's stripe pick was not drawn")
    assertEqual(painted.hover, 0.3, "the player's hover pick was not drawn")
    assertEqual(S:FindRow("settings.rowStripeAlpha").skinValue(), nil,
      "a live slider shows the skin's alpha over the player's")
  end)
  g.rowStripeAlpha, g.rowHoverAlpha = savedS, savedH
  g.rowStripeAlphaFromSkin, g.rowHoverAlphaFromSkin = savedSF, savedHF
  if not ok then error(err, 0) end
end)

test("Util.ReskinRowTint takes each skin's own stripe and hover alpha", function()
  -- The kit's switch test passes the stripe surface on its RGB alone; this holds the alpha.
  local real = NS.Skin.Color
  local painted = {}
  local row = {
    stripe   = { SetColorTexture = function(_, _, _, _, a) painted.stripe = a end, SetShown = function() end },
    rowHover = { SetColorTexture = function(_, _, _, _, a) painted.hover = a end },
  }
  NS.Skin.Color = function(name)
    if name == "list.stripe" then return 1, 1, 1, 0.21 end
    if name == "list.hover" then return 1, 1, 0, 0.27 end
    return real(name)
  end
  local ok, err = pcall(function()
    NS.Util.ReskinRowTint()
    NS.Util.ApplyRowTint(row, true)
  end)
  NS.Skin.Color = real
  NS.Util.ReskinRowTint()
  if not ok then error(err, 0) end
  assertEqual(painted.stripe, 0.21, "the stripe kept another skin's alpha")
  assertEqual(painted.hover, 0.27, "the hover kept another skin's alpha")
end)

test("Util.RowTintAlpha clamps what SavedVariables hands it", function()
  -- These are hand-editable. An alpha of 5 is not an error the client reports: it is a table drawn
  -- opaque white, which reads as the slider not working.
  local saved = NS.db.profile.settings.rowStripeAlpha
  NS.db.profile.settings.rowStripeAlpha = 5
  assertEqual(NS.Util.RowTintAlpha("rowStripeAlpha", 0.03), 1, "above 1 clamps to 1")
  NS.db.profile.settings.rowStripeAlpha = -3
  assertEqual(NS.Util.RowTintAlpha("rowStripeAlpha", 0.03), 0, "below 0 clamps to 0")
  NS.db.profile.settings.rowStripeAlpha = "opaque"
  assertEqual(NS.Util.RowTintAlpha("rowStripeAlpha", 0.03), 0.03,
    "a non-number falls back to the shipped default, not to zero")
  NS.db.profile.settings.rowStripeAlpha = saved
end)

test("Util.ApplyRowTint paints both textures and drives the banding", function()
  local painted = {}
  local row = {
    stripe   = { SetColorTexture = function(_, _, _, _, a) painted.stripe = a end,
                 SetShown = function(_, v) painted.shown = v end },
    rowHover = { SetColorTexture = function(_, _, _, _, a) painted.hover = a end },
  }
  NS.Util.ApplyRowTint(row, true)
  assertEqual(painted.stripe, skinAlpha("list.stripe"))
  assertEqual(painted.hover,  skinAlpha("list.hover"))
  assertEqual(painted.shown, true)
  NS.Util.ApplyRowTint(row, false)
  assertEqual(painted.shown, false, "an odd row must not wear the band")
end)

test("Schema: every row carries a tooltip", function()
  -- The panel renders one per row; a missing one is an empty hover with no explanation, and the
  -- inverted per-store grid is exactly the row that most needed the sentence (F-019).
  for _, row in ipairs(S.Schema) do
    assertTrue((row.tooltip or "") ~= "", row.path .. " has no tooltip")
  end
end)

-- ── The class-color companion (options-ui-§17) ────────────────────────────────

test("Schema: this addon still declares no color row at all", function()
  -- Pinned rather than assumed, because it is what makes the case below a guard rather than a
  -- vacuous loop. The moment a swatch is added, the loop stops passing for free — and this case is
  -- what says the emptiness was a fact about the addon and not an accident of how the loop is
  -- written. settings/OptionsSetup.lua's descriptor carries no colorDecode/colorEncode for the same
  -- reason, so a color row added without them would not even round-trip.
  --
  -- Dies under: adding any `type = "color"` row.
  for _, row in ipairs(S:PageRows()) do
    assertFalse(row.type == "color",
      tostring(row.path) .. " is a color row; the descriptor needs colorDecode/colorEncode and the "
      .. "companion loop below is no longer vacuous")
  end
end)

test("Schema: a color row is followed by its companion, and never carries disabledIf", function()
  -- options-ui-§17: the companion sits immediately to the swatch's right, so it is the very next
  -- row in declaration order, and the swatch is NEVER disabled while the companion is on — it is
  -- still read for its alpha, so graying it would tell the player something untrue
  -- (anti-pattern #74). The composers set both, which is why H.ColorPair is the way to add one.
  --
  -- Dies under: a hand-written swatch with no companion after it, or a `disabledIf` on one.
  local rows = S:PageRows()
  for i, row in ipairs(rows) do
    if row.type == "color" then
      local next_ = rows[i + 1]
      assertTrue(next_ ~= nil and next_.type == "bool" and next_.label == "Use class color",
        tostring(row.path) .. " has no `Use class color` companion beside it")
      assertTrue(row.classColorSource == "player" or row.classColorSource == "unit",
        tostring(row.path) .. " does not declare which class it means")
      assertTrue(row.startsLine == true,
        tostring(row.path) .. " can be split from its companion by an odd row count above it")
    end
    -- The row tint sliders are the one use of disabledIf here, under their skin companions
    -- (SD-SK-BL.1); a color row still never carries it.
    assertTrue(row.type ~= "color" or row.disabledIf == nil,
      tostring(row.path) .. " carries disabledIf; forbidden on a color row")
  end
end)

-- ── General visibility (options-ui-§15) ───────────────────────────────────────

test("Schema: General visibility is a dropdown over the four canonical answers", function()
  -- A boolean can only ever answer two of the four. This addon never shipped a `show only in
  -- combat` checkbox, so there is NO stored value to migrate and SCHEMA_VERSION is deliberately
  -- unmoved — the second half of this case is what pins that claim, so a later reader does not go
  -- looking for a migration step that was never owed.
  --
  -- Dies under: declaring the row `type = "bool"`, or dropping one of the four answers.
  local row = S:FindRow("settings.visibility")
  assertEqual(row.type, "string")
  assertEqual(row.default, "always")
  local want = { "always", "inCombat", "outOfCombat", "never" }
  assertEqual(#row.sorting, #want, "the four answers must all be offered")
  for i, key in ipairs(want) do
    assertEqual(row.sorting[i], key, "visibility answer #" .. i .. " is out of order")
    assertTrue((row.values[key] or "") ~= "", key .. " has no label")
  end
  local shipped = NS.defaults.profile.settings
  assertEqual(shipped.visibility, "always", "the defaults mirror disagrees")
  assertEqual(shipped.showOnlyInCombat, nil,
    "a legacy boolean turned up — it would need a migration, not a type change")
end)

-- ── LibKa0s-Options-1.0 row vocabulary ─────────────────────────────────────────
--
-- The flow engine reads a fixed set of row field names. Three of them are easy to get wrong in a
-- way nothing reports: a missing `step` silently snaps a slider to its endpoints, an unrenderable
-- type silently drops a row from the page, and the old `soloRow` / `panelSkip` spellings are simply
-- never read.

test("Schema: settings.windowScale declares its own step", function()
  -- The library's makeSlider defaults `row.step or 1`. With min 0.6 and max 1.6 that is a slider
  -- with exactly two positions, and nothing raises.
  local row = NS.Schema:FindRow("settings.windowScale")
  assertEqual(row.step, 0.05, "an undeclared step becomes 1 and collapses the slider")
  assertTrue(row.min < row.max)
end)

test("Schema: a row the library cannot draw is marked skipRender, not left to vanish", function()
  -- RenderField dispatches on bool/number/string/color and returns nil for anything else — one row
  -- silently missing from the page, never an error. `skipRender` makes the host-drawn intent
  -- explicit and keeps the row visible to the CLI and to every reset.
  local RENDERABLE = { bool = true, number = true, string = true, color = true }
  for _, row in ipairs(NS.Schema.Schema) do
    if not RENDERABLE[row.type] then
      assertTrue(row.skipRender == true,
        row.path .. " is type '" .. tostring(row.type) .. "', which no library maker draws — it "
        .. "must declare skipRender = true or it will silently disappear from its page")
    end
  end
end)

test("Schema: no row uses the pre-library field spellings", function()
  -- soloRow -> solo, panelSkip -> skipRender. Both old names are simply never read by the library,
  -- so a row carrying one lays out wrong with nothing to notice it.
  for _, row in ipairs(NS.Schema.Schema) do
    assertTrue(row.soloRow == nil, row.path .. " uses soloRow; the library reads solo")
    assertTrue(row.panelSkip == nil, row.path .. " uses panelSkip; the library reads skipRender")
  end
end)

test("Schema: a numeric row carrying values is an enum the panel must draw as a dropdown", function()
  -- LibKa0s-Options-1.0 minor 5 infers this from `values`. Before it, both of these rendered as
  -- 0-to-1 sliders because neither declares min/max/step.
  for _, path in ipairs({ "settings.qualityThreshold", "settings.retentionDays" }) do
    local row = NS.Schema:FindRow(path)
    assertEqual(row.type, "number", path)
    local values = type(row.values) == "function" and row.values() or row.values
    assertTrue(type(values) == "table" and #values > 0, path .. " has no values list")
    assertTrue(row.min == nil and row.max == nil,
      path .. " is an enum; declaring min/max would make it look like a range")
  end
end)

-- ── Test mode (options-ui-§15, preview-mode; standard v2.47.0) ────────────────────────────────
--
-- Every addon with a positionable display ships a test mode, and its only panel switch is the
-- composed `Test mode` checkbox on Master controls. Here it switches the SAMPLE LEDGER (`/bl test`),
-- not the session-window preview (`/bl session`), which stays its own verb: the owner's call.

local TEST_PATH = "state.testMode"
local LTm = NS.LedgerTable

local function browserShown()
  local f = NS.Browser:GetWindow()
  return f ~= nil and f:IsShown() or false
end

-- Run `fn` out of combat, with General visibility at `always` and the ledger window closed, and put
-- the build back with test mode OFF whatever happened: State.testRecords is global to the suite, and
-- a sample ledger leaking out of here would be what every later file reads.
local function withTestModeClean(fn)
  local savedLockdown = mocks.InCombatLockdown
  local g = NS.db.profile.settings
  local savedVis = g.visibility
  mocks.InCombatLockdown = function() return false end
  g.visibility = "always"
  NS.Browser:Hide()
  local ok, err = pcall(fn)
  mocks.InCombatLockdown = savedLockdown
  g.visibility = savedVis
  if LTm:IsTestMode() then
    if LTm.SetTestMode then pcall(LTm.SetTestMode, LTm, false) end
    NS.State.testRecords = nil
  end
  NS.Browser:Hide()
  if not ok then error(err, 0) end
end

test("Test mode: the composed row sits right below Debug console, session-only, on its own line", function()
  -- Emitted by the composer from `testModePath` (LibKa0s v1.37.0), never hand-written.
  --
  -- Dies under: dropping testModePath from S.MASTER_SPEC, a library whose composer emits the row
  -- with no default (before OptionsComposeMaster minor 2, LibKa0s v1.130.0, this addon passed
  -- `defaults.testMode = false` for it), or losing the S.MASTER_DECOR entry.
  local idx, consoleIdx
  for i, row in ipairs(S.Schema) do
    if row.path == TEST_PATH then idx = i end
    if row.path == "state.debugConsole" then consoleIdx = i end
  end
  assertTrue(idx ~= nil, "no state.testMode row was composed")
  -- consoleIdx + 2, not + 1: Minimap button opens the line below Debug console and Test mode
  -- pairs beside it (compose minor 7). The two are one line, in that column order.
  assertEqual(idx, consoleIdx + 2, "Test mode must pair beside Minimap button, below Debug console")
  local row = S.Schema[idx]
  assertEqual(row.label, "Test mode")
  assertEqual(row.type, "bool")
  assertEqual(row.widget, "CheckBox")
  assertEqual(row.group, "Master controls")
  assertTrue(row.sessionOnly == true, "test mode is session state, never a stored setting")
  -- NO `startsLine` AT ALL, and that is the composer computing it rather than declaring it: a row
  -- that pairs beside Minimap button carries no such key, which is the shape the flow engine's
  -- `opensLine` reads. It would be `true` again for a host that passed no minimapPath.
  assertTrue(row.startsLine == nil, "Test mode pairs beside Minimap button rather than opening a line")
  assertEqual(row.default, false, "with no default, a reset cannot end it")
  assertEqual(S.MASTER_SPEC.defaults.testMode, nil,
    "the composer declares the default (OptionsComposeMaster minor 2); the host passes none")
  assertTrue(type(row.get) == "function" and type(row.set) == "function", "the host binds get/set")
  -- The composer's words lead, and this addon's note follows them (MasterControls `notes`, compose
  -- minor 9): the host never replaces a composed tooltip (options-ui-§15). The note names the verb
  -- the box mirrors and the one route that places the session window (BAN-L13).
  local canonical = "Show placeholder content, so the display can be seen and placed without "
    .. "waiting for the real thing."
  assertEqual(row.tooltip:sub(1, #canonical), canonical, "the composed words must lead: " .. row.tooltip)
  assertTrue(row.tooltip:find("/bl test", 1, true) ~= nil,
    "the note names the verb it mirrors: " .. tostring(row.tooltip))
  assertEqual(row.tooltip:sub(-#"To place the session window, use /bl session."),
    "To place the session window, use /bl session.", "the note ends naming /bl session")
  assertEqual((S.MASTER_DECOR[TEST_PATH] or {}).tooltip, nil,
    "the decor table must not rewrite a composed tooltip")
end)

test("Master controls: Lock frame names the three windows it covers, after the composed words", function()
  -- BAN-L16: the note goes through MasterControls `notes.locked`, appended after the canonical
  -- sentence, never a decor rewrite.
  local row = S:FindRow("settings.locked")
  assertEqual(row.tooltip, "Stop the frame being dragged or resized. Covers the ledger, session and export windows.")
  assertEqual((S.MASTER_DECOR["settings.locked"] or {}).tooltip, nil)
end)

test("Test mode: the checkbox is never written to SavedVariables", function()
  withTestModeClean(function()
    S:Set(TEST_PATH, true)
    assertEqual(NS.db.global.state, nil, "nothing was written under db.global")
    S:Set(TEST_PATH, false)
    assertEqual(NS.db.global.state, nil)
  end)
end)

test("Test mode: ticking it loads the sample ledger and opens the ledger window", function()
  withTestModeClean(function()
    assertFalse(browserShown(), "precondition: the window starts closed")
    S:Set(TEST_PATH, true)
    assertTrue(LTm:IsTestMode(), "the sample ledger is not loaded")
    assertTrue(NS.Database:ActiveLedger() == NS.State.testRecords,
      "reads do not resolve against the sample")
    assertTrue(browserShown(), "ticking it must open the ledger window")
    assertTrue(S:Get(TEST_PATH), "the box reads unticked while test mode is on")
    S:Set(TEST_PATH, false)
    assertFalse(LTm:IsTestMode())
    assertTrue(NS.Database:ActiveLedger() == NS.db.global.ledger,
      "unticking must restore the real ledger")
    assertFalse(S:Get(TEST_PATH))
  end)
end)

test("Test mode: /bl test and the checkbox are one switch", function()
  -- The box follows every start and stop, including the ones it did not make.
  withTestModeClean(function()
    local refreshes, savedRefresh = 0, NS.Panel.Refresh
    NS.Panel.Refresh = function() refreshes = refreshes + 1 end
    local ok, err = pcall(function()
      captureChat(handlerFor("test"))
      assertTrue(S:Get(TEST_PATH), "/bl test turned it on and the box reads unticked")
      assertTrue(refreshes > 0, "/bl test must repaint an open panel so the box follows")
      captureChat(handlerFor("test"))
      assertFalse(S:Get(TEST_PATH), "/bl test turned it off and the box reads ticked")
      S:Set(TEST_PATH, true)
      local said = table.concat(captureChat(handlerFor("test")), "\n")
      assertFalse(LTm:IsTestMode(), "/bl test after a tick must turn it off")
      assertTrue(said:find("test mode off", 1, true) ~= nil, said)
    end)
    NS.Panel.Refresh = savedRefresh
    if not ok then error(err, 0) end
  end)
end)

test("Test mode: a start General visibility refuses leaves the box unticked", function()
  -- Browser:Show refuses under the visibility rule; a sample ledger loaded behind a window that
  -- will not open is test mode on with nothing to show for it.
  withTestModeClean(function()
    NS.db.profile.settings.visibility = "never"
    local said = table.concat(captureChat(function() S:Set(TEST_PATH, true) end), "\n")
    assertFalse(LTm:IsTestMode(), "a start the window refused still loaded the sample")
    assertFalse(S:Get(TEST_PATH), "the box reads ticked after a refused start")
    assertTrue(said:find("visibility", 1, true) ~= nil, "the refusal must say why: " .. said)
    said = table.concat(captureChat(handlerFor("test")), "\n")
    assertFalse(LTm:IsTestMode())
    assertTrue(said:find("test mode on", 1, true) == nil,
      "/bl test confirmed a start that was refused: " .. said)
  end)
end)

test("Test mode: a start in combat is refused", function()
  -- Combat ends it, so a start inside combat would be the one test mode that covers a fight.
  withTestModeClean(function()
    mocks.InCombatLockdown = function() return true end
    local said = table.concat(captureChat(function() S:Set(TEST_PATH, true) end), "\n")
    assertFalse(LTm:IsTestMode(), "test mode started in combat")
    assertFalse(S:Get(TEST_PATH))
    assertTrue(said:find("combat", 1, true) ~= nil, "the refusal must say why: " .. said)
  end)
end)

test("Test mode: combat ends it, says so once, and does not open the ledger window", function()
  -- No placeholder covers real data in a fight. Ended at PLAYER_REGEN_DISABLED through
  -- addon:OnCombatChanged, which AceEvent calls with the event name.
  --
  -- Dies under: ending it through ToggleTestMode's old body, which showed the window both ways.
  withTestModeClean(function()
    S:Set(TEST_PATH, true)
    NS.Browser:Hide()
    local refreshes, savedRefresh = 0, NS.Panel.Refresh
    NS.Panel.Refresh = function() refreshes = refreshes + 1 end
    local ok, out = pcall(captureChat, function()
      NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")
    end)
    NS.Panel.Refresh = savedRefresh
    assertTrue(ok, tostring(out))
    assertFalse(LTm:IsTestMode(), "combat did not end test mode")
    assertFalse(S:Get(TEST_PATH), "the box still reads ticked")
    assertFalse(browserShown(), "ending test mode for combat opened the ledger window")
    assertTrue(refreshes > 0, "the panel was not repainted, so an open box stays ticked")
    assertEqual(#out, 1, "one line, not " .. #out .. ": " .. table.concat(out, " | "))
    assertTrue(out[1]:find("combat started", 1, true) ~= nil, out[1])
  end)
end)

test("Test mode: a combat edge with test mode off says nothing and starts nothing", function()
  withTestModeClean(function()
    local out = captureChat(function()
      NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")
      NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
    end)
    assertFalse(LTm:IsTestMode())
    assertEqual(#out, 0, table.concat(out, " | "))
  end)
end)

test("Test mode: /bl session stays its own verb", function()
  -- The checkbox switches the sample ledger, never the session-window preview, and the reverse.
  withTestModeClean(function()
    local SW = NS.SessionWindow
    local savedActive = NS.State.sessionActive
    NS.State.sessionActive = nil
    local ok, err = pcall(function()
      assertFalse(SW.previewSession == true, "precondition: no session preview")
      S:Set(TEST_PATH, true)
      assertFalse(SW.previewSession == true, "ticking Test mode started the session preview")
      captureChat(handlerFor("session"))
      assertTrue(SW.previewSession == true, "precondition: /bl session previews")
      assertTrue(LTm:IsTestMode(), "/bl session ended the sample ledger")
      S:Set(TEST_PATH, false)
      assertTrue(SW.previewSession == true, "unticking Test mode ended the session preview")
    end)
    if SW.previewSession then captureChat(handlerFor("session")) end
    NS.State.sessionActive = savedActive
    if not ok then error(err, 0) end
  end)
end)
