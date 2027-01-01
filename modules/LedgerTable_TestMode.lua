local _, NS = ...
NS.LedgerTable = NS.LedgerTable or {}
local LT = NS.LedgerTable
local C = NS.Constants

-- The History table's test mode: the synthetic dataset and the one switch that puts it on screen.
-- Peeled out of modules/LedgerTable.lua (anti-pattern #53: that file sat in the 1000-1500 band at
-- two release runs). It is a MOVE, not a rewrite -- the block below reached into none of that file's
-- locals, only into NS, C and LT's own methods (LT:Refresh), which it calls through the shared
-- NS.LedgerTable table. The load order is therefore conventional rather than load-bearing: every
-- caller reaches these methods at run time, never at file load.

-- ── Test dataset (test-mode) ────────────────────────────────────────────────────
-- A synthetic ledger so the window and the Insights charts can be seen (and positioned) without
-- waiting to actually fill a bank. A deliberately NON-uniform spread so the charts read like real
-- play: weighted stores/directions/classes/zones/types/qualities/timestamps, a handful of "hot"
-- items over a long tail, and an evening-leaning hour curve. A deterministic PRNG (fixed seed,
-- NOT math.random) keeps the rows identical every run, their times of day included (testClock,
-- below), so the headless tests stay stable. A coverage seed pass first guarantees every store, both
-- directions, every quality and every character appear and that the range spans >14 days regardless
-- of how the dice fall.
--
-- EVERY ITEM IS REAL (TS-1 of docs/test-sim/2026-12-09/). A row's item comes from the running
-- client's own table in modules/SampleItems.lua, read from that client's DB2: its id, its name, its
-- type and subtype, and its quality, so the Wowhead column links that very item and WoW Forever
-- never draws Retail content. The item is picked from the pool of the row's drawn quality, so a
-- Linen Cloth is never epic. Two fixed gold rows near the client's gold cap (TS-6) and, on Retail,
-- an heirloom and an artifact row (TS-1) are appended after the drawn rows and draw nothing.

-- THE SEEDS ARE PER CLIENT (BL-09; clients-§5): one row per client, picked ONCE at load by the
-- sample key core/SimSetup.lua seeded from ClientKey() (NS.SAMPLE_CLIENT). Each row holds every
-- class its client has (TS-10): Retail's thirteen, WoW Forever's classic nine, so every class color
-- and icon draws. The eight "mains" keep their weights; the rest sit on the long tail.
-- tests/test_testmode_client.lua pins the Retail dataset byte for byte. Its zones are the classic
-- capitals with the uiMapIDs the Forever client answers (1453-1458, SkillMaster's
-- defaults/Trainers_Forever.lua precedent), weighted as Retail's are. A class the five shared
-- protagonists lack draws its character from the library's seeded crowd (THE SAMPLE CHARACTERS below).
local TEST_SEEDS_BY_CLIENT = {
  retail = {
    classes = { "MAGE", "PALADIN", "ROGUE", "PRIEST", "DRUID", "WARRIOR", "SHAMAN", "EVOKER",
                "HUNTER", "WARLOCK", "DEATHKNIGHT", "MONK", "DEMONHUNTER" },
    -- A few "mains" do most of the banking.
    classWeights = {
      { "MAGE", 16 }, { "PALADIN", 13 }, { "ROGUE", 11 }, { "PRIEST", 9 },
      { "DRUID", 8 }, { "WARRIOR", 8 }, { "SHAMAN", 6 }, { "EVOKER", 5 },
      { "HUNTER", 4 }, { "WARLOCK", 3 }, { "DEATHKNIGHT", 3 }, { "MONK", 3 }, { "DEMONHUNTER", 3 },
    },
    zones = {
      { name = "Valdrakken",       mapID = 2112 },
      { name = "Dornogal",         mapID = 2339 },
      { name = "Orgrimmar",        mapID = 85 },
      { name = "Stormwind City",   mapID = 84 },
      { name = "Silvermoon City",  mapID = 110 },
      { name = "Boralus",          mapID = 1161 },
    },
  },
  forever = {
    classes = { "MAGE", "PALADIN", "ROGUE", "PRIEST", "DRUID", "WARRIOR", "SHAMAN", "WARLOCK",
                "HUNTER" },
    classWeights = {
      { "MAGE", 16 }, { "PALADIN", 13 }, { "ROGUE", 11 }, { "PRIEST", 9 },
      { "DRUID", 8 }, { "WARRIOR", 8 }, { "SHAMAN", 6 }, { "WARLOCK", 5 },
      { "HUNTER", 4 },
    },
    zones = {
      { name = "Ironforge",        mapID = 1455 },
      { name = "Orgrimmar",        mapID = 1454 },
      { name = "Undercity",        mapID = 1458 },
      { name = "Stormwind City",   mapID = 1453 },
      { name = "Thunder Bluff",    mapID = 1456 },
      { name = "Darnassus",        mapID = 1457 },
    },
  },
}
local TEST_SEEDS = TEST_SEEDS_BY_CLIENT[NS.SAMPLE_CLIENT == "forever" and "forever" or "retail"]
LT.TEST_SEEDS_BY_CLIENT, LT.TEST_SEEDS = TEST_SEEDS_BY_CLIENT, TEST_SEEDS   -- read-only, for the tests

