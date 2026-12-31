-- tests/perf.lua -- offline frame-budget scenarios (performance-§13, LibKa0s#149, PL-R-BankLedger).
-- Run from the repo root:  lua tests/perf.lua   (KA0S_KIT_CLIENT=forever for the Forever profile)
--
-- WHY AN EXEMPT ADDON SHIPS THIS FILE. Bank Ledger holds the performance-§12 no-combat-path
-- exemption (docs/performance.md), which drops the combat harness: nothing here runs in combat. It
-- does NOT drop the §13 frame budgets. The ledger window, its tabs, filter bar and views, the
-- session window, the Export dialog, the settings page's host-drawn blocks, the report verbs that
-- walk SavedVariables and the test and sim starts are all frames a player causes out of combat,
-- which is what §13 measures (performance-§12, *What the exemption suspends*). There is no bracket,
-- so there is no zero-overhead scenario either.
--
-- OUTSIDE the green gate as a commit gate: `run-automated-tests.sh` records it, and it gates the tag.
-- Every check goes through the kit's tests/_kit/perf_budget.lua, so each prints one `budget:` line
-- and the run exits 1 on any breach.
--
-- WHAT IS JUDGED HOW. Wall clock (`ms`, the largest iteration) is held to the owner's budgets times
-- the kit's machine factor: first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms.
-- The deterministic figures are held strictly to the ceilings below, which are the figures measured
-- when the scenario was added plus about 2%: bytes allocated (gross, the collector stopped), client
-- API calls, frames created, and this addon's own work counters: `queries` (Database:QueryList
-- walks of the ledger), `stats` (Database:Stats passes), `storage` (Database:StorageStats walks),
-- `rows` (table rows bound) and, for the reports, the console `lines` written. The frames are the
-- kit's MOCK, so the ms is the Lua logic alone; the counts are what carries the in-client cost, and
-- a count that grows is the regression this file exists to catch.
--
-- THE FIXTURE. An invented ledger of LEDGER_ROWS rows (the audit's 5k: six characters, 800 item ids,
-- 60 days, one row in ten a gold movement), built here from made-up names. Nothing is copied from
-- a player's SavedVariables.
--
-- WHAT STEP 3 CHANGED (PL-R-BankLedger, Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS).
-- The audit (inputs/audit/BankLedger.md) measured rows over budget at 5k rows: the first switch to
-- Insights (T1), Insights again (T2), a filter or search on Insights (T4/T5), History back from
-- Insights (T3), group by Day (T7), the live repaint while banking (T13), the Export Copy click (W4)
-- and test mode's start and end with the window up (S-4). Each now has its scenario here, held to
-- its budget: the Insights Stats pass and the CSV build are stepped (insightsStatsStepped,
-- insightsFirstLands, insightsFilterLands, exportLands, each frame under 16 ms), and the rest answer
-- from views kept by the ledger's revision (core/Database.lua Fresh/Stamp). The History table's own
-- refresh is not stepped: docs/performance.md records why and what it measures.

local PB     = dofile("tests/_kit/perf_budget.lua")
local Loader = dofile("tests/_kit/loader.lua")
local mocks  = dofile("tests/wow_mock.lua")()

-- Frames created, counted at the source: wrapped BEFORE the load, so a file that caches
-- `local CreateFrame = CreateFrame` caches the counted one.
local framesMade = 0
do
  local create = mocks.CreateFrame
  mocks.CreateFrame = function(...)
    framesMade = framesMade + 1
    return create(...)
  end
end

