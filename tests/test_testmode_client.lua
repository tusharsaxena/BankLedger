-- tests/test_testmode_client.lua — test mode's seeds are per client (WoW Forever port design, the
-- per-client tables; clients-§5): modules/LedgerTable_TestMode.lua picks its class list, class
-- weights and zones ONCE at load, by the sample key core/SimSetup.lua seeded (NS.SAMPLE_CLIENT, from
-- ClientKey()). WoW Forever has the nine classic classes, so its row has no Evoker (a Warlock takes
-- the slot), and its zones are the classic capitals with the uiMapIDs the Forever client answers
-- (SkillMaster/defaults/Trainers_Forever.lua's precedent). Retail's dataset is pinned row for row
-- below. The pin moved for FB2-BL-01 (LibKa0s#104: the crowd characters' names, now the library's
-- seeded crowd) and once more for TS-1, TS-6 and TS-10 of docs/test-sim/2026-12-09/ together:
-- real per-client items (modules/SampleItems.lua), two gold rows near the cap, Retail's heirloom
-- and artifact rows, and every class the client has; and once for TS-1 of docs/test-sim/2026-12-30/,
-- the time of day read off the clock. Every case
-- runs on both kit profiles (`KA0S_KIT_CLIENT=forever lua tests/run.lua`).

local T = _G.BL_TEST
local NS = T.NS
local mocks = T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local LT = NS.LedgerTable
local FOREVER = NS.Compat.ClientKey() == "forever"

-- The classes WoW Forever has (the classic nine; DropWatcher/core/ClassDataForever.lua's list).
local FOREVER_CLASSES = {
  WARRIOR = true, PALADIN = true, HUNTER = true, ROGUE = true, PRIEST = true,
  SHAMAN = true, MAGE = true, WARLOCK = true, DRUID = true,
}

local function set(list)
  local out = {}
  for _, v in ipairs(list) do out[v] = true end
  return out
end

test("test mode: the seeds are a per-client table picked once by the sample key", function()
  local rows = LT.TEST_SEEDS_BY_CLIENT
  assertTrue(type(rows) == "table", "LT.TEST_SEEDS_BY_CLIENT")
  assertTrue(type(rows.retail) == "table" and type(rows.forever) == "table", "a row per client")
  assertTrue(LT.TEST_SEEDS == rows[NS.SAMPLE_CLIENT], "the seeds in force are not this client's row")
  assertEqual(NS.SAMPLE_CLIENT, FOREVER and "forever" or "retail")
end)

test("test mode: Retail's seed row has its thirteen classes and the modern capitals (TS-10)", function()
  local r = LT.TEST_SEEDS_BY_CLIENT.retail
  assertEqual(table.concat(r.classes, ","),
    "MAGE,PALADIN,ROGUE,PRIEST,DRUID,WARRIOR,SHAMAN,EVOKER,HUNTER,WARLOCK,DEATHKNIGHT,MONK,DEMONHUNTER")
  local zones = {}
  for _, z in ipairs(r.zones) do zones[#zones + 1] = z.name .. "=" .. z.mapID end
  assertEqual(table.concat(zones, ","),
    "Valdrakken=2112,Dornogal=2339,Orgrimmar=85,Stormwind City=84,Silvermoon City=110,Boralus=1161")
end)

test("test mode: WoW Forever's seed row has only the classic classes, no Evoker", function()
  local f = LT.TEST_SEEDS_BY_CLIENT.forever
  for _, cls in ipairs(f.classes) do
    assertTrue(FOREVER_CLASSES[cls], cls .. " is not a WoW Forever class")
  end
  for _, e in ipairs(f.classWeights) do
    assertTrue(FOREVER_CLASSES[e[1]], e[1] .. " is weighted but not a WoW Forever class")
  end
  assertTrue(not set(f.classes).EVOKER, "an Evoker on WoW Forever")
  assertEqual(#f.classes, 9, "every one of the classic nine (TS-10)")
end)

test("test mode: WoW Forever's zones are the classic capitals, none of Retail's", function()
  local f, r = LT.TEST_SEEDS_BY_CLIENT.forever, LT.TEST_SEEDS_BY_CLIENT.retail
  local retailIDs = {}
  for _, z in ipairs(r.zones) do retailIDs[z.mapID] = true end
  assertEqual(#f.zones, #r.zones)
  for _, z in ipairs(f.zones) do
    assertTrue(not retailIDs[z.mapID], z.name .. " carries a Retail uiMapID")
    assertTrue(z.mapID >= 1453 and z.mapID <= 1458, z.name .. " is not a classic capital's uiMapID")
  end
  for _, z in ipairs(f.zones) do assertTrue(z.name ~= "Valdrakken" and z.name ~= "Dornogal", z.name) end
end)

test("test mode: every class in each row has a library character, shared or from the seeded crowd", function()
  local Sim = mocks.LibStub("LibKa0s-Sim-1.0")
  for client, row in pairs(LT.TEST_SEEDS_BY_CLIENT) do
    assertEqual(row.ownChars, nil, client .. ": a hand-kept name list is back (LibKa0s#104)")
    for _, cls in ipairs(row.classes) do
      local found
      for _, s in ipairs(Sim.Sample(client)) do
        if s.classFile == cls then found = s.fullName end
      end
      if not found then
        for _, c in ipairs(Sim.SampleCrowd(client, Sim.CROWD_MAX, LT.TEST_CROWD_SEED)) do
          if c.classFile == cls then found = c.fullName break end
        end
      end
      assertTrue(found ~= nil, client .. " " .. cls .. " has no character")
      assertEqual(found:find(" ", 1, true) ~= nil, client == "forever", client .. " " .. found .. "'s shape")
    end
  end
end)

test("test mode: the dataset's classes and zones are this client's own", function()
  local classes, zones = set(LT.TEST_SEEDS.classes), {}
  for _, z in ipairs(LT.TEST_SEEDS.zones) do zones[z.name] = z.mapID end
  local seenEvoker = false
  for _, x in ipairs(LT:BuildTestData()) do
    assertTrue(classes[x.classFile], tostring(x.classFile) .. " is not in this client's class list")
    assertEqual(zones[x.zone], x.mapID, tostring(x.zone) .. "'s mapID")
    if x.classFile == "EVOKER" then seenEvoker = true end
  end
  assertEqual(seenEvoker, not FOREVER, "Evoker rows on Retail, none on WoW Forever")
end)

-- Runs `fn` with the client's clock at `now` and its local time UTC, so a case that reads the time of
-- day answers the same on every machine; both are put back whatever `fn` raised.
local MORNING, NIGHT = 1784883600, 1784926800   -- 2026-07-24, 09:00 and 21:00 UTC
local function atClock(now, fn)
  local savedNow, savedDate = mocks.__now, mocks.date
  mocks.__now = now
  mocks.date = function(fmt, ts)
    return os.date(fmt:sub(1, 1) == "!" and fmt or "!" .. fmt, ts or now)
  end
  local ok, a, b = pcall(fn)
  mocks.__now, mocks.date = savedNow, savedDate
  if not ok then error(a, 0) end
  return a, b
end

-- One line per row, every field but the absolute timestamp (which is relative to time()), built at
-- NIGHT so the pin holds in every time zone.
local function fingerprint()
  return atClock(NIGHT, function()
    local rows = LT:BuildTestData()
    local h = 5381
    for _, x in ipairs(rows) do
      local line = table.concat({
        tostring(NIGHT - x.ts), tostring(x.char), tostring(x.classFile), tostring(x.kind),
        tostring(x.direction), tostring(x.store), tostring(x.guild), tostring(x.itemID),
        tostring(x.itemName), tostring(x.quality), tostring(x.itemType), tostring(x.itemSubType),
        tostring(x.quantity), tostring(x.zone), tostring(x.mapID),
      }, "|")
      for i = 1, #line do h = (h * 33 + line:byte(i)) % 2147483647 end
    end
    return h, #rows
  end)
end

-- TS-1 of docs/test-sim/2026-12-30/: the sample's times of day are the clock's own, so By Hour Of Day
-- and When The Bank Is Used show the same evening-heavy bank whenever test mode is turned on.
-- red under: a row's time of day counted back from now (the curve ran mirrored and moved with the
-- hour of the toggle), or a row later than now.
test("test mode: the sample's hours lean to the evening whatever time it is turned on (TS-1)", function()
  local function hours(now)
    return atClock(now, function()
      local rows, clock, byHour = LT:BuildTestData(), {}, {}
      for i, x in ipairs(rows) do
        assertTrue(x.ts <= now, "row " .. i .. " is in the future")
        clock[i] = x.ts % 86400
        local h = math.floor(clock[i] / 3600)
        byHour[h] = (byHour[h] or 0) + 1
      end
      return clock, byHour
    end)
  end
  local morning, byHour = hours(MORNING)
  local night = hours(NIGHT)
  assertEqual(#morning, #night)
  for i, sec in ipairs(morning) do assertEqual(night[i], sec, "row " .. i .. "'s time of day") end
  local evening, small = 0, 0
  for h = 17, 22 do evening = evening + (byHour[h] or 0) end
  for h = 0, 5 do small = small + (byHour[h] or 0) end
  assertTrue(evening > #morning * 0.4, "17:00 to 23:00 holds " .. evening .. " of " .. #morning)
  assertTrue(small < #morning * 0.15, "00:00 to 06:00 holds " .. small .. " of " .. #morning)
end)

test("test mode: Retail's dataset is pinned, row for row (re-pinned for TS-1, TS-6 and TS-10)", function()
  local hash, rows = fingerprint()
  assertEqual(rows, 275)
  assertEqual(hash, 1436842802)
end, (FOREVER and "Retail-only: pins Retail's dataset" or nil))

test("test mode: WoW Forever's dataset is pinned, row for row (TS-1, TS-6 and TS-10)", function()
  local hash, rows = fingerprint()
  assertEqual(rows, 273)
  assertEqual(hash, 171996222)
end, (not FOREVER and "Forever-only: pins WoW Forever's dataset" or nil))

test("test mode: WoW Forever's dataset is deterministic across runs", function()
  assertEqual((fingerprint()), (fingerprint()))
end)

-- ── TS-1, TS-6, TS-10 (docs/test-sim/2026-12-09/) ────────────────────────────────────────────

-- TS-1: every item a sample row names is a real item of the running client, read from that client's
-- DB2 into modules/SampleItems.lua, and the export's Wowhead column links that very item.
-- red under: a synthetic 190000 + i id, a Retail-only id on WoW Forever, or a row whose name, type or
-- quality is not its table row's.
test("test mode: every row's item id is its client's own, and the export names it (TS-1)", function()
  local SI = NS.SampleItems
  assertTrue(type(SI) == "table" and type(SI.ByID) == "function", "NS.SampleItems")
  local items = 0
  for _, x in ipairs(LT:BuildTestData()) do
    if x.kind == "ITEM" then
      items = items + 1
      local row = SI.ByID(x.itemID)
      assertTrue(row ~= nil, tostring(x.itemID) .. " (" .. tostring(x.itemName) .. ") is not this client's sample item")
      assertEqual(x.itemName, row.name, x.itemID .. "'s name")
      assertEqual(x.itemType, row.itemType, x.itemID .. "'s type")
      assertEqual(x.itemSubType, row.itemSubType, x.itemID .. "'s subtype")
      assertEqual(x.quality, row.quality, x.itemID .. "'s quality")
      assertEqual(NS.Util.WowheadURL(x):match("/item=(%d+)"), tostring(x.itemID), "the Wowhead link")
    end
  end
  assertTrue(items > 200, "the item rows")
end)

-- TS-1: the two tables are each their client's: shape, unique ids per client, the quality pools in
-- full, and on Retail the heirloom and the artifact the non-skin quality colors need.
-- red under: a client missing a pool, a duplicated id, or no quality 6 and 7 row on Retail.
test("test mode: the sample item tables carry every quality pool, per client (TS-1)", function()
  for client, items in pairs(NS.SampleItems.BY_CLIENT) do
    local seen = {}
    for q = 0, 5 do
      assertTrue(type(items[q]) == "table" and #items[q] >= 2, client .. " quality " .. q .. "'s pool")
      for _, r in ipairs(items[q]) do
        assertTrue(type(r[1]) == "number" and r[1] < 190000 or r[1] > 200000, client .. " " .. tostring(r[1]))
        assertTrue(not seen[r[1]], client .. ": " .. r[1] .. " twice")
        seen[r[1]] = true
        assertTrue(type(r[2]) == "string" and r[2] ~= "", client .. " " .. r[1] .. "'s name")
      end
    end
    local extra = {}
    for _, r in ipairs(items.extra) do extra[r[5]] = true end
    assertEqual(extra[6] == true and extra[7] == true, client == "retail",
      client .. ": an artifact and an heirloom on Retail, none on WoW Forever")
    for _, id in ipairs(NS.SampleItems.FALLBACK_BY_CLIENT[client]) do
      assertTrue(seen[id], client .. " fallback " .. id .. " is not in its table")
    end
  end
  assertTrue(NS.SampleItems.items == NS.SampleItems.BY_CLIENT[NS.SAMPLE_CLIENT], "the table in force")
end)

-- TS-1: test mode draws the Retail heirloom and artifact once each, so the q.6 and q.7 colors draw.
-- red under: no quality 6 or 7 row in the Retail sample.
test("test mode: the Retail sample draws an artifact and an heirloom row (TS-1)", function()
  local seen = {}
  for _, x in ipairs(LT:BuildTestData()) do
    if x.kind == "ITEM" then seen[x.quality] = true end
  end
  assertEqual(seen[6] == true and seen[7] == true, not FOREVER, "quality 6 and 7 rows on Retail only")
end)

-- TS-6: a gold amount wider than the 92 px Qty cell, so the truncation and the money tooltip that
-- undoes it can be judged in test mode. Near each client's own gold cap: Retail's 9,999,999 g,
-- WoW Forever's classic 214,748 g.
-- red under: every test-mode gold amount under 1,000,000 g on Retail (100,000 g on WoW Forever).
test("test mode: the sample holds a gold amount wider than the Qty column (TS-6)", function()
  local most = 0
  for _, x in ipairs(LT:BuildTestData()) do
    if x.kind == "MONEY" and x.quantity > most then most = x.quantity end
  end
  local floor = (FOREVER and 100000 or 1000000) * 10000
  local cap = (FOREVER and 2147483647 or 9999999 * 10000)
  assertTrue(most >= floor, "the largest sample gold amount is " .. most .. " copper")
  assertTrue(most <= cap, "a sample gold amount over the client's cap: " .. most)
end)

-- TS-10: every class the client has, so every class color and icon draws in test mode.
-- red under: a class of the client missing from the sample (the Hunter, protagonist 1, was).
test("test mode: every class the client has appears (TS-10)", function()
  local want = FOREVER and FOREVER_CLASSES or {
    WARRIOR = true, PALADIN = true, HUNTER = true, ROGUE = true, PRIEST = true, DEATHKNIGHT = true,
    SHAMAN = true, MAGE = true, WARLOCK = true, MONK = true, DRUID = true, DEMONHUNTER = true,
    EVOKER = true,
  }
  local seen = {}
  for _, x in ipairs(LT:BuildTestData()) do seen[x.classFile] = true end
  for cls in pairs(want) do assertTrue(seen[cls], cls .. " is missing from the sample") end
  for cls in pairs(seen) do assertTrue(want[cls], cls .. " is not a class of this client") end
end)
