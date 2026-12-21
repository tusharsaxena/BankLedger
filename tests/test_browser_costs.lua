local T = _G.BL_TEST
local NS = T.NS
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local mocks = T.mocks
local B = NS.Browser
local LT = NS.LedgerTable
local DB = NS.Database

-- tests/test_browser_costs.lua: what a click COSTS in the ledger window, counted (PL-R-BankLedger,
-- the perf audit of 2026-12-19, performance-§13). Each case pins how many Stats passes, ledger
-- queries, table repaints and storage walks one transition pays, so a second pass that comes back
-- fails here as well as in tests/perf.lua's ceilings. Driven through the real window.

local function muted(fn)
  local saved = mocks.DEFAULT_CHAT_FRAME.AddMessage
  mocks.DEFAULT_CHAT_FRAME.AddMessage = function() end
  local ok, err = pcall(fn)
  mocks.DEFAULT_CHAT_FRAME.AddMessage = saved
  if not ok then error(err, 0) end
end

-- A small invented ledger: two characters, three items and a gold row, over three days.
local NOW = 1770000000
local function fixture()
  local rows = {}
  local items = { { 2589, "Linen Cloth", 1 }, { 4306, "Silk Cloth", 2 }, { 2592, "Wool Cloth", 1 } }
  for i = 1, 30 do
    local it = items[(i % 3) + 1]
    rows[i] = { ts = NOW - i * 7000, char = (i % 2 == 0) and NS.Util.PlayerKey() or "Alt-Realm",
                classFile = "MAGE", kind = "ITEM", direction = (i % 4 == 0) and "WITHDRAW" or "DEPOSIT",
                store = (i % 5 == 0) and "GUILD_BANK" or "BANK", itemID = it[1], itemName = it[2],
                quality = it[3], itemType = "Tradegoods", itemSubType = "Cloth", quantity = i }
  end
  rows[#rows + 1] = { ts = NOW - 100, char = NS.Util.PlayerKey(), classFile = "MAGE", kind = "MONEY",
                      direction = "DEPOSIT", store = "BANK", itemName = "Gold", quantity = 50000 }
  return rows
end

-- Count the work: wrap the four calls a transition is made of, restore them after.
-- `storage` counts the stored ledger's WALKS (Database:StorageWalk) where the module has one, else
-- every StorageStats ask (each of which walked, before item 3). `options` counts rebuilds of the
-- filter bar's lists (the Character list is rebuilt with the other five).
local function counting(fn)
  local n = { stats = 0, queries = 0, refresh = 0, storage = 0, options = 0 }
  local walk = DB.StorageWalk and "StorageWalk" or "StorageStats"
  local real = { DB.Stats, DB.QueryList, LT.Refresh, DB[walk] }
  DB.Stats = function(...) n.stats = n.stats + 1 return real[1](...) end
  DB.QueryList = function(...) n.queries = n.queries + 1 return real[2](...) end
  LT.Refresh = function(...) n.refresh = n.refresh + 1 return real[3](...) end
  DB[walk] = function(...) n.storage = n.storage + 1 return real[4](...) end
  local charDD = B._dd and B._dd.char
  local realOpts = charDD and charDD.SetOptions
  if charDD then
    charDD.SetOptions = function(...) n.options = n.options + 1 return realOpts(...) end
  end
  local ok, err = pcall(fn)
  DB.Stats, DB.QueryList, LT.Refresh, DB[walk] = real[1], real[2], real[3], real[4]
  if charDD then charDD.SetOptions = realOpts end
  if not ok then error(err, 0) end
  return n
end

local function withWindow(fn)
  local savedLedger, savedViews = NS.db.global.ledger, NS.db.profile.savedViews
  NS.db.global.ledger, NS.db.profile.savedViews = fixture(), nil
  if DB.Touch then DB:Touch() end
  local ok, err = pcall(function()
    muted(function()
      B:Show()
      B:SelectTab("History")
      B:ClearAllTabs()
      B:ApplyView(nil, "all")
    end)
    fn()
  end)
  muted(function()
    B:SelectTab("History")
    NS.db.global.ledger, NS.db.profile.savedViews = savedLedger, savedViews
    if DB.Touch then DB:Touch() end
    B:ClearAllTabs()
    B:Hide()
  end)
  if not ok then error(err, 0) end
