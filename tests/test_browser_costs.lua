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
local function counting(fn)
  local n = { stats = 0, queries = 0, refresh = 0, storage = 0 }
  local real = { DB.Stats, DB.QueryList, LT.Refresh, DB.StorageStats }
  DB.Stats = function(...) n.stats = n.stats + 1 return real[1](...) end
  DB.QueryList = function(...) n.queries = n.queries + 1 return real[2](...) end
  LT.Refresh = function(...) n.refresh = n.refresh + 1 return real[3](...) end
  DB.StorageStats = function(...) n.storage = n.storage + 1 return real[4](...) end
  local ok, err = pcall(fn)
  DB.Stats, DB.QueryList, LT.Refresh, DB.StorageStats = real[1], real[2], real[3], real[4]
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
    assertEqual(n.stats, 1, "Stats passes on a dataset swap with Insights up")
    muted(function() B:SelectTab("History") end)
    n = counting(function() muted(function() B:OnDatasetChanged() end) end)
    assertEqual(n.stats, 0, "a hidden Insights pane ran a Stats pass")
  end)
end)