local TEST_CLASSES = TEST_SEEDS.classes
local TEST_CLASS_W = TEST_SEEDS.classWeights
local TEST_ZONES = TEST_SEEDS.zones
local TEST_ZONE_W = { { 1, 26 }, { 2, 20 }, { 4, 16 }, { 3, 14 }, { 5, 12 }, { 6, 8 } }
-- The character bank takes the bulk; the guild bank is the lightest. Per client: the Warband Bank is
-- Retail's alone (C.FEATURE.warbandBank, ruling R1), so on WoW Forever the dataset has no row there,
-- its coverage seed walks the two stores that exist and every gold movement is the guild bank's.
local WARBAND = C.FEATURE.warbandBank
local TEST_STORE_W = WARBAND and {
  { "BANK", 38 }, { "WARBAND_BANK", 30 }, { "GUILD_BANK", 24 },
} or {
  { "BANK", 38 }, { "GUILD_BANK", 24 },
}
local TEST_COVER_STORES = WARBAND and { "BANK", "WARBAND_BANK", "GUILD_BANK" } or { "BANK", "GUILD_BANK" }
local TEST_GOLD_ALT = WARBAND and "WARBAND_BANK" or "GUILD_BANK"
local TEST_QUALITY_W = { { 0, 7 }, { 1, 16 }, { 2, 28 }, { 3, 22 }, { 4, 11 }, { 5, 3 } }
local TEST_HOUR_W = {}   -- evening-leaning hour-of-day curve
do
  local w = { [0] = 2, [1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1, [6] = 2, [7] = 3,
              [8] = 4, [9] = 5, [10] = 6, [11] = 6, [12] = 7, [13] = 6, [14] = 5, [15] = 5,
              [16] = 6, [17] = 8, [18] = 11, [19] = 13, [20] = 14, [21] = 12, [22] = 9, [23] = 5 }
  for h = 0, 23 do TEST_HOUR_W[#TEST_HOUR_W + 1] = { h, w[h] } end
end
local TEST_DAY = 86400
local TEST_SPAN_DAYS = 21
local TEST_EVENING = 21 * 3600   -- the fixed rows sit shortly before 21:00
-- The client's item pools, one per quality (NS.SampleItems.items, modules/SampleItems.lua), read at
-- build time. The first two of each pool are its "hot" items (recur often), the rest a long tail,
-- so the ranked lists have real shape.
local TEST_HOT_ITEMS = 2
-- The two gold rows near the client's own gold cap (TS-6): Retail's is 9,999,999 g, WoW Forever's
-- the classic 2^31 - 1 copper (214,748 g). The first is a guild deposit, the second the largest
-- amount the client can hold, at the alternate coin store; both overflow the 92 px Qty cell at the
-- default width and font, and the money tooltip shows them whole.
local TEST_BIG_GOLD = (NS.SAMPLE_CLIENT == "forever")
  and { 50000 * 10000, 213456 * 10000 + 7890 }
  or { 2500000 * 10000, 9876543 * 10000 + 2100 }

-- Minimal-standard (Park-Miller) LCG: products stay below 2^46, so the double arithmetic is exact
-- and the sequence is identical on every platform. rng(n) returns an integer in [1, n].
local function testRng(seed)
  local state = seed % 2147483647
  if state <= 0 then state = state + 2147483646 end
  return function(n)
    state = (state * 16807) % 2147483647
    return (state % n) + 1
  end
end

-- Weighted pick from a { {value, weight}, ... } table.
local function testPick(rng, weighted)
  local total = 0
  for _, e in ipairs(weighted) do total = total + e[2] end
  local roll, acc = rng(total), 0
  for _, e in ipairs(weighted) do
    acc = acc + e[2]
    if roll <= acc then return e[1] end
  end
  return weighted[#weighted][1]
end

-- THE RNG CALL SEQUENCE IS THE CONTRACT for everything below: the dataset is asserted byte-identical
-- run to run, so every helper here consumes the stream at exactly the point the one body it was cut
-- out of did. A helper that draws must therefore stay at its old position in the statement order —
-- never hoisted above a neighbor that also draws, and never sequenced by argument-evaluation order.

-- THE SAMPLE CHARACTERS (LibKa0s#87, #104; preview-mode's sample-character convention). Every
-- person is the library's (FB2-BL-01, decision D1): a class's character is the collection's shared
-- protagonist where the five have that class (core/SimSetup.lua's NS.SampleCharacterOf:
-- Mockflame-Mockrealm the mage, Sampleblade-Samplerealm the paladin, Samplemender-Samplerealm the
-- priest, Mockshield-Mockrealm the warrior), and for the four classes they lack, the first person of
-- that class in the library's crowd seeded with LT.TEST_CROWD_SEED (NS.SampleCrowdCharacterOf), so
-- the dataset stays the same on every build. Both are per client (BL-02; clients-§5): "Name-Realm"
-- on Retail, "First Surname" on WoW Forever (forever-quirks-§4). Without the library there is no
-- sample person, and a row's character is its class token. The names are read once, on first use,
-- and kept: the client and the seed are fixed for the session.
LT.TEST_CROWD_SEED = 104
local TEST_GUILD = "Sample Company"
local testChars = {}

-- "MAGE" -> "Mockflame-Mockrealm". Draws nothing from the dataset's stream.
local function testCharName(cls)
  local name = testChars[cls]
  if name then return name end
  local row = NS.SampleCharacterOf(cls) or NS.SampleCrowdCharacterOf(cls, LT.TEST_CROWD_SEED)
  name = row and row.fullName or cls
  testChars[cls] = name
  return name
end

-- Only guild-bank rows carry a guild. Draws nothing.
local function testGuild(store)
  return (store == "GUILD_BANK") and TEST_GUILD or nil
end

-- The item of a row of `quality`: ~45% of movements land on one of the pool's hot items, the rest on
-- its long tail (a pool of two has one hot item). Draws once or twice.
local function testItem(rng, quality)
  local pool = NS.SampleItems.items[quality]
  local hot = math.min(TEST_HOT_ITEMS, #pool - 1)
  return pool[(rng(100) <= 45) and rng(hot) or (hot + rng(#pool - hot))]
end

-- Gear moves one at a time; junk moves in big stacks and good stuff in small ones. Draws at most
-- once, and only on the non-gear paths — which is exactly what the original expression did.
local function testQuantity(rng, isGear, quality)
  if isGear then return 1 end
  if quality <= 1 then return 1 + rng(60) end
  return 1 + rng(8)
end

-- The sample's clock: at(dayOffset, secInto) is `secInto` seconds after local midnight, `dayOffset` days
-- back. The time of day is the row's own, never counted back from now, so By Hour Of Day and the
-- heatmap read the same whatever time test mode is turned on. A time still to come today moves to
-- the day before. A row across a daylight-saving switch may sit an hour off, which is only looks.
local function testClock(now)
  local d = date("*t", now)
  local midnight = now - d.hour * 3600 - d.min * 60 - d.sec
  return function(dayOffset, secInto)
    local ts = midnight - dayOffset * TEST_DAY + secInto
    return ts <= now and ts or ts - TEST_DAY
  end
end

-- Build one entry from the pivot values; everything else is derived and jittered.
-- Draw order: zone -> item -> second-of-day -> quantity.
local function makeTestEntry(out, rng, at, store, dir, quality, cls, dayOffset)
  local zone = TEST_ZONES[testPick(rng, TEST_ZONE_W)]
  local item = testItem(rng, quality)
  local isGear = (item[3] == "Armor" or item[3] == "Weapon")
  local secInto = testPick(rng, TEST_HOUR_W) * 3600 + (rng(60) - 1) * 60 + (rng(60) - 1)
  local quantity = testQuantity(rng, isGear, quality)
  out[#out + 1] = {
    ts = at(dayOffset, secInto),
    char = testCharName(cls), classFile = cls,
    kind = C.Kind.ITEM, direction = dir, store = store,
    guild = testGuild(store),
    itemID = item[1], itemName = item[2], quality = quality,
    itemType = item[3], itemSubType = item[4],
    quantity = quantity,
    zone = zone.name, mapID = zone.mapID,
  }
end

-- 1) Coverage seed: every store, both directions, every quality 0-5 and every class appear at least
--    once, and the timestamps walk the full window. seedN is what guarantees all four invariants
--    regardless of how the dice fall.
local function seedCoverage(out, rng, at)
  local stores = TEST_COVER_STORES
  local seedN = math.max(#stores, #TEST_CLASSES, 6, TEST_SPAN_DAYS)
  for i = 1, seedN do
    makeTestEntry(out, rng, at,
      stores[((i - 1) % #stores) + 1],
      (i % 2 == 0) and C.Direction.DEPOSIT or C.Direction.WITHDRAW,
      (i - 1) % 6,
      TEST_CLASSES[((i - 1) % #TEST_CLASSES) + 1],
      (i - 1) % TEST_SPAN_DAYS)
  end
end

-- 2) Weighted bulk: deposits outnumber withdrawals, as a real bank does, and a third of the
--    movements cluster onto the last few days.
local function bulkMovements(out, rng, at)
  for _ = 1, 220 do
    local dayOffset = rng(TEST_SPAN_DAYS) - 1
    if rng(3) == 1 then dayOffset = rng(5) - 1 end
    makeTestEntry(out, rng, at,
      testPick(rng, TEST_STORE_W),
      (rng(10) <= 6) and C.Direction.DEPOSIT or C.Direction.WITHDRAW,
      testPick(rng, TEST_QUALITY_W), testPick(rng, TEST_CLASS_W), dayOffset)
  end
end

-- 3) Gold movements, at the stores that hold coin (the guild bank alone on WoW Forever).
-- Draw order: class -> zone -> ts day -> ts seconds -> direction -> amount. The store comes from
-- the loop index, not the dice.
local function goldMovements(out, rng, at)
  for i = 1, 30 do
    local store = (i % 2 == 0) and TEST_GOLD_ALT or "GUILD_BANK"
    local cls = testPick(rng, TEST_CLASS_W)
    local zone = TEST_ZONES[testPick(rng, TEST_ZONE_W)]
    local dayOffset = rng(TEST_SPAN_DAYS) - 1
    out[#out + 1] = {
      ts = at(dayOffset, rng(80000)),
      char = testCharName(cls), classFile = cls,
      kind = C.Kind.MONEY,
      direction = (rng(10) <= 7) and C.Direction.DEPOSIT or C.Direction.WITHDRAW,
      store = store,
      guild = testGuild(store),
      itemName = "Gold", quantity = rng(500) * 10000,
      zone = zone.name, mapID = zone.mapID,
    }
  end
end

-- 4) The fixed rows, after every drawn one: they draw nothing, so the stream above is untouched.
--    The two large gold amounts (TS-6), and the client's extra qualities (TS-1: Retail's heirloom
--    and artifact), each on a shared protagonist at the busiest capital, a few days back.
local function fixedRows(out, at)
  local zone = TEST_ZONES[1]
  for i, amount in ipairs(TEST_BIG_GOLD) do
    local store = (i == 1) and "GUILD_BANK" or TEST_GOLD_ALT
    out[#out + 1] = {
      ts = at(i + 1, TEST_EVENING - 4321 * i),
      char = testCharName("MAGE"), classFile = "MAGE",
      kind = C.Kind.MONEY, direction = C.Direction.DEPOSIT, store = store,
      guild = testGuild(store),
      itemName = "Gold", quantity = amount,
      zone = zone.name, mapID = zone.mapID,
    }
  end
  for i, item in ipairs(NS.SampleItems.items.extra) do
    out[#out + 1] = {
      ts = at(i + 3, TEST_EVENING - 1234 * i),
      char = testCharName("PALADIN"), classFile = "PALADIN",
      kind = C.Kind.ITEM, direction = C.Direction.DEPOSIT, store = "BANK",
      itemID = item[1], itemName = item[2], quality = item[5],
      itemType = item[3], itemSubType = item[4],
      quantity = 1,
      zone = zone.name, mapID = zone.mapID,
    }
  end
end

function LT:BuildTestData()
  local at = testClock(time())
  local rng = testRng(0x0BA17ED9)   -- fixed seed -> an identical dataset every run
  local out = {}
  seedCoverage(out, rng, at)
  bulkMovements(out, rng, at)
  goldMovements(out, rng, at)
  fixedRows(out, at)
  return out
end

-- Is the sample dataset on screen? DERIVED from the one stored fact rather than tracked beside it,
-- so a flag and a dataset can never disagree — and every write path can ask the same question the
-- read paths already answer through State.
function LT:IsTestMode()
  return NS.State.testRecords ~= nil
end

-- Set test mode to a VALUE. The one path the Master controls `Test mode` checkbox, `/bl test` and the
-- combat ending all take (options-ui-§15, standard v2.47.0). Publishing the dataset to State means
-- every read-path query -- the table AND Insights -- resolves against the same data, through the real
-- render path (test-mode).
--
-- Answers IsTestMode(), and on a refused start a second value: the one line saying why, for the
-- caller to print. Asking for the state already in force changes nothing and builds nothing.
--
-- A START opens the ledger window, because the sample is only worth anything on screen. It is refused
-- while a simulation runs (the two datasets are exclusive), in combat (combat ends test mode, so one started inside a fight would be the one that covers it) and
-- when General visibility would keep the window shut (B:Show refuses then, and a sample loaded behind
-- a window that will not open is test mode on with nothing to show for it). A STOP never opens
-- anything: the combat ending comes through here, and a window popping open on the pull is exactly
-- what options-ui-§2 refuses.
--
-- Every change repaints an open settings panel, so the checkbox follows the starts and stops it did
-- not make itself.
--
-- Each outcome is one `[Table]` line (debug-logging-§8): the dataset swap is the material effect a
-- reader cannot infer from the `[Set] state.testMode` line (debug-logging-§10), `/bl test` writes no
-- `[Set]` line at all, and a refused start names its guard.

-- Why a start is refused, or nil: the player's line, and the guard for the trace.
local function startRefusal()
  -- A simulation and test mode are exclusive (Sim-1.0 host contract H5): each refuses while the
  -- other runs, so the window's dataset is never both at once (BankLedger#24).
  if NS.Sim and NS.Sim:IsActive() then
    return NS.L["Stop the simulation before turning on test mode."], "simulation"
  end
  if InCombatLockdown and InCombatLockdown() then
    return "cannot start test mode during combat.", "combat"
  end
  if NS.Util.VisibilityAllows and not NS.Util.VisibilityAllows() then
    return "cannot start test mode \226\128\148 General visibility is keeping the ledger "
      .. "window closed.", "visibility"
  end
end

local function traceTestMode(on, rows, guard)
  if not (NS.State.debug and NS.Debug) then return end
  if guard == "combat" then
    NS.Debug("Table", "test mode start refused: in combat")
  elseif guard == "simulation" then
    NS.Debug("Table", "test mode start refused: a simulation is running")
  elseif guard then
    NS.Debug("Table", "test mode start refused: %s",
      tostring(NS.Util.VisibilityRefusal and NS.Util.VisibilityRefusal()))
  elseif on then
    NS.Debug("Table", "test mode on: %s sample rows", tostring(rows))
  else
    NS.Debug("Table", "test mode off")
  end
end

function LT:SetTestMode(on)
  on = on and true or false
  if on == self:IsTestMode() then return on end
  if on then
    local refusal, guard = startRefusal()
    if refusal then
      traceTestMode(on, nil, guard)
      return false, refusal
    end
    NS.State.testRecords = self:BuildTestData()
    traceTestMode(on, #NS.State.testRecords)
    if NS.Browser and NS.Browser.Show then NS.Browser:Show() end
  else
    NS.State.testRecords = nil
    traceTestMode(on)
  end
  if NS.Browser and NS.Browser.OnDatasetChanged then
    NS.Browser:OnDatasetChanged()
  else
    self:Refresh()
  end
  if NS.Panel and NS.Panel.Refresh then NS.Panel:Refresh() end
  return self:IsTestMode()
end

-- `/bl test`: flip it. Same answers as SetTestMode, refusal line included.
function LT:ToggleTestMode()
  return self:SetTestMode(not self:IsTestMode())
end
