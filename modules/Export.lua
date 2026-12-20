local addonName, NS = ...
-- `addonName` is consumed: the copy window's descriptor hands it to LibKa0s-Widgets-1.0, which
-- needs it to find this addon's own close art. It used to carry a `luacheck: ignore`.
NS.Export = NS.Export or {}
local E = NS.Export
local C = NS.Constants

-- The flat-skin dropdown's library, soft-optional exactly as modules/Browser.lua looks it up. This
-- file needs it for ONE thing the dropdown itself cannot do: CloseMenu(). The popup a dropdown
-- drops is a process-wide singleton parented to UIParent at FULLSCREEN_DIALOG, shared with every
-- other Ka0s addon's dropdowns -- this modal's own Hide() does not reach it. The dropdown itself
-- still arrives through NS.Browser:MakeDropdown, which is where this addon's art and font are
-- injected, so there is still exactly one factory.
local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)

-- ── Serialization ───────────────────────────────────────────────────────────────
-- Pure, unit-tested helpers (CSV text). The modal UI below consumes them; it needs the live client,
-- so it is smoke-tested rather than unit-tested. Export is called directly by the Browser
-- (NS.Export:Open) — it registers no bus message.

-- RFC-4180 field quoting: wrap on comma/quote/CR/LF; double any embedded quote.
local function csvField(v)
  if v == nil then return "" end
  local s = tostring(v)
  if s:find('[,"\r\n]') then s = '"' .. s:gsub('"', '""') .. '"' end
  return s
end

-- Ledger CSV columns: { header, value(entry) }. `ts` is followed by human `date` and `time`.
-- Renamed raw columns carry a *Raw suffix beside a human sibling -- human `quality` (label) before
-- `qualityRaw` (number) -- so a spreadsheet can sort on the raw number while a reader sees the
-- readable form. itemLink / mapID / subzone are intentionally not exported — the raw link is
-- unusable in a spreadsheet, so what it knows is exported as the trailing `wowhead` URL instead.
-- Schema v2 removed the vendorPrice / value / valueRaw / net columns: the addon no longer derives
-- item value at all (an accepted, documented break of the otherwise-stable column contract).
local COLUMNS = {
  { "ts",           function(e) return e.ts end },
  { "date",         function(e) return NS.Util.FormatDate(e.ts) end },
  { "time",         function(e) return NS.Util.FormatClock(e.ts) end },
  { "char",         function(e) return e.char end },
  { "classFile",    function(e) return e.classFile end },
  { "direction",    function(e) return C.DirectionLabel[e.direction] or e.direction end },
  { "store",        function(e) return C.StoreLabel[e.store] or e.store end },
  { "storeRaw",     function(e) return e.store end },
  { "guild",        function(e) return e.guild end },
  { "kind",         function(e) return C.KindLabel[e.kind] or e.kind end },
  { "itemID",       function(e) return e.itemID end },
  { "itemName",     function(e) return e.itemName end },
  { "quality",      function(e) return e.quality ~= nil and NS.Item.QualityLabel(e.quality) or "" end },
  { "qualityRaw",   function(e) return e.quality end },
  { "itemType",     function(e) return e.itemType end },
  { "itemSubType",  function(e) return e.itemSubType end },
  { "quantity",     function(e) return e.quantity end },
  { "zone",         function(e) return e.zone end },
  -- Last column by design: it is long, and appending keeps every existing column index stable for
  -- a sheet keyed on position.
  { "wowhead",      function(e) return NS.Util.WowheadURL(e) end },
}
local HEADER = {}
for i, c in ipairs(COLUMNS) do HEADER[i] = c[1] end

E.COLUMNS = COLUMNS
E.HEADER = HEADER

