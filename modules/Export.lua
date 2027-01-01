local addonName, NS = ...
-- `addonName` is consumed: the export modal's descriptor hands it to LibKa0s-Export-1.0, which
-- paints the modal and its copy window for this skin owner and finds this addon's close art by it.
NS.Export = NS.Export or {}
local E = NS.Export
local C = NS.Constants

-- LibKa0s-Export-1.0 (LibKa0s v1.138.0, LibKa0s#159): the serializer, its stepped job and the export
-- modal. Soft-optional, as every LibKa0s major here: with no library there is no export window, and
-- in game none is reachable either, because the filter bar that carries the Export button refuses to
-- build without the library.
local X = LibStub and LibStub("LibKa0s-Export-1.0", true)

-- ── The ledger table ────────────────────────────────────────────────────────────
-- Pure, unit-tested helpers. The library writes the text (Export.Serialize, Export.Job): RFC-4180
-- quoting, CRLF on every line, the last included, and every cell through its secret guard. Export is
-- called directly by the Browser (NS.Export:Open) -- it registers no bus message.

-- Ledger CSV columns, as LibKa0s-Export-1.0 columns: `key` and `label` are the header word, `export`
-- the cell. `ts` is followed by human `date` and `time`. Renamed raw columns carry a *Raw suffix
-- beside a human sibling -- human `quality` (label) before `qualityRaw` (number) -- so a spreadsheet
-- can sort on the raw number while a reader sees the readable form. They are columns of their own,
-- not the library's `raw` siblings, so the bytes do not move. itemLink / mapID / subzone are
-- intentionally not exported -- the raw link is unusable in a spreadsheet, so what it knows is
-- exported as the trailing `wowhead` URL instead. Schema v2 removed the vendorPrice / value /
-- valueRaw / net columns: the addon no longer derives item value at all (an accepted, documented
-- break of the otherwise-stable column contract).
local function col(name, export) return { key = name, label = name, export = export } end

local COLUMNS = {
  col("ts",           function(e) return e.ts end),
  col("date",         function(e) return NS.Util.ExportDate(e.ts) end),
  col("time",         function(e) return NS.Util.ExportClock(e.ts) end),
  col("char",         function(e) return e.char end),
  col("classFile",    function(e) return e.classFile end),
  col("direction",    function(e) return C.DirectionLabel[e.direction] or e.direction end),
  col("store",        function(e) return C.StoreLabel[e.store] or e.store end),
  col("storeRaw",     function(e) return e.store end),
  col("guild",        function(e) return e.guild end),
  col("kind",         function(e) return C.KindLabel[e.kind] or e.kind end),
  col("itemID",       function(e) return e.itemID end),
  col("itemName",     function(e) return e.itemName end),
  col("quality",      function(e) return e.quality ~= nil and NS.Item.QualityLabel(e.quality) or "" end),
  col("qualityRaw",   function(e) return e.quality end),
  col("itemType",     function(e) return e.itemType end),
  col("itemSubType",  function(e) return e.itemSubType end),
  col("quantity",     function(e) return e.quantity end),
  col("zone",         function(e) return e.zone end),
  -- Last column by design: it is long, and appending keeps every existing column index stable for
  -- a sheet keyed on position.
  col("wowhead",      function(e) return NS.Util.WowheadURL(e) end),
}
local HEADER = {}
for i, c in ipairs(COLUMNS) do HEADER[i] = c.label end

E.COLUMNS = COLUMNS
E.HEADER = HEADER

--- The ledger rows as a LibKa0s-Export-1.0 table. The rows are the dataset's own entries, never a
--- copy: the library only ever hands a row to its column's `export`.
function E:LedgerTable(entries)
  return { columns = COLUMNS, rows = entries or {} }
end

--- Full CSV dump of the ledger rows, in one call. "" with no library.
function E:CSV(entries)
  if not (X and X.Serialize) then return "" end
  return (X.Serialize(self:LedgerTable(entries), "csv"))
end

-- ── Insights table ──────────────────────────────────────────────────────────────
-- The Insights tab's Export produces an ANALYTICS table -- a flat, sectioned dump mirroring the
-- Insights view (summary cards + each breakdown + the ranked list) rather than raw ledger rows.
-- Columns: Section, Label, Count, Value. Pure -- takes a Database:Stats result.

local INSIGHTS_COLUMNS = {
  { key = "section", label = "Section" }, { key = "label", label = "Label" },
  { key = "count", label = "Count", align = "RIGHT" }, { key = "value", label = "Value", align = "RIGHT" },
}
E.INSIGHTS_COLUMNS = INSIGHTS_COLUMNS

-- Count-map → array of { label, count } sorted count-desc then label-asc. `labelOf` maps a raw key
-- to a display label.
local function rankedRows(map, labelOf)
  local rows = {}
  for key, count in pairs(map or {}) do
    rows[#rows + 1] = { label = labelOf and labelOf(key) or tostring(key), count = count }
  end
  table.sort(rows, function(a, b)
    if a.count ~= b.count then return a.count > b.count end
    return tostring(a.label) < tostring(b.label)
  end)
  return rows
end

-- One row: Section, Label, Count, Value. A nil count or value is an empty cell; a value is copper,
-- written as plain money.
local function addRow(rows, section, label, count, valueCopper)
  rows[#rows + 1] = {
    section = section, label = label, count = count,
    value = valueCopper ~= nil and NS.Util.PlainMoney(valueCopper) or nil,
  }
end

local function addSection(rows, name, ranked)
  for _, r in ipairs(ranked) do addRow(rows, name, r.label, r.count, r.value) end
end

-- A map's keys in ascending order.
local function sortedKeys(map)
  local keys = {}
  for k in pairs(map or {}) do keys[#keys + 1] = k end
  table.sort(keys)
  return keys
end

-- The stat cards, in card order: { label, totals field }. A missing figure reads 0.
local SUMMARY_COUNTS = {
  { "Movements", "entries" }, { "Distinct items", "distinctItems" }, { "Characters", "distinctChars" },
  { "Items deposited", "itemsDeposited" }, { "Items withdrawn", "itemsWithdrawn" },
  { "Net items", "netItems" },
}
local SUMMARY_MONEY = {
  { "Gold in", "moneyIn" }, { "Gold out", "moneyOut" }, { "Net gold", "netMoney" },
  { "Gold moved", "moneyMoved" },
}

-- Summary (the stat cards).
local function addSummary(rows, t)
  for _, c in ipairs(SUMMARY_COUNTS) do addRow(rows, "Summary", c[1], t[c[2]] or 0) end
  for _, c in ipairs(SUMMARY_MONEY) do addRow(rows, "Summary", c[1], nil, t[c[2]] or 0) end
  addRow(rows, "Summary", "Active days", t.activeDays or 0)
  if t.firstTs and t.lastTs then
    addRow(rows, "Summary", "Date range",
      NS.Util.ExportDate(t.firstTs) .. " to " .. NS.Util.ExportDate(t.lastTs))
  end
  if t.busiestDay then
    addRow(rows, "Summary", "Busiest day", t.busiestDay.day .. " (" .. t.busiestDay.count .. ")")
  end
end

local function storeLabel(k) return C.StoreLabel[k] or k end

local function addStores(rows, stats)
  addSection(rows, "By Store", rankedRows(stats.byStore, storeLabel))
  -- Net flow per store, signed and counted in MOVEMENTS (schema v2): a store you keep draining
  -- reads negative.
  local netByStore, moneyByStore = stats.netByStore or {}, stats.moneyByStore or {}
  for _, s in ipairs(C.StoreOrder) do
    if netByStore[s] ~= nil then addRow(rows, "Net by Store", storeLabel(s), netByStore[s]) end
  end
  -- Gross coin moved per store.
  for _, s in ipairs(C.StoreOrder) do
    if moneyByStore[s] ~= nil then addRow(rows, "Money By Store", storeLabel(s), nil, moneyByStore[s]) end
  end
end

local function directionLabel(k) return C.DirectionLabel[k] or k end
local function kindLabel(k) return C.KindLabel[k] or k end

local function addBreakdowns(rows, stats)
  addSection(rows, "By Direction", rankedRows(stats.byDirection, directionLabel))
  addSection(rows, "By Kind", rankedRows(stats.byKind, kindLabel))
  addSection(rows, "By Item Type", rankedRows(stats.byItemType))
  addSection(rows, "By Sub-type", rankedRows(stats.byItemSubType))
  -- Quality in ASCENDING quality order rather than by count: Poor→Legendary is the meaningful
  -- ordering, and a spreadsheet reader gets it for free that way.
  for _, q in ipairs(sortedKeys(stats.byQuality)) do
    addRow(rows, "By Quality", NS.Item.QualityLabel(q), stats.byQuality[q])
  end
  addSection(rows, "By Zone", rankedRows(stats.byZone))
end

local function addCharacters(rows, byChar)
  local charRows = {}
  for _, ce in pairs(byChar or {}) do
    charRows[#charRows + 1] = { label = ce.char, count = ce.count }
  end
  table.sort(charRows, function(a, b)
    if a.count ~= b.count then return a.count > b.count end
    return tostring(a.label) < tostring(b.label)
  end)
  addSection(rows, "By Character", charRows)
end

-- The item index, ranked two ways — the same two lists the Insights panel shows, so an export
-- answers "what moved most" and "what moved in bulk" without re-sorting.
local function itemName(it) return it.itemName or ("item " .. tostring(it.itemID)) end

local function addItems(rows, stats)
  for _, it in ipairs(stats.topItems or {}) do
    addRow(rows, "Top Items", itemName(it), it.moves)
  end
  for _, it in ipairs(stats.topItemsByQuantity or {}) do
    addRow(rows, "Top Items By Quantity", itemName(it), it.quantity)
  end
end

-- Per-day activity, chronological. The coin column follows in its own section so a day's gold
-- traffic is separable from its item traffic.
local function addDays(rows, stats)
  for _, day in ipairs(sortedKeys(stats.byDay)) do
    addRow(rows, "By Day", day, stats.byDay[day])
  end
  for _, day in ipairs(sortedKeys(stats.moneyByDay)) do
    addRow(rows, "Gold By Day", day, nil, stats.moneyByDay[day])
  end
end

local WEEKDAY = { [0] = "Sunday", [1] = "Monday", [2] = "Tuesday", [3] = "Wednesday",
                  [4] = "Thursday", [5] = "Friday", [6] = "Saturday" }

-- When the banking happens. Fixed 24-hour and Sunday-first weekday grids rather than only the
-- buckets that fired, so an empty hour reads as a quiet hour instead of a missing row.
local function addClock(rows, stats)
  local byHour, byWeekday = stats.byHour or {}, stats.byWeekday or {}
  for h = 0, 23 do
    addRow(rows, "By Hour", ("%02d:00"):format(h), byHour[h] or 0)
  end
  for d = 0, 6 do
    addRow(rows, "By Weekday", WEEKDAY[d], byWeekday[d] or 0)
  end
end

--- The Insights summary as a LibKa0s-Export-1.0 table (a few hundred rows at most).
function E:InsightsTable(stats)
  stats = stats or {}
  local rows = {}
  addSummary(rows, stats.totals or {})
  addStores(rows, stats)
  addBreakdowns(rows, stats)
  addCharacters(rows, stats.byChar)
  addItems(rows, stats)
  addDays(rows, stats)
  addClock(rows, stats)
  return { columns = INSIGHTS_COLUMNS, rows = rows }
end

--- The Insights CSV, in one call. "" with no library.
function E:InsightsCSV(stats)
  if not (X and X.Serialize) then return "" end
  return (X.Serialize(self:InsightsTable(stats), "csv"))
end

--- The Insights data set's stepped provider (ExportWindow's `prepare`): the kept Stats pass for
--- `filterOf()` when there is one, else a stepped Database:StatsJob, then the (small) table. A
--- stepped pass is kept (Database:StatsStore) only when the ledger stood still while it ran, as
--- Insights' own stepped pass checks. Called with a nil budget it runs to its end in that call.
function E:InsightsPrepare(filterOf)
  return function(budgetMs, state)
    local DB = NS.Database
    if not state.started then
      state.started = true
      state.filter = filterOf and filterOf() or {}
      state.stats = DB.StatsPeek and DB:StatsPeek(state.filter)
      if not state.stats then
        state.job = DB:StatsJob(state.filter)
        state.memo = DB.Stamp and DB:Stamp({}, state.job.set) or nil
      end
    end
    if not state.stats then
      if not state.job:Step(budgetMs) then return false end
      state.stats = state.job.result
      if DB.StatsStore and state.memo and DB:Fresh(state.memo, state.job.set) then
        DB:StatsStore(state.filter, state.stats)
      end
    end
    return true, E:InsightsTable(state.stats)
  end
end

-- ── The two views ───────────────────────────────────────────────────────────────
-- What the Export button hands the modal for each tab. History exports the ledger rows, All Data the
-- dataset's own rows (the same rows and fields Database:Export copies, with no copy) and Current
-- View the rows the table shows, in its order. Insights exports the summary computed off the
-- Insights tab's own filter, its Stats pass stepped (the `prepare` provider above). Over the
-- library's STEP_ROWS (1,000) rows a History export is built a step a frame; an Insights one always
-- steps its Stats pass when no kept pass answers.

local function currentViewRows()
  return (NS.LedgerTable and NS.LedgerTable.OrderedFilteredEntries
    and NS.LedgerTable:OrderedFilteredEntries()) or {}
end

local function allRows() return NS.Database:Query({}) end

local ALL, CURRENT = "All Data", "Current View"
-- Every title here is the bare name, a middle dot, then the view (standalone-windows, Title text).
local TITLE = NS.BRAND_SHORT .. " \194\183 Export"

--- The modal's view for `cfg`: `tab` ("Insights", else History), and for History the two
--- row providers `allData` and `currentView` (each defaulting to the ledger's), for Insights
--- `filter`, the Current View filter (default: none).
function E:View(cfg)
  cfg = cfg or {}
  if cfg.tab == "Insights" then
    local current = cfg.filter or function() return {} end
    return {
      title = TITLE .. " Insights",
      default = "allData",
      datasets = {
        { key = "allData", label = ALL, prepare = E:InsightsPrepare(function() return {} end) },
        { key = "currentView", label = CURRENT, prepare = E:InsightsPrepare(current) },
      },
    }
  end
  local all, current = cfg.allData or allRows, cfg.currentView or currentViewRows
  return {
    title = TITLE .. " History",
    default = "allData",
    -- 19 columns read as a spreadsheet, not as a Markdown or plain-text table (the library's rule 5).
    formats = { "csv", "tsv" },
    datasets = {
      { key = "allData", label = ALL, get = function() return E:LedgerTable(all()) end },
      { key = "currentView", label = CURRENT, get = function() return E:LedgerTable(current()) end },
    },
  }
end

-- ── Export modal ────────────────────────────────────────────────────────────────
-- LibKa0s-Export-1.0's ExportWindow (LibKa0s#159): the Data set and Format dropdowns, the Export
-- button with its stepped build ("Preparing... N% (click to cancel)"), the close, Escape, the shared
-- menu's close and the copy window are the library's. What stays here is the DESCRIPTOR: the two
-- global names, the strata, the mono face, the anchor, this addon's flat button with its mark, the
-- chrome and the gated debug sink. The handle is lazy: a session that never exports builds nothing.

local win

-- The flat-skin action button the library lays out full width in its last row.
--
-- The `export` mark is BESIDE the label, NEVER INSTEAD OF IT: this button opens a copy window full of
-- CSV, and a modal whose only control is a wordless glyph is a modal you have to click to
-- understand. The label stays centered, and the mark is anchored to the label's left edge, so on the
-- full-width button it stays beside the words, through "Preparing..." too. A nil mark (no LibKa0s,
-- or a catalog without that name) leaves the label as it was. No tooltip on the mark. The library
-- hands the name of its own `spreadsheet` mark; this addon draws the `export` mark it declares,
-- resolved at the call site in a literal NS.Icon("…"), the shape tests/test_marks.lua's catalog
-- tripwire can see. The library shows the mark for csv and tsv and hides it otherwise.
--
-- THE SKIN. The box, the label, its hover and the mark's tint are the skin's Button primitive
-- (NS.Skin.Button, `btn.*`), as the filter bar's buttons are (modules/Browser.lua makeBarButton).
local function makeButton(parent, text, width, height, onClick, mark)
  local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
  b:SetSize(width, height)

  local fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  NS.Skin.Font(fs)
  fs:SetPoint("CENTER"); fs:SetText(text)
  b.fs = fs   -- the words, where the mark suite can read them back off the built button
  b.text = fs -- the field the library writes its label to, and the skin's Button reads

  if mark then
    local art = b:CreateTexture(nil, "OVERLAY")
    art:SetPoint("RIGHT", fs, "LEFT", -6, 0)
    art:SetSize(14, 14)
    art:SetTexture(mark)
    b.icon = art
  end

  b:SetScript("OnClick", onClick)
  NS.Skin.Button(b)
  return b
end

--- The click's [TIMING] line (DebugLogTiming 1): "stepped" when a build started, else "written"
--- (a click on Preparing cancels, which writes nothing and is timed the same).
local function timedClick(onClick)
  return function(...)
    local D = NS.DebugLog
    local timer = D and D.OpenTimer and D:OpenTimer("export csv", "transition")
    onClick(...)
    if timer then timer:Done(win and win:IsPreparing() and "stepped" or "written") end
  end
end

local function anchor()
  return NS.Browser and NS.Browser.GetWindow and NS.Browser:GetWindow() or nil
end

--- The modal's chrome: the title bar through the skin's TitleBar (the library lays the header with
--- S.Header) and the Shell with `noTopBar`, once; the master alpha and Lock frame (options-ui-§15) on
--- every open, so a setting changed while it was closed reaches it. Not the scale: the library sets
--- it, as Tool window scale times the descriptor's `scale`.
local function onShow(frame)
  if not frame.__blChrome then
    frame.__blChrome = true
    if frame.titleBar and NS.Skin and NS.Skin.TitleBar then
      NS.Skin.TitleBar(frame.titleBar, { text = frame.title })
    end
    if NS.Browser and NS.Browser.ApplySkin then NS.Browser:ApplySkin(frame, { noTopBar = true }) end
  end
  NS.Util.ApplyMasterFrame(frame, true)
end

--- What the rows on show are (ExportWindow's `marker`): "test", "sim", or nil for the real ledger. No
--- words of its own, so the strip under the title says the library's.
local function marker()
  local kind = NS.Database:DatasetKind()
  return kind ~= "live" and kind or nil
end

local function debugSink(tag, message)
  if NS.State.debug and NS.Debug then NS.Debug(tag, "%s", message) end
end

--- The export flow's one line (debug-logging-§8): which data set and format, how big the text was.
--- Never the text itself.
local function onExport(info)
  if not (NS.State.debug and NS.Debug) then return end
  NS.Debug("UI", "export %s: data set=%s, %s rows, %s chars%s", info.format, info.dataset,
    info.rows or 0, info.chars or 0, info.stepped and ", stepped" or "")
end
E.__onExport = onExport   -- published for the suites, as E.__showCopy is

--- The addon's one export modal handle, or nil without LibKa0s-Export-1.0.
function E:Handle()
  if win or not (X and type(X.Window) == "function") then return win end
  win = X.Window({
    addonName  = addonName,
    name       = "BankLedgerExportWindow",
    copyName   = "BankLedgerExportCopyWindow",
    copyTitle  = TITLE .. " (Ctrl+C, then Esc)",
    font       = C.FONT_MONO,
    -- MODAL (DIALOG): above the ledger window (HIGH) that opens it, below the CSV copy window
    -- (FULLSCREEN) and the dropdown menu (FULLSCREEN_DIALOG). The library makes it toplevel, so a
    -- click raises it over the debug console and the sim panel, its DIALOG peers (frame-layering-§4).
    strata     = C.LAYERS.STRATA.MODAL,
    anchorTo   = anchor,
    makeButton = function(parent, text, width, height, onClick)
      return makeButton(parent, text, width, height, timedClick(onClick), NS.Icon and NS.Icon("export"))
    end,
    onShow     = onShow,
    marker     = marker,
    scale      = NS.Util.MasterScale,
    -- The stand-down drops a build under way (core/BankLedger.lua's TIMER_MODULES walk, below), and
    -- a step that lands while the latch is down drops it too.
    lifecycle  = NS.Lifecycle,
    debug      = debugSink,
    onExport   = onExport,
  })
  return win
end

-- Published for the suites: an EditBox is write-only through the frame API, so the handle is the
-- only way to assert what the copy window is showing.
local function showCopy(text)
  local w = E:Handle()
  local copy = w and w:GetCopyWindow()
  if not copy then return end
  E.__copyWindow = copy
  copy:Show(text)
end
E.__showCopy = showCopy

--- Drop the build under way (core/BankLedger.lua's stand-down walk, TIMER_MODULES).
function E.CancelPending()
  if win then win:Cancel() end
end

--- Re-read what the rows are: the marker strip follows a dataset that changed under an open dialog
--- (NS.Browser:OnDatasetChanged). Builds nothing, and leaves a closed dialog alone: its next open
--- reads the marker again.
function E:RefreshMode()
  local f = self:GetWindow()
  if f and f:IsShown() then win:Refresh() end
end

-- The export modal (or nil if never built), so NS.Util.ApplyMasterChrome can re-apply the master
-- alpha/lock to it the way it does to the two persistent windows.
function E:GetWindow() return win and win:GetFrame() or nil end

--- Show the export modal for `cfg` (see E:View). Re-centers on the ledger window, and a build under
--- way for the other tab is dropped (the library cancels on a re-Open). Answers the frame, which
--- nothing in game reads back -- the suites' handle on it -- or nil with no library.
function E:Open(cfg)
  -- Its [TIMING] line (DebugLogTiming 1); the Export click's own is timedClick's, above.
  local D = NS.DebugLog
  local timer = D and D.OpenTimer and D:OpenTimer("export open", "open")
  local w = self:Handle()
  local ok = w and w:Open(self:View(cfg))
  if timer then timer:Done() end
  return ok and w:GetFrame() or nil
end
