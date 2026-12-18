-- tests/test_sim_panel.lua — the simulator's step panel, Bank Ledger's half (BL-12, BankLedger#24;
-- LibKa0s#53 #54, host contract H7 and H10, OWNER_SCOPE C.5, C.7, C.11).
--
-- The panel is LibKa0s-Sim-1.0's: its rows, states, controls, picker, click-ahead, stale-click
-- guard and placement are pinned by the library's own suites. Bank Ledger passes only the
-- presentation fields (modules/Sim.lua's NS.SimHost.PANEL): the title, each step's label and
-- tooltip, the Start and Stop tooltips, the ledger window to dock beside and the done tick. These
-- cases read the rows through the published NS.Sim:PanelRows() and assert what is Bank Ledger's,
-- plus the host obligations: the panel opens with a start, docks beside the ledger window, keeps a
-- dragged position for the session only (NS.db untouched), and goes away on a stand-down stop.
--
-- The one reach past the public surface is the click: a row is clicked by firing OnClick on the
-- library's headless test record of row buttons (the panel frame's `__rowButtons`, by row index),
-- because no public member clicks a row. Its STATE is never read from there.

local T = _G.BL_TEST
local NS = T.NS
local mocks = T.mocks
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local S = dofile("tests/sim_support.lua")
local L = NS.L
local Host = NS.SimHost
local ENABLED_PATH = "settings.enabled"

local function field(rows, key)
  local out = {}
  for i, row in ipairs(rows) do out[i] = tostring(row[key]) end
  return table.concat(out, "|")
end

local function panelFrame() return mocks.BankLedgerSimPanel end

-- ── the presentation fields ──────────────────────────────────────────────────────────────────

test("sim panel: the descriptor carries Bank Ledger's presentation fields, and no store", function()
  local P = Host.PANEL
  assertEqual(P.title, "Bank Ledger - SIM", "the bare name, never the Ka0s brand (WT-BL)")
  assertEqual(P.check, NS.Icon("confirm"), "the done tick is the declared confirm icon")
  assertEqual(P.store, nil, "a panel store: the position must be session-only (C.11)")
  for _, key in ipairs({ "stepLabel", "stepTip", "anchorTo" }) do
    assertEqual(type(P[key]), "function", key)
  end
  assertTrue(type(P.startTip) == "table" and #P.startTip > 0, "no Start tooltip")
  assertTrue(type(P.stopTip) == "table" and #P.stopTip > 0, "no Stop tooltip")
end)

-- TS-3 (docs/test-sim/2026-12-09/): the session's strip rides the ledger window, which the player can
-- close mid-run, so the panel is the one marker nothing the player clicks can take away while a
-- session runs (preview-mode, the step panel staying on screen for the whole session). From Sim
-- minor 8 (LibKa0s v1.130.0, G-21) the pin follows the session: `close = "session"`, so the IDLE
-- panel has its close mark and Escape back, and a running one has neither.
-- red under: Host.PANEL with close = false (no close mark idle either) or true (a close mark while a
-- session runs, and the frame on UISpecialFrames).
-- The library writes the mock's UISpecialFrames (its chunk env resolves globals through the mock),
-- never _G's, and it writes the frame's global name. The case this one replaced read
-- `_G.UISpecialFrames`, which the library never touches, against the mock frame's GetName(), which
-- is not that string, so its "not on UISpecialFrames" half could not fail.
local PANEL_NAME = "BankLedgerSimPanel"   -- the frame's global name, the one panelFrame() reads
local function onSpecial()
  local n = 0
  for _, name in ipairs(mocks.UISpecialFrames or {}) do
    if name == PANEL_NAME then n = n + 1 end
  end
  return n
end

test("sim panel: pinned while a session runs, closable while idle (TS-3, Sim minor 8)", function()
  assertEqual(Host.PANEL.close, "session", "the panel must pin for the session: close = \"session\"")
  S.withSession(nil, function(sim)
    S.chat(function() sim:RunVerb("") end)
    local frame = panelFrame()
    assertTrue(frame ~= nil and sim:IsPanelShown(), "the premise: the idle panel is up")
    assertTrue(frame.closeButton ~= nil and frame.closeButton:IsShown(), "the idle panel must carry its close mark")
    assertEqual(onSpecial(), 1, "the idle panel must be on UISpecialFrames once, so Escape closes it")

    S.chat(function() sim:Start{ scenario = "bank" } end)
    assertTrue(sim:IsActive() and sim:IsPanelShown(), "the premise: a session runs with the panel up")
    assertFalse(frame.closeButton:IsShown(), "the running panel must carry no close mark")
    assertEqual(onSpecial(), 0, "the running panel is on UISpecialFrames, so Escape closes it")

    S.chat(function() sim:Stop("stop") end)
    assertTrue(sim:IsPanelShown(), "a typed stop leaves the panel open, idle")
    assertTrue(frame.closeButton:IsShown(), "the stopped panel must get its close mark back")
    assertEqual(onSpecial(), 1, "the stopped panel must be back on UISpecialFrames, once")
  end)
  NS.Sim:HidePanel()
end)

test("sim panel: idle, the rows are Start, one per step and Stop, each beside its typed command", function()
  -- The picker follows the last session's scenario, so a bank session first puts it on bank.
  S.withSession("bank", function() end)
  local rows = NS.Sim:PanelRows()
  assertEqual(#rows, 7, "Start, the bank scenario's five steps, Stop")
  assertEqual(field(rows, "key"), "start|step|step|step|step|step|stop")
  assertEqual(rows[1].command, "/bl sim start bank")
  for i = 2, 6 do assertEqual(rows[i].command, "/bl sim step") end
  assertEqual(rows[7].command, "/bl sim stop")
  assertEqual(rows[1].label, "Start: " .. L["Personal bank"])
  -- No world, and the default mock bags hold too few distinct items for a pool: the letter.
  assertEqual(rows[3].label, "Deposit 20 × item A to Character Bank")
  assertEqual(rows[2].label, L["Open the bank"])
  assertEqual(field(rows, "state"), "ready|locked|locked|locked|locked|locked|locked")
end)

-- The step rows' labels and tooltips (Start and Stop left out: their states differ by design).
local function stepTexts(rows)
  local labels, tips = {}, {}
  for _, row in ipairs(rows) do
    if row.key == "step" then
      labels[#labels + 1] = row.label
      local t = {}
      for _, line in ipairs(row.tip or {}) do t[#t + 1] = tostring(line[1]) .. ": " .. tostring(line[2]) end
      tips[#tips + 1] = table.concat(t, " | ")
    end
  end
  return table.concat(labels, "\n"), table.concat(tips, "\n")
end

test("sim panel: idle, the rows name the same real items the running session then shows (BL-12)", function()
  for _, scenario in ipairs(Host.SCENARIOS.names) do
    local runLabels, runTips
    S.withSession(scenario, function(sim) runLabels, runTips = stepTexts(sim:PanelRows()) end)
    -- Stopped again, the picker sits on `scenario`: the same real backpack, and no world.
    local idleLabels, idleTips
    S.withSession(nil, function(sim)
      idleLabels, idleTips = stepTexts(sim:PanelRows())
      assertEqual(Host.world, nil, "an idle preview must not install a world")
      assertFalse(sim:IsActive(), "an idle preview must not start a session")
    end)
    assertEqual(idleLabels, runLabels, scenario .. ": the idle labels differ from the running ones")
    assertEqual(idleTips, runTips, scenario .. ": the idle tooltips differ from the running ones")
    assertTrue(idleLabels:find("item %u") == nil, scenario .. ": a letter is left: " .. idleLabels)
  end
end)

test("sim panel: idle, a bag change shows on the next refresh (BL-12)", function()
  S.withSession("bank", function() end)
  S.withSession(nil, function(sim)
    assertEqual(sim:PanelRows()[3].label, "Deposit 20 × Linen Cloth to Character Bank")
    local pack = mocks.__containers[S.BACKPACK]
    pack[#pack + 1] = { itemID = 25, link = "|Hitem:25::::::::::|h[Worn Shortsword]|h", count = 1 }
    assertEqual(sim:PanelRows()[3].label, "Deposit 20 × Worn Shortsword to Character Bank")
  end)
end)

test("sim panel: idle, too few distinct real bag items keep the scenario's letters (BL-12)", function()
  S.withSession("bank", function() end)
  S.withSession(nil, function(sim)
    local pack = mocks.__containers[S.BACKPACK]
    for i = #pack, 3, -1 do pack[i] = nil end   -- 4306 and 2589 left: two distinct items
    local rows = sim:PanelRows()
    assertEqual(rows[3].label, "Deposit 20 × item A to Character Bank")
    assertEqual(rows[4].label, "Deposit 1 × item B to Character Bank")
    assertEqual(Host.world, nil)
  end)
end)

test("sim panel: running, a move names the REAL item, and the rows take the running states", function()
  S.withSession("warband", function(sim)
    local rows = sim:PanelRows()
    assertEqual(rows[3].label, "Deposit 20 × Linen Cloth to Warband Bank",
      "the warband deposit names the pool's first real item")
    assertEqual(rows[1].state, "done", "Start is done once the world is ready")
    assertEqual(rows[2].state, "ready", "the first step is next")
    assertEqual(rows[3].state, "locked")
    assertEqual(rows[#rows].state, "cancel", "Stop cancels a running session")
    S.chat(function() sim:Step() end)
    S.drain()
    rows = sim:PanelRows()
    assertEqual(rows[2].state, "done")
    assertEqual(rows[3].state, "ready")
  end)
end, T.WARBAND_ONLY)

test("sim panel: a step's tooltip says what it moves, the lagged half, and the events it fires", function()
  S.withSession("warband", function(sim)
    local tip = sim:PanelRows()[3].tip
    local text = {}
    for _, line in ipairs(tip) do text[#text + 1] = line[1] .. ": " .. line[2] end
    text = table.concat(text, " | ")
    assertTrue(text:find("Injects: Moves 20 × Linen Cloth from the bags to the Warband Bank; "
      .. "the warband half lands 1.5 s later", 1, true) ~= nil, text)
    assertTrue(text:find("Fires: BAG_UPDATE, BAG_UPDATE_DELAYED, BAG_UPDATE, BAG_UPDATE_DELAYED", 1, true) ~= nil,
      text)
    assertTrue(text:find("Through: " .. L["the real capture engine"], 1, true) ~= nil, text)
  end)
end, T.WARBAND_ONLY)

test("sim panel: a played move's label and tooltip count the rows the engine recorded", function()
  S.withSession("bank", function(sim)
    S.chat(function() sim:Step() end)   -- open
    S.drain()
    S.chat(function() sim:Step() end)   -- deposit 20 of the first pool item
    S.drain()
    local row = sim:PanelRows()[3]
    assertTrue(row.label:find("(1 recorded)", 1, true) ~= nil, row.label)
    local recorded
    for _, line in ipairs(row.tip) do if line[1] == L["Recorded"] then recorded = line[2] end end
    assertEqual(recorded, "1")
  end)
end)

-- ── opening, repainting and clicking ─────────────────────────────────────────────────────────

test("sim panel: a start opens it beside the ledger window, which the start also opens", function()
  NS.Sim:HidePanel()
  S.withSession("bank", function(sim)
    assertTrue(sim:IsPanelShown(), "the start did not open the panel")
    local win = NS.Browser:GetWindow()
    assertTrue(win:IsShown(), "the start did not open the ledger window")
    local point, rel, relPoint, x, y = panelFrame():GetPoint(1)
    assertEqual(point .. ">" .. relPoint, "TOPLEFT>TOPRIGHT", "not docked right of the ledger window")
    assertTrue(rel == win, "docked to something other than the ledger window")
    assertEqual(x .. "," .. y, "8,0")
  end)
  NS.Sim:HidePanel()
end)

test("sim panel: with the ledger window shut it floats rather than docking beside a hidden frame", function()
  NS.Browser:Hide()
  assertEqual(Host.PanelAnchor(), nil)
  NS.Browser:Show()
  assertTrue(Host.PanelAnchor() == NS.Browser:GetWindow())
  NS.Browser:Hide()
end)

test("sim panel: a typed step repaints the shown panel", function()
  S.withSession("bank", function(sim)
    assertTrue(sim:IsPanelShown(), "the premise: the panel is up")
    local real, asked = Host.StepLabel, 0
    Host.StepLabel = function(...) asked = asked + 1 return real(...) end
    local ok, err = pcall(S.chat, function() NS.Slash:OnSlash("sim step") end)
    Host.StepLabel = real
    if not ok then error(err, 0) end
    -- The step line asks once; the repaint asks again for every step row.
    assertTrue(asked > #sim:Steps(), "the panel's rows were not composed again: " .. asked)
  end)
end)

test("sim panel: clicking a done row does nothing; clicking the next row plays it", function()
  S.withSession("bank", function(sim)
    S.chat(function() sim:Step() end)
    S.drain()
    local buttons = panelFrame().__rowButtons
    local before, events = sim:Status().pos, sim:Status().events
    local out = S.chat(function() buttons[2]:__fire("OnClick") end)   -- the played Open row
    assertEqual(#out, 0, "a done row printed: " .. table.concat(out, " || "))
    assertEqual(sim:Status().pos, before, "a done row advanced the session")
    assertEqual(sim:Status().events, events, "a done row fired an event")
    out = S.chat(function() buttons[3]:__fire("OnClick") end)          -- the ready row
    assertEqual(sim:Status().pos, before + 1, "the ready row did not play")
    assertTrue(S.has(out, "Simulation step 2 of 5: "), table.concat(out, " || "))
  end)
end)

-- ── auto-play: a typed start plays on its own (LibKa0s v1.76.0, Sim 2.3.5; OWNER_SCOPE A.1) ─────
--
-- The member sim:Start{} plays nothing (sim_support's withSession), but the typed `/bl sim start`
-- arms the run: it plays every step on its own, the descriptor's stepDelay apart, and the gate
-- still holds a step until the ledger settles. These cases start through the typed verb inside the
-- quiet world (withSession with no scenario) and run the clock with sim_support's advance.

--- Type `/bl sim start <scenario>` inside the quiet world and run fn(sim) on the started session.
local function typedSession(scenario, fn)
  S.withSession(nil, function(sim)
    S.chat(function() NS.Slash:OnSlash("sim start " .. scenario) end)
    assertTrue(sim:IsActive(), "the typed start did not start a session")
    fn(sim)
  end)
end

test("sim: a typed /bl sim start bank plays on its own", function()
  typedSession("bank", function(sim)
    local st = sim:Status()
    assertTrue(st.playing, "a typed start did not arm the run")
    local steps = sim:Steps()
    local at, last = {}, 0
    local met = S.advance(120, function()
      local now = sim:Status()
      if now.pos > last then
        for p = last + 1, now.pos do at[p] = mocks.__now end
        last = now.pos
      end
      return now.total > 0 and now.pos == now.total and not now.playing
    end)
    assertTrue(met, ("the run stopped at step %d of %d with no verb typed"):format(last, #steps))
    for p = 2, #steps do
      local gap, want = at[p] - at[p - 1], Host.DelayAfter(steps[p - 1])
      assertTrue(gap >= want, ("step %d played %.2f s after step %d, under the %.2f s delay")
        :format(p, gap, p - 1, want))
    end
    assertEqual(Host.DelayAfter({}), 1, "the default step delay is 1 s")
  end)
end)

test("sim panel: the controls are Pause, Restart and Stop", function()
  typedSession("bank", function(sim)
    assertTrue(sim:IsPanelShown(), "the typed start did not open the panel")
    local c = panelFrame().controls
    assertTrue(c ~= nil, "the panel has no controls bar")
    assertEqual(c.run, nil, "the run-all control is still there")
    assertTrue(c.restart ~= nil and c.stop ~= nil, "Restart or Stop is missing")
    assertTrue(c.pause:IsEnabled(), "Pause is disabled while the run plays")
    assertEqual(c.pause.label:GetText(), "Pause")
    sim:Pause()
  end)
end)

test("sim panel: clicking the ready row while it plays pauses and plays one step", function()
  typedSession("bank", function(sim)
    assertTrue(S.advance(30, function() return sim:Status().pos >= 1 end), "the first step never played")
    local st = sim:Status()
    assertTrue(st.playing and st.pos < st.total, "the premise: the run plays with steps left")
    local before = st.pos
    S.chat(function() panelFrame().__rowButtons[before + 2]:__fire("OnClick") end)   -- the ready row
    S.drain()
    st = sim:Status()
    assertEqual(st.pos, before + 1, "the click did not play exactly one step")
    assertTrue(st.paused, "the click did not hold the run")
    assertFalse(st.playing, "the run kept playing after the click")
  end)
end)

-- ── every start shows the panel (FB2-BL-01; LibKa0s v1.113.0 Sim minor 5, decision D2) ──────
--
-- The owner, 2026-11-24: a sim "whether started from a command like /xx sim start <scenario> or
-- from just plain /xx sim should always show the sim stepper window". Since LibKa0s v1.113.0 the
-- library's Start shows the panel on every start, so Bank Ledger's prepare no longer calls
-- ShowPanel itself. Each case below hides the panel first and starts by one path.

--- Hide the panel, run start(sim) inside the quiet world and answer whether the panel then shows.
local function shownAfter(start)
  local shown, active
  S.withSession(nil, function(sim)
    sim:HidePanel()
    assertFalse(sim:IsPanelShown(), "the premise: the panel is hidden")
    S.chat(function() start(sim) end)
    shown, active = sim:IsPanelShown(), sim:IsActive()
  end)
  return shown, active
end

test("sim panel: the host's prepare leaves showing the panel to the library's start (FB2-BL-01)", function()
  -- Dies under: Host.Prepare calling ShowPanel again, a second owner of the rule D2 gives the library.
  local fh = assert(io.open("modules/Sim.lua", "rb"))
  local src = fh:read("*a")
  fh:close()
  local body = src:match("function Host%.Prepare%(.-\n(.-)\nend")
  assertTrue(body ~= nil, "no Host.Prepare in modules/Sim.lua")
  assertTrue(body:find("ShowPanel", 1, true) == nil, "Host.Prepare still shows the panel itself")
end)

test("sim panel: a host's own Start shows the panel (FB2-BL-01)", function()
  local shown, active = shownAfter(function(sim) assert(sim:Start{ scenario = "bank" }) end)
  assertTrue(active, "the member Start did not start a session")
  assertTrue(shown, "the member Start left the panel hidden")
end)

test("sim panel: a typed /bl sim start <scenario> shows the panel (FB2-BL-01)", function()
  for _, scenario in ipairs(Host.SCENARIOS.names) do
    local shown, active = shownAfter(function(sim)
      NS.Slash:OnSlash("sim start " .. scenario)
      sim:Pause()
    end)
    assertTrue(active, scenario .. ": the typed start did not start a session")
    assertTrue(shown, scenario .. ": the typed start left the panel hidden")
  end
end)

test("sim panel: a bare /bl sim shows the panel (FB2-BL-01)", function()
  local shown, active = shownAfter(function() NS.Slash:OnSlash("sim") end)
  assertFalse(active, "the bare verb started a scenario")
  assertTrue(shown, "the bare verb left the panel hidden")
end)

test("sim panel: the Master controls Sim box and the launcher's Sim mode show the panel (FB2-BL-01)", function()
  local shown = shownAfter(function() NS.Schema:Set("state.sim", true) end)
  assertTrue(shown, "ticking the Sim box left the panel hidden")
  shown = shownAfter(function() NS.ToggleSim() end)
  assertTrue(shown, "the launcher's Sim mode entry left the panel hidden")
end)

test("sim panel: the panel's own Start row starts a session with the panel up (FB2-BL-01)", function()
  local shown, active = shownAfter(function(sim)
    sim:ShowPanel()
    panelFrame().__rowButtons[1]:__fire("OnClick")
    if sim:IsActive() then sim:Pause() end
  end)
  assertTrue(active, "the Start row did not start a session")
  assertTrue(shown, "the Start row's session hid the panel")
end)

test("sim panel: a Restart, member or typed, shows the panel again (FB2-BL-01)", function()
  local shown, active = shownAfter(function(sim)
    assert(sim:Start{ scenario = "bank" })
    sim:HidePanel()
    sim:Restart()
  end)
  assertTrue(active and shown, "the member Restart left the panel hidden")
  shown, active = shownAfter(function(sim)
    assert(sim:Start{ scenario = "bank" })
    sim:HidePanel()
    NS.Slash:OnSlash("sim restart")
    sim:Pause()
  end)
  assertTrue(active and shown, "the typed /bl sim restart left the panel hidden")
end)

-- ── the session-only position (C.11, H10) ────────────────────────────────────────────────────

test("sim panel: a drag moves it for the session and writes NOTHING to NS.db; Reset redocks", function()
  S.withSession("bank", function(sim)
    local f = panelFrame()
    local before = S.copy(NS.db.sv)
    f:ClearAllPoints()
    f:SetPoint("CENTER", mocks.UIParent, "CENTER", 11, 22)
    f:__fire("OnDragStop")
    sim:HidePanel()
    sim:ShowPanel()
    local point, _, relPoint, x, y = f:GetPoint(1)
    assertEqual(("%s>%s %s,%s"):format(point, relPoint, x, y), "CENTER>CENTER 11,22",
      "the dragged point did not hold for the session")
    assertTrue(S.deepEqual(before, NS.db.sv), "a drag wrote to the saved variables")
    sim:ResetPanelPosition()
    local p2, rel2, rp2 = f:GetPoint(1)
    assertEqual(p2 .. ">" .. rp2, "TOPLEFT>TOPRIGHT", "Reset did not redock it")
    assertTrue(rel2 == NS.Browser:GetWindow(), "Reset docked it to something other than the ledger window")
    assertTrue(S.deepEqual(before, NS.db.sv), "Reset wrote to the saved variables")
  end)
  NS.Sim:HidePanel()
end)

test("sim panel: no schema row and no default hold its position", function()
  for _, path in ipairs({ "settings/Schema.lua", "core/Database.lua" }) do
    local fh = assert(io.open(path, "r"))
    local src = fh:read("*a")
    fh:close()
    assertFalse(src:find("simPanel", 1, true) ~= nil, path .. " names simPanel")
  end
end)

-- ── the stand-down ───────────────────────────────────────────────────────────────────────────

test("sim panel: a stand-down stop hides it", function()
  S.withSession("bank", function(sim)
    assertTrue(sim:IsPanelShown(), "the premise: the panel is up")
    local ok, err = pcall(S.chat, function() NS.Schema:Set(ENABLED_PATH, false) end)
    local shown = sim:IsPanelShown()
    S.chat(function() NS.Schema:Set(ENABLED_PATH, true) end)
    if not ok then error(err, 0) end
    assertFalse(sim:IsActive(), "the stand-down did not stop the simulation")
    assertFalse(shown, "the panel outlived the stand-down stop")
  end)
end)

-- ── a move step's item name (BL-03: characterizes modules/Sim.lua's itemName before its split) ──

test("sim panel: a move step names its item from the link, else its id, else the scenario's letter", function()
  local D = NS.SimDrivers
  local realWorld, realPool, realResolve = Host.world, Host.PreviewPool, D.ResolveItem
  local resolved, pool = nil, nil
  local asked
  Host.PreviewPool = function() return pool end
  D.ResolveItem = function(ref, p) asked = { ref = ref, pool = p } return resolved end
  local function label(ref) return Host.StepLabel({ kind = "Deposit", n = 3, item = ref, store = "Z" }, 2, {}) end
  local ok, err = pcall(function()
    -- No world and no preview pool: the letter, and nothing is resolved.
    Host.world, pool, asked = nil, nil, nil
    assertEqual(label("1"), "Deposit 3 × item A to Z")
    assertEqual(label("bonus"), "Deposit 3 × item B to Z")
    assertEqual(label("4"), "Deposit 3 × item E to Z")
    assertEqual(label("9"), "Deposit 3 × item 9 to Z", "an index past the letters prints itself")
    assertEqual(label("x"), "Deposit 3 × item x to Z")
    assertEqual(asked, nil, "resolved with neither a world nor a pool")
    -- The idle preview pool resolves against itself.
    pool, resolved = { "p" }, { link = "|cff|Hitem:1|h[Linen Cloth]|h|r", itemID = 2589 }
    assertEqual(label("1"), "Deposit 3 × Linen Cloth to Z")
    assertTrue(asked.pool == pool and asked.ref == "1", "the preview pool was not passed")
    -- A world resolves against its own pool (nil here), never the preview pool.
    Host.world, pool = {}, { "p" }
    assertEqual(label("2"), "Deposit 3 × Linen Cloth to Z")
    assertEqual(asked.pool, nil, "a world's step resolved against the preview pool")
    -- A link with an empty or no bracketed name, or no link at all: the item id.
    resolved = { link = "|cff|Hitem:1|h[]|h|r", itemID = 7 }
    assertEqual(label("1"), "Deposit 3 × 7 to Z")
    resolved = { link = "no name", itemID = 8 }
    assertEqual(label("1"), "Deposit 3 × 8 to Z")
    resolved = { link = 5, itemID = 9 }
    assertEqual(label("1"), "Deposit 3 × 9 to Z")
    -- Nothing resolved: the letter.
    resolved = nil
    assertEqual(label("2"), "Deposit 3 × item C to Z")
    -- No resolver: the letter.
    D.ResolveItem = nil
    assertEqual(label("bonus"), "Deposit 3 × item B to Z")
    -- The Loot step names its item the same way.
    D.ResolveItem = function() return { link = "[Silk Cloth]", itemID = 1 } end
    assertEqual(Host.StepLabel({ kind = "Loot", n = 2, item = "1" }, 2, {}), "Loot 2 × Silk Cloth into the bags")
  end)
  Host.world, Host.PreviewPool, D.ResolveItem = realWorld, realPool, realResolve
  if not ok then error(err, 0) end
end)

-- ── a simulation's routes into the fader (TS-2, docs/test-sim/2026-12-16/) ─────────────────────
--
-- A start opens the ledger window and the OpenBank / CloseBank steps open and close the session
-- window through B:Show and SW:Show / SW:Hide, so they fade; the panel docks by the LOGICAL state.
-- The kit runs fades instantly; these cases switch the shared fader to "live", step it by hand and
-- put the mode and the three fade keys back, whatever the case raised.

--- Run fn(W) with the fader live and this profile's fade on at 0.2 s both ways.
local function liveFade(fn)
  local W = mocks.LibStub("LibKa0s-Widgets-1.0")
  local s = NS.db.profile.settings
  local saved = { s.fade, s.fadeIn, s.fadeOut }
  s.fade, s.fadeIn, s.fadeOut = true, 0.2, 0.2
  W.FadeFinish()
  W.FadeMode("live")
  local ok, err = pcall(fn, W)
  W.FadeFinish()
  W.FadeMode(nil)
  s.fade, s.fadeIn, s.fadeOut = saved[1], saved[2], saved[3]
  if not ok then error(err, 0) end
end

test("sim panel: a start during the ledger window's fade-out reverses it and docks the panel beside it (TS-2)",
  function()
    -- red under: Host.PanelAnchor reading frame:IsShown() (modules/Sim.lua), which answers the window
    -- while it fades out, so the panel would dock beside a window on its way off screen.
    NS.Sim:HidePanel()
    liveFade(function(W)
      S.withSession(nil, function(sim)
        NS.Browser:Show()
        W.FadeFinish()
        local win = NS.Browser:GetWindow()
        NS.Browser:Hide()                    -- the player closes it; the fade-out is under way
        assertEqual(W.FadeIsFading(win), "out", "the premise: the ledger window is fading out")
        assertEqual(Host.PanelAnchor(), nil, "the anchor answers a window fading out")
        local started, why = sim:Start{ scenario = "bank" }
        assertTrue(started, "the simulation did not start: " .. tostring(why))
        assertEqual(W.FadeIsFading(win), "in", "the start did not reverse the fade-out")
        assertTrue(Host.PanelAnchor() == win, "the anchor is not the ledger window after the start")
        assertTrue(sim:IsPanelShown(), "the start did not open the panel")
        local point, rel, relPoint = panelFrame():GetPoint(1)
        assertEqual(point .. ">" .. relPoint, "TOPLEFT>TOPRIGHT", "not docked right of the ledger window")
        assertTrue(rel == win, "the panel floats rather than docking beside the ledger window")
        W.FadeStep(0.3)
        assertTrue(win:IsShown() and NS.Util.FadeShown(win), "the ledger window is not up after the fade-in")
      end)
    end)
    NS.Sim:HidePanel()
  end)

test("sim panel: the OpenBank step fades the session window in and CloseBank fades it out (TS-2)", function()
  -- red under: SW:EndSession hiding the frame directly (modules/SessionWindow.lua) rather than
  -- through SW:Hide's fader, so the window drops at once with no fade-out.
  NS.Sim:HidePanel()
  liveFade(function(W)
    S.withSession("bank", function(sim)
      local SW = NS.SessionWindow
      S.chat(function() sim:Step() end)    -- OpenBank
      S.drain()
      local f = SW:GetWindow()
      assertTrue(f ~= nil and SW:IsShown(), "the OpenBank step did not open the session window")
      assertEqual(W.FadeIsFading(f), "in", "the session window did not fade in")
      W.FadeFinish()
      for _ = 1, 10 do
        local st = sim:Status()
        if st.pos >= st.total then break end
        S.chat(function() sim:Step() end)
        S.drain()
      end
      local st = sim:Status()
      assertEqual(st.pos, st.total, "the scenario did not reach its CloseBank step")
      assertEqual(W.FadeIsFading(f), "out", "the CloseBank step did not fade the session window out")
      assertTrue(not SW:IsShown(), "the session window is not logically hidden from the fade-out's start")
      assertTrue(f:IsShown(), "the frame hid before its fade-out ran")
      W.FadeStep(0.3)
      assertTrue(not f:IsShown(), "the session window is still up after the fade-out")
    end)
  end)
  NS.Sim:HidePanel()
end)
