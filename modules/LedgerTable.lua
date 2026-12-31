local _, NS = ...
NS.LedgerTable = NS.LedgerTable or {}
local LT = NS.LedgerTable
local C = NS.Constants
local print = NS.Print   -- secret-safe, [BL]-prefixed shared printer (events-frames-taint-§8)

-- Virtualized pooled-row table over Database:Query — filter → sort → group → slice → bind.
-- Rows are pooled (events-frames-taint-§6): a 10,000-entry ledger still only ever builds as many
-- row frames as fit on screen.

local HEADER_H = 20
local ITEM_MIN = 150   -- minimum width of the flex (Item) column
local COL_GAP = 8      -- horizontal space between columns

-- Direction and store colors + the ▲/▼ direction glyphs live in Constants (C.DirectionColor,
-- C.DirectionGlyph, C.StoreRGB): the filter dropdowns paint their options from the same tables, so
-- a store or a direction can never read one color in the table and another in the menu.
--
-- The glyph is drawn as a real text glyph rather than a texture, and the reason is COLOR rather
-- than alignment: it takes the direction's red or green from the same SetTextColor call that paints
-- the label beside it, where a texture would need its own tint kept in step by hand. It is the one
-- arrow pair in this addon that stayed a character — the column-header sort arrows and the group
-- expanders further down this file are the collection's marks, and they are textures.
-- It needs the MONO face: the default WoW font has no ▲/▼ and renders a box, while JetBrains Mono
-- carries both. The face is no longer this addon's own — it arrives with the LibKa0s payload and
-- C.FONT_MONO resolves to it through core/MediaSetup.lua, falling back to the client font (and so
-- to a box) only where the library is missing. The mono face is the sanctioned mono-face exception
-- of debug-logging-§2, used here for one glyph the client font cannot draw; it needs no register
-- row.
local ARROW_SIZE, ARROW_GAP = 12, 2

-- ── The skin's colors, resolved once per skin ───────────────────────────────────
-- Every color this table draws is a token of the player's skin (core/SkinSetup.lua's NS.Skin, over
-- LibKa0s-Skin-1.0; anti-pattern #107: no typed look value). LT:PaintCell runs about 7 x 30 times
-- per scroll tick and is allocation-free by design, so the tokens are NOT read per cell: they are
-- resolved into the reused triples below once at load and again on every skin switch
-- (NS.Skin.OnLooksChanged, at the bottom of this file), and the painters read the triples.
--
-- Gold movements name themselves "Gold" in the Item column. A quality color would be a lie (gold
-- has no quality), so they take a pale gold, the owner token bl.gold (BL-G1) — deliberately LIGHTER
-- than the title gold the column headers and window title use, so a gold row reads as data and
-- never as a heading. The search suggestions (modules/Browser.lua) read the same token.
local RGB = {
  gold = {}, body = {}, white = {}, header = {}, good = {}, bad = {},
  quality = {},   -- [0..5] -> the skin's q.* (else the client's color), NS.QualityColor
}
LT._rgb = RGB   -- tests/test_skin_windows.lua

local function resolve(t, name)
  local r, g, b = NS.Skin.Color(name)
  t[1], t[2], t[3] = r or 1, g or 1, b or 1
end

local EM_DASH = "\226\128\148"

-- The Character column's header description, per client and picked ONCE at load by ClientKey()
-- (WoW Forever port, design D12; clients-§5): the key is "Name-Realm" on Retail and the whole
-- "First Surname" on WoW Forever (forever-quirks-§4), which has no realm to name.
local CHAR_COLUMN_DESC_BY_CLIENT = {
  retail  = "Who moved it \226\128\148 full Name-Realm, class-colored, behind its class icon.",
  forever = "Who moved it \226\128\148 full name and surname, class-colored, behind its class icon.",
}
local CHAR_COLUMN_DESC = CHAR_COLUMN_DESC_BY_CLIENT[(NS.Compat and NS.Compat.ClientKey
  and NS.Compat.ClientKey()) or "retail"] or CHAR_COLUMN_DESC_BY_CLIENT.retail

-- ── Column model ────────────────────────────────────────────────────────────────
-- width 0 + flex = true means "absorb the remaining width" (the Item column). Character is
-- deliberately LAST; insert any new column BEFORE it so that stays true.
LT.COLUMNS = {
  { key = "date", label = "Date", width = 66, align = "LEFT",
    desc = "Date the movement happened.",
    valueFn = function(e) return NS.Util.FormatDate(e.ts) end,
    sortFn = function(e) return e.ts or 0 end },
  { key = "time", label = "Time", width = C.TIME_FORMATS[1].width, align = "LEFT",
    desc = "Time of day the movement happened.",
    valueFn = function(e) return NS.Util.FormatClock(e.ts) end,
    sortFn = function(e) return e.ts or 0 end },
  { key = "direction", label = "Direction", width = 82, align = "LEFT",
    -- No ▼/▲ in the words: the tooltip draws in the skin's face, and most faces lack them (D-19).
    -- The cells draw the arrows in the mono face.
    desc = "Deposit means it left your bags for the store; withdraw means it came back out.",
    valueFn = function(e) return C.DirectionLabel[e.direction] or e.direction or "" end,
    sortFn = function(e) return e.direction or "" end },
  { key = "store", label = "Store", width = 112, align = "LEFT",
    desc = "Which bank the movement was to or from.",
    valueFn = function(e) return C.StoreLabel[e.store] or e.store or "" end,
    sortFn = function(e) return C.StoreLabel[e.store] or e.store or "" end },
  { key = "item", label = "Item", width = 0, flex = true, align = "LEFT",
    desc = "What moved. Gold movements show as Gold. Hover for the item tooltip.",
    valueFn = function(e)
      return e.itemName or (e.itemID and ("Item " .. e.itemID)) or "?"
    end,
    sortFn = function(e) return (e.itemName or ""):lower() end, keyMemo = true },
  { key = "qty", label = "Qty", width = 92, align = "RIGHT",
    desc = "How many moved — the stack size for an item, the amount for a gold movement.",
    valueFn = function(e)
      if e.kind == C.Kind.MONEY then return NS.Util.FormatMoney(e.quantity) end
      return tostring(e.quantity or 1)
    end,
    -- Sorts on what the cell shows: a gold row by its copper amount, an item row by stack size.
    sortFn = function(e) return e.quantity or 1 end },
  { key = "quality", label = "Quality", width = 64, align = "LEFT",
    desc = "Item quality (Poor to Legendary). Gold has none, and shows a dash.",
    valueFn = function(e)
      if e.kind == C.Kind.MONEY then return EM_DASH end
      return e.quality ~= nil and NS.Item.QualityLabel(e.quality) or ""
    end,
    sortFn = function(e) return e.quality or -1 end },
  { key = "type", label = "Type", width = 86, align = "LEFT",
    desc = "Item type. Gold movements are typed as Gold.",
    valueFn = function(e) return NS.Util.EntryType(e) end,
    sortFn = function(e) return NS.Util.EntryType(e):lower() end, keyMemo = true },
  { key = "subtype", label = "Sub-type", width = 92, align = "LEFT",
    desc = "Item sub-type (Cloth, Potion, Swords, …). Gold movements are sub-typed as Gold.",
    valueFn = function(e) return NS.Util.EntrySubType(e) end,
    sortFn = function(e) return NS.Util.EntrySubType(e):lower() end, keyMemo = true },
  -- Character is always the last column (see the order note above).
  { key = "char", label = "Character", width = 144, align = "LEFT",
    desc = CHAR_COLUMN_DESC,
    valueFn = function(e) return NS.Util.ClassIconMarkup(e.classFile) .. (e.char or "") end,
    sortFn = function(e) return (e.char or ""):lower() end },
}

