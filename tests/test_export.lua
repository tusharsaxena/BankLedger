local T = _G.BL_TEST
local NS = T.NS
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local NOW = 1770000000
-- A `field = nil` override is invisible to pairs(), so clearing a field needs an explicit sentinel.
local NIL = {}
local function e(over)
  local x = {
    ts = NOW, char = "Mock-Realm", classFile = "MAGE",
    kind = "ITEM", direction = "DEPOSIT", store = "BANK",
    itemID = 2589, itemName = "Linen Cloth", quality = 1,
    itemType = "Tradegoods", itemSubType = "Cloth",
    quantity = 10, zone = "Testville",
  }
  for k, v in pairs(over or {}) do x[k] = (v ~= NIL) and v or nil end
  return x
end

local function lines(csv)
  local out = {}
  for line in csv:gmatch("([^\r\n]+)") do out[#out + 1] = line end
  return out
end

local function cells(line)
  -- Adequate for the fixtures below, which carry no quoted commas.
  local out = {}
  for field in (line .. ","):gmatch("(.-),") do out[#out + 1] = field end
  return out
end

local function columnIndex(name)
  for i, h in ipairs(NS.Export.HEADER) do if h == name then return i end end
  return nil
end

test("Export:CSV emits a header row even with no data", function()
  local l = lines(NS.Export:CSV({}))
  assertEqual(#l, 1)
  assertEqual(l[1], table.concat(NS.Export.HEADER, ","))
end)

test("Export:CSV emits one row per entry", function()
  assertEqual(#lines(NS.Export:CSV({ e(), e(), e() })), 4)   -- header + 3
end)

test("Export:CSV uses CRLF line endings (RFC 4180)", function()
  assertTrue(NS.Export:CSV({ e() }):find("\r\n", 1, true) ~= nil)
end)

test("Export:CSV writes the human direction and store labels", function()
  local row = cells(lines(NS.Export:CSV({ e() }))[2])
  assertEqual(row[columnIndex("direction")], "Deposit")
  assertEqual(row[columnIndex("store")], "Character Bank")
end)

test("Export:CSV keeps the raw store token beside its label", function()
  -- The label is for a reader; the raw token is what a script should match on.
  local row = cells(lines(NS.Export:CSV({ e() }))[2])
  assertEqual(row[columnIndex("storeRaw")], "BANK")
end)

test("Export:CSV pairs each human column with its raw sibling", function()
  local row = cells(lines(NS.Export:CSV({ e({ quality = 4 }) }))[2])
  assertEqual(row[columnIndex("quality")], "Epic")
  assertEqual(row[columnIndex("qualityRaw")], "4")
end)

test("Export:CSV renders a gold row's kind label", function()
  local row = cells(lines(NS.Export:CSV({
    e({ kind = "MONEY", itemID = NIL, itemName = "Gold", quality = NIL,
        itemType = NIL, itemSubType = NIL, quantity = 50000 }) }))[2])
  assertEqual(row[columnIndex("kind")], "Gold")
end)

test("Export:CSV quotes a field containing a comma and doubles embedded quotes", function()
  local csv = NS.Export:CSV({ e({ itemName = 'Cloth, "fine"' }) })
  assertTrue(csv:find('"Cloth, ""fine"""', 1, true) ~= nil, "RFC-4180 quoting")
end)

test("Export:CSV leaves an absent field empty rather than writing nil", function()
  local row = cells(lines(NS.Export:CSV({ e({ guild = NIL }) }))[2])
  assertEqual(row[columnIndex("guild")], "")
end)

test("Export:CSV never emits the item link (a raw link is unusable in a spreadsheet)", function()
  assertEqual(columnIndex("itemLink"), nil)
end)

-- ── Insights CSV ───────────────────────────────────────────────────────────────

local function insightsCSV()
  local saved = NS.db.global.ledger
  NS.db.global.ledger = {
    e(),
    e({ direction = "WITHDRAW", itemID = 4306, itemName = "Silk Cloth", quantity = 3 }),
    e({ kind = "MONEY", store = "GUILD_BANK", itemID = NIL, itemName = "Gold",
        quality = NIL, itemType = NIL, itemSubType = NIL, quantity = 50000 }),
  }
  local csv = NS.Export:InsightsCSV(NS.Database:Stats({}))
  NS.db.global.ledger = saved
  return csv
end

test("Export:InsightsCSV starts with the four-column header", function()
  assertEqual(lines(insightsCSV())[1], "Section,Label,Count,Value")
end)

test("Export:InsightsCSV carries the summary card values", function()
  local csv = insightsCSV()
  assertTrue(csv:find("Summary,Movements,3", 1, true) ~= nil, "the movement total")
  assertTrue(csv:find("Summary,Items deposited,10", 1, true) ~= nil)
  assertTrue(csv:find("Summary,Items withdrawn,3", 1, true) ~= nil)
end)

test("Export:InsightsCSV includes a per-store breakdown", function()
  assertTrue(insightsCSV():find("By Store,Character Bank", 1, true) ~= nil)
end)

test("Export:InsightsCSV includes the signed net-by-store rows", function()
  local csv = insightsCSV()
  assertTrue(csv:find("Net by Store,Guild Bank", 1, true) ~= nil)
end)

test("Export:InsightsCSV includes the direction and kind breakdowns", function()
  local csv = insightsCSV()
  assertTrue(csv:find("By Direction,Deposit", 1, true) ~= nil)
  assertTrue(csv:find("By Kind,", 1, true) ~= nil)
end)

test("Export:InsightsCSV includes the top-items ranking", function()
  assertTrue(insightsCSV():find("Top Items,Linen Cloth", 1, true) ~= nil)
end)

-- ── The expanded Insights CSV sections ─────────────────────────────────────────
-- The panel's new charts each have a matching CSV section, so an export stays a faithful dump of
-- what is on screen rather than a subset of it.

test("Export:InsightsCSV carries the two new summary figures", function()
  local csv = insightsCSV()
  assertTrue(csv:find("Summary,Net items,7", 1, true) ~= nil, "10 in - 3 out")
  assertTrue(csv:find("Summary,Gold moved,", 1, true) ~= nil)
end)

test("Export:InsightsCSV includes the sub-type breakdown", function()
  assertTrue(insightsCSV():find("By Sub-type,Cloth,2", 1, true) ~= nil)
end)

test("Export:InsightsCSV includes the quality breakdown, in quality order", function()
  local csv = insightsCSV()
  assertTrue(csv:find("By Quality,Common,2", 1, true) ~= nil)
end)

test("Export:InsightsCSV includes the zone breakdown", function()
  assertTrue(insightsCSV():find("By Zone,Testville,3", 1, true) ~= nil)
end)

test("Export:InsightsCSV includes the gross coin per store", function()
  assertTrue(insightsCSV():find("Money By Store,Guild Bank", 1, true) ~= nil)
end)

test("Export:InsightsCSV includes the extra top-item ranking", function()
  assertTrue(insightsCSV():find("Top Items By Quantity,Linen Cloth", 1, true) ~= nil)
end)

test("Export:InsightsCSV includes a per-day coin section", function()
  assertTrue(insightsCSV():find("Gold By Day,", 1, true) ~= nil)
end)

test("Export:InsightsCSV emits a full 24-hour and 7-day grid", function()
  -- Fixed grids, not just the buckets that fired: a zero row says "quiet hour", a missing row says
  -- nothing at all.
  local csv = insightsCSV()
  local hours, days = 0, 0
  for _, line in ipairs(lines(csv)) do
    if line:find("^By Hour,") then hours = hours + 1 end
    if line:find("^By Weekday,") then days = days + 1 end
  end
  assertEqual(hours, 24)
  assertEqual(days, 7)
  assertTrue(csv:find("By Weekday,Sunday,", 1, true) ~= nil, "Sunday is the first weekday row")
end)

test("Export:InsightsCSV keeps the original section headers unchanged", function()
  -- The new sections were appended; a downstream sheet keyed on these names must keep working.
  local csv = insightsCSV()
  for _, header in ipairs({ "Summary,", "By Store,", "Net by Store,", "By Direction,",
                            "By Kind,", "By Item Type,", "By Character,", "Top Items,",
                            "By Day," }) do
    assertTrue(csv:find(header, 1, true) ~= nil, "missing section " .. header)
  end
end)

test("Export:InsightsCSV survives an empty stats result", function()
  local csv = NS.Export:InsightsCSV({})
  assertTrue(csv:find("Summary,Movements,0", 1, true) ~= nil)
end)

test("Export:InsightsCSV survives being handed nothing at all", function()
  assertTrue(NS.Export:InsightsCSV(nil):find("Section,Label", 1, true) ~= nil)
end)

-- ── Value is gone from both CSVs (schema v2) ────────────────────────────────────

test("Export: the ledger CSV carries no value columns", function()
  for _, name in ipairs({ "vendorPrice", "value", "valueRaw", "net" }) do
    for _, h in ipairs(NS.Export.HEADER) do
      assertTrue(h ~= name, "column '" .. name .. "' must be gone from the ledger CSV")
    end
  end
end)

test("Export: the insights CSV drops the value summary and the value ranking", function()
  local csv = NS.Export:InsightsCSV(NS.Database:Stats({}))
  assertEqual(csv:find("Value moved", 1, true), nil)
  assertEqual(csv:find("Top Items By Value", 1, true), nil)
end)

test("Export: net by store is written as a count, not a coin string", function()
  local saved = NS.db.global.ledger
  NS.db.global.ledger = {
    { ts = 1, char = "A-R", kind = "ITEM", direction = "DEPOSIT", store = "BANK",
      itemID = 2589, itemName = "Linen Cloth", quantity = 10 },
    { ts = 2, char = "A-R", kind = "ITEM", direction = "DEPOSIT", store = "BANK",
      itemID = 4306, itemName = "Silk Cloth", quantity = 1 },
  }
  local csv = NS.Export:InsightsCSV(NS.Database:Stats({}))
  assertTrue(csv:find("Net by Store,Character Bank,2,", 1, true) ~= nil,
    "the net lands in the Count column as a plain 2")
  NS.db.global.ledger = saved
end)

-- ── The wowhead column ─────────────────────────────────────────────────────────

-- The base is per client (R7; tests/test_wowhead_client.lua): these cases pin the path after it.
local WH_BASE = NS.Util.WOWHEAD_ITEM_URL_BY_CLIENT[NS.Compat.ClientKey()]

test("Export:CSV ends with the wowhead column", function()
  -- Appended last on purpose: a sheet keyed on column position keeps working.
  assertEqual(NS.Export.HEADER[#NS.Export.HEADER], "wowhead")
end)

test("Export:CSV writes a wowhead URL carrying the item's bonus ids", function()
  local row = cells(lines(NS.Export:CSV({ e({ itemID = 151300,
    itemLink = "|cffa335ee|Hitem:151300::::::::80:250::5:3:12801:13440:6652:1:28:2437"
      .. "|h[Sample Helm]|h|r" }) }))[2])
  assertEqual(row[columnIndex("wowhead")],
    WH_BASE .. "151300?bonus=12801:13440:6652")
end)

test("Export:CSV writes a bare item URL when the row has no link", function()
  local row = cells(lines(NS.Export:CSV({ e() }))[2])
  assertEqual(row[columnIndex("wowhead")], WH_BASE .. "2589")
end)

test("Export:CSV leaves the wowhead cell empty for a gold row", function()
  local row = cells(lines(NS.Export:CSV({
    e({ kind = "MONEY", itemID = NIL, itemName = "Gold", quality = NIL,
        itemType = NIL, itemSubType = NIL, quantity = 50000 }) }))[2])
  assertEqual(row[columnIndex("wowhead")], "")
end)

-- ── The export modal (LibKa0s-Export-1.0's ExportWindow, IR-R-BankLedger #159) ─────────────────
--
-- The modal is the library's now: LibKa0s-Export-1.0's `Window` builds it, its Data set and Format
-- dropdowns, its button, its close, its stepped build and its copy window. What stays here is the
-- descriptor (names, strata, face, anchor, the house button, the chrome) and the two views.
--
-- The environments are ISOLATED (T.makeMocks + the loader) rather than the shared NS, for two
-- reasons: the popup menu is a process-wide singleton behind a file-local, so the only way to get a
-- handle on it is to be the FIRST click in a freshly loaded WidgetsDropdown.lua; and the degraded rung is
-- honestly reachable only by loading every LibKa0s major EXCEPT Widgets, which is the real shape of
-- "the vendored copy's NEEDS_CORE floor is unmet" or "the file was never copied in".

local function loadEnv(withWidgets)
  local m = T.makeMocks()
  local ns = {}
  local files = {}
  for _, path in ipairs(T.libka0sFiles) do
    if withWidgets or path ~= "libs/LibKa0s/Widgets.lua" then files[#files + 1] = path end
  end
  T.Loader.loadAll(files, ns, m)
  T.Loader.loadAll(T.Loader.tocFiles("BankLedger.toc"), ns, m)
  ns:InitDB()
  ns.Schema:Register()
  ns.Ledger:Enable()
  return ns, m
end

test("Export modal: it is LibKa0s-Export-1.0's ExportWindow, with a real Data set dropdown", function()
  local ns, m = loadEnv(true)
  assertTrue(m.LibStub("LibKa0s-Widgets-1.0", true) ~= nil, "this rung HAS the library")
  local f = ns.Export:Open({})
  assertTrue(f ~= nil, "the modal did not open")
  assertTrue(f == ns.Export:Handle():GetFrame(), "the frame is the library handle's")
  local ds = f.dataset
  assertTrue(ds ~= nil, "the modal keeps a handle on the control it built")
  assertEqual(ds:GetHeight(), 24, "the modal's own row height")
  assertTrue(type(ds.SetOptions) == "function", "it is the library's dropdown, not a stand-in")
  assertEqual(ds.text:GetText(), "Data set: All Data", "seeded with the default data set")
  assertEqual(f.button.text:GetText(), "Export to CSV", "the button keeps its words")
end)

test("Export modal: the History view offers CSV and TSV, Insights every format", function()
  local ns = loadEnv(true)
  local h = ns.Export:View()
  assertEqual(table.concat(h.formats, ","), "csv,tsv", "History's 19 columns: csv and tsv only")
  assertEqual(h.default, "allData")
  assertEqual(h.datasets[1].key .. "," .. h.datasets[2].key, "allData,currentView")
  local i = ns.Export:View({ tab = "Insights" })
  assertEqual(i.formats, nil, "Insights' four columns read in every format")
  assertTrue(type(i.datasets[1].prepare) == "function", "the Insights data set steps its Stats pass")
end)

-- BL-63 (standalone-windows, Title text): the bare name, a middle dot, then the view.
test("Export modal: the title reads the bare name and the view, from the ledger window's button", function()
  local ns = loadEnv(true)
  local B = ns.Browser
  B:Show()
  B:SelectTab("History")
  B:OpenExport()
  local f = ns.Export:GetWindow()
  assertEqual(f.title:GetText(), "Bank Ledger \194\183 Export History")
  B:SelectTab("Insights")
  B:OpenExport()
  assertEqual(f.title:GetText(), "Bank Ledger \194\183 Export Insights")
end)

test("Export copy window: the title reads the bare name, then how to copy", function()
  local ns = loadEnv(true)
  ns.Export:Open({})
  ns.Export.__showCopy("text")
  assertEqual(ns.Export.__copyWindow:GetFrame().title:GetText(), "Bank Ledger \194\183 Export (Ctrl+C, then Esc)")
end)

test("Export modal: with no Widgets library it opens nothing instead of raising", function()
  -- The library's Open checks Widgets.Dropdown and Widgets.CopyWindow before it creates anything.
  -- Unreachable in game (the filter bar that carries the Export button refuses to build without
  -- the library), but a latent raise on a documented nil is a defect.
  local ns, m = loadEnv(false)
  assertTrue(m.LibStub("LibKa0s-Widgets-1.0", true) == nil, "the degraded rung has no library")
  local f
  local ok, err = pcall(function() f = ns.Export:Open({}) end)
  assertTrue(ok, "opening the modal must not raise on the missing library: " .. tostring(err))
  assertTrue(f == nil, "no modal was built")
end)

-- Opening the shared popup the only way the game can: a real click on a real dropdown. Answers the
-- menu frame, which no host is given a handle to.
local function openMenu(m, ds)
  local onClick = ds:GetScript("OnClick")
  assertTrue(onClick ~= nil, "the dropdown wires an OnClick that opens the shared menu")
  local realCreateFrame, captured = m.CreateFrame, nil
  m.CreateFrame = function(...)
    local f = realCreateFrame(...)
    if not captured then captured = f end
    return f
  end
  local ok, err = pcall(onClick, ds)
  m.CreateFrame = realCreateFrame
  if not ok then error(err, 0) end
  assertTrue(captured ~= nil, "the click built the shared popup menu")
  assertTrue(captured:IsShown(), "and opening the dropdown showed it")
  return captured
end

test("Export modal: hiding the modal closes an open dropdown menu", function()
  local ns, m = loadEnv(true)
  local f = ns.Export:Open({})
  local menu = openMenu(m, f.dataset)
  f:Hide()
  assertTrue(menu:IsShown() == false, "hiding the modal closed the menu via W.CloseMenu()")
end)

test("Export modal: the titlebar close button closes the menu with the modal", function()
  local ns, m = loadEnv(true)
  local f = ns.Export:Open({})
  assertTrue(f.closeButton ~= nil, "the modal keeps a handle on its close control")
  local menu = openMenu(m, f.dataset)
  f.closeButton:GetScript("OnClick")(f.closeButton)
  assertTrue(f:IsShown() == false, "the close button hid the modal")
  assertTrue(menu:IsShown() == false, "and the shared menu went with it")
end)

test("Export modal: Escape reaches the same close path, because the modal is a UISpecialFrame",
  function()
    local ns, m = loadEnv(true)
    ns.Export:Open({})
    local found = false
    for _, name in ipairs(m.UISpecialFrames or {}) do
      if name == "BankLedgerExportWindow" then found = true end
    end
    assertTrue(found, "the modal is in UISpecialFrames, so Escape hides it")
  end)

-- ── The copy window ───────────────────────────────────────────────────────────
--
-- The library handle's copy window (Widgets.CopyWindow, built lazily). __showCopy / __copyWindow are
-- publications made FOR these cases: an EditBox is write-only through the frame API, so the only way
-- to assert what the window is showing is through the handle.

test("Export: the modal and its copy window come from LibKa0s-Export-1.0", function()
  local source = io.open("modules/Export.lua"):read("*a")
  assertEqual(source:find('CreateFrame%("Frame"'), nil,
    "this file builds no window any more; the modal belongs to the library")
  assertEqual(source:find('CreateFrame%("EditBox"'), nil, "nor the copy window's EditBox")
  assertTrue(source:find("Window({", 1, true) ~= nil, "the descriptor call is present")
end)

test("Export: showing the copy window puts the text in it", function()
  local text = "when,item,quality\r\n1,Linen Cloth,1\r\n"
  NS.Export.__showCopy(text)
  assertEqual(NS.Export.__copyWindow:GetText(), text)
end)

test("Export: the copy window is built once and reused", function()
  NS.Export.__showCopy("first")
  local f = NS.Export.__copyWindow:GetFrame()
  NS.Export.__showCopy("second")
  assertTrue(NS.Export.__copyWindow:GetFrame() == f, "no rebuild per open")
end)

-- ── Characterization: the whole InsightsCSV document (GI-BL-02) ──────────────────────────────
-- Pinned byte for byte before E:InsightsCSV was split below CCN 15, so the split is provably a
-- move: every section, its order, the quoting, the money format, the fixed hour/weekday grids, the
-- tie-breaks and the fallbacks for an absent field.

local CHAR_STATS = {
  totals = {
    entries = 5, distinctItems = 3, distinctChars = 2, itemsDeposited = 12, itemsWithdrawn = 4,
    netItems = 8, moneyIn = 12345, moneyOut = 100, netMoney = 12245, moneyMoved = 12445,
    activeDays = 2, firstTs = NOW - 86400, lastTs = NOW,
    busiestDay = { day = "2026-01-02", count = 3 },
  },
  byStore = { BANK = 3, GUILD_BANK = 2 },
  -- Stores both clients have (the Warband Bank is Retail's alone, BL-05).
  netByStore = { GUILD_BANK = -1, BANK = 2 },
  moneyByStore = { GUILD_BANK = 12345 },
  byDirection = { DEPOSIT = 3, WITHDRAW = 2 },
  byKind = { ITEM = 4, MONEY = 1 },
  byItemType = { Tradegoods = 2, Consumable = 2 },
  byItemSubType = { ["Cloth, Fine"] = 1 },
  byQuality = { [3] = 1, [1] = 2 },
  byZone = { Testville = 4 },
  byChar = { a = { char = "Mockzed-Mockrealm", count = 2 }, b = { char = "Mockabe-Mockrealm", count = 2 },
             c = { char = "Mockmid-Mockrealm", count = 5 } },
  topItems = { { itemName = "Linen Cloth", moves = 3 }, { itemID = 999, moves = 1 } },
  topItemsByQuantity = { { itemName = "Linen Cloth", quantity = 10 } },
  byDay = { ["2026-01-02"] = 3, ["2026-01-01"] = 2 },
  moneyByDay = { ["2026-01-02"] = 12345 },
  byHour = { [9] = 2, [23] = 1 },
  byWeekday = { [0] = 1, [6] = 4 },
}

local function grids(byHour, byWeekday)
  local out = {}
  for h = 0, 23 do out[#out + 1] = ("By Hour,%02d:00,%d,"):format(h, byHour[h] or 0) end
  local days = { [0] = "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" }
  for d = 0, 6 do out[#out + 1] = ("By Weekday,%s,%d,"):format(days[d], byWeekday[d] or 0) end
  return out
end

local function joined(list) return table.concat(list, "\r\n") .. "\r\n" end

test("Export:InsightsCSV characterization: the full document, byte for byte", function()
  local Q1, Q3 = NS.Item.QualityLabel(1), NS.Item.QualityLabel(3)
  local expected = {
    "Section,Label,Count,Value",
    "Summary,Movements,5,", "Summary,Distinct items,3,", "Summary,Characters,2,",
    "Summary,Items deposited,12,", "Summary,Items withdrawn,4,", "Summary,Net items,8,",
    "Summary,Gold in,,1g 23s 45c", "Summary,Gold out,,0g 1s 0c", "Summary,Net gold,,1g 22s 45c",
    "Summary,Gold moved,,1g 24s 45c", "Summary,Active days,2,",
    "Summary,Date range," .. NS.Util.ExportDate(NOW - 86400) .. " to " .. NS.Util.ExportDate(NOW) .. ",",
    "Summary,Busiest day,2026-01-02 (3),",
    "By Store,Character Bank,3,", "By Store,Guild Bank,2,",
    "Net by Store,Character Bank,2,", "Net by Store,Guild Bank,-1,",
    "Money By Store,Guild Bank,,1g 23s 45c",
    "By Direction,Deposit,3,", "By Direction,Withdraw,2,",
    "By Kind,Item,4,", "By Kind,Gold,1,",
    "By Item Type,Consumable,2,", "By Item Type,Tradegoods,2,",
    'By Sub-type,"Cloth, Fine",1,',
    "By Quality," .. Q1 .. ",2,", "By Quality," .. Q3 .. ",1,",
    "By Zone,Testville,4,",
    "By Character,Mockmid-Mockrealm,5,", "By Character,Mockabe-Mockrealm,2,", "By Character,Mockzed-Mockrealm,2,",
    "Top Items,Linen Cloth,3,", "Top Items,item 999,1,",
    "Top Items By Quantity,Linen Cloth,10,",
    "By Day,2026-01-01,2,", "By Day,2026-01-02,3,",
    "Gold By Day,2026-01-02,,1g 23s 45c",
  }
  for _, line in ipairs(grids(CHAR_STATS.byHour, CHAR_STATS.byWeekday)) do expected[#expected + 1] = line end
  assertEqual(NS.Export:InsightsCSV(CHAR_STATS), joined(expected))
end)

test("Export:InsightsCSV characterization: empty and absent stats give the same zero document", function()
  local expected = {
    "Section,Label,Count,Value",
    "Summary,Movements,0,", "Summary,Distinct items,0,", "Summary,Characters,0,",
    "Summary,Items deposited,0,", "Summary,Items withdrawn,0,", "Summary,Net items,0,",
    "Summary,Gold in,,0g 0s 0c", "Summary,Gold out,,0g 0s 0c", "Summary,Net gold,,0g 0s 0c",
    "Summary,Gold moved,,0g 0s 0c", "Summary,Active days,0,",
  }
  for _, line in ipairs(grids({}, {})) do expected[#expected + 1] = line end
  assertEqual(NS.Export:InsightsCSV({}), joined(expected))
  assertEqual(NS.Export:InsightsCSV(nil), joined(expected))
end)

test("Export:InsightsCSV characterization: a range needs both ends, a busiest day stands alone", function()
  local csv = NS.Export:InsightsCSV({ totals = { firstTs = NOW, busiestDay = { day = "d", count = 1 } } })
  assertEqual(csv:find("Date range", 1, true), nil, "a range with one end was written")
  assertTrue(csv:find("Summary,Busiest day,d (1),", 1, true) ~= nil)
end)

-- ── The stepped build (LibKa0s#159: the library's ExportWindow build) ──────────────────────────
-- The Copy click serialized every row in its own frame (the audit's rank 3). Bank Ledger's CSVJob
-- and Preparing button moved into the library (Export.Job, the ExportWindow build): a large export
-- runs a step a frame behind "Preparing... N% (click to cancel)" and shows the copy window when it
-- lands. These cases pin that the host wires it: the views, the cancel paths and the stand-down.

local function rowsOf(n)
  local rows = {}
  for i = 1, n do
    rows[i] = { ts = 1770000000 - i * 600, char = "Mock-Realm", classFile = "MAGE", kind = "ITEM",
                direction = (i % 2 == 0) and "DEPOSIT" or "WITHDRAW", store = "BANK", itemID = 2589,
                itemName = ('Cloth, "fine" %d'):format(i), quality = 1, itemType = "Tradegoods",
                itemSubType = "Cloth", quantity = i, zone = "Valdrakken" }
  end
  return rows
end

local function exportFrame()
  T.mocks.__now = T.mocks.__now + 0.016
  T.mocks.__fireTimers()
end

local X = T.mocks.LibStub("LibKa0s-Export-1.0")

local function preparing() return NS.Export:Handle():IsPreparing() end

local function withSmallExport(fn)
  local savedStep, savedRows = X.STEP_ROWS, X.JOB_ROWS
  X.STEP_ROWS, X.JOB_ROWS = 10, 7
  local ok, err = pcall(fn)
  X.STEP_ROWS, X.JOB_ROWS = savedStep, savedRows
  local win = NS.Export:Handle()
  if win then win:Cancel() end
  local f = NS.Export:GetWindow()
  if f then f:Hide() end
  if not ok then error(err, 0) end
end

local function click(f) f.button:GetScript("OnClick")(f.button) end

test("Export: the library's stepped job writes the ledger CSV byte for byte", function()
  withSmallExport(function()
    local rows = rowsOf(40)
    local job, steps = X.Job(NS.Export:LedgerTable(rows), "csv"), 0
    while not job:Step(5) do steps = steps + 1 end
    assertTrue(steps >= 5, "40 rows at 7 a step took " .. steps .. " steps")
    assertEqual(job.text, NS.Export:CSV(rows))
  end)
end)

test("Export: a large export builds a step a frame behind Preparing, then shows the copy window",
  function()
    -- Dies under: the whole serialization in the click's frame.
    withSmallExport(function()
      local rows = rowsOf(40)
      local f = NS.Export:Open({ allData = function() return rows end })
      NS.Export.__showCopy("before")
      click(f)
      assertTrue(preparing(), "no build is under way")
      assertTrue(f.button.text:GetText():find("^Preparing%.%.%. %d+%% %(click to cancel%)$") ~= nil,
        "the button does not say so: " .. tostring(f.button.text:GetText()))
      assertEqual(NS.Export.__copyWindow:GetText(), "before", "the copy window moved before the build landed")
      for _ = 1, 40 do
        if not preparing() then break end
        exportFrame()
      end
      assertTrue(not preparing(), "the build did not land in 40 frames")
      assertEqual(f.button.text:GetText(), "Export to CSV", "the button kept saying Preparing")
      assertEqual(NS.Export.__copyWindow:GetText(), NS.Export:CSV(rows), "the copy window's text")
    end)
  end)

test("Export: closing the modal cancels the build, and a small export is written at once", function()
  withSmallExport(function()
    local f = NS.Export:Open({ allData = function() return rowsOf(40) end })
    click(f)
    assertTrue(preparing(), "no build is under way")
    f:Hide()
    assertTrue(not preparing(), "closing the modal left the build running")
    local small = rowsOf(5)
    f = NS.Export:Open({ allData = function() return small end })
    click(f)
    assertTrue(not preparing(), "a five-row export was stepped")
    assertEqual(NS.Export.__copyWindow:GetText(), NS.Export:CSV(small))
  end)
end)

test("Export: a click on the Preparing button cancels the build", function()
  withSmallExport(function()
    local f = NS.Export:Open({ allData = function() return rowsOf(40) end })
    NS.Export.__showCopy("before")
    click(f)
    assertTrue(preparing(), "no build is under way")
    click(f)
    assertTrue(not preparing(), "the second click did not cancel")
    assertEqual(f.button.text:GetText(), "Export to CSV", "the button kept saying Preparing")
    for _ = 1, 40 do exportFrame() end
    assertEqual(NS.Export.__copyWindow:GetText(), "before", "a canceled build landed")
  end)
end)

test("Export: the stand-down cancels the build under way", function()
  withSmallExport(function()
    local f = NS.Export:Open({ allData = function() return rowsOf(40) end })
    click(f)
    assertTrue(preparing(), "no build is under way")
    NS.Export:CancelPending()
    assertTrue(not preparing(), "CancelPending (core/BankLedger.lua's stand-down walk) left it running")
  end)
end)

test("Export: the Insights data set reuses the kept Stats pass and writes InsightsCSV's text", function()
  NS.Database:StatsCached({})
  local prepare = NS.Export:InsightsPrepare(function() return {} end)
  local done, data = prepare(5, {})
  assertTrue(done, "a kept pass still needed steps")
  assertEqual(X.Serialize(data, "csv"), NS.Export:InsightsCSV(NS.Database:Stats({})))
end)

-- ── Review fixes (PL-R-BankLedger) ─────────────────────────────────────────────

test("Export: an Insights data set whose ledger moved under it does not file its pass as fresh", function()
  -- red under: the prepare provider calling Database:StatsStore with no Database:Fresh check, as
  -- Insights' own stepped pass makes. A stale pass would be stamped with the new revision and
  -- painted by the next Insights Refresh for that filter.
  local DB = NS.Database
  local saved = NS.db.global.ledger
  NS.db.global.ledger = rowsOf(30)
  DB:Touch()
  local ok, err = pcall(function()
    local prepare, state = NS.Export:InsightsPrepare(function() return {} end), {}
    local done = prepare(5, state)
    assertTrue(not done, "a kept pass answered for a ledger just touched")
    DB:Add(e({ ts = NOW + 60 }))
    local data
    repeat done, data = prepare(5, state) until done
    assertTrue(data ~= nil, "the provider handed no table")
    assertEqual(DB:StatsPeek({}), nil, "a pass over the pre-write ledger was kept as fresh")
  end)
  NS.db.global.ledger = saved
  DB:Touch()
  if not ok then error(err, 0) end
end)

test("Export: reopening the modal for another tab drops the build under way", function()
  -- red under: an Open that leaves the old view's build running; it would land the old rows under
  -- the new title.
  withSmallExport(function()
    local f = NS.Export:Open({ allData = function() return rowsOf(40) end })
    NS.Export.__showCopy("before")
    click(f)
    assertTrue(preparing(), "no build is under way")
    NS.Export:Open({ tab = "Insights" })
    assertTrue(not preparing(), "the reopen left the old build running")
    assertEqual(f.button.text:GetText(), "Export to CSV", "the button kept saying Preparing")
    for _ = 1, 40 do exportFrame() end
    assertEqual(NS.Export.__copyWindow:GetText(), "before", "the old build landed after the reopen")
  end)
end)

test("Export: a build that lands while the modal fades out shows nothing", function()
  -- red under: canceling only in OnHide, which fires when the fade-out ENDS; the build lands during
  -- the fade and opens the copy window for a dialog the player already closed.
  withSmallExport(function()
    local W = T.mocks.LibStub("LibKa0s-Widgets-1.0")
    local savedHide, savedShown = W.FadeHide, W.FadeShown
    local f = NS.Export:Open({ allData = function() return rowsOf(40) end })
    NS.Export.__showCopy("before")
    click(f)
    assertTrue(preparing(), "no build is under way")
    -- A fade-out under way: logically hidden, the real Hide (and OnHide) still to come.
    local fading = {}
    W.FadeHide = function(frame) fading[frame] = true; return true end
    W.FadeShown = function(frame) if fading[frame] then return false end return savedShown(frame) end
    local ok, err = pcall(function()
      f.closeButton:GetScript("OnClick")(f.closeButton)
      for _ = 1, 40 do exportFrame() end
    end)
    W.FadeHide, W.FadeShown = savedHide, savedShown
    if not ok then error(err, 0) end
    assertEqual(NS.Export.__copyWindow:GetText(), "before", "the copy window opened for a closed dialog")
  end)
end)

-- ── The marker strip and the two scales (BL-171, LibKa0s#167 and #171) ─────────────────────────

-- An isolated addon with its export dialog built, and the dialog's scale recorded: the mock's
-- SetScale stores nothing.
local function scaledDialog()
  local ns = loadEnv(true)
  ns.Util.RegisterFadeConfig()   -- addon:OnInitialize's: where the library reads settings.toolScale
  local f = ns.Export:Open({})
  f:Hide()
  local scale = 1
  f.SetScale = function(_, s) scale = s end
  f.GetScale = function() return scale end
  return ns, f, function() return math.floor(scale * 1000 + 0.5) / 1000 end
end

test("Export modal: its scale is Tool window scale times Master scale, live, through a lock", function()
  -- red under: onShow or Util.ApplyMasterChrome writing the Master scale alone over the product
  local ns, f, scale = scaledDialog()
  ns.Schema:Set("settings.windowScale", 1.2)
  ns.Schema:Set("settings.toolScale", 1.5)
  ns.Export:Open({})
  assertEqual(scale(), 1.8)
  local movable = nil
  f.SetMovable = function(_, on) movable = on end
  ns.Schema:Set("settings.locked", true)
  assertEqual(scale(), 1.8, "Lock frame leaves the scale alone")
  assertEqual(movable, false, "and still locks the dialog")
  ns.Schema:Set("settings.windowScale", 1)
  assertEqual(scale(), 1.5, "a Master scale change reaches the open dialog at once")
end)

test("Export modal: at a Tool window scale of 1 it opens at the Master scale, as before", function()
  local ns, _, scale = scaledDialog()
  ns.Schema:Set("settings.windowScale", 1.2)
  ns.Export:Open({})
  assertEqual(scale(), 1.2)
end)

test("Export modal: a profile change re-reads both scales", function()
  -- red under: applyProfileEffects refreshing the persistent windows only
  local ns, _, scale = scaledDialog()
  ns.Export:Open({})
  local s = ns.db.profile.settings
  s.windowScale, s.toolScale = 1.2, 1.5
  ns.OnProfileEvent("OnProfileChanged", ns.db, "Default")
  assertEqual(scale(), 1.8)
end)

local function shownStrip(f, kind)
  local strip = f.__markers and f.__markers[kind]
  return strip and strip:IsShown() and strip or nil
end

test("Export modal: test mode puts the amber strip under the title, and its end takes it away", function()
  -- red under: no `marker` in the descriptor, or no refresh when the dataset changes
  local ns = loadEnv(true)
  local f = ns.Export:Open({})
  local bare = f:GetHeight()
  assertTrue(shownStrip(f, "test") == nil and shownStrip(f, "sim") == nil, "live rows wear no strip")
  assertTrue(ns.LedgerTable:SetTestMode(true), "test mode did not start")
  local strip = shownStrip(f, "test")
  assertTrue(strip ~= nil, "the open dialog gains the strip")
  assertEqual(f:GetHeight(), bare + 18)
  ns.LedgerTable:SetTestMode(false)
  assertTrue(shownStrip(f, "test") == nil)
  assertEqual(f:GetHeight(), bare, "and the dialog is as short as it was")
end)

test("Export modal: a simulation's rows put the cyan strip up", function()
  local ns = loadEnv(true)
  ns.State.simLog = {}
  local f = ns.Export:Open({})
  assertTrue(shownStrip(f, "sim") ~= nil)
  assertTrue(shownStrip(f, "test") == nil)
  ns.State.simLog = nil
  ns.Browser:OnDatasetChanged()
  assertTrue(shownStrip(f, "sim") == nil)
end)

test("Export:RefreshMode builds nothing when no dialog was ever opened", function()
  local ns = loadEnv(true)
  ns.LedgerTable:SetTestMode(true)
  assertTrue(ns.Export:GetWindow() == nil)
end)

test("Export: the CSV of sample rows carries no marker line", function()
  -- The marker is the window's, never the text's.
  local ns = loadEnv(true)
  local rows = { e(), e({ quantity = 3 }) }
  local live = ns.Export:CSV(rows)
  ns.LedgerTable:SetTestMode(true)
  assertEqual(ns.Export:CSV(rows), live)
end)
