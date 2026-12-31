-- tests/test_table_settings.lua: the table settings the review of 2026-12-30 built
-- (docs/settings/2026-12-30/, SC-1 and SC-2).
--
-- Each is resolved once into a local of core/Util.lua (options-ui-§29) and read from there while the
-- rows paint, so beside the default, the bounds and the draw, the cases walk every route that has to
-- refresh that cache: the seam, `/bl set`, a profile switch, a copy and a reset.

local T = _G.BL_TEST
local NS = T.NS
local mocks = T.mocks
local assertEqual, assertTrue = T.assertEqual, T.assertTrue
local test = T.upFirst(T.test)

local S, U, LT, SW, B = NS.Schema, NS.Util, NS.LedgerTable, NS.SessionWindow, NS.Browser

local function muted(fn)
  local saved = mocks.DEFAULT_CHAT_FRAME.AddMessage
  mocks.DEFAULT_CHAT_FRAME.AddMessage = function() end
  local ok, err = pcall(fn)
  mocks.DEFAULT_CHAT_FRAME.AddMessage = saved
  if not ok then error(err, 0) end
end

--- Run `fn`, then put every path in `paths` back to its default through the seam.
local function restoring(paths, fn)
  local ok, err = pcall(fn)
  for _, path in ipairs(paths) do S:Set(path, S:Default(path)) end
  if not ok then error(err, 0) end
end

--- Walk every profile route: `read` answers `changed` while a profile stores `value` at `key`, and
--- `stock` once it does not. A switch there and back, a copy, and the global reset.
local function profileRoutes(key, value, changed, stock, read)
  local db = NS.db
  db.sv.profiles.Alt = { settings = { [key] = value } }
  local ok, err = pcall(muted, function()
    db:SetProfile("Alt")
    assertEqual(read(), changed, "a profile switch left the old value cached")
    db:SetProfile("Default")
    assertEqual(read(), stock, "the switch back left Alt's value cached")
    db:CopyProfile("Alt")
    assertEqual(read(), changed, "a profile copy left the old value cached")
    NS.Slash:ResetEverything()
    assertEqual(read(), stock, "the reset left the old value cached")
  end)
  muted(function()
    if db:GetCurrentProfile() ~= "Default" then db:SetProfile("Default") end
    db:DeleteProfile("Alt")
    NS.Slash:ResetEverything()
  end)
  if not ok then error(err, 0) end
end

-- ── Row height ─────────────────────────────────────────────────────────────────

local ROW = "settings.rowHeight"

--- Both tables with rows on screen (the sample ledger and the session preview), while `fn` runs.
local function withBothTables(fn)
  muted(function()
    LT:SetTestMode(true)
    B:Show()
    B:SelectTab("History")
    if not SW.previewSession then SW:TogglePreview() end
  end)
  local ok, err = pcall(fn)
  muted(function()
    if SW.previewSession then SW:TogglePreview() end
    LT:SetTestMode(false)
    B:Hide()
  end)
  if not ok then error(err, 0) end
end