local COLUMN_BY_KEY = {}
for _, col in ipairs(LT.COLUMNS) do COLUMN_BY_KEY[col.key] = col end

-- Test seam: pure cell text for a column key + entry. No production caller -- the UI reads valueFn
-- off the column spec directly (LT:PaintCell, and LT:Column for the session window); this is the
-- one handle a suite has to pin every column's valueFn by key (tests/test_ledgertable.lua).
function LT:CellText(key, entry)
  local col = COLUMN_BY_KEY[key]
  if not col then return "" end
  return col.valueFn(entry)
end

-- The column spec behind a key (label, width, align, desc, valueFn, sortFn), or nil.
--
-- Public because the session window (modules/SessionWindow.lua) renders a SUBSET of these same
-- columns in its own slim table. Sharing the spec — rather than restating widths and valueFns there
-- — is what guarantees the Item column shows the same text and measures the same width in both
-- windows. See also LT:PaintCell for the matching color seam.
function LT:Column(key)
  return COLUMN_BY_KEY[key]
end

-- ── Pipeline ────────────────────────────────────────────────────────────────────
LT.filter = {}

-- Active sort. Default: newest movement first.
LT.sortKey = "date"
LT.sortAsc = false

-- Columns whose sortFn yields a number: a new sort on these starts descending (largest/newest
-- first); text columns start ascending (A→Z). Re-clicking the active column toggles.
local NUMERIC_SORT = { date = true, time = true, qty = true, quality = true }

-- Grouping. "none" = flat; otherwise entries are partitioned under collapsible headers.
LT.groupBy = "none"
LT.collapsed = {}
LT.groupAsc = true

-- The header sort arrows and the group-header expander, as INLINE TEXTURE MARKUP appended to a
-- FontString. Markup rather than characters because the default WoW font has no ▲/▼ and no boxed
-- +/-, and the header labels are drawn in the GAME font — only the MONO face (C.FONT_MONO, which
-- the LibKa0s payload supplies through core/MediaSetup.lua) carries the direction glyphs, and it is
-- not this font.
--
-- The marks are the collection's now, with the Blizzard textures kept as the rung below. Both
-- spellings are built HERE, as named locals, so the choice is made once at load and every draw site
-- appends a string that is already correct. Concatenating a path into an escape sequence at the
-- point of use is what turns "no LibKa0s" into a header whose label ends in a rectangle.
--
-- ":0" sizes the texture to the surrounding line height. The library's paths are EXTENSIONLESS by
-- contract and that is exactly what |T…|t wants; a path carrying ".tga" here draws nothing and
-- raises nothing, which in a column header reads as "this column does not sort".
local function markup(name, blizzard, lead, token)
  local path = NS.Icon and NS.Icon(name)
  return (lead or "") .. NS.Skin.MarkText(path or blizzard, 0, token or "icon.arrow")
end

-- The gold every column header and every group header is drawn in: HEADER_RGB feeds the FontString
-- calls below, and the two sort marks take the skin's `list.header.arrow` (SF-L2) and the two
-- expanders its `icon.arrow`, the same gold under Ka0s Default, through S.MarkText. A skin may split the two.
--
-- ALL FOUR ARE TINTED, because all four sit inside gold text — the two sort arrows in the column
-- header's label, the two expanders in the group header's. The art ships near-white by contract,
-- and near-white beside gold reads as a second color inside one string rather than as one control.
--
-- The tint rides on the ESCAPE, not on the art, so it survives the fall to the Blizzard rung: a
-- degraded install draws the same boxed +/- and Arrow-Up-Up it always did, in the header's gold.
--
-- The gold is the skin's list.header.text, resolved into HEADER_RGB (the RGB table above), and the
-- four marks are REBUILT on every skin switch (LT.ReskinColors, below): they are strings built once
-- rather than per draw, so a switch that left them alone would keep the old skin's tint.
local HEADER_RGB = RGB.header

local ARROW_ASC, ARROW_DESC, GROUP_SHUT, GROUP_OPEN
-- The group header's "(n)" count escape, text.disabled: also resolved once per skin here, because
-- BindRow runs on every scroll tick and a token read there would be one per bound header.
local COUNT_ESC = ""

--- Resolve every cached color from the live skin and rebuild the four tinted marks. At load and on
--- every skin switch; allocation is fine here, it runs once per switch.
function LT.ReskinColors()
  resolve(RGB.gold, "bl.gold")
  resolve(RGB.body, "text.body")
  resolve(RGB.white, "q.common")
  resolve(RGB.header, "list.header.text")
  resolve(RGB.good, "sem.good")
  resolve(RGB.bad, "sem.bad")
  for q = 0, 5 do
    local t = RGB.quality[q] or {}
    local r, g, b = NS.QualityColor(q)
    t[1], t[2], t[3] = r or RGB.white[1], g or RGB.white[2], b or RGB.white[3]
    RGB.quality[q] = t
  end
  ARROW_ASC   = markup("sort-up", "Interface\\Buttons\\Arrow-Up-Up", " ", "list.header.arrow")
  ARROW_DESC  = markup("sort-down", "Interface\\Buttons\\Arrow-Down-Up", " ", "list.header.arrow")
  GROUP_SHUT  = markup("chevron-right", "Interface\\Buttons\\UI-PlusButton-Up")
  GROUP_OPEN  = markup("chevron-down",  "Interface\\Buttons\\UI-MinusButton-Up")
  COUNT_ESC   = NS.SkinEscape("text.disabled") or ""
end
LT.ReskinColors()

-- Shared by "type" and "subtype": both key on the EFFECTIVE type, so gold movements gather under
-- "Gold" exactly as the column shows them, and an untyped item reads "Unknown" rather than blank.
local function typeGroup(v)
  if v == "" then v = "Unknown" end
  return v, v
end

