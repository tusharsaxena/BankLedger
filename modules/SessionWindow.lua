local addonName, NS = ...
NS.SessionWindow = NS.SessionWindow or {}
local SW = NS.SessionWindow
local C = NS.Constants

-- The "Current Banking Session" window (standalone-windows): a small, live passbook of what you move
-- during ONE visit to a bank, opened automatically whenever a storage frame is open.
--
-- A banking session is the span between a storage frame opening and closing — exactly the span
-- modules/Ledger.lua already arms `NS.State.openContext` for — so this window rides the
-- Ka0s_BankLedger_SessionChanged message rather than re-deriving the span from the open/close events.
-- That matters for the guild bank, which gets no usable open event and is armed by the arrival of tab
-- data instead.
--
-- Nothing here is persisted but the window's geometry. Session rows are REFERENCES to the entries
-- Database:Add already stored, held in NS.State.sessionEntries and dropped when the frame closes —
-- there is no second copy of the ledger and no new SavedVariables field.
--
-- It is deliberately NOT a second instance of NS.LedgerTable. That module is a stateful singleton
-- (one row pool, one display list, one sort/group/filter/collapse state) and this table has no
-- sorting, no grouping, no filtering and no collapsing — so a slim renderer is smaller than the
-- refactor that would generalize it. What is NOT duplicated is the definition of a column: the
-- widths, labels, tooltips, cell text and cell colors all come from LedgerTable's public
-- `Column` / `PaintCell` seams, so a column reads identically in both windows.

local HEADER_H = 20
local COL_GAP = 8
local ITEM_MIN = 150          -- minimum width of the flex (Item) column
local SCROLLBAR_GUTTER = 24
local PANE_MARGIN = 12
local ARROW_SIZE, ARROW_GAP = 12, 2
local TITLE = NS.BRAND_SHORT .. " \194\183 Current Banking Session"

-- The History window's columns, minus the four the session view has no use for:
--   * date/time  — every row happened moments ago, during this session
--   * char       — capture only ever records the logged-in character's own movements
-- Order matches the History table, so the two windows read the same left-to-right.
SW.COLUMN_KEYS = { "direction", "store", "item", "qty", "quality", "type", "subtype" }

-- Default and minimum window size. The width is DERIVED from the column model (below) so it can
-- never be too narrow for the columns it must show; the height is a comfortable ~13 rows.
local DEFAULT_H, MIN_H = 320, 200

local frame

-- ── Column geometry ─────────────────────────────────────────────────────────────