-- ── The CSV as a job (PL-R-BankLedger item 6, STEP + PARTIAL) ────────────────────────────────
-- Serializing a few thousand rows cost one long frame on the Copy click (the audit's rank 3: 109 ms
-- at 5,000 rows, 426 ms at 20,000). The serialization is a job: each Step writes up to CSV_ROWS
-- rows (stopping early past its budget where debugprofilestop answers), and the join is a step of
-- its own. E:CSV runs the same job to its end, so the stepped text is byte for byte the one-pass
-- text. The export modal runs a large one a step a frame (E:Open's `job`, below).
local CSV_ROWS, CSV_CHECK = 250, 50
E.CSV_ROWS = CSV_ROWS   -- read per step, so a suite can shrink it

local CSVJob = {}
CSVJob.__index = CSVJob

--- A CSV job over `entries` (header + one CRLF-terminated line each).
function E:CSVJob(entries)
  return setmetatable({ entries = entries or {}, i = 0, lines = { table.concat(HEADER, ",") } },
    CSVJob)
end

function CSVJob:Step(budgetMs)
  if self.text then return true end
  local entries, lines = self.entries, self.lines
  local total, i = #entries, self.i
  local last = math.min(total, i + (E.CSV_ROWS or CSV_ROWS))
  local clock = budgetMs and debugprofilestop
  local t0 = clock and clock()
  while i < last do
    local stop = math.min(last, i + CSV_CHECK)
    for j = i + 1, stop do
      local e, cells = entries[j], {}
      for k, c in ipairs(COLUMNS) do cells[k] = csvField(c[2](e)) end
      lines[#lines + 1] = table.concat(cells, ",")
    end
    i = stop
    if t0 and clock() - t0 >= budgetMs then break end
  end
  self.i = i
  if i < total then return false end
  if budgetMs and not self.joined then
    self.joined = true   -- the join of a few MB is a step of its own
    return false
  end
  self.text = table.concat(lines, "\r\n") .. "\r\n"
  return true
end

-- Full CSV dump of the ledger rows.
function E:CSV(entries)
  local job = self:CSVJob(entries)
  while not job:Step() do end
  return job.text
end

-- ── Insights CSV ────────────────────────────────────────────────────────────────
-- The Insights tab's Export produces an ANALYTICS csv — a flat, sectioned dump mirroring the
-- Insights view (summary cards + each breakdown + the ranked list) rather than raw ledger rows.
-- Columns: Section, Label, Count, Value. Pure — takes a Database:Stats result, returns text.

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

-- One CSV line: Section, Label, Count, Value. A nil count or value is an empty cell; a value is
-- copper, written as plain money.
local function addRow(lines, section, label, count, valueCopper)
  lines[#lines + 1] = table.concat({
    csvField(section), csvField(label),
    count ~= nil and csvField(count) or "",
    valueCopper ~= nil and csvField(NS.Util.PlainMoney(valueCopper)) or "",
  }, ",")
end

local function addSection(lines, name, rows)
  for _, r in ipairs(rows) do addRow(lines, name, r.label, r.count, r.value) end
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
local function addSummary(lines, t)
  for _, c in ipairs(SUMMARY_COUNTS) do addRow(lines, "Summary", c[1], t[c[2]] or 0) end
  for _, c in ipairs(SUMMARY_MONEY) do addRow(lines, "Summary", c[1], nil, t[c[2]] or 0) end
  addRow(lines, "Summary", "Active days", t.activeDays or 0)
  if t.firstTs and t.lastTs then
    addRow(lines, "Summary", "Date range",
      NS.Util.FormatDate(t.firstTs) .. " to " .. NS.Util.FormatDate(t.lastTs))
  end
  if t.busiestDay then
    addRow(lines, "Summary", "Busiest day", t.busiestDay.day .. " (" .. t.busiestDay.count .. ")")
  end
end

local function storeLabel(k) return C.StoreLabel[k] or k end

local function addStores(lines, stats)
  addSection(lines, "By Store", rankedRows(stats.byStore, storeLabel))
  -- Net flow per store, signed and counted in MOVEMENTS (schema v2): a store you keep draining
  -- reads negative.
  local netByStore, moneyByStore = stats.netByStore or {}, stats.moneyByStore or {}
  for _, s in ipairs(C.StoreOrder) do
    if netByStore[s] ~= nil then addRow(lines, "Net by Store", storeLabel(s), netByStore[s]) end
  end
  -- Gross coin moved per store.
  for _, s in ipairs(C.StoreOrder) do
    if moneyByStore[s] ~= nil then addRow(lines, "Money By Store", storeLabel(s), nil, moneyByStore[s]) end
  end
end

local function directionLabel(k) return C.DirectionLabel[k] or k end
local function kindLabel(k) return C.KindLabel[k] or k end

local function addBreakdowns(lines, stats)
  addSection(lines, "By Direction", rankedRows(stats.byDirection, directionLabel))
  addSection(lines, "By Kind", rankedRows(stats.byKind, kindLabel))
  addSection(lines, "By Item Type", rankedRows(stats.byItemType))
  addSection(lines, "By Sub-type", rankedRows(stats.byItemSubType))
  -- Quality in ASCENDING quality order rather than by count: Poor→Legendary is the meaningful
  -- ordering, and a spreadsheet reader gets it for free that way.
  for _, q in ipairs(sortedKeys(stats.byQuality)) do
    addRow(lines, "By Quality", NS.Item.QualityLabel(q), stats.byQuality[q])
  end
  addSection(lines, "By Zone", rankedRows(stats.byZone))
end

local function addCharacters(lines, byChar)
  local charRows = {}
  for _, ce in pairs(byChar or {}) do
    charRows[#charRows + 1] = { label = ce.char, count = ce.count }
  end
  table.sort(charRows, function(a, b)
    if a.count ~= b.count then return a.count > b.count end
    return tostring(a.label) < tostring(b.label)
  end)
  addSection(lines, "By Character", charRows)
end

-- The item index, ranked two ways — the same two lists the Insights panel shows, so an export
-- answers "what moved most" and "what moved in bulk" without re-sorting.
local function itemName(it) return it.itemName or ("item " .. tostring(it.itemID)) end

local function addItems(lines, stats)
  for _, it in ipairs(stats.topItems or {}) do
    addRow(lines, "Top Items", itemName(it), it.moves)
  end
  for _, it in ipairs(stats.topItemsByQuantity or {}) do
    addRow(lines, "Top Items By Quantity", itemName(it), it.quantity)
  end
end

-- Per-day activity, chronological. The coin column follows in its own section so a day's gold
-- traffic is separable from its item traffic.
local function addDays(lines, stats)
  for _, day in ipairs(sortedKeys(stats.byDay)) do
    addRow(lines, "By Day", day, stats.byDay[day])
  end
  for _, day in ipairs(sortedKeys(stats.moneyByDay)) do
    addRow(lines, "Gold By Day", day, nil, stats.moneyByDay[day])
  end
end

local WEEKDAY = { [0] = "Sunday", [1] = "Monday", [2] = "Tuesday", [3] = "Wednesday",
                  [4] = "Thursday", [5] = "Friday", [6] = "Saturday" }

-- When the banking happens. Fixed 24-hour and Sunday-first weekday grids rather than only the
-- buckets that fired, so an empty hour reads as a quiet hour instead of a missing row.
local function addClock(lines, stats)
  local byHour, byWeekday = stats.byHour or {}, stats.byWeekday or {}
  for h = 0, 23 do
    addRow(lines, "By Hour", ("%02d:00"):format(h), byHour[h] or 0)
  end
  for d = 0, 6 do
    addRow(lines, "By Weekday", WEEKDAY[d], byWeekday[d] or 0)
  end
end

function E:InsightsCSV(stats)
  stats = stats or {}
  local lines = { "Section,Label,Count,Value" }
  addSummary(lines, stats.totals or {})
  addStores(lines, stats)
  addBreakdowns(lines, stats)
  addCharacters(lines, stats.byChar)
  addItems(lines, stats)
  addDays(lines, stats)
  addClock(lines, stats)
  return table.concat(lines, "\r\n") .. "\r\n"
end

--- The Insights CSV as a job: the kept Stats pass for `filter` when there is one, else a stepped
--- Database:StatsJob, then the (small) sectioned document. `job.small` marks one with nothing left
--- to step, which the modal writes at once. A stepped pass is kept (Database:StatsStore) only when
--- the ledger stood still while it ran (`memo`), as Insights' own stepped pass checks.
local InsightsJob = {}
InsightsJob.__index = InsightsJob

function E:InsightsJob(filter)
  local DB = NS.Database
  local kept = DB.StatsPeek and DB:StatsPeek(filter)
  local statsJob = (not kept) and DB:StatsJob(filter) or nil
  return setmetatable({ filter = filter, stats = kept, small = kept ~= nil, statsJob = statsJob,
                        memo = statsJob and DB.Stamp and DB:Stamp({}, statsJob.set) or nil },
                      InsightsJob)
end

function InsightsJob:Step(budgetMs)
  if self.text then return true end
  if not self.stats then
    if not self.statsJob:Step(budgetMs) then return false end
    self.stats = self.statsJob.result
    local DB = NS.Database
    if DB.StatsStore and self.memo and DB:Fresh(self.memo, self.statsJob.set) then
      DB:StatsStore(self.filter, self.stats)
    end
    if budgetMs then return false end
  end
  self.text = E:InsightsCSV(self.stats)
  return true
end

-- ── Export modal ────────────────────────────────────────────────────────────────
-- A small skinned window: a Data Set selector (All Data / Current View) plus an Export-to-CSV
-- button. Reuses the Browser's flat skin and close glyph.
local frame
-- Per-open config: { title, providers = { allData, currentView }, csv = function(dataset) }.
local config = {}
local dataset = "allData"

-- Center a popup on the ledger window (falling back to the screen when it isn't built/shown).
local function centerOnBrowser(f)
  f:ClearAllPoints()
  local win = NS.Browser and NS.Browser.GetWindow and NS.Browser:GetWindow()
  if NS.Util.FadeShown(win) then
    f:SetPoint("CENTER", win, "CENTER", 0, 0)
  else
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
  end
end

-- The copy window belongs to LibKa0s-Widgets-1.0. What stays here is the DESCRIPTOR: the frame's
-- global name, the face, the title, the skin owner and the anchor -- the things a vendored library
-- cannot know about this addon. The build is lazy inside the library, so a session that never exports
-- creates nothing.
--
-- `width` (640), `height` (420), `editWidth` (590) and the 0.06/0.06/0.08/0.95 backdrop are OMITTED
-- because the library's defaults ARE the values this file used to write out by hand -- checked
-- against the builder that was deleted here, not assumed. `fontSize` is omitted for the same
-- reason: the default is the 10pt this file passed to SetFont.
--
-- The scroll-width read-back that used to live in ShowCopy -- `f.scroll:GetWidth() > 0 and ... or
-- 590` -- happens inside the library now. It is still the same argument: the ScrollFrame's real
-- width is only known after layout, and the descriptor's editWidth is the fallback for the first
-- open, before the client has measured anything.
local copyWindow

local function ensureCopyWindow()
  if copyWindow then return copyWindow end
  if not W or not W.CopyWindow then return nil end
  copyWindow = W.CopyWindow({
    addonName = addonName,
    name      = "BankLedgerExportCopyWindow",
    title     = "Export \226\128\148 Ctrl+C, then Esc",
    font      = NS.Constants.FONT_MONO,
    -- NO `applySkin` (the skinning rollout's BL-04). `addonName` is the window's skin OWNER
    -- (Widgets minor 16), which the library honors only when the host passes no applySkin of its
    -- own: then Core.ApplySkin paints the window for "BankLedger", the dense fill and the scroll
    -- bar included, and a skin switch repaints it. On Ka0s Default it is the edge B:ApplySkin drew.
    -- Consulted on EVERY show, so the popup lands over the ledger window wherever the user has
    -- since dragged it, and over the screen when that window is not up.
    anchorTo  = function()
      return NS.Browser and NS.Browser.GetWindow and NS.Browser:GetWindow() or nil
    end,
  })
  -- Published for tests/test_export.lua: an EditBox is write-only through the frame API, so the
  -- handle is the only way to assert what the window is showing.
  E.__copyWindow = copyWindow
  return copyWindow
end

--- Show text in the copy window, selected and ready for Ctrl+C.
---
--- The ORDER inside the window -- width, text, cursor, show, focus, highlight -- is the library's
--- now. It was load-bearing here and it is load-bearing there; what changed is that it is written
--- down once instead of four times.
---
--- DEGRADED: with no LibKa0s-Widgets-1.0 there is no copy window at all, and this is a no-op rather
--- than an error, exactly as the Data Set dropdown degrades a few lines below.
local function showCopy(text)
  local win = ensureCopyWindow()
  if not win then return end
  win:Show(text)
end

E.__showCopy = showCopy

-- The data for the current Data Set selection. An empty table when the provider is missing.
local function selectedData()
  local fn = config.providers and config.providers[dataset]
  return (fn and fn()) or {}
end

-- ── The stepped build behind the Export button (PL-R-BankLedger item 6) ────────────────────────
-- An open whose config carries `job` (dataset -> a job with :Step and, once done, .text) builds a
-- large CSV a step a frame through LibKa0s-Stepper-1.0 while the button says PREPARING, and shows
-- the copy window when the text lands. A job over at most STEP_ROWS rows (its `entries`, or its
-- Stats job's dataset), or one marked `small`, is written at once, as is every job where the
-- Stepper is missing. Closing the
-- modal or the stand-down cancels the build; a second click while one runs does nothing.
E.STEP_ROWS = 1000
local PREPARING = "Preparing\226\128\166"
local EXPORT_LABEL = "Export to CSV"

local Stepper = LibStub and LibStub("LibKa0s-Stepper-1.0", true)
local stepper, building

local function setPreparing(on)
  local b = frame and frame.csvBtn
  if b and b.text then b.text:SetText(on and PREPARING or EXPORT_LABEL) end
end

local function buildDone()
  local job = building
  building = nil
  setPreparing(false)
  -- Not for a modal already closing: a fade-out runs before OnHide (and its cancel) fires.
  if job and job.text and NS.Util.FadeShown(frame) then showCopy(job.text) end
end

--- Whether a stepped build is under way.
function E.IsBuilding() return building ~= nil end

--- Drop the build under way (the modal closing, the stand-down).
function E.CancelBuild()
  if stepper then stepper:Cancel() end
  building = nil
  setPreparing(false)
end
E.CancelPending = E.CancelBuild   -- core/BankLedger.lua's stand-down walk (TIMER_MODULES)

local function startBuild(job)
  if not stepper then
    stepper = Stepper:New{
      name = "Export CSV",
      step = function(budget) return building == nil or building:Step(budget) end,
      onDone = buildDone,
      lifecycle = NS.Lifecycle,
      debug = function(tag, message)
        if NS.State.debug and NS.Debug then NS.Debug(tag, "%s", message) end
      end,
    }
  end
  building = job
  setPreparing(true)
  if stepper:Start() then return true end
  building = nil
  setPreparing(false)
  return false
end

local function writeNow()
  local job = config.job and config.job(dataset)
  if job then
    local rows = (job.entries and #job.entries) or (job.statsJob and #job.statsJob.set) or 0
    local big = not job.small and rows > E.STEP_ROWS
    if big and Stepper and startBuild(job) then return "stepped" end
    while not job:Step() do end
    showCopy(job.text)
    return "written"
  end
  local serialize = config.csv or function(d) return E:CSV(d) end
  showCopy(serialize(selectedData()))
  return "written"
end

local function exportClick()
  if building then return end
  local D = NS.DebugLog
  local timer = D and D.OpenTimer and D:OpenTimer("export csv", "transition")
  local how = writeNow()
  if timer then timer:Done(how) end
end

-- A flat-skin action button for the export modal, matching the Browser bar buttons.
--
-- `mark` is OPTIONAL and is a RESOLVED PATH — `NS.Icon("export")` — for a LibKa0s-Media mark drawn
-- BESIDE the label. THE MARK IS BESIDE THE LABEL, NEVER INSTEAD OF IT: this button opens a copy
-- window full of CSV, and a modal whose only control is a wordless glyph is a modal you have to
-- click to understand. The label stays centered whether or not the art resolves, so a nil mark — no
-- LibKa0s, or a catalog without that name — leaves the button exactly as it was rather than
-- off-center. No tooltip on the mark.
--
-- Resolved at the CALL SITE for the same reason modules/Browser.lua's makeBarButton is: it keeps
-- every icon name in this addon spelled inside a literal `NS.Icon("…")`, the one shape the catalog
-- tripwire in tests/test_marks.lua can see.
--
-- THE SKIN. The box, the label, its hover and the mark's tint are the skin's Button primitive
-- (NS.Skin.Button, `btn.*`), as the filter bar's buttons are (modules/Browser.lua makeBarButton):
-- on Ka0s Default the box this drew, a white label that turns gold under the pointer and the mark at
-- .85 (`btn.icon`). The label is `b.text`, the field the primitive reads; `b.fs` is the same string.
local function makeButton(parent, text, width, onClick, mark)
  local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
  b:SetSize(width, 24)

  if mark then
    local art = b:CreateTexture(nil, "OVERLAY")
    art:SetPoint("LEFT", b, "LEFT", 10, 0)
    art:SetSize(14, 14)
    art:SetTexture(mark)
    b.icon = art
  end

  local fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  NS.Skin.Font(fs)
  fs:SetPoint("CENTER"); fs:SetText(text)
  b.fs = fs   -- the words, where the mark suite can read them back off the built button
  b.text = fs
  b:SetScript("OnClick", onClick)
  NS.Skin.Button(b)
  return b
end

local DATASET_OPTIONS = {
  { value = "allData", label = "All Data" },
  { value = "currentView", label = "Current View" },
}
local function datasetLabel(v)
  for _, o in ipairs(DATASET_OPTIONS) do if o.value == v then return o.label end end
  return v
end

local function EnsureFrame()
  if frame then return frame end
  frame = CreateFrame("Frame", "BankLedgerExportWindow", UIParent, "BackdropTemplate")
  frame:SetSize(372, 150)
  frame:SetPoint("CENTER")
  -- MODAL (DIALOG): above the ledger window (HIGH) that opens it, below the CSV copy window
  -- (FULLSCREEN) and the dropdown menu (FULLSCREEN_DIALOG). Toplevel, so a click raises it over the
  -- debug console and the sim panel, its DIALOG peers; the copy window it opens is a strata higher,
  -- so the raise cannot cover it (frame-layering-§4).
  frame:SetFrameStrata(C.LAYERS.STRATA.MODAL)
  frame:SetToplevel(true)
  frame:EnableMouse(true); frame:SetMovable(true); frame:SetClampedToScreen(true)
  -- Master scale, master alpha and Lock frame (options-ui-§15), from the one seam every window
  -- in this addon reads. It runs AFTER SetMovable(true) deliberately: Lock frame is expressed as
  -- SetMovable(false), so the stock line above is the unlocked case and this is what overrides it.
  NS.Util.ApplyMasterFrame(frame)

  local tbar = CreateFrame("Frame", nil, frame)
  tbar:SetPoint("TOPLEFT", 1, -1); tbar:SetPoint("TOPRIGHT", -1, -1); tbar:SetHeight(30)
  tbar:EnableMouse(true); tbar:RegisterForDrag("LeftButton")
  tbar:SetScript("OnDragStart", function() frame:StartMoving() end)
  tbar:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)
  local t = tbar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  t:SetPoint("CENTER"); t:SetText("Export")
  frame.titleFS = t
  frame.titleBar = tbar
  -- The bar's fill and the title through the skin's TitleBar. The Shell below is called with
  -- `noTopBar` because this bar paints itself (the rollout's D6, Loot History's export modal).
  NS.Skin.TitleBar(tbar, { text = t })
  -- The close alone, through HeaderButtons (B:HeaderMarks, modules/Browser_Chrome.lua; LibKa0s#86).
  -- The modal is a companion of the ledger window (FB-BL-01, standard v2.119.0): it opens only from
  -- the ledger's Export button, shows only its rows and keeps no position, so it has no settings mark.
  local marks
  if NS.Browser and NS.Browser.HeaderMarks then
    local close
    close, marks = NS.Browser:HeaderMarks(frame, tbar, function()
      E.CancelBuild()   -- now, not when the fade-out ends and OnHide fires
      NS.Util.FadeHide(frame)
    end, { companion = true })
    frame.closeBtn = close   -- the suite fires this to prove the close ROUTE, not just Hide()
  end
  -- The header on the modal's band, as the ledger window's (modules/Browser.lua EnsureFrame, R5-WIN).
  NS.Skin.Header(frame, { title = t, right = marks or {}, bars = { tbar } })

  -- GUARDED, because NS.Browser:MakeDropdown answers nil with no LibKa0s-Widgets-1.0
  -- (modules/Browser.lua's B:MakeDropdown documents exactly that) and the SetHeight below would raise on it.
  -- REFUSE THE CONTROL rather than build a dead one that opens no menu: the modal's one job -- hand
  -- the player the CSV -- still works, on the default data set. This rung is not reachable in game
  -- today, because the filter bar that carries the Export button also refuses to build without the
  -- library, but a latent raise on a documented nil is a defect and not a design.
  local ds = NS.Browser and NS.Browser.MakeDropdown and NS.Browser:MakeDropdown(frame, 148)
  if ds then
    ds:SetHeight(24)
    ds:ClearAllPoints()
    ds:SetPoint("TOPLEFT", 16, -40)
    ds:SetPoint("TOPRIGHT", -16, -40)
    ds:SetOptions(DATASET_OPTIONS)
    ds:SetValue(dataset, "Data set: " .. datasetLabel(dataset))
    ds.onSelect = function(v)
      dataset = v
      ds:SetValue(v, "Data set: " .. datasetLabel(v))
    end
  end
  frame.datasetDD = ds

  -- 150px, so the mark and the words sit side by side with room to spare — and the words stay,
  -- because "Export to CSV" is what this button promises and a bare arrow is not.
  --
  -- ANCHORED BY ITS TOP EDGE ALONE, deliberately. A TOPLEFT/TOPRIGHT pair here would override the
  -- 150 against a 372-wide modal and stretch the button to 340 — leaving the mark pinned at LEFT+10
  -- and the centered label a clear 150px away from it, which reads as an unrelated decoration rather
  -- than as a mark BESIDE a label. The mark suite asserts the anchor set for exactly that reason.
  local csvBtn = makeButton(frame, EXPORT_LABEL, 150, exportClick, NS.Icon and NS.Icon("export"))
  frame.csvBtn = csvBtn   -- the one marked button in this modal; the mark suite reads it back
  csvBtn:SetPoint("TOP", frame, "TOP", 0, -80)

  -- EVERY NON-CLICK CLOSE PATH, through one seam. The Data Set menu is LibKa0s-Widgets-1.0's
  -- process-wide singleton and this frame's Hide() cannot reach it, so Escape (this frame is a
  -- UISpecialFrame, below) or the titlebar close button would otherwise leave the menu floating
  -- over the game at FULLSCREEN_DIALOG with nothing left to hide it. Both of those routes -- and
  -- any future one -- close this modal by hiding it, so OnHide is the seam that covers all of them.
  -- CloseMenu() is a safe no-op when no menu is open, and there is no library to call on the
  -- degraded rung, which is why the call is guarded rather than the frame left unhooked.
  frame:HookScript("OnHide", function()
    if W then W.CloseMenu() end
    E.CancelBuild()   -- nothing is shown for a closed modal (PL-R-BankLedger item 6)
  end)

  if NS.Browser and NS.Browser.ApplySkin then NS.Browser:ApplySkin(frame, { noTopBar = true }) end
  frame:Hide()
  if type(UISpecialFrames) == "table" then
    table.insert(UISpecialFrames, "BankLedgerExportWindow")
  end
  return frame
end

-- Build (once) and show the export modal for the given config. `cfg.title` is the header the
-- invoking tab supplies; `cfg.providers` feeds the Data Set dropdown; `cfg.csv` serializes the
-- selected dataset. Always re-centers on the ledger window. Answers the frame, which nothing in
-- game reads back — the modal is a singleton reached only through here, so the out-of-game mark
-- suite has no other handle on the button inside it.
-- The export modal (or nil if never built), so NS.Util.ApplyMasterChrome can re-apply the master
-- scale/alpha/lock to it the way it does to the two persistent windows.
function E:GetWindow() return frame end

function E:Open(cfg)
  -- A build under way belongs to the config it was started for (a reopen from the other tab).
  E.CancelBuild()
  config = cfg or {}
  -- Its [TIMING] line (DebugLogTiming 1); the Export click's own is exportClick's, below.
  local D = NS.DebugLog
  local timer = D and D.OpenTimer and D:OpenTimer("export open", "open")
  local f = EnsureFrame()
  -- Re-read on every open: the modal is built once and lives for the session, so a master
  -- setting changed while it was closed would otherwise never reach it.
  NS.Util.ApplyMasterFrame(f)
  if f.titleFS then f.titleFS:SetText(config.title or "Export") end
  centerOnBrowser(f)
  NS.Util.FadeShow(f)   -- through the fader (FF-2, LibKa0s#98)
  if timer then timer:Done() end
  return f
end