-- "typesub": one group per Type + SubType pair, headed "Type: Armor · Cloth". The third value is
-- the group ORDER, since this mode has no column: the lowercased raw key, so groups sort by type and
-- then sub-type (\001 sorts below every printable byte, so "Armor · Cloth" stays beside "Armor"
-- rather than after "Armor Kit"). A missing sub-type reads as the bare type with no trailing
-- separator and leads its siblings. Gold has no real sub-type (EntrySubType answers "Gold" only so
-- the column reads), so it groups as plain "Gold" rather than "Gold · Gold".
local function typeSubGroup(e)
  local ty = NS.Util.EntryType(e)
  if ty == "" then ty = "Unknown" end
  local st = (e.kind ~= "MONEY") and NS.Util.EntrySubType(e) or ""
  if st == "" then return ty, ty, ty:lower() end
  local raw = ty .. "\001" .. st
  return ty .. " \194\183 " .. st, raw, raw:lower()
end

-- One arm per group-by mode, each returning `label, raw[, order]` — the label the header shows, the
-- raw value the namespaced key is built from and, for a mode with no table column, an optional
-- group sort value (else the label orders the groups).
--
-- MODULE-LEVEL, built once at file load: groupOf runs once per entry inside BuildDisplayList, over
-- a ledger that can be thousands of rows, so the dispatch must allocate nothing per call. It also
-- replaces up to eight string comparisons with one hash lookup.
-- The day clock of the grouping under way: GroupEntries makes a fresh one per pass (a zone change
-- reaches the next pass), and the Day arm reads it.
local dayClock

local GROUP_OF = {
  store = function(e)
    return C.StoreLabel[e.store] or e.store or "Unknown", e.store or "?"
  end,
  direction = function(e)
    return C.DirectionLabel[e.direction] or e.direction or "?", e.direction or "?"
  end,
  kind = function(e)
    return C.KindLabel[e.kind] or e.kind or "?", e.kind or "?"
  end,
  type = function(e) return typeGroup(NS.Util.EntryType(e)) end,
  subtype = function(e) return typeGroup(NS.Util.EntrySubType(e)) end,
  typesub = typeSubGroup,
  -- Keyed on the quality id, so the group sorts Poor→Legendary rather than alphabetically. Gold
  -- has no quality; it gathers under its own group instead of vanishing into "Poor".
  quality = function(e)
    if e.quality == nil then return "None", "none" end
    return NS.Item.QualityLabel(e.quality), tostring(e.quality)
  end,
  char = function(e)
    local c = e.char or "Unknown"
    return c, c
  end,
  -- The key stays ISO (stable, unique per calendar day); the label matches the Date column. Both
  -- come off GroupEntries' day clock (dayClock below): the offset once per UTC day block and each
  -- day's two strings once, never date() twice a row (PL-R-BankLedger item 1).
  day = function(e)
    local dayNum = dayClock:Fields(e.ts or 0)
    return NS.Util.DayLabel(dayNum), NS.Util.DayKey(dayNum)
  end,
}

-- Group identity + display label for an entry under the active group-by. The key is namespaced by
-- group mode, so the collapsed-state map can never collide across modes. \001 is an unprintable
-- separator. An unknown mode answers "?" on both halves, never nil. The third return is the arm's
-- optional group order (nil for every mode but typesub).
local function groupOf(groupBy, e)
  local arm = GROUP_OF[groupBy]
  local label, raw, order = "?", "?", nil
  if arm then label, raw, order = arm(e) end
  return groupBy .. "\001" .. raw, label, order
end

-- groupBy mode → the table column it corresponds to (which drives the header arrow and the
-- group-order toggle) and the human prefix each group header carries.
local GROUP_COLUMN = { store = "store", direction = "direction", char = "char", day = "date",
                       type = "type", subtype = "subtype", quality = "quality" }
-- "kind" is the Item/Gold split, NOT the Type column — its prefix says so, now that Type groups too.
local GROUP_PREFIX = { store = "Store", direction = "Direction", kind = "Item/Gold",
                       char = "Character", day = "Day", type = "Type", subtype = "Sub-type",
                       typesub = "Type", quality = "Quality" }

-- Stable sort by the active column into a NEW array (entries are never mutated). Lua 5.1's
-- table.sort is not stable, so equal keys tiebreak on the original index to keep their prior order.
--
-- No table per row (PL-R-BankLedger item 5, GC): the keys go in one reused array and an index
-- array is sorted against it by two module-level comparators, where each sort used to decorate
-- every row with a { r, i, k } table and build a fresh comparator closure. A column flagged
-- `keyMemo` (the lowered text keys: Item, Type, Sub-type) keeps each entry's key in a weak side
-- table, never on the entry and so never in SavedVariables, until the ledger's revision moves.
local sortKeys, sortIdx = {}, {}
local keyMemo, keyMemoRev = {}, nil

local function ascending(a, b)
  local ka, kb = sortKeys[a], sortKeys[b]
  if ka ~= kb then return ka < kb end
  return a < b
end

local function descending(a, b)
  local ka, kb = sortKeys[a], sortKeys[b]
  if ka ~= kb then return ka > kb end
  return a < b
end

-- The column's per-entry key memo, dropped whole when the ledger's revision moved.
local function memoFor(col)
  local rev = NS.Database:Revision()
  if keyMemoRev ~= rev then keyMemo, keyMemoRev = {}, rev end
  local m = keyMemo[col.key]
  if not m then m = setmetatable({}, { __mode = "k" }); keyMemo[col.key] = m end
  return m
end

function LT:SortEntries(entries)
  local col = COLUMN_BY_KEY[self.sortKey]
  if not col or not col.sortFn then return entries end
  local keyFn, n = col.sortFn, #entries
  local memo = col.keyMemo and memoFor(col)
  for i = 1, n do
    local e = entries[i]
    local k
    if memo then
      k = memo[e]
      if k == nil then k = keyFn(e); memo[e] = k end
    else
      k = keyFn(e)
    end
    sortKeys[i], sortIdx[i] = k, i
  end
  for i = n + 1, #sortIdx do sortKeys[i], sortIdx[i] = nil, nil end
  table.sort(sortIdx, self.sortAsc and ascending or descending)
  local out = {}
  for i = 1, n do out[i] = entries[sortIdx[i]] end
  return out
end

-- Handle a header click. If the table is grouped by this column, flip the GROUP order; otherwise
-- set the row sort.
function LT:SetSort(key)
  local col = COLUMN_BY_KEY[key]
  if not col or not col.sortFn then return end
  local groupedCol = self.groupBy ~= "none" and GROUP_COLUMN[self.groupBy] or nil
  if key == groupedCol then
    self.groupAsc = not self.groupAsc
    self:UpdateHeaderArrows()
    self:Refresh()
    return
  end
  if self.sortKey == key then
    self.sortAsc = not self.sortAsc
  else
    self.sortKey = key
    self.sortAsc = not NUMERIC_SORT[key]
  end
  self:UpdateHeaderArrows()
  self:Refresh()
end

function LT:SetGroupBy(key)
  self.groupBy = key or "none"
  self:Refresh()
end