-- The column specs this window renders, resolved from LedgerTable. Resolved lazily (not at load)
-- because the TOC loads this file after LedgerTable but a nil-safe read is cheaper than a load-order
-- assumption — then cached, because this is read once per row per bind and the specs never change.
function SW:Columns()
  if self._columns then return self._columns end
  local cols = {}
  for _, key in ipairs(self.COLUMN_KEYS) do
    local col = NS.LedgerTable and NS.LedgerTable.Column and NS.LedgerTable:Column(key)
    if col then cols[#cols + 1] = col end
  end
  -- Only cache a COMPLETE resolution: a partial one means LedgerTable was not loaded yet, and
  -- caching that would leave the window permanently short of columns.
  if #cols == #self.COLUMN_KEYS then self._columns = cols end
  return cols
end

-- The minimum (and default-open) window width: every fixed column at full width, the Item column at
-- its minimum, one gap each, plus the scrollbar gutter and the pane margins. Pure — unit-tested.
function SW:MinFrameWidth()
  local w = 0
  for _, col in ipairs(self:Columns()) do
    w = w + (col.flex and ITEM_MIN or col.width) + COL_GAP
  end
  return math.ceil(w + SCROLLBAR_GUTTER + PANE_MARGIN)
end

-- Width available to the columns right now, with a pre-layout fallback.
local function contentWidth()
  local w = SW.rowHost and SW.rowHost:GetWidth()
  if type(w) ~= "number" or w <= 0 then return SW:MinFrameWidth() - SCROLLBAR_GUTTER - PANE_MARGIN end
  return w
end

-- Cumulative x offset + width for each column, with the Item column absorbing the slack. Shared by
-- the header cells and the row cells so the two can never drift apart.
--
-- Recomputed once per bind (BuildHeaderCells caches it into `_layout`, which the rows then read),
-- because the flex column's width depends on the window's current width and a bind lays out every
-- visible row. Computing it per row was ~13 identical passes and 13 throwaway tables per repaint.
function SW:ColumnLayout()
  local cols = self:Columns()
  local fixed = 0
  for _, col in ipairs(cols) do
    if not col.flex then fixed = fixed + col.width + COL_GAP end
  end
  local flexW = math.max(ITEM_MIN, contentWidth() - fixed)
  local out, x = {}, 0
  for _, col in ipairs(cols) do
    local w = col.flex and flexW or col.width
    out[#out + 1] = { col = col, x = x, width = w }
    x = x + w + COL_GAP
  end
  return out
end

-- ── Session data ────────────────────────────────────────────────────────────────

function SW:Entries()
  return NS.State.sessionEntries or {}
end

-- Is the window allowed to appear at all?
--
-- Two conditions, for opposite reasons. `showSessionWindow` gates the WINDOW only: capture is
-- untouched by it, so turning it off loses no history. `enabled` is the master capture switch, and it
-- gates the window because with capture off no movement can ever be recorded — a live window that is
-- guaranteed to stay empty for the whole visit reads as a broken feature, not as a disabled one.
function SW:Enabled()
  local s = NS.db and NS.db.profile and NS.db.profile.settings
  if not s then return true end
  return s.showSessionWindow ~= false and s.enabled ~= false
end

-- A session started: throw away the previous visit's rows and open on an empty table. Clearing here
-- (rather than on close) is what makes the window answer "what did I do THIS visit".
function SW:StartSession(context)
  NS.State.sessionEntries = {}
  NS.State.sessionActive = true
  SW.previewSession = false
  SW.context = context
  if NS.State.debug and NS.Debug then
    local held = self:ShowRefusal()
    NS.Debug("Session", "started (%s)%s", tostring(context),
      held and (", window not shown: " .. held) or "")
  end
  if self:Enabled() then self:Show() else self:Hide() end
end

--- Which guard keeps the window off screen at a session start, or nil when it may show: the
--- window's own switch, the capture switch (SW:Enabled's two conditions), then General visibility.
--- For the started line only, so a bank visit with no session window says why.
function SW:ShowRefusal()
  if not self:Enabled() then
    local s = (NS.db and NS.db.profile and NS.db.profile.settings) or {}
    return s.enabled == false and "capture off" or "session window off"
  end
  return NS.Util.VisibilityRefusal()
end

-- A guild bank close sends the end twice, once from the final pass's self-disarm and once from the
-- close itself, so only the end of an active session is traced: the second would count 0 movements.
function SW:EndSession()
  local wasActive = NS.State.sessionActive
  NS.State.sessionActive = false
  SW.context = nil
  if wasActive and NS.State.debug and NS.Debug then
    NS.Debug("Session", "ended, %s movements", tostring(#self:Entries()))
  end
  self:Hide()
  NS.State.sessionEntries = {}
end

-- A movement was recorded. Only movements made DURING a session belong here; anything else (the
-- `/bl test` dataset toggle, a future backfill) is ignored rather than silently attributed to a
-- visit that isn't happening.
function SW:OnEntryAdded(entry)
  if not (NS.State.sessionActive and entry) then return end
  local list = NS.State.sessionEntries
  list[#list + 1] = entry
  self:Refresh()
end

-- The stored ledger changed under us (a row deleted from the History table, a purge, a retention
-- prune). Drop any session row that no longer exists, so this view can never outlive its data.
-- It walks the WRITE sink (Database:Sink), never ActiveLedger: under `/bl test` the read path is the
-- sample while a real session still writes the real ledger, and under a simulator the session's
-- rows live in the session-only sim log.
function SW:PruneMissing()
  if SW.previewSession then return 0 end
  -- Nothing on the session list means nothing to prune, and the presence set below walks the
  -- WHOLE stored ledger to build it. Checked first, so the common case (no session open, or an
  -- open one that has recorded nothing yet) costs one length test instead of a full walk.
  if #self:Entries() == 0 then return 0 end
  local present = {}
  for _, e in ipairs((NS.Database and NS.Database:Sink()) or {}) do present[e] = true end
  local kept, dropped = {}, 0
  for _, e in ipairs(self:Entries()) do
    if present[e] then kept[#kept + 1] = e else dropped = dropped + 1 end
  end
  NS.State.sessionEntries = kept
  if dropped > 0 then self:Refresh() end
  return dropped
end

-- Newest movement first, matching the History window's default sort. A fresh array each time, so the
-- session list itself is never reordered in place.
function SW:DisplayList()
  local src = self:Entries()
  local out = {}
  for i = #src, 1, -1 do out[#out + 1] = src[i] end
  return out
end

-- ── Preview session (preview-mode) ──────────────────────────────────────────────
-- The window is positionable, so it must be placeable without waiting to actually stand at a bank
-- (preview-mode). `/bl session` opens it on a synthetic visit fed through the REAL render path. The
-- rows are never recorded, and a real session opening replaces them.
--
-- Per client (C.FEATURE.warbandBank, ruling R1): the Warband Bank is absent on WoW Forever, so there
-- its five rows sit in the character bank and the one gold movement at the guild bank, the only
-- store there that holds coin.
--
-- The items are real, per client (TS-1 of docs/test-sim/2026-12-09/): each row names an id of the
-- running client's sample table (modules/SampleItems.lua), whose name, type, subtype and quality it
-- takes, read when the preview is built. Retail leads with Midnight trade goods; WoW Forever's are
-- classic. Thunderfury and the Hearthstone are both clients'.
--
-- FIFTEEN item rows and the gold row (TS-7): more than the thirteen the window shows at its default
-- 320 px height, so the list overflows and scrolls, as a long visit does, while a resized-up window
-- still holds them all. Each row is { direction, store, the Retail id, the WoW Forever id, quantity }.
local WARBAND = C.FEATURE.warbandBank
local PREVIEW_ITEM_STORE = WARBAND and "WARBAND_BANK" or "BANK"
local PREVIEW_ROWS = {
  { "WITHDRAW", "BANK",             237359, 2589,  40 },   -- Refulgent Copper Ore / Linen Cloth
  { "DEPOSIT",  "BANK",             236963, 2770,  200 },  -- Bright Linen / Copper Ore
  { "DEPOSIT",  PREVIEW_ITEM_STORE, 241323, 13510, 4 },    -- Flask of the Magisters / of the Titans
  { "WITHDRAW", PREVIEW_ITEM_STORE, 19019,  19019, 1 },    -- Thunderfury
  { "DEPOSIT",  "GUILD_BANK",       6948,   6948,  1 },    -- Hearthstone
  { "DEPOSIT",  "BANK",             236761, 4306,  60 },   -- Tranquility Bloom / Silk Cloth
  { "DEPOSIT",  "BANK",             238511, 2447,  25 },   -- Void-Tempered Leather / Peacebloom
  { "WITHDRAW", "BANK",             241305, 929,   10 },   -- Silvermoon Health Potion / Healing Potion
  { "DEPOSIT",  PREVIEW_ITEM_STORE, 237015, 12360, 12 },   -- Sunfire Silk / Arcanite Bar
  { "DEPOSIT",  PREVIEW_ITEM_STORE, 237366, 13468, 8 },    -- Dazzling Thorium / Black Lotus
  { "WITHDRAW", "GUILD_BANK",       242305, 8952,  20 },   -- Silvermoon Standard / Roasted Quail
  { "DEPOSIT",  "GUILD_BANK",       242553, 7910,  3 },    -- Sanguine Garnet / Star Ruby
  { "DEPOSIT",  "BANK",             237904, 12620, 1 },    -- a plate helm, Retail's and classic's
  { "WITHDRAW", "BANK",             238481, 4865,  5 },    -- Glittering Garbage / Ruined Pelt
  { "DEPOSIT",  PREVIEW_ITEM_STORE, 242608, 12640, 1 },    -- Eversong Diamond / Lionheart Helm
}
local PREVIEW_ID = (NS.SAMPLE_CLIENT == "forever") and 4 or 3
local PREVIEW_GOLD_STORE = WARBAND and "WARBAND_BANK" or "GUILD_BANK"

-- The preview's character (LibKa0s#138): the sample "you" (core/SimSetup.lua's NS.SampleYouAs), its
-- fullName the record key on each client, so the preview never names the real player; the class
-- stays the player's own. Without the library there is no sample person, and the row is keyed by
-- its class token, as test mode's are.
local function previewChar(classFile)
  local you = NS.SampleYouAs(classFile)
  return you and you.fullName or classFile or "Unknown"
end

function SW:BuildPreviewSession()
  local classFile = NS.Compat.PlayerClass()
  local char = previewChar(classFile)
  local now = time()
  local out = {}
  for i, r in ipairs(PREVIEW_ROWS) do
    local id = r[PREVIEW_ID]
    local item = NS.SampleItems.ByID(id) or {}
    out[#out + 1] = {
      ts = now - (#PREVIEW_ROWS - i) * 20,
      char = char, classFile = classFile,
      kind = C.Kind.ITEM, direction = r[1], store = r[2],
      guild = (r[2] == "GUILD_BANK") and NS.Compat.GetGuildName() or nil,
      itemID = id, itemName = item.name, quality = item.quality,
      itemType = item.itemType, itemSubType = item.itemSubType, quantity = r[5],
    }
  end
  -- One gold movement, at a store that actually holds gold.
  out[#out + 1] = {
    ts = now, char = char, classFile = classFile,
    kind = C.Kind.MONEY, direction = C.Direction.DEPOSIT, store = PREVIEW_GOLD_STORE,
    guild = (PREVIEW_GOLD_STORE == "GUILD_BANK") and NS.Compat.GetGuildName() or nil,
    itemName = "Gold", quantity = 1234567,
  }
  return out
end

-- One [Session] line per `/bl session` outcome, naming the guard (debug-logging-§8 refusals and
-- no-ops): the refusal while a real session is open, and a preview turned on that SW:Show then holds
-- shut, which chat still reports as "sample on" with nothing on screen.
local function tracePreview(outcome, held)
  if not (NS.State.debug and NS.Debug) then return end
  if outcome == nil then
    NS.Debug("Session", "preview refused: a real session is open")
  elseif outcome then
    NS.Debug("Session", "preview on%s", held and (", window not shown: " .. held) or "")
  else
    NS.Debug("Session", "preview off")
  end
end

-- Toggle a synthetic session so the window can be positioned on demand. A no-op refusal while a REAL
-- session is open — that data is the point, and replacing it with placeholders would be a lie.
function SW:TogglePreview()
  if NS.State.sessionActive and not SW.previewSession then
    tracePreview(nil)
    return nil
  end
  if SW.previewSession then
    SW.previewSession = false
    NS.State.sessionEntries = {}
    self:UpdateTestStrip()
    self:Hide()
    tracePreview(false)
    return false
  end
  SW.previewSession = true
  NS.State.sessionEntries = self:BuildPreviewSession()
  tracePreview(true, NS.State.debug and self:ShowRefusal() or nil)
  self:Show()
  return true
end

-- ── Window geometry persistence ─────────────────────────────────────────────────
-- settings.sessionWindow = { point, x, y, w, h }. A storage carve-out written directly here, exactly
-- as settings.window is for the main window: geometry is runtime view state that standalone-windows
-- requires be persisted and that has no place in the settings panel (architecture-§5).

-- WHEN the save happens matters as much as what it writes. Saving only at the end of a drag or a
-- resize looks sufficient and is not: those fire at the end of an *interaction*, and the resize one
-- in particular is easy to miss, because releasing the grip a pixel outside a 16×16 button never
-- delivers its OnMouseUp. Miss it and the geometry lives only in the frame — which survives every
-- Hide/Show, so it looks perfectly persistent all game and is gone on the first /reload.
--
-- So the save is anchored to moments that are GUARANTEED instead: every time the window hides (which
-- is every bank close) and at logout (for a /reload with the window still on screen, where OnHide
-- never runs). The interaction handlers stay as well — they cost nothing and keep the saved value
-- current mid-session.

function SW:SaveGeometry()
  if not frame then return false end
  local settings = NS.db and NS.db.profile and NS.db.profile.settings
  if not settings then return false end
  local point, _, _, x, y = frame:GetPoint(1)
  -- A frame with no anchor yet has nothing worth saving, and writing a point-less table would make
  -- ApplyGeometry fall through to the default and quietly discard the real position.
  if not point then return false end
  -- Folded, the height written is the expanded one (NS.Browser.SavedHeight, MIN-BL): a fold never
  -- changes the saved size.
  local B = NS.Browser
  settings.sessionWindow = {
    point = point, x = x or 0, y = y or 0,
    w = frame:GetWidth(), h = (B and B.SavedHeight) and B.SavedHeight(frame) or frame:GetHeight(),
  }
  return true
end

function SW:ApplyGeometry()
  if not frame then return end
  local g = NS.db and NS.db.profile and NS.db.profile.settings.sessionWindow
  local sized = false
  frame:ClearAllPoints()
  if g and g.point then
    frame:SetPoint(g.point, UIParent, g.point, g.x or 0, g.y or 0)
    -- Clamped on the way back in as well as on the way out: a saved size from an older column set
    -- (or a hand-edited SavedVariables) must not be able to reopen the window too small to read.
    if type(g.w) == "number" and type(g.h) == "number" then
      frame:SetSize(math.max(self._minW or 0, g.w), math.max(MIN_H, g.h))
      sized = true
    end
  else
    -- Default: right of center, clear of the bank frame rather than on top of it.
    frame:SetPoint("CENTER", UIParent, "CENTER", 420, 0)
  end
  -- The folded state is the profile's (settings.sessionWindowMinimized), laid after the size, as the
  -- ledger window's (NS.Browser.ReapplyFold, MIN-BL).
  if NS.Browser and NS.Browser.ReapplyFold then NS.Browser.ReapplyFold(frame, sized) end
end

-- Persist at logout, the one teardown path that does not run OnHide.
function SW:OnLogout()
  self:SaveGeometry()
end

function SW:ResetWindow()
  if NS.db and NS.db.profile and NS.db.profile.settings then
    NS.db.profile.settings.sessionWindow = {}
  end
  if frame then
    frame:SetSize(SW._minW or 0, DEFAULT_H)
    self:ApplyGeometry()
  end
end

-- ── Pooled rows ─────────────────────────────────────────────────────────────────

-- The free/active bookkeeping is LibKa0s-Pool-1.0's now (core/PoolSetup.lua); what is left here is
-- the frame construction, in SW:BuildRow below.
function SW:AcquireRow()
  return NS.Pool.Acquire(self.rowPool, function() return self:BuildRow() end)
end

function SW:BuildRow()
  local row = CreateFrame("Button", nil, self.rowHost)
  row:SetPoint("LEFT", self.rowHost, "LEFT", 0, 0)
  row:SetPoint("RIGHT", self.rowHost, "RIGHT", 0, 0)

  local stripe = row:CreateTexture(nil, "BACKGROUND")
  stripe:SetAllPoints()
  row.stripe = stripe

  local hl = row:CreateTexture(nil, "HIGHLIGHT")
  hl:SetAllPoints()
  -- Parked on the row so NS.Util.ApplyRowTint can reach it again: both alphas are settings now
  -- (Settings > Interface), and a texture only the constructor could see would be stuck at
  -- whatever the slider said when the row was built.
  row.rowHover = hl
  NS.Util.ApplyRowTint(row)

  row.cells = {}
  for _, col in ipairs(self:Columns()) do
    local fs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    NS.Skin.Font(fs)   -- the skin's face, once at build; the color is LT:PaintCell's, at bind
    fs:SetJustifyH(col.align)
    fs:SetWordWrap(false)
    row.cells[col.key] = fs
  end

  -- The ▲/▼ direction glyph, in the MONO face (C.FONT_MONO, which now arrives with the LibKa0s
  -- payload rather than this addon's own media/) for the same reason, and under the same documented
  -- deviation, as the History table's: WoW's default font renders both as a box.
  local glyph = row:CreateFontString(nil, "OVERLAY")
  glyph:SetFont(C.FONT_MONO, ARROW_SIZE, "")
  glyph:SetJustifyH("CENTER")
  glyph:SetWidth(ARROW_SIZE)
  glyph:Hide()
  row.dirGlyph = glyph
  NS.Util.SizeRow(row)

  -- Shift-left-click links the item, exactly as in the History table. No right-click menu here: its
  -- actions (delete, blacklist) belong to the history view, not to a live session read-out.
  row:RegisterForClicks("LeftButtonUp")
  row:SetScript("OnClick", function(self2)
    local e = self2.entry
    if e and e.itemLink and IsShiftKeyDown() and ChatEdit_InsertLink then
      ChatEdit_InsertLink(e.itemLink)
    end
  end)
  row:SetScript("OnEnter", function(self2)
    local e = self2.entry
    if not (e and GameTooltip) then return end
    -- A body element: beside the session window, right when it fits, else left, top level with
    -- the row (AD-92-BL; the comparison side follows it).
    if e.itemLink then
      local tip = NS.Util.TipOwn(self2)
      tip:SetHyperlink(e.itemLink)
      tip:Show()
      NS.Util.TipBeside(tip, self2, frame)
      NS.Util.TipFollow(tip, self2)   -- an uncached item's lines arrive after Show (RV124A-BL)
    elseif e.kind == C.Kind.MONEY then
      local tip = NS.Util.TipOwn(self2)
      NS.LedgerTable.AddMoneyTooltip(e)   -- the History table's lines, in the skin's colors
      tip:Show()
      NS.Util.TipBeside(tip, self2, frame)
    end
  end)
  row:SetScript("OnLeave", function(self2) NS.Util.TipHide(self2) end)

  self:LayoutRowCells(row)
  return row
end

function SW:LayoutRowCells(row)
  for _, slot in ipairs(self._layout or self:ColumnLayout()) do
    local fs = row.cells[slot.col.key]
    if fs then
      fs:ClearAllPoints()
      -- The Direction cell gives its first ARROW_SIZE+ARROW_GAP pixels to the direction glyph.
      if slot.col.key == "direction" and row.dirGlyph then
        row.dirGlyph:ClearAllPoints()
        row.dirGlyph:SetPoint("LEFT", row, "LEFT", slot.x, 0)
        fs:SetPoint("LEFT", row, "LEFT", slot.x + ARROW_SIZE + ARROW_GAP, 0)
        fs:SetWidth(math.max(1, slot.width - ARROW_SIZE - ARROW_GAP))
      else
        fs:SetPoint("LEFT", row, "LEFT", slot.x, 0)
        fs:SetWidth(slot.width)
      end
    end
  end
end

function SW:ReleaseAllRows()
  NS.Pool.ReleaseAll(self.rowPool)
end

-- ── Header ──────────────────────────────────────────────────────────────────────
-- Plain FontStrings on a plain frame, NOT Buttons: the session view has no sort, so a clickable
-- header would be a control that does nothing. The column tooltip is kept — it explains the column
-- rather than acting on it — so it hangs off a mouse-enabled, click-less frame.

function SW:BuildHeaderCells()
  local header = self.headerFrame
  header.cells = header.cells or {}
  -- The one place the layout is recomputed per bind; the rows read the cached result.
  self._layout = self:ColumnLayout()
  for _, slot in ipairs(self._layout) do
    local col = slot.col
    local cell = header.cells[col.key]
    if not cell then
      cell = CreateFrame("Frame", nil, header)
      cell:SetHeight(HEADER_H)
      cell:EnableMouse(true)
      local fs = cell:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
      NS.Skin.Font(fs)
      fs:SetPoint("LEFT", 0, 0)
      fs:SetJustifyH(col.align)
      fs:SetText(col.label)
      fs:SetTextColor(NS.SkinColor("list.header.text"))
      cell.fs = fs
      cell:SetScript("OnEnter", function(self2)
        local tip = NS.Util.TipOwn(self2)
        if not tip then return end
        NS.LedgerTable.AddColumnTooltip(col)
        tip:Show()
        NS.Util.TipBeside(tip, self2, frame)   -- a column header is a body element (AD-92-BL)
      end)
      cell:SetScript("OnLeave", function(self2) NS.Util.TipHide(self2) end)
      header.cells[col.key] = cell
    end
    cell:ClearAllPoints()
    cell:SetPoint("LEFT", header, "LEFT", slot.x, 0)
    cell:SetWidth(slot.width)
    if cell.fs then cell.fs:SetWidth(slot.width) end
  end
end

-- ── The simulation strip (preview-mode marker, BankLedger#24) ───────────────────

-- While a simulation runs this window draws its rows, so it wears the ledger window's marker:
-- LibKa0s-Widgets-1.0's TestStrip in the strip's simulation flavor (kind "sim", cyan), docked by
-- the library directly under the title bar (dock = "title", Widgets minor 27, LibKa0s#88;
-- preview-mode, *Where the strip sits*), with the same line (NS.SimHost.MarkerText) and the same
-- one predicate (Database:DatasetKind() == "sim"). The rows move down by the strip's
-- strip:BodyOffset(), its height, while it shows.
-- Test mode never reaches this window (its session rows are the real ones). `/bl session`'s preview
-- does: it fills the window with placeholder rows, so while SW.previewSession is on the window wears
-- the amber TestStrip (kind "test", f.testStrip), docked the same way with its own line and its own
-- tooltip, and its right-click ends the preview (TS-5 of docs/test-sim/2026-12-09/). A real visit
-- clears the preview, and a simulation's visit is a real session of the simulation's, so the two
-- strips never show together.
local anchorPane

local PREVIEW_LINE = NS.L["SAMPLE: a placeholder banking session, not a real visit."]

-- The preview strip's tooltip: a title, what it shows and what ends it, in the skin's colors (as
-- the ledger window's NS.Browser.AddStripTip draws its own).
local function addPreviewTip()
  local lines = { NS.L["Sample session"], NS.L["Shows: placeholder rows to place this window by, never recorded"],
    NS.L["Ended by: /bl session, a real bank visit"] }
  for i, line in ipairs(lines) do
    local r, g, b = NS.SkinColor(i == 1 and "gtip.title" or "gtip.body")
    GameTooltip:AddLine(line, r, g, b, i > 1)
  end
end

local function buildPreviewStrip(f, titleBar, W)
  local strip = W.TestStrip(f, { kind = "test", text = PREVIEW_LINE, icon = NS.Icon and NS.Icon("info"),
    owner = addonName,
    onEnd = function() if SW.previewSession then SW:TogglePreview() end end,
    dock = "title", titleBar = titleBar, window = f, onOffset = function() anchorPane() end })
  strip:EnableMouse(true)
  strip:HookScript("OnEnter", function(self2)
    if not GameTooltip then return end
    local tip = NS.Util.TipOwn(self2)
    addPreviewTip()
    tip:Show()
    NS.Util.TipAttached(tip, self2)   -- chrome: the strip, above it (AD-92-BL)
  end)
  strip:HookScript("OnLeave", function(self2) NS.Util.TipHide(self2) end)
  strip:Hide()
  f.testStrip = strip
end

local function buildStrip(f, titleBar)
  local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
  if not (W and W.TestStrip) then return end
  local strip = W.TestStrip(f, { kind = "sim", icon = NS.Icon and NS.Icon("info"), owner = addonName,
    sim = NS.Sim,   -- SF-F1: the strip's right-click menu ends, steps and restarts the sim
    dock = "title", titleBar = titleBar, window = f, onOffset = function() anchorPane() end })
  strip:EnableMouse(true)
  strip:HookScript("OnEnter", function(self2)
    if not (GameTooltip and NS.Browser and NS.Browser.StripTipLines) then return end
    local tip = NS.Util.TipOwn(self2)
    NS.Browser.AddStripTip()   -- the ledger window's strip lines, in the skin's colors
    tip:Show()
    NS.Util.TipAttached(tip, self2)   -- chrome: the strip, above it (AD-92-BL)
  end)
  strip:HookScript("OnLeave", function(self2) NS.Util.TipHide(self2) end)
  f.simStrip = strip
  buildPreviewStrip(f, titleBar, W)
end

anchorPane = function()
  local pane = SW.pane
  if not (frame and pane and frame._paneTop) then return end
  local strip = frame.simStrip
  if not (strip and strip:IsShown()) then strip = frame.testStrip end
  local top = frame._paneTop + ((strip and strip:IsShown() and strip.BodyOffset) and strip:BodyOffset() or 0)
  pane:ClearAllPoints()
  pane:SetPoint("TOPLEFT", frame, "TOPLEFT", 6, -top)
  pane:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -6, 6)
end

--- Is the session window folded to its title bar (MIN-BL)?
function SW:IsMinimized()
  return (frame and frame.fold and frame.fold:IsFolded()) and true or false
end

--- Show the simulation strip while the dataset is the simulation's, with its line, or the preview's
--- test strip while the preview is on, and make the rows room. Folded, both strips hide with the body
--- and the fold's own marker says the mode in the title bar instead, SIM or SAMPLE (FF-3, W.Fold's
--- `spec.marker`; preview-mode, *A minimized window keeps a marker*), repainted here.
function SW:UpdateTestStrip()
  if not frame then return end
  local strip = frame.simStrip
  local on = NS.Database:DatasetKind() == "sim"
  local preview = SW.previewSession == true and not on
  local folded = SW:IsMinimized()
  if strip then
    local host = NS.SimHost
    if on then strip.text:SetText(host and host.MarkerText and host.MarkerText() or "") end
    strip:SetShown(on and not folded)
  end
  if frame.testStrip then frame.testStrip:SetShown(preview and not folded) end
  if frame.fold and frame.fold.RefreshMarker then frame.fold:RefreshMarker() end
  anchorPane()
end

-- The fold's layout (MIN-BL; NS.Browser:NewFold): the height (NS.Browser.FoldHeight), and the mode
-- strips, which hide with the body (the fold's `body`, the rows' pane) while the fold's marker says
-- the mode.
local function foldLayout(_, down)
  if not frame then return end
  NS.Browser.FoldHeight(frame, down)
  SW:UpdateTestStrip()
end

-- ── Frame construction ──────────────────────────────────────────────────────────

local function ensureFrame()
  if frame then return frame end

  local minW = SW:MinFrameWidth()
  SW._minW = minW

  frame = CreateFrame("Frame", "BankLedgerSessionWindow", UIParent, "BackdropTemplate")
  frame:SetSize(minW, DEFAULT_H)
  -- WINDOW (HIGH): a bank companion, so it must sit above the bank and guild bank frames (MEDIUM
  -- and HIGH) and below every dialog and popup. Toplevel, so a click raises it over the ledger
  -- window, which is routinely open beside it at a bank (frame-layering-§4).
  frame:SetFrameStrata(C.LAYERS.STRATA.WINDOW)
  frame:SetToplevel(true)
  frame:EnableMouse(true)
  frame:SetMovable(true)
  frame:SetClampedToScreen(true)

  local skin = (NS.Browser and NS.Browser.SKIN) or { titleBarH = 30 }

  local titleBar = CreateFrame("Frame", nil, frame)
  titleBar:SetPoint("TOPLEFT", 1, -1)
  titleBar:SetPoint("TOPRIGHT", -1, -1)
  titleBar:SetHeight(skin.titleBarH or 30)
  titleBar:EnableMouse(true)
  titleBar:RegisterForDrag("LeftButton")
  titleBar:SetScript("OnDragStart", function() frame:StartMoving() end)
  titleBar:SetScript("OnDragStop", function()
    frame:StopMovingOrSizing()
    SW:SaveGeometry()
  end)
  frame.titleBar = titleBar

  local title = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("CENTER")
  title:SetText(TITLE)
  frame.title = title

  -- The title bar through the skin, as the ledger window's. The 1px `dividerBar` under it draws
  -- nothing: no window has a line under its title band (R4-SEP, modules/Browser.lua EnsureFrame).
  NS.Skin.TitleBar(titleBar, { text = title })
  local divider = CreateFrame("Frame", nil, frame)
  divider:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 0, 0)
  divider:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", 0, 0)
  divider:SetHeight(1)
  frame.dividerBar = divider

  -- Minimize · settings · close, through HeaderButtons (B:HeaderMarks, modules/Browser_Chrome.lua;
  -- LibKa0s#86). The minimize mark and its fold because every titled window folds to its title bar
  -- (MIN-BL, standalone-windows, *The minimize mark*), the state in settings.sessionWindowMinimized;
  -- the fold's body and grip are filled in once they are built, below. No hideOnSettings: the window
  -- and the settings panel are HIGH peers, and the panel raises over it.
  local marks, fold
  if NS.Browser and NS.Browser.HeaderMarks then
    -- The folded mode word is the fold's (FF-3): SIM under a simulation, SAMPLE for the preview.
    fold = NS.Browser:NewFold(frame, "sessionWindowMinimized", { onFold = foldLayout,
      marker = NS.Browser.FoldMarker(function()
        if NS.Database:DatasetKind() == "sim" then return "sim" end
        if SW.previewSession == true then return "test" end
        return nil
      end, function(kind) return kind == "sim" and NS.L["SIM"] or NS.L["SAMPLE"] end) })
    local close
    close, marks = NS.Browser:HeaderMarks(frame, titleBar, function() SW:Hide() end, { fold = fold })
    frame.closeButton = close
  end
  -- The header on the window's band, as the ledger window's (modules/Browser.lua EnsureFrame, R5-WIN).
  NS.Skin.Header(frame, { title = title, right = marks or {}, bars = { titleBar } })

  -- One pane, straight under the title bar: no tab strip, no filter bar, no footer. It moves down
  -- by the strip's body offset while the simulation strip or the preview's test strip shows
  -- (SW:UpdateTestStrip).
  local pane = CreateFrame("Frame", nil, frame)
  SW.pane = pane
  frame._paneTop = (skin.titleBarH or 30) + 8
  buildStrip(frame, titleBar)
  if fold then fold.spec.marker.strips = { frame.simStrip, frame.testStrip } end
  anchorPane()

  local header = CreateFrame("Frame", nil, pane)
  header:SetPoint("TOPLEFT", 0, 0)
  header:SetPoint("TOPRIGHT", -SCROLLBAR_GUTTER, 0)
  header:SetHeight(HEADER_H)
  SW.headerFrame = header
  -- The header band (list.header.bg), as the History table's (the rollout's D6).
  NS.Skin.SortHeaderBar(header)

  local scroll = CreateFrame("ScrollFrame", nil, pane, "FauxScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -2)
  -- 16px of bottom inset keeps the scrollbar's down-arrow clear of the resize grip.
  scroll:SetPoint("BOTTOMRIGHT", pane, "BOTTOMRIGHT", -SCROLLBAR_GUTTER, 16)
  scroll:SetScript("OnVerticalScroll", function(self2, offset)
    FauxScrollFrame_OnVerticalScroll(self2, offset, NS.Util.RowHeight(), function() SW:Bind() end)
  end)
  scroll:SetScript("OnSizeChanged", function() SW:Bind() end)
  SW.scroll = scroll
  if scroll.ScrollBar then NS.Skin.ScrollBar(scroll.ScrollBar) end

  local host = CreateFrame("Frame", nil, pane)
  host:SetPoint("TOPLEFT", scroll, "TOPLEFT", 0, 0)
  host:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", 0, 0)
  SW.rowHost = host

  SW.rowPool = NS.Pool.New()

  local empty = pane:CreateFontString(nil, "OVERLAY", "GameFontDisableLarge")
  NS.Skin.Text(empty, "disabled")
  empty:SetPoint("CENTER", scroll, "CENTER", 0, 0)
  empty:SetText("Nothing has moved yet this session.")
  empty:Hide()
  SW.emptyText = empty

  -- The resize grip is LibKa0s-Core's, through core/CoreSetup.lua's NS.MakeResizable seam, the same
  -- as the ledger window's (modules/Browser.lua says why the save is in `onResizeStop`, once per
  -- release, and never in `onResize`). The rows re-bind live through the scroll's OnSizeChanged.
  -- `isLocked`: Lock frame hides the grip and refuses a press (R8B-GRIP), as on the ledger window.
  NS.MakeResizable(frame, {
    minWidth = minW, minHeight = MIN_H, owner = addonName,
    isLocked = NS.Util.IsFrameLocked,
    onResizeStop = function()
      SW:SaveGeometry()
      SW:Refresh()
    end,
  })
  -- What the fold hides: the rows' pane, and the grip (MIN-BL).
  if fold then
    fold.spec.body = { pane }
    fold.spec.grip = frame.resizeGrip
  end

  -- The skin's window edge (modules/Browser_Chrome.lua B:ApplySkin). That file always loads
  -- first (the TOC), and degraded the Skin seam's Shell draws the pre-library edge, so there is no
  -- second, bare-backdrop arm here (the rollout's D11). `noTopBar`: the title bar paints its fill.
  NS.Browser:ApplySkin(frame, { noTopBar = true })

  -- Persist on every hide. This is the save that actually carries the geometry across a game
  -- session: the window hides on every bank close, where the drag/resize handlers may never have
  -- fired at all.
  frame:HookScript("OnHide", function() SW:SaveGeometry() end)

  SW:BuildHeaderCells()
  SW:ApplyGeometry()
  -- Master scale, master alpha and Lock frame in one read (options-ui-§15). It replaced a bare
  -- SetScale here; the other two rows are new and this is where the window first honors them.
  NS.Util.ApplyMasterFrame(frame)
  frame:Hide()

  -- ESC closes it and it joins the standard close-stack (standalone-windows).
  if type(UISpecialFrames) == "table" then
    table.insert(UISpecialFrames, "BankLedgerSessionWindow")
  end
  return frame
end

-- ── Render ──────────────────────────────────────────────────────────────────────

function SW:Refresh()
  if not frame then return end
  self.displayList = self:DisplayList()
  self:Bind()
end

function SW:Bind()
  if not (frame and self.scroll) then return end
  self:BuildHeaderCells()
  local list = self.displayList or {}
  local rowH = NS.Util.RowHeight()
  local viewH = self.scroll:GetHeight()
  if type(viewH) ~= "number" or viewH <= 0 then viewH = rowH * 13 end
  local numVisible = math.max(1, math.floor(viewH / rowH))

  FauxScrollFrame_Update(self.scroll, #list, numVisible, rowH)
  local offset = FauxScrollFrame_GetOffset(self.scroll) or 0

  self:ReleaseAllRows()
  self.emptyText:SetShown(#list == 0)
  if #list == 0 then return end

  -- The acquired row is already on the pool's active list: NS.Pool.Acquire puts it there, where
  -- the hand-rolled AcquireRow left that to this loop.
  for i = 1, numVisible do
    local entry = list[offset + i]
    if entry then
      local row = self:AcquireRow()
      row:SetPoint("TOP", self.rowHost, "TOP", 0, -(i - 1) * rowH)
      NS.Util.SizeRow(row)
      self:LayoutRowCells(row)
      self:BindRow(row, entry, offset + i)
    end
  end
end

function SW:BindRow(row, entry, absIndex)
  row.entry = entry
  -- Tint AND banding in one call: a recycled row may have been built before the slider
  -- moved, so the color is re-read here rather than trusted from construction.
  NS.Util.ApplyRowTint(row, absIndex % 2 == 0)
  -- Text AND color come from LedgerTable's shared seam, so a cell can never read one way in the
  -- History window and another here.
  for _, col in ipairs(self:Columns()) do
    NS.LedgerTable:PaintCell(row.cells[col.key], col.key,
      entry, col.key == "direction" and row.dirGlyph or nil)
  end
end

-- ── Visibility ──────────────────────────────────────────────────────────────────

function SW:Show()
  if not self:Enabled() then return end
  -- General visibility (options-ui-§15), the addon-wide gate. Distinct from :Enabled(), which is
  -- this ONE window's own switch: either alone keeps it off screen.
  if not NS.Util.VisibilityAllows() then return end
  -- Its [TIMING] line (DebugLogTiming 1), as the ledger window's (modules/Browser.lua).
  local D = NS.DebugLog
  local timer = D and D.OpenTimer and D:OpenTimer("session window open", "open")
  local f = ensureFrame()
  self:UpdateTestStrip()
  self:Refresh()
  -- Through the fader (FF-2, LibKa0s#98): a fade-in, or the reversal of a fade-out under way.
  NS.Util.FadeShow(f)
  if timer then timer:Done() end
end

function SW:Hide()
  if frame then NS.Util.FadeHide(frame) end
end

-- Both read the LOGICAL state (FF-2, call C5): false from the start of a fade-out.
function SW:Toggle()
  if self:IsShown() then self:Hide() else self:Show() end
end

function SW:IsShown()
  return NS.Util.FadeShown(frame)
end

-- The frame (or nil if never built), so a sibling can anchor to it.
function SW:GetWindow() return frame end

function SW:SetScale(v)
  if frame then frame:SetScale(v) end
end

-- A setting changed: honor the master chrome, and close immediately if the window was just
-- switched off.
function SW:OnSettingsChanged()
  if not frame then return end
  NS.Util.ApplyMasterFrame(frame)
  if not self:Enabled() then self:Hide() end
end

-- ── Enable ──────────────────────────────────────────────────────────────────────

function SW:Enable()
  if self._enabled then return end
  self._enabled = true
  -- A private bus target (never the shared bus-as-self): CallbackHandler keys callbacks by
  -- (message, target), so sharing one with the Browser or Insights would silently clobber their
  -- handlers for the same messages (architecture-§4).
  SW.__ev = NS.NewBusTarget()
  if not SW.__ev then return end
  SW.__ev:RegisterMessage(NS.MSG.SESSION_CHANGED, function(_, active, context)
    if active then SW:StartSession(context) else SW:EndSession() end
  end)
  SW.__ev:RegisterMessage(NS.MSG.ENTRY_ADDED, function(_, entry)
    SW:OnEntryAdded(entry)
  end)
  SW.__ev:RegisterMessage(NS.MSG.LEDGER_CHANGED, function() SW:PruneMissing() end)
  SW.__ev:RegisterMessage(NS.MSG.SETTINGS_CHANGED, function() SW:OnSettingsChanged() end)
  -- The last belt on geometry: a /reload with the window on screen tears the frame down without
  -- running OnHide, so PLAYER_LOGOUT is the only remaining chance to write the position out.
  if SW.__ev.RegisterEvent then
    NS.RegisterEventSafely(SW.__ev, "PLAYER_LOGOUT", function() SW:OnLogout() end)
  end
end

-- ── A skin switch ───────────────────────────────────────────────────────────────
-- Called from modules/LedgerTable.lua's OnLooksChanged listener, after the shared cell colors and
-- the row tints are re-resolved: the header labels, then a rebind, which repaints every pooled row.
function SW:Reskin()
  local header = self.headerFrame
  for _, cell in pairs(header and header.cells or {}) do
    if cell.fs then cell.fs:SetTextColor(NS.SkinColor("list.header.text")) end
  end
  if self.scroll then self:Bind() end
end