-- The client's boot: every file in load order, then OnInitialize (the store, the skin, the schema,
-- the slash command, the settings category) and OnEnable (the latch stands the addon up).
Loader.addonName = "BankLedger"
local NS = {}
Loader.loadAll(Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml"), NS, mocks)
Loader.loadAll(Loader.tocFiles("BankLedger.toc"), NS, mocks)
NS.addon:OnInitialize()
NS.addon:OnEnable()
mocks.__timers = {}
if NS.HideSkinPicker then NS.HideSkinPicker() end
-- No fades: a fade is a timer, and the scenarios measure the work, not the clock.
NS.db.profile.settings.fadeIn, NS.db.profile.settings.fadeOut = 0, 0

-- ── The invented ledger ─────────────────────────────────────────────────────────────────────────
local LEDGER_ROWS = 5000
local DAYS, ITEMS = 60, 800
local ME = NS.Util.PlayerKey()
local CHARS = { ME }
for i = 1, 5 do CHARS[#CHARS + 1] = ("Perfalt%d-Testrealm"):format(i) end
local CLASSES = { "MAGE", "WARRIOR", "PRIEST", "ROGUE", "HUNTER", "DRUID" }
local STORES = { "BANK", "GUILD_BANK", "BANK", "BANK" }
local TYPES = { { "Tradeskill", "Cloth" }, { "Tradeskill", "Herb" }, { "Consumable", "Potion" },
  { "Armor", "Plate" }, { "Weapon", "Sword" }, { "Miscellaneous", "Junk" }, { "Recipe", "Book" } }
local NOW = mocks.__now or os.time()
do
  local ledger = {}
  for i = 1, LEDGER_ROWS do
    local c = (i % #CHARS) + 1
    local e = {
      ts = NOW - math.floor((i * 86400 * DAYS) / LEDGER_ROWS) - (i % 3600),
      char = CHARS[c], classFile = CLASSES[c],
      direction = (i % 2 == 0) and "DEPOSIT" or "WITHDRAW",
      store = STORES[(i % #STORES) + 1],
      zone = "Perfville", mapID = 1000 + (i % 7),
    }
    if i % 10 == 0 then
      e.kind, e.itemName, e.quantity = "MONEY", "Gold", 10000 + i
    else
      local id = 100000 + (i * 7919) % ITEMS
      local t = TYPES[(id % #TYPES) + 1]
      e.kind, e.itemID, e.quantity = "ITEM", id, 1 + (i % 20)
      e.itemName = ("Perf Item %03d"):format(id % ITEMS)
      e.quality = id % 5
      e.itemType, e.itemSubType = t[1], t[2]
    end
    if e.store == "GUILD_BANK" then e.guild = "Perf Guild" end
    ledger[i] = e
  end
  NS.db.global.ledger = ledger
end

-- ── Counters ────────────────────────────────────────────────────────────────────────────────────
local DB, LT, B = NS.Database, NS.LedgerTable, NS.Browser
local counts = { queries = 0, stats = 0, storage = 0, rows = 0 }
local function countCalls(owner, key, counter)
  local real = owner[key]
  owner[key] = function(...)
    counts[counter] = counts[counter] + 1
    return real(...)
  end
end
countCalls(DB, "QueryList", "queries")
countCalls(DB, "Stats", "stats")
countCalls(DB, DB.StorageWalk and "StorageWalk" or "StorageStats", "storage")
countCalls(LT, "BindRow", "rows")

local function counter(name) return function() return counts[name] end end
local AceGUI = mocks.__libs["AceGUI-3.0"]
local api = PB.countCalls(mocks)
local Bud = PB.new{ counters = {
  api     = api.count,
  frames  = function() return framesMade end,
  queries = counter("queries"),
  stats   = counter("stats"),
  storage = counter("storage"),
  rows    = counter("rows"),
  widgets = function() return #AceGUI.__created end,
} }

-- THE CEILINGS, one row per check: the figures measured when the scenario was added (2026-12-20,
-- both kit profiles, the larger of the two) plus about 2%, rounded up. A count that has to grow
-- moves its row in the same commit, and the commit says why.
local CEIL = {
  -- IR-R-BankLedger (#159): the export modal and its build are LibKa0s-Export-1.0's now. Its first
  -- open builds a Format dropdown beside the Data set one (exportFirstOpen: frames 9 to 12), the
  -- click makes the library's Job (exportClick) and the job joins its lines in pieces
  -- (exportLands bytes); re-measured 2026-12-22 on both profiles, the larger plus about 2%.
  -- BL-169 (LibKa0s#169): Insights draws the heatmap, 168 cells, 14 legend cells and its labels. Its
  -- first landing makes those frames (insightsFirstLands: 358 to 548), every later paint binds them
  -- again from the pools (bytes, no frame), and the pane's build makes the chart context
  -- (insightsFirst: api 111 to 135). Re-measured 2026-12-28 on both profiles, the larger plus
  -- about 2%.
  -- BL-171: the export's click hands the copy window the dialog's marker with the text (exportClick:
  -- bytes 151600 to 155900, measured 152836).
  ledgerFirstOpen    = { bytes = 2680800, api = 744, frames = 85, rows = 40, widgets = 0, queries = 1, stats = 0, storage = 1 },
  ledgerReopen       = { bytes = 401800, api = 57, frames = 0, rows = 20, widgets = 0, queries = 0, stats = 0, storage = 0 },
  filterCharacter    = { bytes = 636100, api = 43, frames = 0, rows = 20, widgets = 0, queries = 1, stats = 0, storage = 0 },
  searchApply        = { bytes = 665300, api = 45, frames = 0, rows = 20, widgets = 0, queries = 1, stats = 0, storage = 0 },
  suggestNames       = { bytes = 475100, api = 1471, frames = 0, rows = 0, widgets = 0, queries = 1, stats = 0, storage = 0 },
  suggestTyping      = { bytes = 86900, api = 0, frames = 0, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0 },
  sortColumn         = { bytes = 1001200, api = 43, frames = 0, rows = 20, widgets = 0, queries = 1, stats = 0, storage = 0 },
  groupByTypeSub     = { bytes = 499500, api = 41, frames = 0, rows = 20, widgets = 0, queries = 0, stats = 0, storage = 0 },
  groupByDay         = { bytes = 642500, api = 290, frames = 0, rows = 20, widgets = 0, queries = 0, stats = 0, storage = 0 },
  groupFold          = { bytes = 369500, api = 41, frames = 0, rows = 20, widgets = 0, queries = 0, stats = 0, storage = 0 },
  scrollBind         = { bytes = 253400, api = 43, frames = 0, rows = 20, widgets = 0, queries = 0, stats = 0, storage = 0 },
  windowFold         = { bytes = 10300, api = 0, frames = 0, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0 },
  viewClear          = { bytes = 289300, api = 48, frames = 0, rows = 20, widgets = 0, queries = 1, stats = 0, storage = 0 },
  insightsFirst      = { bytes = 634600, api = 135, frames = 47, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0 },
  insightsFilter     = { bytes = 1475300, api = 652, frames = 0, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0 },
  insightsFirstLands = { bytes = 6630200, api = 2104, frames = 548, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0, steps = 6 },
  insightsFilterLands = { bytes = 1560300, api = 588, frames = 0, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0, steps = 6 },
  insightsStatsStepped = { bytes = 1278600, api = 151, frames = 0, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0, steps = 6 },
  historyReturn      = { bytes = 398800, api = 56, frames = 0, rows = 20, widgets = 0, queries = 0, stats = 0, storage = 0 },
  insightsAgain      = { bytes = 1502900, api = 665, frames = 0, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0 },
  exportClick        = { bytes = 155900, api = 5, frames = 0, rows = 0, widgets = 0, queries = 1, stats = 0, storage = 0 },
  exportLands        = { bytes = 14124700, api = 10451, frames = 9, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0, steps = 21 },
  bankingRepaint     = { bytes = 649300, api = 60, frames = 0, rows = 20, widgets = 0, queries = 1, stats = 0, storage = 0 },
  storageWalk        = { bytes = 0, api = 0, frames = 0, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 1 },
  testModeStart      = { bytes = 2759200, api = 119, frames = 0, rows = 40, widgets = 0, queries = 2, stats = 0, storage = 0 },
  testModeEnd        = { bytes = 312900, api = 64, frames = 0, rows = 20, widgets = 0, queries = 1, stats = 0, storage = 0 },
  rowMenuFirstOpen   = { bytes = 49100, api = 41, frames = 5, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0 },
  -- RV-BL (LibKa0s v1.148.0, ExportWindow minor 5): the modal's marker and scale hooks (221877 ->
  -- 222541 bytes on Retail).
  exportFirstOpen    = { bytes = 227000, api = 44, frames = 12, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0 },
  sessionFirstOpen   = { bytes = 814000, api = 280, frames = 35, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0 },
  simStart           = { bytes = 640000, api = 189, frames = 36, rows = 0, widgets = 0, queries = 1, stats = 0, storage = 0 },
  settingsFirstOpen  = { bytes = 487400, api = 14, frames = 10, rows = 0, widgets = 25, queries = 0, stats = 0, storage = 0 },
  settingsTabCapture = { bytes = 268500, api = 2, frames = 0, rows = 0, widgets = 18, queries = 0, stats = 0, storage = 0 },
  settingsTabFilters = { bytes = 368400, api = 616, frames = 2, rows = 0, widgets = 13, queries = 0, stats = 0, storage = 0 },
  settingsTabHistory = { bytes = 178700, api = 3, frames = 0, rows = 0, widgets = 9, queries = 0, stats = 0, storage = 0 },
  settingsFiltersSub = { bytes = 297900, api = 5, frames = 2, rows = 0, widgets = 13, queries = 0, stats = 0, storage = 0 },
  -- DC-6: the report's view and saved-views lines (lines: 138 to 140 on WoW Forever, 132 to 134 on
  -- Retail; the ceiling moves from 138 to 142).
  reportDiagnostics  = { bytes = 447300, api = 1061, frames = 18, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0, lines = 142 },
  -- RV-BL: the report counts one more schema row (4852 -> 4994 bytes on both profiles).
  reportPanel        = { bytes = 5100, api = 3, frames = 0, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0, lines = 2 },
  -- reportScan's bytes vary run to run by about 4 KB (37.3 to 41.0 KB seen on one machine, same
  -- code), so its ceiling sits over that spread rather than at the first figure plus 2%.
  reportScan         = { bytes = 42000, api = 909, frames = 0, rows = 0, widgets = 0, queries = 0, stats = 0, storage = 0, lines = 53 },
}

local function ceil(name) return assert(CEIL[name], "no ceilings for " .. name) end

-- ── The ledger window ───────────────────────────────────────────────────────────────────────────
Bud:open("ledgerFirstOpen", function() B:Show() end, { ceilings = ceil("ledgerFirstOpen") })
local win = B:GetWindow()
assert(win and win:IsShown(), "the first open showed the ledger window")
-- Every later check reads the whole invented ledger: Character: All.
B:ApplyView(nil, "all")

Bud:open("ledgerReopen", function() B:Show() end, { iters = 5,
  setup = function() win:Hide() end, ceilings = ceil("ledgerReopen") })

-- A filter dropdown pick on History (T4): Character between All and the current character.
do
  local dd, on = B._dd.char, false
  Bud:repaint("filterCharacter", function()
    on = not on
    local set = on and { [ME] = true } or {}
    dd:SetSelected(set)
    dd.onMultiSelect(set)
  end, { iters = 6, ceilings = ceil("filterCharacter") })
  dd:SetSelected({})
  dd.onMultiSelect({})
end

-- A search on History (T5): the box's typed change, applied when its debounce runs out.
do
  local W = mocks.LibStub("LibKa0s-Widgets-1.0")
  local box, words, i = B._search, { "perf item 1", "perf item 2", "gold", "perf" }, 0
  Bud:repaint("searchApply", function()
    i = i % #words + 1
    box:SetText(words[i])
    box:__fire("OnTextChanged", true)
    W.SearchFlush(box)
  end, { iters = 8, ceilings = ceil("searchApply") })
  B:SetSearchText("")
end

-- The suggestion list's provider for a typed prefix (T6): the first ask walks the slice, and the
-- asks while only the text changes rank the names kept from it (PL-R-BankLedger item 7).
Bud:frame("suggestNames", function() return #B.SuggestNames("perf item 1") end, { iters = 8,
  ceilings = ceil("suggestNames") })
do
  local words, i = { "perf item 1", "perf item 12", "perf item 123", "gold", "perf" }, 0
  Bud:frame("suggestTyping", function()
    i = i % #words + 1
    return #B.SuggestNames(words[i])
  end, { iters = 10, ceilings = ceil("suggestTyping") })
end

-- A column sort (T8), cycling the item and type columns.
do
  local keys, i = { "item", "type", "date" }, 0
  Bud:repaint("sortColumn", function()
    i = i % #keys + 1
    LT:SetSort(keys[i])
  end, { iters = 6, ceilings = ceil("sortColumn") })
end

-- Group by Type & Sub-type (T7).
Bud:repaint("groupByTypeSub", function() LT:SetGroupBy("typesub") end, { iters = 4,
  setup = function() LT:SetGroupBy("none") end, ceilings = ceil("groupByTypeSub") })

-- Group by Day (T7): the day clock's arm (PL-R-BankLedger item 1), no date() per row.
Bud:repaint("groupByDay", function() LT:SetGroupBy("day") end, { iters = 4,
  setup = function() LT:SetGroupBy("none") end, ceilings = ceil("groupByDay") })
LT:SetGroupBy("typesub")

-- A group header fold and unfold (T9), on the grouping above.
do
  local key = LT.displayList and LT.displayList[1] and LT.displayList[1].key
  assert(key, "the grouped view has a first group to fold")
  Bud:transition("groupFold", function() LT:ToggleCollapse(key) end, { iters = 6,
    ceilings = ceil("groupFold") })
  if LT.collapsed and LT.collapsed[key] then LT:ToggleCollapse(key) end
  LT:SetGroupBy("none")
end

-- A scroll step (T10): one Bind of the visible rows.
do
  local scroll, step = LT.scroll, 0
  Bud:frame("scrollBind", function()
    step = (step + 1) % 40
    scroll.__offset = step
    LT:Bind()
  end, { iters = 20, ceilings = ceil("scrollBind") })
end

-- The window's fold and unfold (T11).
Bud:transition("windowFold", function()
  win.minimizeButton:__fire("OnClick", "LeftButton")
end, { iters = 6, ceilings = ceil("windowFold") })
if win.minimizeButton:GetMinimized() then win.minimizeButton:__fire("OnClick", "LeftButton") end

-- The bar's Clear (T12): the whole tab view back to its baseline.
Bud:transition("viewClear", function() B:ClearFilters() end, { iters = 4,
  setup = function() B:ApplyView(nil, "all") end, ceilings = ceil("viewClear") })
B:ApplyView(nil, "all")

-- ── The Insights tab ────────────────────────────────────────────────────────────────────────────
-- Past Insights.STEP_ROWS (the fixture's 5,000 rows are) a Stats pass the cache cannot answer runs
-- a step a frame through LibKa0s-Stepper-1.0 (PL-R-BankLedger item 4): the click's own frame builds
-- or re-shows the pane and starts the pass, and the pass paints when it lands. One client frame here
-- is one timer pass with the mock clock moved, as LibKa0s' stepper suite runs one.
local I = NS.Insights
local function clientFrame()
  mocks.__now = mocks.__now + 0.016
  mocks.__fireTimers()
end
local function drain()
  local n = 0
  while I.IsStepping() do
    n = n + 1
    assert(n < 1000, "the stepped Insights pass never finished")
    clientFrame()
  end
end
-- Every frame of a running pass, the landing paint included, as one `stepped` check judged against
-- the 16 ms FRAME budget (each "step" here is a whole client frame, not the job's 5 ms step).
local function framesUntilLanded(name, budget)
  Bud:stepped(name, function()
    clientFrame()
    return not I.IsStepping()
  end, { budget = budget or PB.BUDGETS.frame, ceilings = ceil(name) })
end

-- The first switch (T1): the pane's build and the pass's start, the hidden table left alone. Then
-- the frames until it lands: the steps, and the first paint's frames in the landing frame.
Bud:transition("insightsFirst", function() B:SelectTab("Insights") end, {
  ceilings = ceil("insightsFirst") })
-- The landing frame builds the pane's bars and lists for the first time (~550 frames), so it is
-- judged as the pane's first open (50 ms); every later landing re-uses them (insightsFilterLands).
framesUntilLanded("insightsFirstLands", PB.BUDGETS.open)
B:ApplyView(nil, "all")
drain()

-- A filter pick on Insights (T4): the Store dropdown between All and the bank. Each pick's frame
-- starts (or restarts) the pass; the second pick of each pair is answered from the kept pass.
do
  local dd, on = B._dd.store, false
  Bud:repaint("insightsFilter", function()
    on = not on
    local set = on and { BANK = true } or {}
    dd:SetSelected(set)
    dd.onMultiSelect(set)
  end, { iters = 6, ceilings = ceil("insightsFilter") })
  drain()
  -- A pick no pass is kept for, and its frames until it lands: the steps, then one Layout over the
  -- pooled bars, each within the 16 ms frame budget.
  dd:SetSelected({ GUILD_BANK = true })
  dd.onMultiSelect({ GUILD_BANK = true })
  framesUntilLanded("insightsFilterLands")
  dd:SetSelected({})
  dd.onMultiSelect({})
  drain()
end

-- The stepped Stats pass on its own: the whole job run to its end, the largest step against the
-- 5 ms step budget. The mock's debugprofilestop stands still, so each step reads the job's row cap
-- (Database.STATS_JOB_ROWS): the step count is deterministic.
do
  local job
  Bud:stepped("insightsStatsStepped", function(budget) return job:Step(budget) end, {
    start = function() job = DB:StatsJob(B:CurrentFilter()) end,
    ceilings = ceil("insightsStatsStepped") })
end

-- Back to History (T3), then Insights again (T2): each tab's own state comes back.
Bud:transition("historyReturn", function() B:SelectTab("History") end, { iters = 4,
  setup = function() B:SelectTab("Insights") end, ceilings = ceil("historyReturn") })
Bud:transition("insightsAgain", function() B:SelectTab("Insights") end, { iters = 4,
  setup = function() B:SelectTab("History") end, ceilings = ceil("insightsAgain") })
B:SelectTab("History")
B:ApplyView(nil, "all")

-- The row context menu's first open (W5).
do
  local row = LT.activeRows and LT.activeRows[1]
  local entry = row and row.entry or NS.db.global.ledger[1]
  Bud:open("rowMenuFirstOpen", function() LT:ShowRowMenu(row or win, entry) end, {
    ceilings = ceil("rowMenuFirstOpen") })
  LT:HideRowMenu()
end

-- The Export dialog's first open (W4), then its Export to CSV click over All Data (5,000 rows):
-- the click's own frame starts the stepped build (LibKa0s-Export-1.0's ExportWindow, LibKa0s#159),
-- and every frame until the copy window shows is held to the 16 ms frame budget. The last of them joins the text and hands it
-- to the copy window; the client's EditBox SetText of a few MB is not in the mock's figure.
Bud:open("exportFirstOpen", function() B:OpenExport() end, { ceilings = ceil("exportFirstOpen") })
do
  local E = NS.Export
  local ef = E:GetWindow()
  local function building() return E:Handle():IsPreparing() end
  Bud:transition("exportClick", function() ef.button:GetScript("OnClick")(ef.button) end, {
    ceilings = ceil("exportClick") })
  -- The mock's debugprofilestop stands still, so each step of the library's job reads its row cap
  -- (Export.JOB_ROWS, 1000), where the client's clock stops it at the Stepper's 5 ms budget well
  -- before that. The cap is held at 250 here, the rows a step of this addon's own CSVJob wrote
  -- before #159, so the step count stays deterministic and a step's figure is a budget-bound one.
  local X = mocks.LibStub("LibKa0s-Export-1.0")
  local savedRows = X.JOB_ROWS
  X.JOB_ROWS = 250
  Bud:stepped("exportLands", function()
    clientFrame()
    return not building()
  end, { budget = PB.BUDGETS.frame, ceilings = ceil("exportLands") })
  X.JOB_ROWS = savedRows
  local copy = E:Handle():GetCopyWindow()
  if copy and copy:GetFrame() then copy:GetFrame():Hide() end
  ef:Hide()
end

-- The live repaint while banking (T13): one recorded row on History, then the coalesced repaint
-- its EntryAdded schedules (B:ScheduleLedgerRefresh, a 0 s timer). The storage figure moves as a
-- running total (PL-R-BankLedger item 8), so the repaint walks nothing for it.
do
  local n = 0
  Bud:transition("bankingRepaint", function()
    n = n + 1
    DB:Add({ ts = NOW + n, char = ME, classFile = "MAGE", kind = "ITEM", direction = "DEPOSIT",
             store = "BANK", itemID = 100001, itemName = "Perf Item 001", quality = 1,
             itemType = "Tradegoods", itemSubType = "Cloth", quantity = 1, zone = "Perfville" })
    mocks.__fireTimers()
  end, { iters = 4, ceilings = ceil("bankingRepaint") })
end

-- The storage walk on its own (a first ask, the settings History tab after a /reload): no table
-- per row (item 8).
Bud:frame("storageWalk", function() DB:StorageWalk(NS.db.global.ledger) end, { iters = 4,
  ceilings = ceil("storageWalk") })

-- Test mode's start and end with the window up (the audit's S-4): the sample set swapped in and
-- out and History repainted over it. Measured over before step 3 (three ledger queries, a Stats
-- pass and two storage walks for a start); OnDatasetChanged no longer refreshes a hidden Insights
-- and the kept views answer, so neither walks the stored ledger now.
do
  Bud:transition("testModeStart", function() LT:SetTestMode(true) end, {
    setup = function() LT:SetTestMode(false) end, iters = 4, ceilings = ceil("testModeStart") })
  Bud:transition("testModeEnd", function() LT:SetTestMode(false) end, {
    setup = function() LT:SetTestMode(true) end, iters = 4, ceilings = ceil("testModeEnd") })
end

win:Hide()

-- ── The session window ──────────────────────────────────────────────────────────────────────────
Bud:open("sessionFirstOpen", function() NS.SessionWindow:TogglePreview() end, {
  ceilings = ceil("sessionFirstOpen") })
NS.SessionWindow:TogglePreview()

-- ── The simulator's start ───────────────────────────────────────────────────────────────────────
-- `/bl sim start bank`: the session, the panel, the sim dataset on the ledger's sink.
do
  local started, why
  -- No real bank or guild vault open (the mock's guild frame starts shown): a session refuses
  -- beside one.
  mocks.__guildVisible = false
  NS.State.openContext, NS.State.lastSnapshot = nil, nil
  Bud:transition("simStart", function() started, why = NS.Sim:Start{ scenario = "bank" } end, {
    ceilings = ceil("simStart") })
  assert(started, "the simulation did not start: " .. tostring(why))
  NS.Sim:Stop("stop")
  NS.Sim:HidePanel()
  mocks.__timers = {}
end

-- ── The settings page: first draw, and each tab ─────────────────────────────────────────────────
local P = NS.Panel
local general = mocks.__settingsPanels["General"]
assert(general, "the General settings page is registered")
local ctx
for _, c in ipairs(P.__pagesForTest()) do if c.panel == general then ctx = c end end
assert(ctx, "the General page has a ctx")
-- As the client shows a canvas: the frame shown, then its OnShow (the mock's Show fires none).
Bud:open("settingsFirstOpen", function() general:Show(); general:__fire("OnShow") end, {
  ceilings = ceil("settingsFirstOpen") })

-- The strip's order (tests/panel_support.lua's GENERAL_TABS is the suites' copy). A click is
-- checked by the tab it selected, so a reordered strip fails here rather than measuring another tab.
local TAB_INDEX = { ["Master controls"] = 1, Capture = 2, Filters = 3, History = 5 }
local function clickTab(label)
  ctx.__tabLayout.buttons[TAB_INDEX[label]]:__fire("OnClick")
  assert(ctx.activeTab == label, "the click selected " .. tostring(ctx.activeTab) .. ", not " .. label)
end
-- The tabs whose body this addon draws itself (an afterGroup block): Capture's store grid,
-- Filters' secondary strip over the two id lists, History's storage read-out. Each reached from
-- Master controls, the strip's first tab.
for _, tab in ipairs({ "Capture", "Filters", "History" }) do
  Bud:transition("settingsTab" .. tab, function() clickTab(tab) end, { iters = 4,
    setup = function() clickTab("Master controls") end, ceilings = ceil("settingsTab" .. tab) })
end
-- The Filters tab's secondary strip: Blacklist to Whitelist.
clickTab("Filters")
Bud:transition("settingsFiltersSub", function()
  ctx.__subTabKids[2]:__fire("OnClick")
  assert(ctx.activeSubTab.Filters == "whitelist", "the sub-tab click did not select the whitelist")
end, { iters = 4, setup = function() ctx.__subTabKids[1]:__fire("OnClick") end,
  ceilings = ceil("settingsFiltersSub") })
clickTab("Master controls")
general:Hide()

-- ── The report verbs that walk SavedVariables ───────────────────────────────────────────────────
local D = NS.DebugLog
local function lines() return #D.buffer end
local function chatless(fn)
  local saved = mocks.DEFAULT_CHAT_FRAME.AddMessage
  mocks.DEFAULT_CHAT_FRAME.AddMessage = function() end
  local ok, err = pcall(fn)
  mocks.DEFAULT_CHAT_FRAME.AddMessage = saved
  if not ok then error(err, 0) end
end
for _, verb in ipairs({ "diagnostics", "panel", "scan" }) do
  Bud:frame("report" .. verb:sub(1, 1):upper() .. verb:sub(2), function()
    chatless(function() NS.Slash:OnSlash("debug " .. verb) end)
  end, { counters = { lines = lines }, ceilings = ceil("report" .. verb:sub(1, 1):upper() .. verb:sub(2)) })
  if D:IsShown() then D:Hide() end
end

api.restore()
Bud:finish()