end

-- ── One Stats pass per transition (item 2) ─────────────────────────────────────

test("costs: a switch to Insights runs one Stats pass and leaves the hidden table alone", function()
  -- red under: ApplyFilter repainting the History table that the switch just hid.
  withWindow(function()
    local n = counting(function() muted(function() B:SelectTab("Insights") end) end)
    assertEqual(n.stats, 1, "Stats passes on the switch")
    assertEqual(n.refresh, 0, "the hidden History table was repainted")
  end)
end)

test("costs: a filter change on Insights runs one Stats pass and no History repaint", function()
  -- red under: ApplyFilter's LT:SetFilter on every Insights filter (the audit's T4, rank 2).
  withWindow(function()
    muted(function() B:SelectTab("Insights") end)
    local n = counting(function()
      B.activeFilter.store = { BANK = true }
      B:ApplyFilterNow()
    end)
    assertEqual(n.stats, 1, "Stats passes on the filter change")
    assertEqual(n.refresh, 0, "the hidden History table was repainted")
  end)
end)

test("costs: Insights' footer counts the Insights slice, not the table's last paint", function()
  -- The table is no longer re-queried under Insights, so the footer reads the Stats pass.
  withWindow(function()
    muted(function() B:SelectTab("Insights") end)
    B.activeFilter.store = { GUILD_BANK = true }
    B:ApplyFilterNow()
    local want = DB:Stats(B:CurrentFilter()).totals.entries
    assertTrue(want > 0, "the fixture has guild-bank rows")
    assertEqual(B._foot.left:GetText(), ("Showing %d of %d"):format(want, #NS.db.global.ledger))
  end)
end)

test("costs: History comes back painted under its own filter after Insights filtered", function()
  withWindow(function()
    muted(function()
      B:ApplyView({ store = { GUILD_BANK = true } }, "all")   -- History's own live filter
      B:SelectTab("Insights")
      B.activeFilter.store = { BANK = true }
      B:ApplyFilterNow()
    end)
    local n = counting(function() muted(function() B:SelectTab("History") end) end)
    assertEqual(n.refresh, 1, "History repaints once on the way back")
    assertEqual((LT.filter.store or {}).GUILD_BANK, true, "History came back on Insights' filter")
    for _, item in ipairs(LT.displayList) do
      if item.kind == "row" then assertEqual(item.entry.store, "GUILD_BANK") end
    end
  end)
end)

test("costs: a dataset swap with Insights up runs one Stats pass, and none while it is hidden", function()
  -- red under: OnDatasetChanged's own Insights:Refresh after the baseline's ApplyView painted it.
  withWindow(function()
    muted(function() B:SelectTab("Insights") end)
    local n = counting(function() muted(function() B:OnDatasetChanged() end) end)
    assertTrue(n.stats <= 1, "Stats passes on a dataset swap with Insights up: " .. n.stats)
    muted(function() B:SelectTab("History") end)
    n = counting(function() muted(function() B:OnDatasetChanged() end) end)
    assertEqual(n.stats, 0, "a hidden Insights pane ran a Stats pass")
  end)
end)

-- ── Views kept under the ledger's revision (item 3) ────────────────────────────

test("costs: a reopen with nothing written queries, walks and rebuilds nothing", function()
  -- red under: LT:Refresh's QueryList, RefreshFilterOptions' six walks and StorageStats' walk on
  -- every open (the audit's W2, rank 9).
  withWindow(function()
    muted(function() B:Hide(); B:Show() end)   -- one open to fill every cache
    local n = counting(function() muted(function() B:Hide(); B:Show() end) end)
    assertEqual(n.queries, 0, "ledger queries on a reopen")
    assertEqual(n.storage, 0, "storage walks on a reopen")
    assertEqual(n.options, 0, "filter-list rebuilds on a reopen")
    assertTrue(#LT.displayList > 0, "the reopened table shows its rows")
  end)
end)

test("costs: Insights again with nothing written reuses its last Stats pass", function()
  -- red under: a Stats pass per switch (the audit's T2, rank 5).
  withWindow(function()
    muted(function() B:SelectTab("Insights"); B:SelectTab("History") end)
    local n = counting(function() muted(function() B:SelectTab("Insights") end) end)
    assertEqual(n.stats, 0, "Stats passes on a return to an unchanged Insights")
    assertTrue(NS.Insights.stats.totals.entries > 0, "Insights still shows its slice")
  end)
end)

test("costs: a recorded row reaches the next open, the lists and the storage figure", function()
  withWindow(function()
    muted(function() B:Hide(); B:Show() end)
    local before, bytes = LT.matchCount, DB:StorageStats().bytes
    DB:Add({ ts = NOW + 60, char = "Third-Realm", classFile = "PRIEST", kind = "ITEM",
             direction = "DEPOSIT", store = "BANK", itemID = 2589, itemName = "Linen Cloth",
             quality = 1, itemType = "Tradegoods", itemSubType = "Cloth", quantity = 1 })
    local n = counting(function() muted(function() B:Hide(); B:Show() end) end)
    assertEqual(n.queries, 1, "the open after a write re-queries once")
    assertEqual(LT.matchCount, before + 1, "the new row is in the table")
    assertTrue(DB:StorageStats().bytes > bytes, "the storage figure counts the new row")
    local found = false
    for _, o in ipairs(B._dd.char._options) do
      if o.value == "Third-Realm" then found = true end
    end
    assertEqual(n.options, 1, "the filter lists rebuild once after a write")
    assertTrue(found, "the new character is offered")
  end)
end)

test("costs: a delete and a dataset swap each drop the kept views", function()
  withWindow(function()
    muted(function() B:Hide(); B:Show() end)
    local before = LT.matchCount
    DB:Delete(function(e) return e.store == "GUILD_BANK" end)
    muted(function() B:Hide(); B:Show() end)
    assertTrue(LT.matchCount < before, "the deleted rows still show")
    local stats1 = DB:StatsCached({})
    NS.State.testRecords = { { ts = NOW, char = "Test-Realm", kind = "ITEM", direction = "DEPOSIT",
                               store = "BANK", itemID = 1, itemName = "Test Item", quantity = 1 } }
    local ok, err = pcall(function()
      assertEqual(DB:StatsCached({}).totals.entries, 1, "the swapped dataset reused the live pass")
    end)
    NS.State.testRecords = nil
    if not ok then error(err, 0) end
    assertTrue(DB:StatsCached({}) ~= nil and stats1.totals.entries > 1, "the live pass")
  end)
end)

test("costs: StatsCached keys on the filter and on the ledger's revision", function()
  withWindow(function()
    local a = DB:StatsCached({ store = { BANK = true } })
    assertTrue(DB:StatsCached({ store = { BANK = true } }) == a, "the same filter reused the pass")
    assertTrue(DB:StatsCached({ store = { GUILD_BANK = true } }) ~= a, "another filter got its own")
    DB:Touch()
    assertTrue(DB:StatsCached({ store = { BANK = true } }) ~= a, "a touched ledger kept a stale pass")
  end)
end)

-- ── Insights steps a large pass behind its loading state (item 4) ──────────────
-- The fixture is 31 rows; STEP_ROWS drops to 10 and the job's row cap to 8, so a pass takes several
-- steps. A "frame" is one timer pass with the clock moved, as LibKa0s' own stepper suite runs one.
local function frame()
  mocks.__now = mocks.__now + 0.016
  mocks.__fireTimers()
end

local function withSmallSteps(fn)
  local I = NS.Insights
  local savedRows, savedJob = I.STEP_ROWS, DB.STATS_JOB_ROWS
  I.STEP_ROWS, DB.STATS_JOB_ROWS = 10, 8
  local ok, err = pcall(fn)
  I.STEP_ROWS, DB.STATS_JOB_ROWS = savedRows, savedJob
  if I.CancelStepped then I:CancelStepped() end
  if not ok then error(err, 0) end
end

local function runFrames(max)
  for _ = 1, max do
    if not NS.Insights.IsStepping() then return end
    frame()
  end
end

test("costs: Insights over a large dataset steps its pass behind the loading state", function()
  -- red under: the whole Stats pass in the switch's frame (the audit's T1, rank 1).
  withWindow(function()
    withSmallSteps(function()
      DB:Touch()
      local I = NS.Insights
      local n = counting(function() muted(function() B:SelectTab("Insights") end) end)
      assertEqual(n.stats, 0, "a Stats pass ran in the switch's own frame")
      assertTrue(I.IsStepping and I.IsStepping(), "no stepped pass is under way")
      assertTrue(I.loading and I.loading:IsShown(), "the loading state is not shown")
      runFrames(20)
      assertTrue(not I.IsStepping(), "the pass did not finish in 20 frames")
      assertTrue(not I.loading:IsShown(), "the loading state outlived the pass")
      local want = DB:Stats(B:CurrentFilter())
      assertEqual(I.stats.totals.entries, want.totals.entries, "the stepped pass's count")
      assertEqual(I.stats.totals.moneyIn, want.totals.moneyIn, "the stepped pass's gold in")
      assertEqual(B._foot.left:GetText(),
        ("Showing %d of %d"):format(want.totals.entries, #NS.db.global.ledger), "the footer")
    end)
  end)
end)

test("costs: a new filter restarts the stepped pass, and leaving the tab cancels it", function()
  withWindow(function()
    withSmallSteps(function()
      local I = NS.Insights
      DB:Touch()
      muted(function() B:SelectTab("Insights") end)
      frame()
      B.activeFilter.store = { GUILD_BANK = true }
      B:ApplyFilterNow()
      runFrames(20)
      assertEqual(I.stats.totals.entries, DB:Stats(B:CurrentFilter()).totals.entries,
        "the pass painted the filter it started under, not the new one")
      DB:Touch()
      B.activeFilter.store = nil
      B:ApplyFilterNow()
      assertTrue(I.IsStepping(), "the new filter did not start a pass")
      muted(function() B:SelectTab("History") end)
      assertTrue(not I.IsStepping(), "leaving the tab left the pass running")
      assertTrue(not I.loading:IsShown(), "leaving the tab left the loading state up")
    end)
  end)
end)

test("costs: a kept pass paints at once, whatever the dataset's size", function()
  withWindow(function()
    withSmallSteps(function()
      local I = NS.Insights
      DB:Touch()
      muted(function() B:SelectTab("Insights") end)
      runFrames(20)
      muted(function() B:SelectTab("History"); B:SelectTab("Insights") end)
      assertTrue(not I.IsStepping(), "an unchanged ledger stepped its pass again")
    end)
  end)
end)

-- ── Suggestions reuse the slice they were built from (item 7) ──────────────────

test("costs: the search suggestions walk the slice once while only the typed text changes", function()
  -- red under: a full QueryList per suggestion ask (the audit's T6). The library's list already asks
  -- once per burst, after its own debounce; this is the provider's half.
  withWindow(function()
    local first
    local n = counting(function()
      first = B.SuggestNames("li")
      B.SuggestNames("lin")
      B.SuggestNames("silk")
    end)
    assertEqual(n.queries, 1, "suggestion asks that walked the slice")
    assertTrue(#first > 0 and first[1].text == "Linen Cloth", "the suggestions still rank the slice")
    B.activeFilter.store = { GUILD_BANK = true }
    n = counting(function() B.SuggestNames("li") end)
    assertEqual(n.queries, 1, "a new filter must walk its own slice")
    B.activeFilter.store = nil
    DB:Add({ ts = NOW + 5, char = "Mock-Realm", classFile = "MAGE", kind = "ITEM", direction = "DEPOSIT",
             store = "BANK", itemID = 9999, itemName = "Lindenwood Plank", quantity = 1 })
    local names = {}
    for _, it in ipairs(B.SuggestNames("lind")) do names[#names + 1] = it.text end
    assertEqual(table.concat(names, ","), "Lindenwood Plank", "a recorded row reached the suggestions")
  end)
end)

-- ── The storage estimate (item 8) ──────────────────────────────────────────────

test("costs: the storage walk builds no table per row", function()
  -- red under: estimateEntryBytes' per-row { e.itemLink, e.itemName, ... } (the audit's rank 10).
  local rows = fixture()
  for i = #rows + 1, 4000 do rows[i] = rows[(i % 30) + 1] end
  DB:StorageWalk(rows)
  collectgarbage("collect")
  collectgarbage("stop")
  local kb0 = collectgarbage("count")
  DB:StorageWalk(rows)
  local kb = collectgarbage("count") - kb0
  collectgarbage("restart")
  assertTrue(kb < 8, ("walking 4,000 rows allocated %.0f KB"):format(kb))
end)

test("costs: a recorded row, a delete and a prune move the estimate with no walk", function()
  -- red under: every write dropping the kept estimate, so the next ask walks the whole ledger.
  withWindow(function()
    local function walked(fn)
      return counting(function() fn(); DB:StorageStats() end).storage
    end
    DB:StorageStats()
    local function truth()
      local first, bytes = DB:StorageWalk(NS.db.global.ledger)
      return first, bytes
    end
    assertEqual(walked(function()
      DB:Add({ ts = NOW + 9, char = "Mock-Realm", classFile = "MAGE", kind = "ITEM",
               direction = "DEPOSIT", store = "BANK", itemID = 2589, itemName = "Linen Cloth",
               quantity = 1, zone = "Valdrakken" })
    end), 0, "walks after a recorded row")
    local _, bytes = truth()
    assertEqual(DB:StorageStats().bytes, bytes, "the running total after a recorded row")
    assertEqual(walked(function() DB:Delete(function(e) return e.store == "GUILD_BANK" end) end), 0,
      "walks after a delete")
    _, bytes = truth()
    assertEqual(DB:StorageStats().bytes, bytes, "the running total after a delete")
    local savedDays = NS.db.global.settings.retentionDays
    NS.db.global.settings.retentionDays = 1
    local ok, err = pcall(function()
      local w = walked(function() DB:PruneOld() end)
      assertEqual(w, 0, "walks after a prune")
      local first
      first, bytes = truth()
      assertEqual(DB:StorageStats().bytes, bytes, "the running total after a prune")
      assertEqual(DB:StorageStats().count, #NS.db.global.ledger, "the count after a prune")
      assertTrue(first == nil or first >= mocks.time() - 86400, "the earliest row after a prune")
    end)
    NS.db.global.settings.retentionDays = savedDays
    if not ok then error(err, 0) end
  end)
end)

-- ── The [TIMING] lines (the baseline's step 4) ─────────────────────────────────

local function timed(fn)
  local D = NS.DebugLog
  local before = {}
  for _, t in ipairs(D:Timings()) do before[t.label] = t.count end
  fn()
  local moved = {}
  for _, t in ipairs(D:Timings()) do
    if (t.count or 0) > (before[t.label] or 0) then moved[t.label] = (t.count or 0) - (before[t.label] or 0) end
  end
  return moved
end

test("costs: the window opens, tab switches and the export build are timed", function()
  -- red under: no D:OpenTimer at the opens and transitions the in-game budgets are read from.
  local moved = timed(function()
    withWindow(function()
      B:SelectTab("Insights")
      B:SelectTab("History")
      B:OpenExport()
      local ef = NS.Export:GetWindow()
      ef:Hide()
    end)
  end)
  assertEqual(moved["ledger window open"], 1, "the ledger window's open")
  assertEqual(moved["tab Insights"], 1, "the switch to Insights")
  assertTrue((moved["tab History"] or 0) >= 1, "the switch to History")
  assertEqual(moved["export open"], 1, "the export dialog's open")
  assertTrue(not moved["tab nil"], "a stray label")
  moved = timed(function()
    muted(function()
      NS.SessionWindow:Show()
      NS.SessionWindow:Hide()
    end)
  end)
  if NS.SessionWindow:Enabled() then
    assertEqual(moved["session window open"], 1, "the session window's open")
  end
end)

test("costs: the diagnostics report lists the timing section and the long-frame watch is wanted", function()
  local names = {}
  for _, s in ipairs(NS.Diagnostics.Sections()) do names[s[1]] = s[2] end
  assertTrue(names.timing ~= nil, "no timing section")
  assertEqual(names.timing, NS.DebugLog.TimingSection)
  -- The watch costs nothing until logging is on: turning it on sets the OnUpdate, off clears it.
  local D, was = NS.DebugLog, NS.State.debug
  muted(function() D:SetEnabled(true) end)
  local w = D:__longFrameWatcher()
  local watching = w ~= nil and w:GetScript("OnUpdate") ~= nil
  muted(function() D:SetEnabled(false) end)
  local cleared = w == nil or w:GetScript("OnUpdate") == nil
  NS.State.debug = was   -- the flag as it was, with no OnUpdate left behind for later suites
  assertTrue(watching, "D:WatchLongFrames(true) was not asked for")
  assertTrue(cleared, "the watch outlived logging")
end)