function LT:ToggleCollapse(key)
  self.collapsed[key] = (not self.collapsed[key]) or nil
  self:Refresh()
end

-- GroupEntries' group ordering, hoisted to module scope to bring it back under the
-- automated-tests-§3 CCN 15 release gate (BL-R-01 / BL-A-02): lizard counts every and/or as a
-- decision, and the sort-key default alone carried three.
--
-- A group's sort value: the grouped column's sortFn when the mode has a column (so groups order the
-- way that column sorts), else the arm's own group order (typesub), else the header's value label.
local function groupSortKey(sortFn, e, groupOrder, valueLabel)
  return sortFn and sortFn(e) or groupOrder or valueLabel
end

-- The two group-order comparators: by sortKey in the chosen direction, a tie broken on the
-- namespaced key ASCENDING either way, so equal-keyed groups keep one stable order. Named and
-- module-level, never a per-call closure capturing the direction.
local function groupAscending(a, b)
  if a.sortKey ~= b.sortKey then return a.sortKey < b.sortKey end
  return a.key < b.key
end

local function groupDescending(a, b)
  if a.sortKey ~= b.sortKey then return a.sortKey > b.sortKey end
  return a.key < b.key
end

-- Turn an (already-sorted) entry array into the flat display list. With no grouping every entry is
-- a { kind = "row" } item; with grouping, entries are partitioned under { kind = "header" } items
-- labeled "<Column>: <Value>" with a count. A collapsed group emits only its header. The active
-- row sort still holds within each group.
--
-- Split in two (PL-R-BankLedger item 5, GC + CACHE): LT:BuildGroups partitions and orders the
-- groups, and is kept for the list, mode and order it ran on; the flattening below re-runs on every
-- call. A group fold or unfold changes only the flattening, so it re-uses the kept groups rather
-- than grouping every row again. A row's display item is one small table per ENTRY, kept in a weak
-- side table, rather than a new one per row per repaint.
local rowItems = setmetatable({}, { __mode = "k" })

local function rowItem(e)
  local item = rowItems[e]
  if not item then item = { kind = "row", entry = e }; rowItems[e] = item end
  return item
end

