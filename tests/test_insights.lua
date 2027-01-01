local T = _G.BL_TEST
local NS = T.NS
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse

local W = NS.InsightsWidgets
local I = NS.Insights
local mocks = T.mocks
local NOW = 1770000000
local DAY = 86400

-- ── Palette ────────────────────────────────────────────────────────────────────

test("InsightsWidgets.PaletteColor returns an rgb triple for rank 1", function()
  local c = W.PaletteColor(1)
  assertEqual(#c, 3)
  for _, v in ipairs(c) do
    assertTrue(v >= 0 and v <= 1, "each channel is a 0..1 fraction")
  end
end)

test("InsightsWidgets.PaletteColor gives adjacent ranks different colors", function()
  -- The whole point of the rank-ordered palette: two neighboring bars must never look alike.
  for rank = 1, W.PALETTE_SIZE - 1 do
    local a, b = W.PaletteColor(rank), W.PaletteColor(rank + 1)
    assertFalse(a[1] == b[1] and a[2] == b[2] and a[3] == b[3],
      "ranks " .. rank .. " and " .. (rank + 1) .. " must differ")
  end
end)

test("InsightsWidgets.PaletteColor cycles past the end of the palette", function()
  local first = W.PaletteColor(1)
  local wrapped = W.PaletteColor(W.PALETTE_SIZE + 1)
  assertEqual(wrapped[1], first[1])
  assertEqual(wrapped[3], first[3])
end)

test("InsightsWidgets.PaletteMap assigns colors by list position", function()
  local m = W.PaletteMap({ "Tradegoods", "Consumable", "Weapon" })
  assertEqual(m.Tradegoods[1], W.PaletteColor(1)[1])
  assertEqual(m.Weapon[1], W.PaletteColor(3)[1])
  assertEqual(m.Nothing, nil)
end)

test("InsightsWidgets.PaletteMap of an empty list is empty", function()
  assertEqual(next(W.PaletteMap({})), nil)
  assertEqual(next(W.PaletteMap(nil)), nil)
end)

-- ── Labels ─────────────────────────────────────────────────────────────────────

test("InsightsWidgets.Truncate leaves a short label alone", function()
  local text, cut = W.Truncate("Cloth", 17)
  assertEqual(text, "Cloth")
  assertFalse(cut)
end)

test("InsightsWidgets.Truncate cuts a long label to an ellipsis at the limit", function()
  local text, cut = W.Truncate("Explosive Sheep Wrangling Kit", 10)
  assertTrue(cut, "it must report that it cut")
  assertEqual(text, "Explosive" .. "\226\128\166")
  -- 9 kept glyphs + the 3-byte ellipsis.
  assertEqual(#text, 9 + 3)
end)

test("InsightsWidgets.Truncate handles nil as an empty label", function()
  assertEqual((W.Truncate(nil, 5)), "")
end)

test("InsightsWidgets.ShortChar drops the realm from a Name-Realm key", function()
  assertEqual(W.ShortChar("Samplemage-Samplerealm"), "Samplemage")
  assertEqual(W.ShortChar("Samplemage"), "Samplemage")
  assertEqual(W.ShortChar(nil), "?")
end)

test("InsightsWidgets.FitFontSize keeps the base size when the string fits", function()
  assertEqual(W.FitFontSize(80, 120, 20, 11), 20)
  assertEqual(W.FitFontSize(120, 120, 20, 11), 20)
end)

test("InsightsWidgets.FitFontSize shrinks proportionally when it overflows", function()
  assertEqual(W.FitFontSize(240, 120, 20, 5), 10)
end)

test("InsightsWidgets.FitFontSize never shrinks below the floor", function()
  assertEqual(W.FitFontSize(10000, 100, 20, 11), 11)
end)

test("InsightsWidgets.FitFontSize treats a missing measurement as fitting", function()
  assertEqual(W.FitFontSize(nil, 120, 20, 11), 20)
  assertEqual(W.FitFontSize(0, 120, 20, 11), 20)
end)

-- ── Signed formatting ──────────────────────────────────────────────────────────

test("InsightsWidgets.SignedMoney colors a gain green and a loss red", function()
  assertTrue(W.SignedMoney(100):find("40ff40", 1, true) ~= nil, "green for a gain")
  assertTrue(W.SignedMoney(100):find("+", 1, true) ~= nil, "and carries the sign")
  assertTrue(W.SignedMoney(-100):find("ff4040", 1, true) ~= nil, "red for a loss")
end)

-- 808080 is Ka0s Default's neutral gray, so both cases wear it by name (T.onKa0sDefault): the
-- Forever client's default skin draws its own.
test("InsightsWidgets.SignedMoney renders zero as a neutral dash", function()
  T.onKa0sDefault(function()
    assertTrue(W.SignedMoney(0):find("808080", 1, true) ~= nil)
    assertTrue(W.SignedMoney(nil):find("808080", 1, true) ~= nil)
  end)
end)

test("InsightsWidgets.SignedCount signs a count the same way", function()
  T.onKa0sDefault(function()
    assertTrue(W.SignedCount(7):find("+7", 1, true) ~= nil)
    assertTrue(W.SignedCount(-7):find("-7", 1, true) ~= nil)
    assertTrue(W.SignedCount(0):find("808080", 1, true) ~= nil)
  end)
end)

test("InsightsWidgets.Money renders nothing as a plain zero, not an empty cell", function()
  assertEqual(W.Money(0), "0")
  assertEqual(W.Money(nil), "0")
  assertEqual(W.Money(10000), "1g")
end)

-- ── Split geometry ────────────────────────────────────────────────────────────

test("InsightsWidgets.PeakShares fills the larger side and scales the smaller against it", function()
  local a, b = W.PeakShares(75, 25)
  assertEqual(a, 1)
  assertEqual(b, 25 / 75)
end)

test("InsightsWidgets.PeakShares fills the larger side whichever side it is on", function()
  local a, b = W.PeakShares(25, 100)
  assertEqual(a, 0.25)
  assertEqual(b, 1)
end)

test("InsightsWidgets.PeakShares gives an empty split two zero-width halves", function()
  local a, b = W.PeakShares(0, 0)
  assertEqual(a, 0)
  assertEqual(b, 0)
end)

test("InsightsWidgets.PeakShares treats a negative side as zero", function()
  local a, b = W.PeakShares(-5, 10)
  assertEqual(a, 0)
  assertEqual(b, 1)
end)

test("InsightsWidgets.Percent rounds to a whole percentage", function()
  assertEqual(W.Percent(1, 3), 33)
  assertEqual(W.Percent(2, 3), 67)
  assertEqual(W.Percent(3, 3), 100)
end)

test("InsightsWidgets.Percent is zero for an empty total, never a divide by zero", function()
  assertEqual(W.Percent(5, 0), 0)
  assertEqual(W.Percent(5, nil), 0)
end)

-- ── Strip metrics ──────────────────────────────────────────────────────────────

test("InsightsWidgets.StripMetrics widens the bars when there are few buckets", function()
  local slot, barW = W.StripMetrics(4, 400)
  assertEqual(slot, 100)
  assertEqual(barW, 14, "capped at the maximum bar width")
end)

test("InsightsWidgets.StripMetrics keeps a minimum bar width when buckets are dense", function()
  local _, barW = W.StripMetrics(400, 400)
  assertEqual(barW, 2)
end)

test("InsightsWidgets.StripMetrics thins the axis labels as the bars tighten", function()
  local _, _, wide = W.StripMetrics(4, 400)
  assertEqual(wide, 1, "a wide strip labels every bucket")
  local _, _, dense = W.StripMetrics(100, 400)
  assertTrue(dense > 1, "a dense strip must skip labels to keep them legible")
end)

test("InsightsWidgets.StripMetrics survives zero buckets", function()
  local slot, barW, stride = W.StripMetrics(0, 400)
  assertTrue(slot > 0 and barW > 0 and stride >= 1)
end)

-- ── Day keys ───────────────────────────────────────────────────────────────────

test("InsightsWidgets.DayKeys covers every day inclusive of both ends", function()
  local keys = W.DayKeys(NOW - 2 * DAY, NOW)
  assertEqual(#keys, 3)
  assertEqual(keys[3], os.date("%Y-%m-%d", NOW))
end)

test("InsightsWidgets.DayKeys includes the quiet days in between", function()
  -- A strip that plots only active days compresses a fortnight of silence into no space and lies
  -- about the shape of the history, so the gaps must be present as zero-height buckets.
  local keys = W.DayKeys(NOW - 9 * DAY, NOW)
  assertEqual(#keys, 10)
end)

test("InsightsWidgets.DayKeys caps a long span to the most recent bars", function()
  local keys = W.DayKeys(NOW - 200 * DAY, NOW, 30)
  assertEqual(#keys, 30)
  assertEqual(keys[30], os.date("%Y-%m-%d", NOW), "the cap keeps the NEWEST days")
end)

test("InsightsWidgets.DayKeys is empty without both ends, or when they are inverted", function()
  assertEqual(#W.DayKeys(nil, NOW), 0)
  assertEqual(#W.DayKeys(NOW, nil), 0)
  assertEqual(#W.DayKeys(NOW, NOW - DAY), 0)
end)

--- Run `fn` with the client's date() reading a zone whose offset is `before` hours until `change` and
--- `after` hours from it on, whatever zone the machine is in.
local function inZone(before, after, change, fn)
  local saved = mocks.date
  mocks.date = function(fmt, ts)
    if fmt:sub(1, 1) == "!" then return saved(fmt, ts) end
    return saved("!" .. fmt, ts + (ts < change and before or after) * 3600)
  end
  local ok, err = pcall(fn)
  mocks.date = saved
  if not ok then error(err, 0) end
end

test("InsightsWidgets.DayKeys lists every day once when the clocks go back, the newest included", function()
  -- Los Angeles: daylight saving ends 2026-11-01 09:00 UTC. The span is 21 days at local noon.
  -- red under: a walk by 86,400 seconds, which lands at 23:00 the day before from the change on, so
  -- 2026-11-01 came twice and the newest day not at all (TS-2 of docs/test-sim/2026-12-30/).
  local change = 1793523600
  inZone(-7, -8, change, function()
    local last = change + 9 * DAY + 11 * 3600    -- 2026-11-10, noon
    local keys = W.DayKeys(last - 20 * DAY, last)
    assertEqual(#keys, 21)
    assertEqual(keys[1], "2026-10-21")
    assertEqual(keys[12], "2026-11-01", "the day of the change")
    assertEqual(keys[13], "2026-11-02", "and it is listed once")
    assertEqual(keys[21], "2026-11-10", "the newest day has its bar")
    local capped = W.DayKeys(last - 20 * DAY, last, 5)
    assertEqual(#capped, 5)
    assertEqual(capped[5], "2026-11-10", "the cap keeps the newest day too")
  end)
end)

test("InsightsWidgets.DayKeys lists every day once when the clocks go forward", function()
  -- Los Angeles: daylight saving starts 2026-03-08 10:00 UTC.
  local change = 1772964000
  inZone(-8, -7, change, function()
    local last = change + 2 * DAY - 9 * 3600     -- 2026-03-09, 18:00
    local keys = W.DayKeys(last - 4 * DAY, last)
    assertEqual(table.concat(keys, " "), "2026-03-05 2026-03-06 2026-03-07 2026-03-08 2026-03-09")
  end)
end)

test("Util.ShortDay compacts an ISO day key for the axis", function()
  assertEqual(NS.Util.ShortDay("2026-07-04"), "7/4")
  assertEqual(NS.Util.ShortDay("nonsense"), "nonsense")
  assertEqual(NS.Util.DayText("nonsense"), "nonsense")
end)

-- ── Sorting + normalizing ──────────────────────────────────────────────────────

test("InsightsWidgets.SortedByCount ranks count-desc then key-asc", function()
  local rows = W.SortedByCount({ zebra = 2, apple = 2, mango = 5 })
  assertEqual(rows[1].key, "mango")
  assertEqual(rows[2].key, "apple")
  assertEqual(rows[3].key, "zebra")
end)

test("InsightsWidgets.NormalizeFractions makes the largest bar fill its track", function()
  local rows = W.NormalizeFractions({ { frac = 5 }, { frac = 10 }, { frac = 0 } })
  assertEqual(rows[2].frac, 1)
  assertEqual(rows[1].frac, 0.5)
  assertEqual(rows[3].frac, 0)
end)

test("InsightsWidgets.NormalizeFractions leaves an all-zero list alone", function()
  local rows = W.NormalizeFractions({ { frac = 0 }, { frac = 0 } })
  assertEqual(rows[1].frac, 0, "no division by zero")
end)

-- ── Stacked bars ───────────────────────────────────────────────────────────────

test("InsightsWidgets.StackSegments orders segments by their global rank", function()
  local segs = W.StackSegments({ B = 1, A = 5 }, { "A", "B" })
  assertEqual(segs[1].key, "A")
  assertEqual(segs[2].key, "B")
  -- Reversing the global order reverses the segments, whatever the magnitudes are.
  segs = W.StackSegments({ B = 1, A = 5 }, { "B", "A" })
  assertEqual(segs[1].key, "B")
end)

test("InsightsWidgets.StackSegments returns the row's total", function()
  local _, total = W.StackSegments({ A = 5, B = 1 }, { "A", "B" })
  assertEqual(total, 6)
end)

test("InsightsWidgets.StackSegments lumps the overflow into one Other segment, last", function()
  local mags, order = {}, {}
  for i = 1, 12 do
    mags["k" .. i] = 13 - i
    order[i] = "k" .. i
  end
  local segs = W.StackSegments(mags, order, 4)
  assertEqual(#segs, 4, "three kept plus one Other")
  assertEqual(segs[4].key, "__OTHER__")
  -- The Other segment carries everything the cut dropped.
  local kept = segs[1].mag + segs[2].mag + segs[3].mag
  local all = 0
  for _, v in pairs(mags) do all = all + v end
  assertEqual(segs[4].mag, all - kept)
end)

test("InsightsWidgets.StackSegments drops zero and negative magnitudes", function()
  local segs = W.StackSegments({ A = 0, B = 3, C = -1 }, { "A", "B", "C" })
  assertEqual(#segs, 1)
  assertEqual(segs[1].key, "B")
end)

test("InsightsWidgets.BuildStackRows scales every row against the biggest row", function()
  local rows = W.BuildStackRows({ Alt = { BANK = 5 }, Main = { BANK = 10 } }, { "BANK" })
  assertEqual(rows[1].label, "Main", "the biggest row sorts first")
  assertEqual(rows[1].segments[1].frac, 1)
  assertEqual(rows[2].segments[1].frac, 0.5)
end)

test("InsightsWidgets.BuildStackRows breaks total ties on the label", function()
  local rows = W.BuildStackRows({ Zed = { BANK = 3 }, Abe = { BANK = 3 } }, { "BANK" })
  assertEqual(rows[1].label, "Abe")
end)

-- ── Back-to-back (x Deposits/Withdrawals) rows ────────────────────────────────
-- The whole point of the form is that the split sits on ONE vertical line in every row, which
-- only holds if both sides share a single scale. These pin that.

test("InsightsWidgets.BuildBackToBackRows scales both sides against one shared maximum", function()
  -- Largest single magnitude anywhere is Main's 10 deposits, so that fills its half exactly and
  -- everything else -- including the OTHER direction -- is measured against the same 10.
  local rows, scale = W.BuildBackToBackRows(
    { Main = { DEPOSIT = 10, WITHDRAW = 5 }, Alt = { DEPOSIT = 2, WITHDRAW = 4 } },
    "DEPOSIT", "WITHDRAW")
  assertEqual(scale, 10)
  assertEqual(rows[1].label, "Main", "the biggest total sorts first")
  assertEqual(rows[1].rightFrac, 1)
  assertEqual(rows[1].leftFrac, 0.5)
  assertEqual(rows[2].rightFrac, 0.2, "the second row uses the SAME scale, not its own")
  assertEqual(rows[2].leftFrac, 0.4)
end)

test("InsightsWidgets.BuildBackToBackRows reports each side's raw magnitude and the total",
  function()
    local rows = W.BuildBackToBackRows({ Main = { DEPOSIT = 7, WITHDRAW = 3 } },
      "DEPOSIT", "WITHDRAW")
    assertEqual(rows[1].rightMag, 7)
    assertEqual(rows[1].leftMag, 3)
    assertEqual(rows[1].total, 10)
    assertEqual(rows[1].value, "10")
  end)

test("InsightsWidgets.BuildBackToBackRows gives a one-sided row a zero-width other half", function()
  local rows = W.BuildBackToBackRows({ Main = { DEPOSIT = 4 } }, "DEPOSIT", "WITHDRAW")
  assertEqual(rows[1].rightFrac, 1)
  assertEqual(rows[1].leftFrac, 0, "an absent direction contributes nothing, not a stub bar")
  assertEqual(rows[1].leftMag, 0)
end)

test("InsightsWidgets.BuildBackToBackRows breaks total ties on the label", function()
  local rows = W.BuildBackToBackRows(
    { Zed = { DEPOSIT = 3 }, Abe = { DEPOSIT = 3 } }, "DEPOSIT", "WITHDRAW")
  assertEqual(rows[1].label, "Abe")
end)

test("InsightsWidgets.BuildBackToBackRows survives an all-zero matrix", function()
  -- Every magnitude zero must yield zero-width halves, never a divide by zero.
  local rows, scale = W.BuildBackToBackRows({ Main = { DEPOSIT = 0, WITHDRAW = 0 } },
    "DEPOSIT", "WITHDRAW")
  assertEqual(scale, 0)
  assertEqual(rows[1].rightFrac, 0)
  assertEqual(rows[1].leftFrac, 0)
end)

test("InsightsWidgets.BuildBackToBackRows of an empty matrix is empty", function()
  assertEqual(#W.BuildBackToBackRows({}, "DEPOSIT", "WITHDRAW"), 0)
end)

test("InsightsWidgets.BuildStackRows tips each segment with its category and value", function()
  local rows = W.BuildStackRows({ Main = { BANK = 4 } }, { "BANK" },
    { catLabelOf = function() return "Character Bank" end })
  assertEqual(rows[1].segments[1].tip, "Character Bank: 4")
end)

test("InsightsWidgets.BuildStackRows of an empty matrix is empty", function()
  assertEqual(#W.BuildStackRows({}, { "BANK" }), 0)
  assertEqual(#W.BuildStackRows(nil, { "BANK" }), 0)
end)

-- The four formatter defaults, pinned: an omitted formatter falls back, a FALSY one falls back the
-- same way (that is `opts.x or <default>` semantics, and it is what a reader would get wrong first),
-- and labelColorOf alone has no default so labelColor stays nil. Breaking any one default read —
-- dropping the `or`, or answering something other than W.NEUTRAL — fails this test.
--
-- What this test does NOT pin, and no behavioral test can: how those defaults are applied. The
-- reverted `withDefaults` options bag produced identical output for every input; it was reverted for
-- allocation and lookup cost, not behavior. The guard against it coming back is the rationale in
-- modules/InsightsWidgets.lua and in docs/superpowers/plans/2026-08-04-ccn-elimination.md, not a case
-- here. Do not add a case that claims otherwise.
test("InsightsWidgets.BuildStackRows falls back to tostring and the neutral color", function()
  local rows = W.BuildStackRows({ [7] = { BANK = 4 } }, { "BANK" })
  assertEqual(rows[1].label, "7", "labelOf defaults to tostring")
  assertEqual(rows[1].value, "4", "valueFmt defaults to tostring")
  assertEqual(rows[1].segments[1].tip, "BANK: 4", "catLabelOf defaults to tostring")
  assertEqual(rows[1].segments[1].color, W.NEUTRAL, "colorOf defaults to the neutral color")
  assertEqual(rows[1].labelColor, nil, "labelColorOf has no default")

  local falsy = W.BuildStackRows({ [7] = { BANK = 4 } }, { "BANK" },
    { labelOf = false, colorOf = false, catLabelOf = false, valueFmt = false })
  assertEqual(falsy[1].label, "7", "a false override falls back, same as `or`")
  assertEqual(falsy[1].segments[1].color, W.NEUTRAL)
end)

-- ── Pools ──────────────────────────────────────────────────────────────────────

test("InsightsWidgets pools reuse a released widget instead of building another", function()
  local pool = W.NewPool()
  local built = 0
  local factory = function()
    built = built + 1
    return { Show = function() end, Hide = function() end }
  end
  W.Acquire(pool, factory)
  W.Acquire(pool, factory)
  assertEqual(built, 2)
  W.ReleaseAll(pool)
  assertEqual(#pool.active, 0)
  assertEqual(#pool.free, 2)
  W.Acquire(pool, factory)
  W.Acquire(pool, factory)
  assertEqual(built, 2, "a second pass must allocate nothing")
  W.ReleaseAll(pool)
end)

-- ── Card values ────────────────────────────────────────────────────────────────

test("Insights.CardValues renders every declared card", function()
  local v = I.CardValues({ entries = 12, itemsDeposited = 30, itemsWithdrawn = 8, netItems = 22,
    distinctItems = 5, distinctChars = 2, activeDays = 3,
    moneyIn = 20000, moneyOut = 5000, netMoney = 15000, moneyMoved = 25000,
    firstTs = NOW - DAY, lastTs = NOW, busiestDay = { day = "2026-02-01", count = 9 },
    topStore = { store = "GUILD_BANK", count = 7 } })
  assertEqual(v.movements, "12")
  assertEqual(v.itemsIn, "30")
  assertEqual(v.itemsOut, "8")
  assertEqual(v.distinctItems, "5")
  assertEqual(v.chars, "2")
  assertEqual(v.activeDays, "3")
  assertEqual(v.topStore, "Guild Bank")
  assertEqual(v.itemsMoved, "38")
  assertEqual(v.goldIn, "2g")
  assertEqual(v.goldOut, "50s")
  assertTrue(v.netItems:find("+22", 1, true) ~= nil, "net items is signed")
  assertTrue(v.netGold:find("40ff40", 1, true) ~= nil, "net gold is signed and colored")
  assertTrue(v.busiest:find("01-Feb-2026", 1, true) ~= nil)
  assertTrue(v.busiest:find("(9)", 1, true) ~= nil, "the busiest day carries its count")
  assertTrue(v.span:find("\226\128\147", 1, true) ~= nil, "the range uses an en-dash")
end)

test("Insights.CardValues shows a dash where there is genuinely nothing", function()
  local v = I.CardValues({})
  assertEqual(v.movements, "0", "a count of nothing is zero, not a dash")
  assertEqual(v.span, "\226\128\148", "no date range at all is a dash")
  assertEqual(v.busiest, "\226\128\148")
end)

test("Insights.CardValues survives being handed nothing at all", function()
  local v = I.CardValues(nil)
  assertEqual(v.movements, "0")
end)

test("Insights.CardValues covers every card the panel declares", function()
  -- CARD_DEFS is local to modules/Insights.lua, so this cannot read it directly. Instead it drives
  -- I:Attach, whose card frames ARE built one-per-CARD_DEFS-entry (see I:Attach), and checks every
  -- key that produced a card also has a value. That way a newly added card with no CardValues entry
  -- fails here automatically, rather than requiring this list to be kept in sync by hand.
  if not I.pane then I:Attach(T.mocks.CreateFrame()) end
  assertTrue(next(I.cards) ~= nil, "the panel must have built at least one card")
  local values = I.CardValues({ entries = 1 })
  for key in pairs(I.cards) do
    assertTrue(values[key] ~= nil, "card '" .. key .. "' has no value")
  end
end)

test("Insights.CardValues no longer produces value or biggest-move cards", function()
  local v = I.CardValues({ entries = 3, itemsDeposited = 10, itemsWithdrawn = 4 })
  assertEqual(v.value, nil)
  assertEqual(v.biggest, nil)
end)

test("Insights.CardValues reports items moved and the top store", function()
  local v = I.CardValues({
    entries = 3, itemsDeposited = 10, itemsWithdrawn = 4,
    topStore = { store = "GUILD_BANK", count = 7 },
  })
  assertEqual(v.itemsMoved, "14")
  assertEqual(v.topStore, "Guild Bank")
end)

test("Insights.CardValues em-dashes the top store on an empty slice", function()
  assertEqual(I.CardValues({}).topStore, "\226\128\148")
end)

test("Insights.SummaryLine names the scope and the count", function()
  assertEqual(I.SummaryLine("filtered", 12), "computed scope=filtered, 12 movements")
end)

-- ── Render smoke test ──────────────────────────────────────────────────────────
-- Insights deliberately computes against the Browser's SHARED filter, which means these cases have
-- to state the filter they expect rather than inherit whatever the last suite left behind — opening
-- the ledger window scopes it to the current character, which would silently empty every fixture.
local function unfiltered()
  NS.Browser.activeFilter = {}
end
-- Attach the real panel to a stub pane and drive a full layout pass. The math above is unit-tested
-- in isolation; this proves the ~16 sections actually bind against a Stats result without raising,
-- which is the failure mode that would otherwise only show up in-game.

test("Insights:Attach and Refresh survive an empty ledger", function()
  unfiltered()
  NS.db.global.ledger = {}
  I:Attach(T.mocks.CreateFrame())
  assertTrue(I.content ~= nil, "the panel built")
  I:Refresh()
  assertEqual((I.stats.totals or {}).entries, 0)
end)

test("Insights:Refresh lays out every section against a populated ledger", function()
  unfiltered()
  local stores = { "BANK", "WARBAND_BANK", "GUILD_BANK" }
  local chars = { { "Samplemage-Samplerealm", "MAGE" }, { "Mocksneak-Mockrealm", "ROGUE" } }
  local ledger = {}
  for i = 1, 24 do
    local who = chars[(i % #chars) + 1]
    ledger[#ledger + 1] = {
      ts = NOW - (i % 6) * DAY, char = who[1], classFile = who[2],
      kind = "ITEM", direction = (i % 3 == 0) and "WITHDRAW" or "DEPOSIT",
      store = stores[(i % #stores) + 1],
      itemID = 2589 + (i % 4), itemName = "Item " .. (i % 4), quality = i % 5,
      itemType = "Tradegoods", itemSubType = "Cloth", quantity = i,
      zone = (i % 2 == 0) and "Valdrakken" or "Dornogal",
    }
  end
  -- Two coin movements, so the GOLD section is exercised too.
  ledger[#ledger + 1] = { ts = NOW, char = "Samplemage-Samplerealm", classFile = "MAGE",
    kind = "MONEY", direction = "DEPOSIT", store = "WARBAND_BANK",
    itemName = "Gold", quantity = 500000, zone = "Valdrakken" }
  ledger[#ledger + 1] = { ts = NOW - DAY, char = "Mocksneak-Mockrealm", classFile = "ROGUE",
    kind = "MONEY", direction = "WITHDRAW", store = "GUILD_BANK",
    itemName = "Gold", quantity = 120000, zone = "Valdrakken" }
  NS.db.global.ledger = ledger

  I:Refresh()
  assertEqual(I.stats.totals.entries, 26)
  assertTrue(I.stats.totals.moneyMoved > 0, "the GOLD section had data to render")
  NS.db.global.ledger = {}
end)

test("Insights:Refresh renders a slice with no gold at all", function()
  unfiltered()
  -- The GOLD divider and its two charts must hide rather than render empty: two blank charts under a
  -- banner read as a broken addon, not as "you moved no gold".
  NS.db.global.ledger = {
    { ts = NOW, char = "Samplemage-Samplerealm", classFile = "MAGE", kind = "ITEM", direction = "DEPOSIT",
      store = "BANK", itemID = 2589, itemName = "Linen Cloth", quality = 1,
      itemType = "Tradegoods", itemSubType = "Cloth", quantity = 5,
      zone = "Valdrakken" },
  }
  I:Refresh()
  assertEqual(I.stats.totals.moneyMoved, 0)
  assertEqual(I.stats.totals.entries, 1)
  NS.db.global.ledger = {}
end)

-- Regression: the GOLD guard is `<= 0`, the exact inversion of the `> 0` it was written as. An
-- `== 0` spelling agrees on the zero and positive cases but draws a GOLD banner and two charts for a
-- NEGATIVE total, which is the "this addon is broken" screen the guard exists to prevent. Stats
-- happens to sum two gross non-negative accumulators today, so this is driven through LayoutSections
-- directly — the guard must not depend on an invariant that lives in another file.
test("Insights: a negative moneyMoved hides the GOLD section rather than drawing it", function()
  unfiltered()
  NS.db.global.ledger = {
    { ts = NOW, char = "Samplemage-Samplerealm", classFile = "MAGE", kind = "ITEM", direction = "DEPOSIT",
      store = "BANK", itemID = 2589, itemName = "Linen Cloth", quality = 1,
      itemType = "Tradegoods", itemSubType = "Cloth", quantity = 5, zone = "Valdrakken" },
  }
  I:Refresh()

  local totals = {}
  for k, v in pairs(I.stats.totals) do totals[k] = v end

  -- The zero case, as the baseline: no gold chrome, and a known end-of-pane y.
  totals.moneyMoved = 0
  local yZero = I:LayoutSections(0, 400, I.stats, totals)

  -- Show the gold chrome first, so the assertions below can only pass if LayoutSections hid it
  -- again. (The two gold HEADERS are FontStrings, whose shown state the headless stub does not
  -- track — the divider and the strip are real frames, and the y equality covers the rest.)
  I.dividers.gold:Show()
  I.strips.goldDay:Show()

  totals.moneyMoved = -1
  local yNeg = I:LayoutSections(0, 400, I.stats, totals)

  assertFalse(I.dividers.gold:IsShown(), "the GOLD divider stays hidden")
  assertFalse(I.strips.goldDay:IsShown(), "the gold-per-day strip stays hidden")
  assertEqual(yNeg, yZero, "a negative total consumes no vertical space, same as a zero one")
  NS.db.global.ledger = {}
end)

test("Insights: the four direction-split companions render without raising", function()
  unfiltered()
  NS.db.global.ledger = {
    { ts = NOW, char = "Samplemage-Samplerealm", classFile = "MAGE", kind = "ITEM", direction = "DEPOSIT",
      store = "BANK", itemID = 2589, itemName = "Linen Cloth", quality = 1,
      itemType = "Tradegoods", itemSubType = "Cloth", quantity = 5, zone = "Valdrakken" },
    { ts = NOW - DAY, char = "Samplemage-Samplerealm", classFile = "MAGE", kind = "ITEM",
      direction = "WITHDRAW", store = "GUILD_BANK", itemID = 4306, itemName = "Silk Cloth",
      quality = 2, itemType = "Tradegoods", itemSubType = "Cloth", quantity = 2,
      zone = "Valdrakken" },
  }
  I:Refresh()
  assertTrue(next(I.stats.qualityByDirection) ~= nil, "the quality split had data")
  assertTrue(next(I.stats.storeByDirection) ~= nil, "the store split had data")
  NS.db.global.ledger = {}
end)

-- ── Icon markup must survive truncation ────────────────────────────────────────
-- Regression: the class icon was concatenated into the label BEFORE W.Truncate cut it at 17
-- bytes, so the cut landed inside the |T...|t escape and WoW rendered the raw texture path.

test("Insights.BarLabel truncates the name and leaves the icon escape intact", function()
  local icon = "|TInterface\\TargetingFrame\\UI-Classes-Circles:12:12:0:0:256:256:0:64:0:64|t "
  local out = I.BarLabel({ icon = icon, label = "Samplelongcharactername", labelMax = 14 })
  assertTrue(out:sub(1, #icon) == icon, "the icon escape is emitted whole and unmodified")
  assertTrue(out:find("|t", 1, true) ~= nil, "the escape is still closed")
  -- The budget applies to the NAME only: the rendered label is the icon verbatim followed by
  -- exactly what W.Truncate makes of the name. Asserting that relationship rather than a byte
  -- count keeps the test honest if the ellipsis ever changes.
  assertEqual(out, icon .. (W.Truncate("Samplelongcharactername", 14)),
    "only the name passes through the budget")
end)

test("Insights.BarLabel is a plain truncation when there is no icon", function()
  assertEqual(I.BarLabel({ label = "Bank" }), "Bank")
end)

test("Insights: character bars carry the icon out of band", function()
  -- Drive the REAL row builder (I:Refresh -> I:Layout -> LayoutSections), rather than hand-building
  -- a row, so this actually regresses if the production code goes back to concatenating the icon
  -- into `label` before truncation. Capture the rows LayoutSections hands to RenderBars for the
  -- character-bar section by temporarily wrapping I:RenderBars.
  unfiltered()
  NS.db.global.ledger = {
    { ts = NOW, char = "Samplelongcharactername-Samplerealm", classFile = "MAGE", kind = "ITEM",
      direction = "DEPOSIT", store = "BANK", itemID = 2589, itemName = "Linen Cloth", quality = 1,
      itemType = "Tradegoods", itemSubType = "Cloth", quantity = 5, zone = "Valdrakken" },
  }
  local captured
  local original = I.RenderBars
  I.RenderBars = function(self, poolKey, headerKey, rows, y, w, legendPool)
    if headerKey == "char" then captured = rows end
    return original(self, poolKey, headerKey, rows, y, w, legendPool)
  end
  local ok, err = pcall(function() I:Refresh() end)
  I.RenderBars = original
  NS.db.global.ledger = {}
  if not ok then error(err, 0) end

  assertTrue(captured ~= nil and #captured > 0, "the character-bar section built at least one row")
  local row = captured[1]
  assertEqual(row.label:find("|T", 1, true), nil, "the row's label field holds no markup")
  assertTrue(row.icon ~= nil and row.icon:find("|T", 1, true) ~= nil,
    "the icon markup is carried out of band on its own field")
  -- The truncation guard itself: I.BarLabel must still emit the icon whole and keep the escape closed.
  local out = I.BarLabel(row)
  assertTrue(out:sub(1, #row.icon) == row.icon, "the icon escape is emitted whole and unmodified")
  assertTrue(out:find("|t", 1, true) ~= nil, "the escape is still closed")
end)

test("InsightsWidgets exports the split bar's two-part height", function()
  assertEqual(W.SPLIT_H, 22)
  assertEqual(W.SPLIT_CAPTION_H, 14)
end)

test("InsightsWidgets pools list panels, each carrying its own row pool", function()
  local parent = T.mocks.CreateFrame()
  local pool = W.NewPool()
  local a = W.Acquire(pool, function() return W.MakeListPanel(parent) end)
  local b = W.Acquire(pool, function() return W.MakeListPanel(parent) end)
  W.SetPanelTitle(a, "Top Items")
  assertTrue(a ~= b, "two acquisitions yield two distinct panels")
  -- Rows are parented to a specific panel at creation, so two live panels sharing one row pool
  -- would re-parent rows across panels and corrupt the layout. Assert the pools are SEPARATE
  -- objects: a module-level pool would satisfy "not nil" while still being the bug.
  assertTrue(a._rows ~= nil and b._rows ~= nil, "each pooled panel owns a row pool")
  assertTrue(a._rows ~= b._rows, "and the two pools are distinct")
  -- ReleasePanels must release each panel's ROWS as well as the panels, or rows leak on screen
  -- between refreshes.
  W.Acquire(a._rows, function() return W.MakeListRow(a) end)
  assertEqual(#a._rows.active, 1, "the row is checked out")
  W.ReleasePanels(pool)
  assertEqual(#pool.active, 0, "releasing empties the active panel list")
  assertEqual(#a._rows.active, 0, "and releases that panel's rows with it")
  local c = W.Acquire(pool, function() return W.MakeListPanel(parent) end)
  assertTrue(c == a or c == b, "a released panel is reused, never re-allocated")
end)

test("InsightsWidgets.MakeCard builds every headline on one base font template", function()
  local a = W.MakeCard(T.mocks.CreateFrame())
  local b = W.MakeCard(T.mocks.CreateFrame())
  -- The caption is the FIRST font string a card creates; the headline follows it, as it stands under
  -- it. Asserting the template is what catches a reintroduced second, smaller template for the wide
  -- cards.
  assertEqual(a.__fontTemplates[2], "GameFontNormalHuge")
  assertEqual(b.__fontTemplates[2], "GameFontNormalHuge")
  assertEqual(a.__fontTemplates[1], "GameFontHighlightSmall", "the caption keeps its own small template")
end)

test("Insights: the reorganized list section renders every group", function()
  unfiltered()
  local stores = { "BANK", "WARBAND_BANK", "GUILD_BANK" }
  local ledger = {}
  for i = 1, 18 do
    ledger[#ledger + 1] = {
      ts = NOW - (i % 5) * DAY, char = "Samplemage-Samplerealm", classFile = "MAGE",
      kind = "ITEM", direction = (i % 3 == 0) and "WITHDRAW" or "DEPOSIT",
      store = stores[(i % #stores) + 1],
      itemID = 2589 + (i % 4), itemName = "Item " .. (i % 4), quality = i % 5,
      itemType = "Tradegoods", itemSubType = "Cloth", quantity = i,
      zone = (i % 2 == 0) and "Valdrakken" or "Dornogal",
    }
  end
  NS.db.global.ledger = ledger
  I:Refresh()
  assertTrue(#I.stats.topItemsIn > 0, "the deposits ranking has rows")
  assertTrue(#I.stats.topItemsOut > 0, "the withdrawals ranking has rows")
  assertTrue(#I.stats.topTypeSub > 0, "the type/sub-type ranking has rows")
  assertTrue(#I.panelPool.active > 0, "panels were acquired from the pool")
  -- A second pass must reuse, never re-allocate.
  local first = #I.panelPool.active + #I.panelPool.free
  I:Refresh()
  assertEqual(#I.panelPool.active + #I.panelPool.free, first, "panels are pooled, not leaked")
  NS.db.global.ledger = {}
end)

-- ── Hover tips carry the value ─────────────────────────────────────────────────

test("Insights.ElementTip pairs the full label with the figure the element shows", function()
  assertEqual(I.ElementTip("Character Bank", "12  67%"), "Character Bank:  12  67%")
end)

test("Insights.ElementTip falls back to the bare label when there is no value", function()
  assertEqual(I.ElementTip("Character Bank", nil), "Character Bank")
  assertEqual(I.ElementTip("Character Bank", ""), "Character Bank")
end)

test("Insights: a bar's tip carries its untruncated label AND its value", function()
  -- The bar prints the value and a TRUNCATED label, so the tip is the only place the full name
  -- and the number appear together.
  local captured
  local original = I.RenderBars
  I.RenderBars = function(self, poolKey, headerKey, rows, yy, ww, legendKey)
    if headerKey == "store" then captured = rows end
    return original(self, poolKey, headerKey, rows, yy, ww, legendKey)
  end
  unfiltered()
  NS.db.global.ledger = {
    { ts = NOW, char = "Samplemage-Samplerealm", classFile = "MAGE", kind = "ITEM", direction = "DEPOSIT",
      store = "BANK", itemID = 2589, itemName = "Linen Cloth", quality = 1,
      itemType = "Tradegoods", itemSubType = "Cloth", quantity = 5, zone = "Valdrakken" },
  }
  I:Refresh()
  I.RenderBars = original
  assertTrue(captured ~= nil, "the store chart rendered")
  local tip = I.ElementTip(captured[1].fullLabel or captured[1].label, captured[1].value)
  assertTrue(tip:find("Character Bank", 1, true) ~= nil, "the tip names the store")
  assertTrue(tip:find("1", 1, true) ~= nil, "and carries its count")
  NS.db.global.ledger = {}
end)

-- The headline split must obey the same side-to-direction rule as every companion chart below it:
-- withdrawals LEFT of the center axis, deposits RIGHT, both scaled so the larger side fills its
-- half. This is the whole point of the form — a chart family that flips sides teaches nothing.
test("Insights: the headline split puts withdrawals left, deposits right, peak-scaled", function()
  local left, right
  local original = W.PlaceSplitBar
  W.PlaceSplitBar = function(bar, host, x, y, barW, l, r)
    left, right = l, r
    return original(bar, host, x, y, barW, l, r)
  end
  unfiltered()
  -- Three deposits, one withdrawal: deposits fill their half, withdrawals show as a third of it.
  local ledger = {}
  for i = 1, 4 do
    ledger[i] = { ts = NOW - i, char = "Samplemage-Samplerealm", classFile = "MAGE", kind = "ITEM",
      direction = (i == 4) and "WITHDRAW" or "DEPOSIT", store = "BANK",
      itemID = 2589, itemName = "Linen Cloth", quality = 1,
      itemType = "Tradegoods", itemSubType = "Cloth", quantity = 1, zone = "Valdrakken" }
  end
  NS.db.global.ledger = ledger
  I:Refresh()
  W.PlaceSplitBar = original
  assertTrue(left ~= nil, "the headline split rendered")
  assertTrue(left.text:find("Withdrawals", 1, true) == 1, "the left half is the withdrawal side")
  assertTrue(right.text:find("Deposits", 1, true) == 1, "the right half is the deposit side")
  assertEqual(right.frac, 1)
  assertEqual(left.frac, 1 / 3)
  NS.db.global.ledger = {}
end)

test("Insights: a back-to-back half's tip carries its count and its share of the row", function()
  local captured
  local original = I.RenderBackToBack
  I.RenderBackToBack = function(self, poolKey, headerKey, rows, yy, ww)
    if headerKey == "storeDir" then captured = rows end
    return original(self, poolKey, headerKey, rows, yy, ww)
  end
  unfiltered()
  -- Three deposits and one withdrawal at the same store: 75% / 25%.
  local ledger = {}
  for i = 1, 4 do
    ledger[i] = { ts = NOW - i, char = "Samplemage-Samplerealm", classFile = "MAGE", kind = "ITEM",
      direction = (i == 4) and "WITHDRAW" or "DEPOSIT", store = "BANK",
      itemID = 2589, itemName = "Linen Cloth", quality = 1,
      itemType = "Tradegoods", itemSubType = "Cloth", quantity = 1, zone = "Valdrakken" }
  end
  NS.db.global.ledger = ledger
  I:Refresh()
  I.RenderBackToBack = original
  assertTrue(captured ~= nil, "the store x direction chart rendered")
  assertEqual(captured[1].rightTip, "Deposit: 3 (75%)")
  assertEqual(captured[1].leftTip, "Withdraw: 1 (25%)")
  NS.db.global.ledger = {}
end)

-- ── Characterization: BuildBackToBackRows' whole row shape (GI-BL-02) ────────────────────────
-- Pinned field by field before the function was split below CCN 15.

local function rowString(r)
  return table.concat({ tostring(r.key), tostring(r.label), tostring(r.labelColor),
    tostring(r.rightMag), tostring(r.leftMag), tostring(r.total), tostring(r.rightFrac),
    tostring(r.leftFrac), tostring(r.value) }, "|")
end

test("InsightsWidgets.BuildBackToBackRows characterization: every field, with the defaults", function()
  local rows, scale = W.BuildBackToBackRows({ A = { R = 4, L = -2 }, B = false, C = { R = 1 } }, "R", "L")
  assertEqual(scale, 4)
  assertEqual(#rows, 3)
  assertEqual(rowString(rows[1]), "A|A|nil|4|0|4|1|0|4", "a negative magnitude is not clamped to 0")
  assertEqual(rowString(rows[2]), "C|C|nil|1|0|1|0.25|0|1")
  assertEqual(rowString(rows[3]), "B|B|nil|0|0|0|0|0|0", "a missing magnitude table is not all-zero")
end)

test("InsightsWidgets.BuildBackToBackRows characterization: the three opts hooks", function()
  local color = { 1, 0, 0 }
  local rows = W.BuildBackToBackRows({ k = { R = 2, L = 6 } }, "R", "L", {
    labelOf = function(key) return "label-" .. key end,
    labelColorOf = function() return color end,
    valueFmt = function(total) return total .. " moves" end,
  })
  assertEqual(rows[1].label, "label-k")
  assertTrue(rows[1].labelColor == color)
  assertEqual(rows[1].value, "8 moves")
  assertEqual(rows[1].rightFrac, 2 / 6)
  assertEqual(rows[1].leftFrac, 1)
end)

test("InsightsWidgets.BuildBackToBackRows characterization: nothing in, nothing out", function()
  local rows, scale = W.BuildBackToBackRows(nil, "R", "L")
  assertEqual(#rows, 0)
  assertEqual(scale, 0)
end)

-- ── The heatmap: when the bank is used (BL-169, LibKa0s#169) ───────────────────────────────────

-- Two movements on one Thursday at 14:00, one on a Sunday at 00:10. Local times, so the fixture is
-- the same on every machine.
local THURSDAY = os.time({ year = 2026, month = 11, day = 5, hour = 14, min = 30, sec = 0 })
local SUNDAY   = os.time({ year = 2026, month = 11, day = 8, hour = 0, min = 10, sec = 0 })
local function movement(ts, store)
  return { ts = ts, char = "Samplemage-Samplerealm", classFile = "MAGE", kind = "ITEM",
           direction = "DEPOSIT", store = store or "BANK", itemID = 2589, itemName = "Linen Cloth",
           quality = 1, itemType = "Tradegoods", itemSubType = "Cloth", quantity = 1 }
end
local function heatLedger() return { movement(THURSDAY), movement(THURSDAY + 60), movement(SUNDAY, "GUILD_BANK") } end

-- Paint `insights` over `rows` and answer the shown cells, row by row.
local function heatCells(ns, insights, rows)
  ns.Browser.activeFilter = {}
  ns.db.global.ledger = rows
  insights:Refresh()
  return insights.charts and insights.charts:Pool("heat").active or {}
end
local function tipOf(f)
  return type(f._tip) == "table" and table.concat(f._tip, "|") or tostring(f._tip)
end

test("Insights: the heatmap draws every weekday and hour, Monday first, under the weekday bars", function()
  -- red under: no byWeekdayHour section, a week that starts on Sunday, or a shifted hour
  local cells = heatCells(NS, I, heatLedger())
  assertTrue(I.headers.heat ~= nil and I.headers.heat:IsShown(), "the heading shows")
  assertEqual(I.headers.heat:GetText(), "When The Bank Is Used")
  assertEqual(#cells, 7 * 24)
  local thursday, sunday = cells[3 * 24 + 15], cells[6 * 24 + 1]
  assertEqual(tipOf(thursday), "Thursday 14:00|2 movements")
  assertEqual(tipOf(sunday), "Sunday 00:00|1 movement")
  assertEqual(tipOf(cells[1]), "Monday 00:00|0 movements")
  assertEqual(thursday._level, NS.Charts.K.HEAT_STEPS, "the busiest hour takes the top step")
  assertEqual(sunday._level, 5, "one of two is the middle step")
  assertEqual(cells[1]._level, 0, "an empty hour has no color")
  local _, _, _, _, heatY = I.headers.heat:GetPoint(1)
  local _, _, _, _, dayY = I.headers.weekday:GetPoint(1)
  assertTrue(heatY < dayY, "under the weekday bars")
end)

test("Insights: the heatmap's day and hour labels answer their sums, and the axis reads every sixth hour", function()
  heatCells(NS, I, heatLedger())
  local rows, axis = {}, {}
  for _, f in ipairs(I.charts:Pool("heatLabels").active) do
    local words = f.text:GetText()
    if words:match("^%d%d$") then axis[#axis + 1] = f
    elseif #words == 3 then rows[#rows + 1] = f end
  end
  assertEqual(#rows, 7)
  assertEqual(rows[1].text:GetText(), "Mon"); assertEqual(rows[7].text:GetText(), "Sun")
  assertEqual(table.concat(rows[4]._tip(4), "|"), "Thursday|2 movements")
  local words = {}
  for i, f in ipairs(axis) do words[i] = f.text:GetText() end
  assertEqual(table.concat(words, ","), "00,06,12,18")
  assertEqual(table.concat(axis[1]._tip(1), "|"), "00:00|1 movement")
end)

test("Insights: the heatmap follows a new slice and builds nothing on a second pass", function()
  heatCells(NS, I, heatLedger())
  local pool = I.charts:Pool("heat")
  local made = #pool.active + #pool.free
  local cells = heatCells(NS, I, { movement(SUNDAY) })
  assertEqual(#cells, 7 * 24)
  assertEqual(#pool.active + #pool.free, made, "the cells are pooled")
  assertEqual(tipOf(cells[3 * 24 + 15]), "Thursday 14:00|0 movements")
  assertEqual(tipOf(cells[6 * 24 + 1]), "Sunday 00:00|1 movement")
end)

test("Insights: an empty slice hides the heatmap with the rest", function()
  -- red under: no charts:ReleaseAll before I:Layout's empty-slice return (the cells stay on screen)
  heatCells(NS, I, heatLedger())
  local cells = heatCells(NS, I, {})
  assertFalse(I.headers.heat:IsShown())
  assertEqual(#cells, 0)
end)

test("Insights: without LibKa0s-Charts-1.0 the heatmap is skipped and the rest lays out", function()
  -- red under: a chart call with no guard on NS.Charts
  local m, ns, files = T.makeMocks(), {}, {}
  for _, path in ipairs(T.libka0sFiles) do
    if not path:find("/Charts", 1, true) then files[#files + 1] = path end
  end
  T.Loader.loadAll(files, ns, m)
  T.Loader.loadAll(T.Loader.tocFiles("BankLedger.toc"), ns, m)
  ns:InitDB()
  assertTrue(ns.Charts == nil, "the major is absent")
  ns.Insights:Attach(m.CreateFrame(), true)
  heatCells(ns, ns.Insights, heatLedger())
  assertTrue(ns.Insights.charts == nil)
  assertFalse(ns.Insights.headers.heat:IsShown(), "no heading over nothing")
  assertTrue(ns.Insights.headers.weekday:IsShown(), "the rest is drawn")
end)
