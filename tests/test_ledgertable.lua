local T = _G.BL_TEST
local NS = T.NS
local mocks = T.mocks
local assertEqual, assertTrue, assertFalse = T.assertEqual, T.assertTrue, T.assertFalse
-- Stood up first (tests/run.lua's T.upFirst): the row menu's Delete repaints through the Browser's
-- LedgerChanged subscription, which only NS.StandUp wires.
local test = T.upFirst(T.test)

local LT = NS.LedgerTable
local NOW = 1770000000

-- A `field = nil` override is invisible to pairs(), so clearing a field needs an explicit sentinel.
local NIL = {}

local function e(over)
  local x = {
    ts = NOW, char = "Mock-Realm", classFile = "MAGE",
    kind = "ITEM", direction = "DEPOSIT", store = "BANK",
    itemID = 2589, itemName = "Linen Cloth", quality = 1,
    itemType = "Tradegoods", quantity = 10,
  }
  for k, v in pairs(over or {}) do x[k] = (v ~= NIL) and v or nil end
  return x
end

-- ── Cell rendering ─────────────────────────────────────────────────────────────

test("LedgerTable:CellText renders the direction as a human label", function()
  assertEqual(LT:CellText("direction", e()), "Deposit")
  assertEqual(LT:CellText("direction", e({ direction = "WITHDRAW" })), "Withdraw")
end)

test("LedgerTable:Column exposes the spec behind a key, and nil for an unknown one", function()
  local col = LT:Column("item")
  assertTrue(col ~= nil, "the Item column must be reachable")
  assertEqual(col.key, "item")
  assertTrue(col.flex == true, "Item is the flex column the session window also relies on")
  assertEqual(LT:Column("nosuchcolumn"), nil)
end)

test("LedgerTable:PaintCell writes the column's text into the cell", function()
  -- A minimal FontString stand-in: PaintCell is the ONE place both windows set text and color, so
  -- it must be callable against any FontString, not just a pooled History row's.
  local calls = {}
  local fs = {
    SetText = function(_, v) calls.text = v end,
    SetTextColor = function(_, r, g, b) calls.rgb = { r, g, b } end,
  }
  LT:PaintCell(fs, "store", e())
  assertEqual(calls.text, "Character Bank")
  assertEqual(calls.rgb[1], 1.00, "the Character Bank keeps its gold from the shared palette")
end)

test("LedgerTable:PaintCell drives the direction glyph only for the Direction column", function()
  local glyph = { shown = nil, text = nil,
    SetText = function(self, v) self.text = v end,
    SetTextColor = function() end,
    SetShown = function(self, v) self.shown = v end }
  local fs = { SetText = function() end, SetTextColor = function() end }
  LT:PaintCell(fs, "direction", e({ direction = "WITHDRAW" }), glyph)
  assertEqual(glyph.text, "\226\150\178", "a withdrawal draws the up arrow")
  assertTrue(glyph.shown, "and the glyph is shown")
  -- Passing a glyph for any other column must leave it alone.
  glyph.text = "untouched"
  LT:PaintCell(fs, "store", e(), glyph)
  assertEqual(glyph.text, "untouched")
end)

test("LedgerTable:PaintCell is a safe no-op for a missing cell or column", function()
  LT:PaintCell(nil, "store", e())
  LT:PaintCell({ SetText = function() end, SetTextColor = function() end }, "nosuchcolumn", e())
  assertTrue(true, "neither call may raise")
end)

test("LedgerTable:CellText renders the store as a human label", function()
  assertEqual(LT:CellText("store", e()), "Character Bank")
  assertEqual(LT:CellText("store", e({ store = "GUILD_BANK" })), "Guild Bank")
end)

test("LedgerTable:CellText labels a Warband Bank row (Retail)", function()
  assertEqual(LT:CellText("store", e({ store = "WARBAND_BANK" })), "Warband Bank")
end, T.WARBAND_ONLY)

test("LedgerTable:CellText falls back to 'Item <id>' for an uncached item", function()
  assertEqual(LT:CellText("item", e({ itemName = NIL, itemID = 12345 })), "Item 12345")
end)

test("LedgerTable:CellText shows a gold row's amount as money in the Qty column", function()
  -- There is no Value column: a gold movement's amount IS its quantity, formatted as money so a
  -- "50000" can never read as 50,000 items.
  assertEqual(LT:CellText("qty", e({ kind = "MONEY", quantity = 50000 })), "5g")
end)

test("LedgerTable:CellText shows the stack size for an item row", function()
  assertEqual(LT:CellText("qty", e({ quantity = 7 })), "7")
end)

test("LedgerTable:CellText renders the quality label, and blank when unknown", function()
  assertEqual(LT:CellText("quality", e({ quality = 4 })), "Epic")
  assertEqual(LT:CellText("quality", e({ quality = NIL })), "")
end)

test("LedgerTable:CellText shows a dash for a gold row's quality", function()
  assertEqual(LT:CellText("quality", e({ kind = "MONEY", quality = NIL })), "\226\128\148")
end)

test("LedgerTable:CellText renders the item type and sub-type, and blank when unknown", function()
  assertEqual(LT:CellText("type", e()), "Tradegoods")
  assertEqual(LT:CellText("subtype", e({ itemSubType = "Cloth" })), "Cloth")
  assertEqual(LT:CellText("subtype", e({ itemSubType = NIL })), "")
end)

test("LedgerTable:CellText types a gold row as Gold on both type columns", function()
  assertEqual(LT:CellText("type", e({ kind = "MONEY", itemType = NIL })), "Gold")
  assertEqual(LT:CellText("subtype", e({ kind = "MONEY", itemSubType = NIL })), "Gold")
end)

test("LedgerTable:CellText returns empty for an unknown column key", function()
  assertEqual(LT:CellText("nonesuch", e()), "")
end)

-- ── Sorting ────────────────────────────────────────────────────────────────────

local function withSort(key, asc, fn)
  local sk, sa = LT.sortKey, LT.sortAsc
  LT.sortKey, LT.sortAsc = key, asc
  local ok, err = pcall(fn)
  LT.sortKey, LT.sortAsc = sk, sa
  if not ok then error(err, 0) end
end

test("LedgerTable:SortEntries orders by the active column", function()
  local list = { e({ ts = NOW - 100 }), e({ ts = NOW }), e({ ts = NOW - 50 }) }
  withSort("date", false, function()
    local out = LT:SortEntries(list)
    assertEqual(out[1].ts, NOW, "newest first when descending")
    assertEqual(out[3].ts, NOW - 100)
  end)
end)

test("LedgerTable:SortEntries honors the ascending direction", function()
  local list = { e({ ts = NOW }), e({ ts = NOW - 100 }) }
  withSort("date", true, function()
    assertEqual(LT:SortEntries(list)[1].ts, NOW - 100)
  end)
end)

test("LedgerTable:SortEntries is stable across equal keys", function()
  -- Lua 5.1's table.sort is not stable, so equal keys must tiebreak on the original index or the
  -- table visibly reshuffles rows that should not move.
  local list = { e({ itemName = "A" }), e({ itemName = "B" }), e({ itemName = "C" }) }
  withSort("date", false, function()
    local out = LT:SortEntries(list)
    assertEqual(out[1].itemName, "A")
    assertEqual(out[2].itemName, "B")
    assertEqual(out[3].itemName, "C")
  end)
end)

test("LedgerTable:SortEntries never mutates the array it is given", function()
  local list = { e({ ts = NOW - 100 }), e({ ts = NOW }) }
  withSort("date", false, function()
    LT:SortEntries(list)
    assertEqual(list[1].ts, NOW - 100, "the caller's order is untouched")
  end)
end)

test("LedgerTable:SortEntries sorts the Qty column on what the cell shows", function()
  -- A gold row's quantity is its copper amount — the same number the Qty cell formats as money.
  local list = { e({ quantity = 1 }), e({ kind = "MONEY", quantity = 99999 }) }
  withSort("qty", false, function()
    assertEqual(LT:SortEntries(list)[1].kind, "MONEY")
  end)
end)

-- ── Grouping ───────────────────────────────────────────────────────────────────

local function withGroup(mode, fn)
  local g, c = LT.groupBy, LT.collapsed
  LT.groupBy, LT.collapsed = mode, {}
  local ok, err = pcall(fn)
  LT.groupBy, LT.collapsed = g, c
  if not ok then error(err, 0) end
end

test("LedgerTable:GroupEntries with no grouping emits one row item each", function()
  withGroup("none", function()
    local list = LT:GroupEntries({ e(), e() })
    assertEqual(#list, 2)
    assertEqual(list[1].kind, "row")
  end)
end)

test("LedgerTable:GroupEntries inserts a header per group, with a count", function()
  withGroup("store", function()
    local list = LT:GroupEntries({ e(), e({ store = "GUILD_BANK" }), e() })
    -- 2 headers + 3 rows
    assertEqual(#list, 5)
    local headers = 0
    for _, item in ipairs(list) do if item.kind == "header" then headers = headers + 1 end end
    assertEqual(headers, 2)
  end)
end)

test("LedgerTable:GroupEntries labels a header with its column prefix and value", function()
  withGroup("store", function()
    local list = LT:GroupEntries({ e() })
    assertEqual(list[1].label, "Store: Character Bank")
    assertEqual(list[1].count, 1)
  end)
end)

test("LedgerTable:GroupEntries emits only the header for a collapsed group", function()
  withGroup("store", function()
    local list = LT:GroupEntries({ e(), e() })
    local key = list[1].key
    LT.collapsed[key] = true
    local collapsedList = LT:GroupEntries({ e(), e() })
    assertEqual(#collapsedList, 1, "just the header")
    assertEqual(collapsedList[1].collapsed, true)
  end)
end)

test("LedgerTable:GroupEntries namespaces group keys by mode, so they cannot collide", function()
  withGroup("store", function()
    local storeKey = LT:GroupEntries({ e() })[1].key
    LT.groupBy = "direction"
    local dirKey = LT:GroupEntries({ e() })[1].key
    assertTrue(storeKey ~= dirKey, "different modes produce different keys")
  end)
end)

test("LedgerTable:GroupEntries groups gold and items apart under 'kind'", function()
  withGroup("kind", function()
    local list = LT:GroupEntries({ e(), e({ kind = "MONEY" }) })
    assertEqual(#list, 4)   -- 2 headers + 2 rows
    -- 'kind' is the Item/Gold split; the Type prefix belongs to the Type column's own grouping.
    -- 'kind' maps to no table column, so its groups order by label: Gold before Item.
    assertEqual(list[1].label, "Item/Gold: Gold")
    assertEqual(list[3].label, "Item/Gold: Item")
  end)
end)

test("LedgerTable:GroupEntries groups by item type and sub-type", function()
  withGroup("type", function()
    local list = LT:GroupEntries({ e(), e({ itemType = "Consumable" }) })
    assertEqual(#list, 4)
    assertEqual(list[1].label, "Type: Consumable", "groups sort by label ascending")
  end)
  withGroup("subtype", function()
    local list = LT:GroupEntries({ e({ itemSubType = "Cloth" }), e({ itemSubType = "Herb" }) })
    assertEqual(#list, 4)
    assertEqual(list[1].label, "Sub-type: Cloth")
  end)
end)

test("LedgerTable:GroupEntries gathers gold under Gold when grouping by type", function()
  withGroup("type", function()
    local list = LT:GroupEntries({ e({ kind = "MONEY" }), e({ kind = "MONEY" }) })
    assertEqual(#list, 3)   -- one header + two rows
    assertEqual(list[1].label, "Type: Gold")
  end)
end)

test("LedgerTable:GroupEntries labels an untyped item group Unknown", function()
  withGroup("type", function()
    assertEqual(LT:GroupEntries({ e({ itemType = NIL }) })[1].label, "Type: Unknown")
  end)
end)

-- "Type & SubType" (P9): one group per type + sub-type pair, ordered by type then sub-type.
local function typesubLabels(list)
  local out = {}
  for _, item in ipairs(list) do
    if item.kind == "header" then out[#out + 1] = item.label end
  end
  return table.concat(out, " | ")
end

test("LedgerTable:GroupEntries 'typesub' orders by type then sub-type, bare type first", function()
  withGroup("typesub", function()
    local list = LT:GroupEntries({
      e({ itemType = "Armor Kit", itemSubType = "Leather" }),
      e({ itemType = "Armor", itemSubType = "Leather" }),
      e({ kind = "MONEY" }),
      e({ itemType = NIL }),
      e({ itemType = "Armor", itemSubType = "cloth" }),
      e({ itemType = "Armor" }),
    })
    -- "Armor · cloth" sits beside "Armor" rather than after "Armor Kit", and the sub-type compares
    -- case-insensitively ("cloth" before "Leather").
    assertEqual(typesubLabels(list),
      "Type: Armor | Type: Armor \194\183 cloth | Type: Armor \194\183 Leather"
      .. " | Type: Armor Kit \194\183 Leather | Type: Gold | Type: Unknown")
  end)
end)

test("LedgerTable:GroupEntries 'typesub' reads a missing or blank sub-type as the bare type", function()
  withGroup("typesub", function()
    local list = LT:GroupEntries({ e({ itemType = "Armor", itemSubType = "" }),
                                   e({ itemType = "Armor" }) })
    assertEqual(#list, 3, "blank and absent sub-types share one group")
    assertEqual(list[1].label, "Type: Armor", "no trailing separator")
    assertEqual(list[1].count, 2)
  end)
end)

test("LedgerTable:GroupEntries 'typesub' groups gold as plain Gold, never 'Gold · Gold'", function()
  withGroup("typesub", function()
    local list = LT:GroupEntries({ e({ kind = "MONEY" }), e({ kind = "MONEY" }) })
    assertEqual(#list, 3)
    assertEqual(list[1].label, "Type: Gold")
  end)
end)

test("LedgerTable:GroupEntries 'typesub' keys are namespaced apart from the Type grouping", function()
  withGroup("typesub", function()
    local key = LT:GroupEntries({ e({ itemType = "Armor", itemSubType = "Cloth" }) })[1].key
    assertEqual(key, "typesub\001Armor\001Cloth")
    LT.groupBy = "type"
    local typeKey = LT:GroupEntries({ e({ itemType = "Armor", itemSubType = "Cloth" }) })[1].key
    assertTrue(key ~= typeKey, "the two modes cannot share a collapsed-state key")
  end)
end)

test("LedgerTable:GroupEntries 'typesub' group order flips with groupAsc", function()
  withGroup("typesub", function()
    local saved = LT.groupAsc
    LT.groupAsc = false
    local list = LT:GroupEntries({ e({ itemType = "Armor" }),
                                   e({ itemType = "Armor", itemSubType = "Cloth" }) })
    LT.groupAsc = saved
    assertEqual(typesubLabels(list), "Type: Armor \194\183 Cloth | Type: Armor")
  end)
end)

-- Characterization for the GroupEntries comparator hoist (BL-R-01 / BL-A-02): the group order the
-- inline closure produced, pinned before the comparators moved to module scope. Two typesub groups
-- whose raw values differ only in case share a sort key (the lowercased raw) and are split by the
-- namespaced key, ascending, in BOTH directions.
local function typesubTieEntries()
  return { e({ itemType = "armor", itemSubType = "cloth" }),
           e({ itemType = "Weapon" }),
           e({ itemType = "Armor", itemSubType = "Cloth" }) }
end

test("LedgerTable:GroupEntries 'typesub' ascending breaks a sort-key tie on the key", function()
  -- red under: a tie-break that falls back to first-seen order, or compares the keys descending.
  withGroup("typesub", function()
    local saved = LT.groupAsc
    LT.groupAsc = true
    local list = LT:GroupEntries(typesubTieEntries())
    LT.groupAsc = saved
    assertEqual(typesubLabels(list),
      "Type: Armor \194\183 Cloth | Type: armor \194\183 cloth | Type: Weapon")
  end)
end)

test("LedgerTable:GroupEntries 'typesub' descending still breaks a sort-key tie key-ascending",
function()
  -- red under: a descending comparator that flips the tie-break too, or ignores groupAsc = false.
  withGroup("typesub", function()
    local saved = LT.groupAsc
    LT.groupAsc = false
    local list = LT:GroupEntries(typesubTieEntries())
    LT.groupAsc = saved
    assertEqual(typesubLabels(list),
      "Type: Weapon | Type: Armor \194\183 Cloth | Type: armor \194\183 cloth")
  end)
end)

test("LedgerTable:GroupEntries orders a column-backed grouping by the column's sortFn", function()
  -- The Character column sorts case-insensitively; the raw labels would put "Bob" before "alice".
  -- red under: a sort key that prefers the arm's group order or the label over the column's sortFn.
  withGroup("char", function()
    local saved = LT.groupAsc
    LT.groupAsc = true
    local asc = LT:GroupEntries({ e({ char = "Bob-Realm" }), e({ char = "alice-Realm" }) })
    LT.groupAsc = false
    local desc = LT:GroupEntries({ e({ char = "alice-Realm" }), e({ char = "Bob-Realm" }) })
    LT.groupAsc = saved
    assertEqual(typesubLabels(asc), "Character: alice-Realm | Character: Bob-Realm")
    assertEqual(typesubLabels(desc), "Character: Bob-Realm | Character: alice-Realm")
  end)
end)

test("LedgerTable:GroupEntries orders quality groups Poor to Legendary", function()
  withGroup("quality", function()
    local list = LT:GroupEntries({ e({ quality = 4 }), e({ quality = 1 }) })
    assertEqual(list[1].label, "Quality: Common", "quality sorts by id, not alphabetically")
    assertEqual(list[3].label, "Quality: Epic")
  end)
end)

test("LedgerTable:GroupEntries puts gold in its own quality group", function()
  -- Gold has no quality at all; folding it into Poor would misreport it.
  withGroup("quality", function()
    local list = LT:GroupEntries({ e({ kind = "MONEY", quality = NIL }), e({ quality = 0 }) })
    assertEqual(list[1].label, "Quality: None")
  end)
end)

-- The group KEY is what the collapsed-state map in SavedVariables is keyed on, so it is a storage
-- contract: change its shape and every user's collapsed groups silently reset. This case pins the
-- exact (key, label) pair every mode produces, including the unknown-mode fallback — the header item
-- is the only place both halves surface together.
test("LedgerTable:GroupEntries emits the exact key and label for every group mode", function()
  local cases = {
    { mode = "store",      entry = {},                       key = "store\001BANK",
      label = "Store: Character Bank" },
    { mode = "direction",  entry = {},                       key = "direction\001DEPOSIT",
      label = "Direction: Deposit" },
    { mode = "kind",       entry = {},                       key = "kind\001ITEM",
      label = "Item/Gold: Item" },
    { mode = "type",       entry = {},                       key = "type\001Tradegoods",
      label = "Type: Tradegoods" },
    { mode = "subtype",    entry = { itemSubType = "Cloth" }, key = "subtype\001Cloth",
      label = "Sub-type: Cloth" },
    { mode = "typesub",    entry = { itemSubType = "Cloth" }, key = "typesub\001Tradegoods\001Cloth",
      label = "Type: Tradegoods \194\183 Cloth" },
    { mode = "quality",    entry = {},                       key = "quality\0011",
      label = "Quality: Common" },
    { mode = "char",       entry = {},                       key = "char\001Mock-Realm",
      label = "Character: Mock-Realm" },
    -- The key stays ISO so it is stable and unique per calendar day; the label matches the Date column.
    -- os.date, because the mock's `date` global is injected into the ADDON's environment, not this one.
    { mode = "day",        entry = {},                       key = "day\001" .. os.date("%Y-%m-%d", NOW),
      label = "Day: " .. NS.Util.FormatDate(NOW) },
    -- An unrecognized mode falls back to "?" on both halves rather than to nil.
    { mode = "nosuchmode", entry = {},                       key = "nosuchmode\001?",
      label = "?: ?" },
  }
  for _, c in ipairs(cases) do
    withGroup(c.mode, function()
      local header = LT:GroupEntries({ e(c.entry) })[1]
      assertEqual(header.key, c.key, c.mode .. " key")
      assertEqual(header.label, c.label, c.mode .. " label")
    end)
  end
end)

test("LedgerTable:GroupEntries by Day asks date() about the days, not twice a row", function()
  -- PL-R-BankLedger item 1: the Day arm called FormatDate and date("%Y-%m-%d") per row (the audit's
  -- rank 4, 44 ms at 5,000 rows). The day clock reads the offset once per UTC day block.
  -- Dies under: the per-row date() pair back in GROUP_OF.day.
  local saved, calls = mocks.date, 0
  mocks.date = function(...) calls = calls + 1 return saved(...) end
  local rows = {}
  for i = 1, 400 do rows[i] = e({ ts = NOW - i * 1800 }) end   -- 400 rows over about 8 days
  local ok, list = pcall(function()
    local out
    withGroup("day", function() out = LT:GroupEntries(rows) end)
    return out
  end)
  mocks.date = saved
  assertTrue(ok, tostring(list))
  assertTrue(calls <= 2 * 10 + 2 * 10, "grouping 400 rows by Day asked date() " .. calls .. " times")
  -- And the groups are the calendar days date() names, labeled as the Date column labels them.
  for _, item in ipairs(list) do
    if item.kind == "header" then
      local first
      for _, r in ipairs(rows) do
        if "day\001" .. os.date("%Y-%m-%d", r.ts) == item.key then first = r break end
      end
      assertTrue(first ~= nil, "a Day group no row belongs to: " .. item.key)
      assertEqual(item.label, "Day: " .. NS.Util.FormatDate(first.ts))
    end
  end
end)

test("LedgerTable:GroupEntries defaults a missing group value rather than dropping the entry",
function()
  local cases = {
    { mode = "store",   entry = { store = NIL },    key = "store\001?",
      label = "Store: Unknown" },
    { mode = "char",    entry = { char = NIL },     key = "char\001Unknown",
      label = "Character: Unknown" },
    -- Gold has no quality, and gets its own group rather than falling into Poor.
    { mode = "quality", entry = { quality = NIL },  key = "quality\001none",
      label = "Quality: None" },
    { mode = "type",    entry = { itemType = NIL }, key = "type\001Unknown",
      label = "Type: Unknown" },
    { mode = "subtype", entry = {},                 key = "subtype\001Unknown",
      label = "Sub-type: Unknown" },
    { mode = "typesub", entry = { itemType = NIL }, key = "typesub\001Unknown",
      label = "Type: Unknown" },
  }
  for _, c in ipairs(cases) do
    withGroup(c.mode, function()
      local header = LT:GroupEntries({ e(c.entry) })[1]
      assertEqual(header.key, c.key, c.mode .. " key")
      assertEqual(header.label, c.label, c.mode .. " label")
    end)
  end
end)

-- ── Test dataset (test-mode) ───────────────────────────────────────────────────

test("LedgerTable:BuildTestData produces a non-trivial sample ledger", function()
  local data = LT:BuildTestData()
  assertTrue(#data > 150, "enough rows for the charts to look real, got " .. #data)
end)

test("LedgerTable:BuildTestData is deterministic across runs", function()
  -- A fixed-seed PRNG, never math.random: the tests below could not assert on the data otherwise.
  local a, b = LT:BuildTestData(), LT:BuildTestData()
  assertEqual(#a, #b)
  assertEqual(a[1].itemID, b[1].itemID)
  assertEqual(a[#a].quantity, b[#b].quantity)
end)

-- The client's stores a movement can target: the display order without BAGS (the Warband Bank is
-- Retail's alone, C.FEATURE.warbandBank).
local function clientStores()
  local out = {}
  for _, s in ipairs(NS.Constants.StoreOrder) do if s ~= "BAGS" then out[#out + 1] = s end end
  return out
end

test("LedgerTable:BuildTestData covers every store the client has", function()
  local seen = {}
  for _, x in ipairs(LT:BuildTestData()) do seen[x.store] = true end
  for _, store in ipairs(clientStores()) do
    assertTrue(seen[store], store .. " is missing from the test data")
  end
  assertEqual(seen.WARBAND_BANK == true, NS.Constants.FEATURE.warbandBank,
    "Warband Bank rows on Retail, none on WoW Forever")
end)

test("LedgerTable:BuildTestData covers both directions and both kinds", function()
  local dirs, kinds = {}, {}
  for _, x in ipairs(LT:BuildTestData()) do dirs[x.direction] = true; kinds[x.kind] = true end
  assertTrue(dirs.DEPOSIT and dirs.WITHDRAW, "both directions")
  assertTrue(kinds.ITEM and kinds.MONEY, "items and gold")
end)

test("LedgerTable:BuildTestData only puts gold where gold can live", function()
  for _, x in ipairs(LT:BuildTestData()) do
    if x.kind == "MONEY" then
      assertTrue(NS.Ledger.MONEY_STORES[x.store], x.store .. " has no gold slot")
    end
  end
end)

test("LedgerTable:BuildTestData stamps the guild name only on guild-bank rows", function()
  for _, x in ipairs(LT:BuildTestData()) do
    if x.store == "GUILD_BANK" then assertTrue(x.guild ~= nil)
    else assertEqual(x.guild, nil) end
  end
end)

test("LedgerTable.RenderSummary is one line carrying the render's shape", function()
  local line = LT.RenderSummary(12, 400, 2, "store", "date", false)
  assertTrue(line:find("12/400", 1, true) ~= nil, "the shown/total counts")
  assertTrue(line:find("group=store", 1, true) ~= nil)
  assertTrue(line:find("sort=date desc", 1, true) ~= nil)
  assertTrue(line:find("filters=2", 1, true) ~= nil)
end)

test("LedgerTable:MinFrameWidth is wide enough for every column", function()
  assertTrue(LT:MinFrameWidth() > 800, "got " .. LT:MinFrameWidth())
end)

-- ── Test-mode dataset coverage ─────────────────────────────────────────────────
-- The generator is deterministic (fixed-seed Park-Miller LCG, never math.random), so these
-- assertions are stable. The coverage seed pass is what guarantees them regardless of the dice.

local function testData() return NS.LedgerTable:BuildTestData() end

test("BuildTestData is byte-identical across two builds", function()
  local a, b = testData(), testData()
  assertEqual(#a, #b)
  for i = 1, #a do
    assertEqual(a[i].itemID, b[i].itemID, "entry " .. i .. " itemID")
    assertEqual(a[i].store, b[i].store, "entry " .. i .. " store")
    assertEqual(a[i].quantity, b[i].quantity, "entry " .. i .. " quantity")
  end
end)

test("BuildTestData covers every store and both directions", function()
  local stores, dirs = {}, {}
  for _, entry in ipairs(testData()) do
    stores[entry.store] = true
    dirs[entry.direction] = true
  end
  for _, s in ipairs(clientStores()) do
    assertTrue(stores[s], "store " .. s .. " must appear")
  end
  assertTrue(dirs.DEPOSIT and dirs.WITHDRAW, "both directions must appear")
end)

test("BuildTestData covers every item quality 0-5", function()
  local seen = {}
  for _, entry in ipairs(testData()) do
    if entry.kind == "ITEM" then seen[entry.quality] = true end
  end
  for q = 0, 5 do assertTrue(seen[q], "quality " .. q .. " must appear") end
end)

test("BuildTestData spans more than 14 days", function()
  local first, last
  for _, entry in ipairs(testData()) do
    if not first or entry.ts < first then first = entry.ts end
    if not last or entry.ts > last then last = entry.ts end
  end
  assertTrue((last - first) > 14 * 86400, "the span must exceed a fortnight")
end)

test("BuildTestData spreads across many characters and zones", function()
  local chars, zones = {}, {}
  local nc, nz = 0, 0
  for _, entry in ipairs(testData()) do
    if entry.char and not chars[entry.char] then chars[entry.char] = true; nc = nc + 1 end
    if entry.zone and not zones[entry.zone] then zones[entry.zone] = true; nz = nz + 1 end
  end
  assertTrue(nc >= 8, "at least 8 characters, got " .. nc)
  assertTrue(nz >= 6, "at least 6 zones, got " .. nz)
end)

test("BuildTestData never carries vendor value", function()
  for _, entry in ipairs(testData()) do
    assertEqual(entry.vendorPrice, nil)
  end
end)

test("LedgerTable:ToggleTestMode publishes and clears the dataset", function()
  assertTrue(NS.LedgerTable:ToggleTestMode(), "first toggle turns it on")
  assertTrue(NS.State.testRecords ~= nil, "the dataset is published to State")
  assertFalse(NS.LedgerTable:ToggleTestMode(), "second toggle turns it off")
  assertEqual(NS.State.testRecords, nil)
end)

test("LedgerTable:SetTestMode sets a value rather than flipping one, and a stop opens nothing", function()
  -- The one path the Master controls checkbox, `/bl test` and the combat ending share. A stop must
  -- not open the ledger window: combat ends test mode, and a window popping up on the pull is the
  -- behavior options-ui-§2 refuses.
  local savedLockdown = mocks.InCombatLockdown
  mocks.InCombatLockdown = function() return false end
  local ok, err = pcall(function()
    assertTrue(NS.LedgerTable:SetTestMode(true), "on")
    local first = NS.State.testRecords
    assertTrue(NS.LedgerTable:SetTestMode(true), "on again is still on")
    assertTrue(NS.State.testRecords == first, "a second start rebuilt the dataset")
    NS.Browser:Hide()
    assertFalse(NS.LedgerTable:SetTestMode(false), "off")
    assertFalse(NS.LedgerTable:SetTestMode(false), "off again is still off")
    local f = NS.Browser:GetWindow()
    assertFalse(f ~= nil and f:IsShown(), "stopping test mode opened the ledger window")
  end)
  NS.State.testRecords = nil
  mocks.InCombatLockdown = savedLockdown
  if not ok then error(err, 0) end
end)

-- ── Test mode is a read-only sandbox ───────────────────────────────────────────
-- The sample rows live only in State (real item ids of the client since TS-1, synthetic 190001+
-- before). Any menu action that WRITES would cross out of the sandbox: blacklisting one puts a
-- sample's id into the real, persisted capture filter, and Delete matches nothing in real storage while still firing LedgerChanged.

-- Build the menu under a given test-mode state and put State back BEFORE asserting. State.testRecords
-- is global to the suite, so a failed assertion left mid-test would otherwise leak test mode into
-- every later file (Insights and Export both resolve their data through it).
local function menuByLabel(entry, testMode)
  local saved = NS.State.testRecords
  NS.State.testRecords = testMode and { { kind = "ITEM" } } or nil
  local ok, items = pcall(function() return NS.LedgerTable:RowMenuItems(entry) end)
  NS.State.testRecords = saved
  if not ok then error(items, 0) end
  local out = {}
  for _, item in ipairs(items) do
    -- Labels carry color escapes; key on the visible text.
    out[(item.label:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))] = item
  end
  return out
end

test("LedgerTable:IsTestMode is derived from the published dataset, not a second flag", function()
  -- One stored fact means the two can never disagree.
  local saved = NS.State.testRecords
  NS.State.testRecords = nil
  local whenClear = NS.LedgerTable:IsTestMode()
  NS.State.testRecords = { { kind = "ITEM" } }
  local whenSet = NS.LedgerTable:IsTestMode()
  NS.State.testRecords = saved
  assertFalse(whenClear)
  assertTrue(whenSet)
end)

test("LedgerTable row menu offers the mutating actions on a real row", function()
  local m = menuByLabel({ itemID = 2589, itemName = "Linen Cloth", itemLink = "|Hitem:2589|h" }, false)
  assertTrue(m["Blacklist item"].enabled, "blacklist is live")
  assertTrue(m["Whitelist item"].enabled)
  assertTrue(m["Delete"].enabled)
end)

test("LedgerTable row menu disables every mutating action in test mode", function()
  local m = menuByLabel({ itemID = 190001, itemName = "Sample", itemLink = "|Hitem:190001|h" }, true)
  assertFalse(m["Blacklist item"].enabled, "a synthetic id must never reach the real filter list")
  assertFalse(m["Whitelist item"].enabled)
  assertFalse(m["Delete"].enabled, "Delete matched nothing yet still broadcast LedgerChanged")
  assertTrue(m["Link to chat"].enabled, "linking mutates nothing, so it stays available")
end)

test("LedgerTable row menu disables every mutating action on a simulator dataset", function()
  -- DatasetKind() ~= "live" is the gate, so "sim" refuses exactly what "test" refuses.
  local saved = NS.State.simLog
  NS.State.simLog = { { kind = "ITEM", sim = true } }
  local ok, m = pcall(menuByLabel, { itemID = 2589, itemName = "Linen Cloth", itemLink = "|Hitem:2589|h" }, false)
  NS.State.simLog = saved
  if not ok then error(m, 0) end
  assertFalse(m["Blacklist item"].enabled, "a sim row must never reach the real filter list")
  assertFalse(m["Whitelist item"].enabled)
  assertFalse(m["Delete"].enabled, "a sim row is not in the saved ledger")
  assertTrue(m["Link to chat"].enabled)
end)

test("LedgerTable row menu still disables item actions on a money row", function()
  -- The pre-existing rule (no itemID, no item actions) must survive the test-mode gate.
  local m = menuByLabel({ kind = "MONEY", quantity = 5000 }, false)
  assertFalse(m["Blacklist item"].enabled)
  assertFalse(m["Link to chat"].enabled)
  assertTrue(m["Delete"].enabled, "a real money row is still deletable")
end)

test("LedgerTable row menu Delete repaints the History table once, through LedgerChanged", function()
  -- Database:Delete fires LEDGER_CHANGED and Browser:OnLedgerChanged repaints the table while History
  -- is the visible tab, which it always is while the row menu is open. A second, explicit Refresh in
  -- the menu entry painted the same rows twice (review F-006).
  local savedLockdown = mocks.InCombatLockdown
  mocks.InCombatLockdown = function() return false end
  local realRefresh = LT.Refresh
  local calls = 0
  local ok, err = pcall(function()
    NS.Browser:Show()
    NS.Browser:SelectTab("History")
    local m = menuByLabel({ itemID = 2589, itemName = "Linen Cloth", itemLink = "|Hitem:2589|h" }, false)
    LT.Refresh = function(...) calls = calls + 1; return realRefresh(...) end
    m["Delete"].fn()
  end)
  LT.Refresh = realRefresh
  NS.Browser:Hide()
  mocks.InCombatLockdown = savedLockdown
  if not ok then error(err, 0) end
  assertEqual(calls, 1, "a row delete repainted the History table more than once")
end)

-- ── The confirmation lines point at a page that exists (R3) ────────────────────
--
-- The Filters sub-page was deregistered when its two lists became General's Blacklist and Whitelist
-- tabs (settings/Panel.lua). These two chat lines are the only user-facing copy that names the
-- destination, and a stale one sends the player to a sidebar entry that is no longer there.

local function captureChat(fn)
  local out = {}
  local saved = mocks.DEFAULT_CHAT_FRAME.AddMessage
  mocks.DEFAULT_CHAT_FRAME.AddMessage = function(_, msg) out[#out + 1] = msg end
  local ok, err = pcall(fn)
  mocks.DEFAULT_CHAT_FRAME.AddMessage = saved
  if not ok then error(err, 0) end
  return table.concat(out, "\n")
end

--- Fire one row-menu entry with both filter lists restored afterwards, so the assertion cannot
--- leave a stray id in the persisted capture filter for a later file to trip over.
local function fireMenuItem(label, entry)
  local blacklist, whitelist = NS.Filters:Blacklist(), NS.Filters:Whitelist()
  local out = captureChat(function() menuByLabel(entry, false)[label].fn() end)
  NS.db.profile.blacklist, NS.db.profile.whitelist = blacklist, whitelist
  NS.Filters:_notify()
  return out
end

test("LedgerTable: the blacklist confirmation names the tab the list actually lives on", function()
  -- The route is three deep now: Filters is a TAB of General, and Blacklist a sub-tab of it. A line
  -- naming only the tab would leave the player on whichever list was last selected.
  -- The separator is ASCII ' > ' since item 020 (options-ui-§21's location strings).
  -- Dies under: restoring "Settings > Filters." — the deregistered PAGE, which is the
  -- same words one level short — the old triangle glyph, or pointing the blacklist line at the
  -- Whitelist sub-tab.
  local out = fireMenuItem("Blacklist item", { itemID = 2589, itemName = "Linen Cloth" })
  assertTrue(out:find("Settings > General > Filters > Blacklist.", 1, true) ~= nil,
    "blacklist line must route to General > Filters > Blacklist, got: " .. out)
  assertFalse(out:find("\226\150\184", 1, true) ~= nil, "the route still draws the triangle glyph")
  assertFalse(out:find("Settings > Filters", 1, true) ~= nil,
    "the Filters PAGE no longer exists; the tab is reached through General")
end)

test("LedgerTable: the whitelist confirmation names the tab the list actually lives on", function()
  -- Dies under: stopping at the Filters tab, or copying the blacklist wording.
  local out = fireMenuItem("Whitelist item", { itemID = 2589, itemName = "Linen Cloth" })
  assertTrue(out:find("Settings > General > Filters > Whitelist.", 1, true) ~= nil,
    "whitelist line must route to General > Filters > Whitelist, got: " .. out)
  assertFalse(out:find("Settings > Filters", 1, true) ~= nil,
    "the Filters PAGE no longer exists; the tab is reached through General")
end)

test("LedgerTable: blacklisting from the row menu prints one line naming the item and where to manage it", function()
  -- BL-17 (events-frames-taint-§8): the label and the route are separate printer arguments, not
  -- one pre-formatted string, so the bytes are the printer's space join. Pinned whole, both lists
  -- and the id fallback a row with no cached name falls back to.
  -- red under: the old `("blacklisted %s. Manage in ..."):format(label)` wording.
  local route = " \226\128\148 manage it in Settings > General > Filters > "
  assertEqual(fireMenuItem("Blacklist item", { itemID = 2589, itemName = "Linen Cloth" }),
    "|cff00ffff[BL]|r blacklisted Linen Cloth" .. route .. "Blacklist.")
  assertEqual(fireMenuItem("Whitelist item", { itemID = 2589, itemName = "Linen Cloth" }),
    "|cff00ffff[BL]|r whitelisted Linen Cloth" .. route .. "Whitelist.")
  assertEqual(fireMenuItem("Blacklist item", { itemID = 2589 }),
    "|cff00ffff[BL]|r blacklisted item 2589" .. route .. "Blacklist.")
end)

-- ── Cheaper sort and group (PL-R-BankLedger item 5: GC + CACHE) ────────────────
-- A sort decorated every row with a { r, i, k } table and lowered the item and type keys per row
-- per sort; a group fold re-grouped the whole list. These pin the cheaper shapes.

local function bigList(n)
  local list = {}
  for i = 1, n do
    list[i] = e({ ts = NOW - i, itemName = ("Item %04d"):format((i * 37) % n), quantity = i % 7 })
  end
  return list
end

test("LedgerTable:SortEntries builds no table per row", function()
  -- Dies under: the per-row { r = ..., i = ..., k = ... } decoration back in SortEntries.
  local list = bigList(4000)
  withSort("qty", true, function()
    LT:SortEntries(list)   -- warm the reused index arrays
    collectgarbage("collect")
    collectgarbage("stop")
    local kb0 = collectgarbage("count")
    local out = LT:SortEntries(list)
    local kb = collectgarbage("count") - kb0
    collectgarbage("restart")
    assertEqual(#out, 4000)
    -- The answer array itself is ~64 KB for 4,000 slots; a table per row added ~250 KB more.
    assertTrue(kb < 120, ("sorting 4,000 rows allocated %.0f KB"):format(kb))
  end)
end)

test("LedgerTable:SortEntries lowers a text key once per entry until the ledger moves", function()
  -- Dies under: the item column's sortFn (a :lower() per row) called on every sort.
  local list = bigList(300)
  local col
  for _, c in ipairs(LT.COLUMNS) do if c.key == "item" then col = c end end
  local real, calls = col.sortFn, 0
  col.sortFn = function(x) calls = calls + 1 return real(x) end
  local ok, err = pcall(function()
    withSort("item", true, function()
      LT:SortEntries(list)
      local first = calls
      LT:SortEntries(list)
      assertEqual(calls, first, "the second sort re-read every key")
      NS.Database:Touch()
      LT:SortEntries(list)
      assertEqual(calls, first * 2, "a moved ledger kept stale keys")
    end)
  end)
  col.sortFn = real
  if not ok then error(err, 0) end
end)

test("LedgerTable:GroupEntries folds a group without grouping the list again", function()
  -- Dies under: ToggleCollapse re-running the group pass over every row (the audit's T9).
  local list = bigList(200)
  withGroup("quality", function()
    local first = LT:GroupEntries(list)
    local real, groups = LT.BuildGroups, 0
    assertTrue(real ~= nil, "LT.BuildGroups is the group pass")
    LT.BuildGroups = function(...) groups = groups + 1 return real(...) end
    local ok, err = pcall(function()
      LT.collapsed[first[1].key] = true
      local folded = LT:GroupEntries(list)
      assertEqual(groups, 0, "the fold grouped the list again")
      assertEqual(folded[1].collapsed, true)
      assertTrue(#folded < #first, "the folded group's rows still show")
    end)
    LT.BuildGroups = real
    if not ok then error(err, 0) end
  end)
end)