--- The rows of `tbl` stand `h` apart and are `h` high, cells and direction glyph included.
local function assertRows(tbl, h, name)
  local rows = tbl.rowPool.active
  assertTrue(#rows >= 2, name .. ": the fixture drew " .. #rows .. " rows")
  for i, row in ipairs(rows) do
    assertEqual(row:GetHeight(), h, name .. " row " .. i .. "'s height")
    assertEqual(row.cells.item:GetHeight(), h, name .. " row " .. i .. "'s item cell")
    assertEqual(row.dirGlyph:GetHeight(), h, name .. " row " .. i .. "'s direction glyph")
    local top
    for p = 1, row:GetNumPoints() do
      local point, _, _, _, y = row:GetPoint(p)
      if point == "TOP" then top = y end
    end
    assertEqual(top, -(i - 1) * h, name .. " row " .. i .. "'s place")
  end
end

test("Row height: the default is the 18 px both tables always drew", function()
  -- options-ui-§26. red under: any other default, or a table still reading a number of its own.
  assertEqual(S:Default(ROW), 18)
  assertEqual(NS.defaults.profile.settings.rowHeight, 18, "the defaults mirror disagrees")
  withBothTables(function()
    assertRows(LT, 18, "ledger")
    assertRows(SW, 18, "session")
  end)
end)

test("Row height: a change reaches both open tables at once, rows already built included", function()
  -- red under: a row sized only when it is built, or an onChange that repaints one table.
  restoring({ ROW }, function()
    withBothTables(function()
      S:Set(ROW, 26)
      assertRows(LT, 26, "ledger")
      assertRows(SW, 26, "session")
      S:Set(ROW, 14)
      assertRows(LT, 14, "ledger")
      assertRows(SW, 14, "session")
    end)
  end)
end)

test("Row height: the scroll bar stays on the row the table is showing", function()
  -- The bar counts pixels: left at the old height's figure, the next turn of the wheel would jump.
  -- red under: Util.RebindTables without keepScrollRow.
  local realOffset, at = mocks.FauxScrollFrame_GetOffset, nil
  restoring({ ROW }, function()
    withBothTables(function()
      LT.scroll.ScrollBar = { SetValue = function(_, v) at = v end }
      mocks.FauxScrollFrame_GetOffset = function(scroll) return scroll == LT.scroll and 10 or 0 end
      local ok, err = pcall(S.Set, S, ROW, 24)
      mocks.FauxScrollFrame_GetOffset = realOffset
      LT.scroll.ScrollBar = nil
      if not ok then error(err, 0) end
      assertEqual(at, 240, "row 10 at 24 px")
    end)
  end)
end)

test("Row height: /bl set holds it to 14 to 28, and a hand-edited value is clamped at the read", function()
  -- red under: a row with no min or max, or a read that trusts SavedVariables.
  restoring({ ROW }, function()
    muted(function() NS.Slash:CliSet(ROW .. " 99") end)
    assertEqual(S:Get(ROW), 28)
    assertEqual(U.RowHeight(), 28, "/bl set did not refresh the cached height")
    muted(function() NS.Slash:CliSet(ROW .. " 3") end)
    assertEqual(S:Get(ROW), 14)
    assertEqual(U.RowHeight(), 14)
    local g = NS.db.profile.settings
    for stored, want in pairs({ [400] = 28, [-5] = 14, [20.4] = 20, tall = 18 }) do
      g.rowHeight = stored
      U.ResolveTableSettings()
      assertEqual(U.RowHeight(), want, "stored " .. tostring(stored))
    end
  end)
end)

test("Row height: a profile switch, a copy and a reset each refresh the cached height", function()
  -- options-ui-§29. red under: NS.OnProfileEvent without Util.ResolveTableSettings.
  profileRoutes("rowHeight", 24, 24, 18, U.RowHeight)
end)

-- ── Date format and Time format ────────────────────────────────────────────────

local DATE, TIME = "settings.dateFormat", "settings.timeFormat"

-- 2026-07-11 21:05 local, the day and month distinct so a swapped pair shows.
local STAMP = os.time({ year = 2026, month = 7, day = 11, hour = 21, min = 5 })

--- The Date and Time cells and the Day heading the ledger table draws for one entry at STAMP.
local function drawn()
  local entry = { ts = STAMP, char = "A-R", kind = "ITEM", direction = "DEPOSIT", store = "BANK",
    itemID = 2589, itemName = "Linen Cloth", quantity = 1 }
  local row = LT:BuildRow()
  LT:BindRow(row, { kind = "row", entry = entry }, 1)
  local mode = LT.groupBy
  LT.groupBy = "day"
  local heading = LT:GroupEntries({ entry })[1].label
  LT.groupBy = mode
  return row.cells.date:GetText(), row.cells.time:GetText(), heading
end

test("Date and Time format: the defaults write exactly what the addon always wrote", function()
  -- options-ui-§26. red under: any other default.
  assertEqual(NS.defaults.profile.settings.dateFormat, S:Default(DATE), "the defaults mirror disagrees")
  assertEqual(NS.defaults.profile.settings.timeFormat, S:Default(TIME), "the defaults mirror disagrees")
  local d, t, heading = drawn()
  assertEqual(d, "11-Jul-2026")
  assertEqual(t, "21:05")
  assertEqual(heading, "Day: 11-Jul-2026")
end)

test("Date and Time format: every choice reaches the cells and the Day heading", function()
  -- red under: a Day label memoized in the old form, or a choice with no `fmt` of its own.
  local dates = { ["dd-mmm-yyyy"] = "11-Jul-2026", ["yyyy-mm-dd"] = "2026-07-11",
    ["dd/mm/yyyy"] = "11/07/2026", ["mm/dd/yyyy"] = "07/11/2026" }
  local times = { ["24h"] = "21:05", ["12h"] = "09:05 PM" }
  restoring({ DATE, TIME }, function()
    for _, opt in ipairs(NS.Constants.DATE_FORMATS) do
      S:Set(DATE, opt.value)
      local d, _, heading = drawn()
      assertEqual(d, dates[opt.value], opt.value)
      assertEqual(heading, "Day: " .. dates[opt.value], opt.value .. " heading")
      assertTrue(opt.text:find(dates[opt.value], 1, true) == 1, "the choice reads " .. opt.text)
    end
    for _, opt in ipairs(NS.Constants.TIME_FORMATS) do
      S:Set(TIME, opt.value)
      local _, t = drawn()
      assertEqual(t, times[opt.value], opt.value)
    end
  end)
end)

test("Date format: the open table regroups in the new form, its kept groups dropped", function()
  -- The groups are memoized with their labels, and the entries under them have not changed.
  -- red under: LT:OnFormatsChanged without `groupMemo.entries = nil`.
  restoring({ DATE }, function()
    withBothTables(function()
      local mode = LT.groupBy
      LT.groupBy = "day"
      LT:Refresh()
      local before = LT.displayList[1].label
      S:Set(DATE, "yyyy-mm-dd")
      local after = LT.displayList[1].label
      LT.groupBy = mode
      LT:Refresh()
      assertTrue(before:find("^Day: %d%d%-%a%a%a%-%d%d%d%d$") ~= nil, before)
      assertTrue(after:find("^Day: %d%d%d%d%-%d%d%-%d%d$") ~= nil, after)
    end)
  end)
end)

test("Date format: the open Insights tab redraws its date range", function()
  -- red under: Util.RefreshFormats without the Insights refresh.
  restoring({ DATE }, function()
    withBothTables(function()
      B:SelectTab("Insights")
      local real, n = NS.Insights.Refresh, 0
      NS.Insights.Refresh = function(...) n = n + 1 return real(...) end
      local ok, err = pcall(S.Set, S, DATE, "yyyy-mm-dd")
      NS.Insights.Refresh = real
      B:SelectTab("History")
      if not ok then error(err, 0) end
      assertEqual(n, 1, "Insights refreshes for one write")
    end)
  end)
end)

test("Date and Time format: the export never moves", function()
  -- red under: modules/Export.lua reading Util.FormatDate or FormatClock.
  local rows = { { ts = STAMP, char = "A-R", kind = "ITEM", direction = "DEPOSIT", store = "BANK",
    itemID = 2589, itemName = "Linen Cloth", quantity = 1 } }
  restoring({ DATE, TIME }, function()
    local before = NS.Export:CSV(rows)
    assertTrue(before:find("11-Jul-2026,21:05", 1, true) ~= nil, before)
    S:Set(DATE, "mm/dd/yyyy")
    S:Set(TIME, "12h")
    assertEqual(NS.Export:CSV(rows), before)
  end)
end)

test("Time format: the 12-hour clock widens its column and the window's floor, and both come back", function()
  -- red under: Util.RefreshFormats without B:SyncMinWidth, or a Time column that keeps 40 px.
  restoring({ TIME }, function()
    withBothTables(function()
      local col = LT:Column("time")
      local floor, frame = B:MinWidth(), B:GetWindow()
      local tableFloor = LT:MinFrameWidth()
      frame:SetWidth(floor)
      local bounds
      frame.GetResizeBounds = function() return floor, 100, 5000, 4000 end
      frame.SetResizeBounds = function(_, ...) bounds = { ... } end
      local ok, err = pcall(S.Set, S, TIME, "12h")
      frame.GetResizeBounds, frame.SetResizeBounds = nil, nil
      if not ok then error(err, 0) end
      assertEqual(col.width, 58)
      assertEqual(LT:MinFrameWidth(), tableFloor + 18)
      assertEqual(B._minW, B:MinWidth(), "the floor the bounds use")
      assertEqual(B:MinWidth(), floor + 18, "the table's floor is the window's")
      assertEqual(bounds[1], floor + 18, "the grip's smallest width")
      assertEqual(bounds[3], 5000, "the grip's largest width was dropped")
      assertTrue(frame:GetWidth() >= B:MinWidth(), "the window stayed under its floor")
      S:Set(TIME, "24h")
      assertEqual(col.width, 40)
      assertEqual(B:MinWidth(), floor)
      assertEqual(B._minW, floor)
    end)
  end)
end)

test("Date and Time format: /bl set refuses an unknown form, and a hand-edited one draws the default", function()
  -- red under: a row with no `values`, or a resolve that trusts SavedVariables.
  restoring({ DATE, TIME }, function()
    muted(function() NS.Slash:CliSet(DATE .. " yyyy-mm-dd") end)
    assertEqual((drawn()), "2026-07-11", "/bl set did not reach the cell")
    muted(function() NS.Slash:CliSet(DATE .. " nonsense") end)
    assertEqual(S:Get(DATE), "yyyy-mm-dd", "/bl set stored an unknown form")
    local g = NS.db.profile.settings
    g.dateFormat, g.timeFormat = "nonsense", 12
    U.ResolveTableSettings()
    local d, t = drawn()
    assertEqual(d, "11-Jul-2026")
    assertEqual(t, "21:05")
  end)
end)

test("Date and Time format: a profile switch, a copy and a reset each refresh the cached forms", function()
  -- options-ui-§29. red under: NS.OnProfileEvent without Util.ResolveTableSettings.
  profileRoutes("dateFormat", "yyyy-mm-dd", "2026-07-11", "11-Jul-2026", function() return U.FormatDate(STAMP) end)
  profileRoutes("timeFormat", "12h", "09:05 PM", "21:05", function() return U.FormatClock(STAMP) end)
end)
