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