--- The ordered groups of an (already-sorted) entry array under the active group-by: each
--- { key, label, rows, sortKey }. Pure apart from the Day arm's clock.
function LT:BuildGroups(entries)
  local groupBy = self.groupBy
  local colKey = GROUP_COLUMN[groupBy]
  local col = colKey and COLUMN_BY_KEY[colKey]
  local sortFn = col and col.sortFn
  local prefix = GROUP_PREFIX[groupBy] or "?"

  if groupBy == "day" then dayClock = NS.Util.NewDayClock() end
  local order, byKey = {}, {}
  for _, e in ipairs(entries) do
    local key, valueLabel, groupOrder = groupOf(groupBy, e)
    local g = byKey[key]
    if not g then
      g = { key = key, label = prefix .. ": " .. valueLabel, rows = {},
            sortKey = groupSortKey(sortFn, e, groupOrder, valueLabel) }
      byKey[key] = g
      order[#order + 1] = g
    end
    g.rows[#g.rows + 1] = e
  end

  table.sort(order, (self.groupAsc ~= false) and groupAscending or groupDescending)
  return order
end

local groupMemo = {}

--- The player picked another date or time form (NS.Util.ResolveTableSettings): the Time column takes that
--- clock's width, and the kept groups go, because a Day group's label is written in the old form.
function LT:OnFormatsChanged(clockWidth)
  COLUMN_BY_KEY.time.width = clockWidth
  groupMemo.entries = nil
end

function LT:GroupEntries(entries)
  local list = {}
  local groupBy = self.groupBy
  if not groupBy or groupBy == "none" then
    for i, e in ipairs(entries) do list[i] = rowItem(e) end
    return list
  end

  local asc = self.groupAsc ~= false
  local m = groupMemo
  if m.entries ~= entries or m.groupBy ~= groupBy or m.asc ~= asc then
    m.order, m.entries, m.groupBy, m.asc = self:BuildGroups(entries), entries, groupBy, asc
  end

  for _, g in ipairs(m.order) do
    local collapsed = self.collapsed[g.key] or false
    list[#list + 1] = { kind = "header", key = g.key, label = g.label,
                        count = #g.rows, collapsed = collapsed }
    if not collapsed then
      for _, e in ipairs(g.rows) do list[#list + 1] = rowItem(e) end
    end
  end
  return list
end

-- The base dataset the table shows: the synthetic dataset in test mode, else the live ledger.
function LT:CurrentEntries()
  return NS.Database:ActiveLedger()
end

-- Filter → sort → group into the flat display list the virtualizer binds. matchCount is the number
-- of entries that passed the filter (the "X" the footer shows), captured before grouping inserts
-- header items.
--
-- The filtered and sorted list is kept under the ledger's revision stamp with its (filter, sort) key
-- (PL-R-BankLedger item 3): a reopen, a tab return or a group-by change with nothing else moved
-- re-groups the list it already has instead of re-querying and re-sorting the whole ledger.
local sortedMemo = {}

function LT:SortedFilteredEntries()
  local DB = NS.Database
  local set = self:CurrentEntries()
  local key = DB.FilterKey(self.filter) .. "\003" .. tostring(self.sortKey) .. "\003"
    .. tostring(self.sortAsc)
  if sortedMemo.key ~= key or not DB:Fresh(sortedMemo, set) then
    local entries = DB:QueryList(set, self.filter)
    sortedMemo.list, sortedMemo.key = self:SortEntries(entries), key
    DB:Stamp(sortedMemo, set)
  end
  return sortedMemo.list
end

function LT:BuildDisplayList()
  local sorted = self:SortedFilteredEntries()
  self.matchCount = #sorted
  return self:GroupEntries(sorted)
end

function LT:SetFilter(filter)
  self.filter = filter or {}
  self:Refresh()
end

--- Take `filter` without repainting: the table is hidden under the Insights tab, and the switch back
--- to History applies History's own filter, which repaints it then (PL-R-BankLedger item 2). A
--- Refresh in between (a ledger change, Export's Current View) reads this filter.
function LT:StoreFilter(filter)
  self.filter = filter or {}
end

-- The filtered entries in the current sort/group order (group headers dropped) — the "Current View"
-- dataset the Export modal serializes, so what you export is what you see.
function LT:OrderedFilteredEntries()
  local out = {}
  for _, item in ipairs(self:BuildDisplayList()) do
    if item.kind == "row" then out[#out + 1] = item.entry end
  end
  return out
end

-- The test dataset (LT:BuildTestData) and the test-mode switch (LT:IsTestMode, LT:SetTestMode,
-- LT:ToggleTestMode) live in modules/LedgerTable_TestMode.lua, on this same NS.LedgerTable table.

-- ── Pooled rows ─────────────────────────────────────────────────────────────────

-- The six qualities the skin names come out of the cache; any other (artifact, heirloom, token) is
-- the client's color through NS.QualityColor, read at bind, and white when even that is missing.
local function qualityColor(q)
  local t = RGB.quality[q or 1]
  if t then return t[1], t[2], t[3] end
  local r, g, b = NS.QualityColor(q)
  if r then return r, g, b end
  return RGB.white[1], RGB.white[2], RGB.white[3]
end

-- The Item and Quality columns share ONE painter, because they are the same rule: a gold movement
-- has no quality, so in either column it takes the pale gold rather than a quality color.
local function paintQualityCell(fs, entry)
  if entry.kind == C.Kind.MONEY then
    fs:SetTextColor(RGB.gold[1], RGB.gold[2], RGB.gold[3])
  else
    fs:SetTextColor(qualityColor(entry.quality))
  end
end

-- The only painter that touches the row's glyph FontString, and it sets text, color AND shown-state:
-- rows are pooled, so a glyph left over from the entry that last used this row is the failure mode.
local function paintDirectionCell(fs, entry, glyphFS)
  local rgb = (entry.direction == "DEPOSIT" and RGB.good)
    or (entry.direction == "WITHDRAW" and RGB.bad) or RGB.body
  fs:SetTextColor(rgb[1], rgb[2], rgb[3])
  if glyphFS then
    local glyph = C.DirectionGlyph[entry.direction]
    glyphFS:SetText(glyph or "")
    glyphFS:SetTextColor(rgb[1], rgb[2], rgb[3])
    glyphFS:SetShown(glyph ~= nil)
  end
end

-- The store palette is this addon's own categorical meaning (which bank), kept under every skin as
-- the rollout's exception E7; a store it does not know takes the body color.
local function paintStoreCell(fs, entry)
  local rgb = C.StoreRGB[entry.store] or RGB.body
  fs:SetTextColor(rgb[1], rgb[2], rgb[3])
end

-- RAID_CLASS_COLORS stays guarded: it does not exist under the headless mock, and an unknown class
-- falls back to the same body color every other column uses. A class color is game meaning, kept
-- under every skin (the rollout's exception E3).
local function paintCharCell(fs, entry)
  local cc = RAID_CLASS_COLORS and entry.classFile and RAID_CLASS_COLORS[entry.classFile]
  if cc then fs:SetTextColor(cc.r, cc.g, cc.b) else fs:SetTextColor(RGB.body[1], RGB.body[2], RGB.body[3]) end
end

-- Column key → the painter that colors it. MODULE-LEVEL, built once at file load: PaintCell runs
-- once per visible cell per repaint (roughly 7 columns x ~30 rows, on every scroll tick and every
-- filter change), so this must allocate nothing per call.
local CELL_PAINT = {
  item = paintQualityCell, quality = paintQualityCell, direction = paintDirectionCell,
  store = paintStoreCell, char = paintCharCell,
}

-- Paint ONE cell: set its text from the column's valueFn and its color from the shared palette.
--
-- The single definition of "what color is this cell", so the History table and the session window's
-- slim table can never disagree. `glyphFS` is the row's direction glyph FontString; pass it only for
-- the "direction" column (any other column ignores it).
function LT:PaintCell(fs, colKey, entry, glyphFS)
  local col = COLUMN_BY_KEY[colKey]
  if not (fs and col and entry) then return end
  fs:SetText(col.valueFn(entry))
  local paint = CELL_PAINT[colKey]
  -- Every column without a painter of its own gets the body color.
  if paint then paint(fs, entry, glyphFS) else fs:SetTextColor(RGB.body[1], RGB.body[2], RGB.body[3]) end
end

-- The tooltip lines both tables write onto GameTooltip, in the skin's colors (skinning-§7: only the
-- lines this addon writes take skin colors; the frame stays Blizzard's). Shared by the History rows
-- and headers here and by the session window's (modules/SessionWindow.lua), so the two cannot drift.
-- Read at each hover, so a skin switch needs no repaint.

--- A gold movement's tooltip body: its title in bl.gold, the amount in gtip.body / gtip.value.
function LT.AddMoneyTooltip(e)
  local r, g, b = NS.SkinColor("bl.gold")
  GameTooltip:AddLine(C.KindLabel.MONEY, r, g, b)
  local lr, lg, lb = NS.SkinColor("gtip.body")
  local vr, vg, vb = NS.SkinColor("gtip.value")
  GameTooltip:AddDoubleLine("Amount", NS.Util.FormatMoney(e.quantity), lr, lg, lb, vr, vg, vb)
end

--- A column header's tooltip: the label in gtip.title, the description (wrapped) in gtip.body.
function LT.AddColumnTooltip(col)
  local tr, tg, tb = NS.SkinColor("gtip.title")
  GameTooltip:AddLine(col.label, tr, tg, tb)
  if col.desc then
    local r, g, b = NS.SkinColor("gtip.body")
    GameTooltip:AddLine(col.desc, r, g, b, true)
  end
end

-- The free/active bookkeeping is LibKa0s-Pool-1.0's now (core/PoolSetup.lua); what is left here is
-- the frame construction, in LT:BuildRow below.
function LT:AcquireRow()
  return NS.Pool.Acquire(self.rowPool, function() return self:BuildRow() end)
end

function LT:BuildRow()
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

  -- One FontString per data column, laid out left→right with the Item column flexing.
  row.cells = {}
  for _, col in ipairs(self.COLUMNS) do
    local fs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    NS.Skin.Font(fs)   -- the skin's face, once at build; the color is the painter's, at bind
    fs:SetJustifyH(col.align)
    fs:SetWordWrap(false)
    row.cells[col.key] = fs
  end

  -- The direction glyph, drawn to the left of the Direction text and colored with it.
  local glyph = row:CreateFontString(nil, "OVERLAY")
  glyph:SetFont(C.FONT_MONO, ARROW_SIZE, "")
  glyph:SetJustifyH("CENTER")
  glyph:SetWidth(ARROW_SIZE)
  glyph:Hide()
  row.dirGlyph = glyph
  NS.Util.SizeRow(row)

  -- Group-header styling; hidden for data rows.
  local header = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  NS.Skin.Font(header)
  header:SetPoint("LEFT", 4, 0)
  header:SetTextColor(HEADER_RGB[1], HEADER_RGB[2], HEADER_RGB[3])
  header:Hide()
  row.header = header

  row:SetScript("OnEnter", function(self2)
    local item = self2.item
    if not (item and item.kind == "row") then return end
    local e = item.entry
    if not GameTooltip then return end
    -- A body element: beside the ledger window, right when it fits, else left, top level with the
    -- row, so it covers none of the rows being compared (AD-92-BL; the comparison side follows it).
    if e.itemLink then
      local tip = NS.Util.TipOwn(self2)
      tip:SetHyperlink(e.itemLink)
      local mr, mg, mb = NS.SkinColor("gtip.muted")
      tip:AddLine("Shift-click to link \194\183 right-click for options", mr, mg, mb)
      tip:Show()
      NS.Util.TipBeside(tip, self2, NS.Util.TipWindowGroup())
      NS.Util.TipFollow(tip, self2)   -- an uncached item's lines arrive after Show (RV124A-BL)
    elseif e.kind == C.Kind.MONEY then
      -- A gold movement has no item to hover, so build the tooltip by hand rather than leave the
      -- row silent: the amount is the one thing the Qty cell can truncate.
      local tip = NS.Util.TipOwn(self2)
      LT.AddMoneyTooltip(e)
      local mr, mg, mb = NS.SkinColor("gtip.muted")
      tip:AddLine("Right-click for options", mr, mg, mb)
      tip:Show()
      NS.Util.TipBeside(tip, self2, NS.Util.TipWindowGroup())
    end
  end)
  row:SetScript("OnLeave", function(self2) NS.Util.TipHide(self2) end)

  -- A header left-click toggles collapse. Data rows: shift-left-click links the item to chat;
  -- right-click opens the row action menu.
  row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  row:SetScript("OnClick", function(self2, button)
    local item = self2.item
    if not item then return end
    if item.kind == "header" then
      if button == "LeftButton" then LT:ToggleCollapse(item.key) end
      return
    end
    local link = item.entry.itemLink
    if button == "LeftButton" then
      if IsShiftKeyDown() and link and ChatEdit_InsertLink then
        ChatEdit_InsertLink(link)
      end
    elseif button == "RightButton" then
      LT:ShowRowMenu(self2, item.entry)
    end
  end)

  self:LayoutRowCells(row)
  return row
end

-- Width available for columns (the row host's viewport), with a fallback before first layout.
function LT:ContentWidth()
  local w = self.rowHost and self.rowHost:GetWidth()
  if not w or w <= 0 then return 900 end
  return w
end

-- The minimum window width that shows every column without truncation: fixed column widths + gaps
-- + the Item column's minimum + the scrollbar gutter + the pane margins. The Browser uses this as
-- both the default and the minimum window width, so columns can never overflow.
function LT:MinFrameWidth()
  local w = 0
  for _, col in ipairs(self.COLUMNS) do
    w = w + (col.flex and ITEM_MIN or col.width) + COL_GAP
  end
  return math.ceil(w + 24 + 12)
end

-- Position each cell by cumulative column widths; the flex column takes the slack.
function LT:LayoutRowCells(row)
  local total = self:ContentWidth()
  local fixed = 0
  for _, col in ipairs(self.COLUMNS) do
    if not col.flex then fixed = fixed + col.width + COL_GAP end
  end
  local flexW = math.max(ITEM_MIN, total - fixed)

  local x = 0
  for _, col in ipairs(self.COLUMNS) do
    local w = col.flex and flexW or col.width
    local fs = row.cells[col.key]
    fs:ClearAllPoints()
    -- The Direction cell gives its first ARROW_SIZE+ARROW_GAP pixels to the direction glyph.
    if col.key == "direction" and row.dirGlyph then
      row.dirGlyph:ClearAllPoints()
      row.dirGlyph:SetPoint("LEFT", row, "LEFT", x, 0)
      fs:SetPoint("LEFT", row, "LEFT", x + ARROW_SIZE + ARROW_GAP, 0)
      fs:SetWidth(math.max(1, w - ARROW_SIZE - ARROW_GAP))
    else
      fs:SetPoint("LEFT", row, "LEFT", x, 0)
      fs:SetWidth(w)
    end
    x = x + w + COL_GAP
  end
end

function LT:ReleaseAllRows()
  NS.Pool.ReleaseAll(self.rowPool)
end

-- ── Attach + render ─────────────────────────────────────────────────────────────

function LT:Attach(pane)
  if self.frame then return end
  self.pane = pane

  -- Header row (its right inset matches the row host, so header columns line up with data cells).
  local header = CreateFrame("Frame", nil, pane)
  header:SetPoint("TOPLEFT", 0, 0)
  header:SetPoint("TOPRIGHT", -24, 0)
  header:SetHeight(HEADER_H)
  self.headerFrame = header
  -- The header band (list.header.bg; the rollout's D6 accepts it, as Loot History wears it). The
  -- labels are the buttons' own, colored list.header.text below.
  NS.Skin.SortHeaderBar(header)

  -- A FauxScrollFrame drives the scrollbar + offset. Pooled rows live in a sibling overlay
  -- (rowHost) aligned with the scroll viewport, so the ScrollFrame never clips them.
  local scroll = CreateFrame("ScrollFrame", nil, pane, "FauxScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -2)
  -- The bottom is raised 16px so the scrollbar's down-arrow clears the window resize grip.
  scroll:SetPoint("BOTTOMRIGHT", pane, "BOTTOMRIGHT", -24, 16)
  scroll:SetScript("OnVerticalScroll", function(self2, offset)
    FauxScrollFrame_OnVerticalScroll(self2, offset, NS.Util.RowHeight(), function() LT:Bind() end)
  end)
  scroll:SetScript("OnSizeChanged", function() LT:Bind() end)
  self.scroll = scroll

  local host = CreateFrame("Frame", nil, pane)
  host:SetPoint("TOPLEFT", scroll, "TOPLEFT", 0, 0)
  host:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", 0, 0)
  self.rowHost = host

  self.rowPool = NS.Pool.New()

  -- The bar's own art faded and a flat knob over a corridor, in the skin's scroll.* tokens.
  if scroll.ScrollBar then NS.Skin.ScrollBar(scroll.ScrollBar) end

  local empty = pane:CreateFontString(nil, "OVERLAY", "GameFontDisableLarge")
  NS.Skin.Text(empty, "disabled")
  empty:SetPoint("CENTER", scroll, "CENTER", 0, 0)
  empty:Hide()
  self.emptyText = empty

  self:BuildHeaderCells()
  self.frame = pane
  self:Refresh()
end

function LT:MakeHeaderButton(col)
  local btn = CreateFrame("Button", nil, self.headerFrame)
  btn:SetHeight(HEADER_H)
  local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  NS.Skin.Font(fs)
  fs:SetPoint("LEFT", 0, 0)
  fs:SetJustifyH(col.align)
  fs:SetText(col.label)
  fs:SetTextColor(HEADER_RGB[1], HEADER_RGB[2], HEADER_RGB[3])
  btn.fs = fs
  btn:SetScript("OnEnter", function(self2)
    local tip = NS.Util.TipOwn(self2)
    if not tip then return end
    LT.AddColumnTooltip(col)
    tip:Show()
    NS.Util.TipBeside(tip, self2, NS.Util.TipWindowGroup())   -- a column header is a body element (AD-92-BL)
  end)
  btn:SetScript("OnLeave", function(self2) NS.Util.TipHide(self2) end)
  btn:SetScript("OnClick", function() LT:SetSort(col.key) end)
  return btn
end

-- Repaint the sort arrow: the grouped column shows the group-order arrow, the row-sort column the
-- sort arrow, everything else its bare label.
function LT:UpdateHeaderArrows()
  local header = self.headerFrame
  if not header or not header.buttons then return end
  local groupedCol = self.groupBy ~= "none" and GROUP_COLUMN[self.groupBy] or nil
  for key, btn in pairs(header.buttons) do
    if btn.fs then
      local col = COLUMN_BY_KEY[key]
      local label = col and col.label or ""
      if key == groupedCol then
        label = label .. (self.groupAsc and ARROW_ASC or ARROW_DESC)
      elseif key == self.sortKey then
        label = label .. (self.sortAsc and ARROW_ASC or ARROW_DESC)
      end
      btn.fs:SetText(label)
    end
  end
end

function LT:BuildHeaderCells()
  local header = self.headerFrame
  header.buttons = header.buttons or {}
  local total = self:ContentWidth()
  local fixed = 0
  for _, col in ipairs(self.COLUMNS) do
    if not col.flex then fixed = fixed + col.width + COL_GAP end
  end
  local flexW = math.max(ITEM_MIN, total - fixed)

  local x = 0
  for _, col in ipairs(self.COLUMNS) do
    local w = col.flex and flexW or col.width
    local btn = header.buttons[col.key]
    if not btn then
      btn = self:MakeHeaderButton(col)
      header.buttons[col.key] = btn
    end
    btn:ClearAllPoints()
    btn:SetPoint("LEFT", header, "LEFT", x, 0)
    btn:SetWidth(w)
    if btn.fs then btn.fs:SetWidth(w) end
    x = x + w + COL_GAP
  end
  self:UpdateHeaderArrows()
end

-- Pure one-line render summary for the [Table] trace: one line per render pass, never one per row
-- (debug-logging-§9). filterCount is the number of active filter keys.
function LT.RenderSummary(matchCount, total, filterCount, groupBy, sortKey, sortAsc)
  return ("rendered %s/%s rows (group=%s, sort=%s %s, filters=%s)"):format(
    tostring(matchCount), tostring(total), tostring(groupBy or "none"),
    tostring(sortKey), sortAsc and "asc" or "desc", tostring(filterCount or 0))
end

-- Recompute the display list and repaint. A safe no-op before Attach.
function LT:Refresh()
  if not self.frame then return end
  self.displayList = self:BuildDisplayList()
  self:Bind()
  if NS.State.debug and NS.Debug then
    local total = #(NS.Database:ActiveLedger() or {})
    local fc = 0
    for _ in pairs(self.filter or {}) do fc = fc + 1 end
    NS.Debug("Table", "%s", LT.RenderSummary(
      self.matchCount or 0, total, fc, self.groupBy, self.sortKey, self.sortAsc))
  end
end

-- Bind the visible slice of the display list onto pooled rows.
function LT:Bind()
  if not self.frame then return end
  self:BuildHeaderCells()   -- keep header columns aligned with rows across resizes
  local list = self.displayList or {}
  local scroll = self.scroll
  local rowH = NS.Util.RowHeight()
  local viewH = scroll:GetHeight()
  if type(viewH) ~= "number" or viewH <= 0 then viewH = rowH * 20 end
  local numVisible = math.max(1, math.floor(viewH / rowH))

  FauxScrollFrame_Update(scroll, #list, numVisible, rowH)
  local offset = FauxScrollFrame_GetOffset(scroll) or 0

  self:ReleaseAllRows()
  self.emptyText:SetShown(#list == 0)
  if #list == 0 then
    self.emptyText:SetText(next(self.filter or {}) and "No movements match your filters."
      or "No bank movements recorded yet. Open your bank and move something.")
    return
  end

  -- The acquired row is already on the pool's active list: NS.Pool.Acquire puts it there, where
  -- the hand-rolled AcquireRow left that to this loop.
  for i = 1, numVisible do
    local item = list[offset + i]
    if item then
      local row = self:AcquireRow()
      row:SetPoint("TOP", self.rowHost, "TOP", 0, -(i - 1) * rowH)
      NS.Util.SizeRow(row)
      self:LayoutRowCells(row)
      self:BindRow(row, item, offset + i)
    end
  end
end

function LT:BindRow(row, item, absIndex)
  row.item = item
  -- Tint AND banding in one call: a recycled row may have been built before the slider
  -- moved, so the color is re-read here rather than trusted from construction.
  NS.Util.ApplyRowTint(row, absIndex % 2 == 0)

  if item.kind == "header" then
    for _, col in ipairs(self.COLUMNS) do row.cells[col.key]:SetText("") end
    row.dirGlyph:Hide()
    row.header:Show()
    row.header:SetTextColor(HEADER_RGB[1], HEADER_RGB[2], HEADER_RGB[3])   -- a pooled row, any skin
    -- The expander marks collapsed/expanded, and both spellings were resolved once at load (see
    -- GROUP_SHUT / GROUP_OPEN at the top of this file) — a chevron on a working install, Blizzard's
    -- own +/- box on one without the shared art.
    local arrow = item.collapsed and GROUP_SHUT or GROUP_OPEN
    row.header:SetText(arrow .. "  " .. (item.label or "")
      .. "  " .. COUNT_ESC .. "(" .. (item.count or 0) .. ")|r")
    return
  end

  row.header:Hide()
  local e = item.entry
  for _, col in ipairs(self.COLUMNS) do
    self:PaintCell(row.cells[col.key], col.key,
      e, col.key == "direction" and row.dirGlyph or nil)
  end
end

-- ── Row context menu (right-click) ──────────────────────────────────────────────
local rowMenu
-- POPUP (FULLSCREEN_DIALOG), over both windows and every dialog. An outside click closes it by
-- LISTENING, not by intercepting: `GLOBAL_MOUSE_DOWN` fires for a press anywhere, so the press both
-- dismisses the menu and reaches what is under it (a right-click on another row re-opens the menu
-- there). It replaced a full-screen FULLSCREEN catcher button that swallowed the dismissing click
-- and, while up, left every window, dialog and StaticPopup unclickable — the defect LibKa0s retired
-- from its own dropdown menu (Widgets.lua, minor 5), whose pattern this follows (frame-layering-§4).
-- Registered on show and dropped on hide, so nothing runs on every press for the session. A press
-- on the menu itself is exempt, or it would close under the player's own pick before the release.
-- ShowRowMenu runs from the row's OnClick (a release), so the opening press is already over.
local function EnsureRowMenu()
  if rowMenu then return rowMenu end
  rowMenu = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
  rowMenu:SetFrameStrata(C.LAYERS.STRATA.POPUP)
  -- Clamped like its opener (frame-layering-§4, anti-pattern #104): opened off the last row of a
  -- window parked at the screen's bottom edge, the menu would otherwise hang off screen (BLS-5).
  rowMenu:SetClampedToScreen(true)
  -- The skin's MenuFrame with the `alt` edge: menu.bg under menu.borderAlt, which Ka0s Default keeps
  -- at the muted gold this menu always wore, the WHITE8X8 box with no insets, call for call the
  -- backdrop it drew before. Recorded, so a skin switch repaints it; the entries' hover and text are
  -- read per open (ShowRowMenu).
  NS.Skin.MenuFrame(rowMenu, { alt = true })
  rowMenu:Hide()
  rowMenu.buttons = {}

  rowMenu:SetScript("OnEvent", function(self, event)
    if event == "GLOBAL_MOUSE_DOWN" and not self:IsMouseOver() then self:Hide() end
  end)
  -- The record /bl debug scan reads names what is bound now, so the transient listener leaves it on
  -- hide, as the login backfill's does (modules/Backfill.lua).
  rowMenu:HookScript("OnHide", function(self)
    self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
    local list = NS.EventRecord and NS.EventRecord.registered
    for i = #(list or {}), 1, -1 do
      if list[i] == "GLOBAL_MOUSE_DOWN" then table.remove(list, i) end
    end
  end)
  return rowMenu
end

-- Close the row menu, if one was ever built. The ledger window calls it from its OnHide and from
-- Browser:Hide, because the menu is UIParent's and does not hide with the window on its own.
function LT:HideRowMenu()
  if rowMenu then rowMenu:Hide() end
end

-- The row menu's entries, as plain data — no frames, so the enable rules are unit-testable.
--
-- Every entry that WRITES is disabled while a synthetic dataset, test or sim (Database:DatasetKind),
-- is on screen. The sample rows live nowhere but State (their ids were synthetic, 190001+, until
-- TS-1 made them real items of the client), so blacklisting one used to put a fake id into the
-- real, persisted capture filter, and Delete matched nothing in storage while still broadcasting
-- LedgerChanged — the row visibly stayed (F-002). A real id is no safer: blacklisting it from a
-- sample would still change what the real capture records. "Link to chat" mutates nothing and
-- stays available.
--
-- The two filter confirmations hand the printer their parts as arguments (events-frames-taint-§8)
-- rather than one pre-formatted string. The label is addon-owned (the stored item name, or the id),
-- and the route ends in the list name with no separator, so that one join stays a literal concat.
-- The separator is ASCII ' > ', options-ui-§21's location-string form (item 020).
local MANAGE_ROUTE = "\226\128\148 manage it in Settings > General > Filters > "
local function rowLabel(entry)
  return entry.itemName or ("item " .. tostring(entry.itemID))
end

function LT:RowMenuItems(entry)
  -- Any synthetic dataset, test or sim (Database:DatasetKind), refuses the mutating actions.
  local live = NS.Database:DatasetKind() == "live"
  return {
    { label = "Link to chat", enabled = entry.itemLink ~= nil, fn = function()
        if entry.itemLink and ChatEdit_InsertLink then ChatEdit_InsertLink(entry.itemLink) end
      end },
    -- Blacklisting is point-in-time: it stops FUTURE movements of this id being recorded and leaves
    -- every stored row alone. Manage the list in Settings > General > Filters.
    { label = "Blacklist item", enabled = live and entry.itemID ~= nil, fn = function()
        if NS.Filters:AddBlacklist(entry.itemID) then
          print("blacklisted", rowLabel(entry), MANAGE_ROUTE .. "Blacklist.")
        end
      end },
    { label = "Whitelist item", enabled = live and entry.itemID ~= nil, fn = function()
        if NS.Filters:AddWhitelist(entry.itemID) then
          print("whitelisted", rowLabel(entry), MANAGE_ROUTE .. "Whitelist.")
        end
      end },
    { label = (NS.SkinEscape("sem.danger") or "") .. "Delete|r", enabled = live, fn = function()
        -- Fires LedgerChanged, and Browser:OnLedgerChanged repaints the table: History is the visible
        -- tab while this menu is open, so a Refresh here would paint the same rows a second time.
        NS.Database:Delete(function(r) return r == entry end)
      end },
  }
end

function LT:ShowRowMenu(anchor, entry)
  local m = EnsureRowMenu()
  local MENU_ROW_H, W = 18, 160
  local items = self:RowMenuItems(entry)

  for _, b in ipairs(m.buttons) do b:Hide() end
  for i, item in ipairs(items) do
    local b = m.buttons[i]
    if not b then
      b = CreateFrame("Button", nil, m)
      b:SetHeight(MENU_ROW_H)
      local fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      NS.Skin.Font(fs)
      fs:SetPoint("LEFT", 8, 0)
      fs:SetJustifyH("LEFT")
      b.fs = fs
      local hl = b:CreateTexture(nil, "HIGHLIGHT")
      hl:SetAllPoints()
      hl:SetColorTexture(NS.SkinColor("menu.hover"))
      b.hl = hl
      m.buttons[i] = b
    end
    b:SetWidth(W)
    b.hl:SetColorTexture(NS.SkinColor("menu.hover"))   -- read per open: the skin may have moved
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", 0, -4 - (i - 1) * MENU_ROW_H)
    b.fs:SetText(item.label)
    if item.enabled then
      b.fs:SetTextColor(NS.SkinColor("menu.text"))
      b:EnableMouse(true)
      b:SetScript("OnClick", function() m:Hide(); item.fn() end)
    else
      b.fs:SetTextColor(NS.SkinColor("text.disabled"))
      b:EnableMouse(false)
      b:SetScript("OnClick", nil)
    end
    b:Show()
  end

  m:SetSize(W, #items * MENU_ROW_H + 8)
  m:ClearAllPoints()
  m:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 4, 0)
  m:Show()
  -- Through the isolating helper (events-frames-taint-§1, BLS-10): a client that refuses the name
  -- costs the outside-click dismiss, never the menu, and the refusal lands in NS.EventRecord.
  NS.RegisterEventSafely(m, "GLOBAL_MOUSE_DOWN")
  return m
end

-- ── A skin switch ───────────────────────────────────────────────────────────────
-- Fires after the new skin is resolved and every recorded frame repainted (NS.Skin.OnLooksChanged).
-- What no primitive records is redone here: the cached colors and the four tinted marks, the row
-- tints' RGB, the header labels, and then a rebind of both tables, which repaints every pooled row
-- (cells, group headers, stripe and hover) from the new cache. A no-op walk before either is built.
function LT:Reskin()
  LT.ReskinColors()
  NS.Util.ReskinRowTint()
  local header = self.headerFrame
  for _, btn in pairs(header and header.buttons or {}) do
    if btn.fs then btn.fs:SetTextColor(HEADER_RGB[1], HEADER_RGB[2], HEADER_RGB[3]) end
  end
  if self.frame then self:Bind() end
  if NS.SessionWindow and NS.SessionWindow.Reskin then NS.SessionWindow:Reskin() end
end

if NS.Skin then NS.Skin.OnLooksChanged(function() LT:Reskin() end) end
