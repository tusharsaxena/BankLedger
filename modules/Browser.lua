local addonName, NS = ...
NS.Browser = NS.Browser or {}
local B = NS.Browser
local C = NS.Constants
local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)   -- the flat-skin dropdown, vendored
local frame


-- The standalone ledger window (standalone-windows): a plain, non-secure, movable/resizable frame,
-- so it touches nothing protected and needs no combat gate. It hosts two tabs — the History table
-- and the Insights charts — over ONE set of filter-bar widgets, but each tab keeps its OWN filter
-- state and its own saved view: a tab switch captures the outgoing tab's state and paints the
-- incoming tab's onto the bar, and Save · Reset · Clear act on the tab on screen alone.
-- That per-tab view machinery lives in modules/Browser_Views.lua (see B._viewSeam below), and the
-- skin edge, the close control and the geometry persistence in modules/Browser_Chrome.lua.

-- The window CHROME's geometry: every height the layout is measured from. No color is here: the
-- window's look is the player's skin (the Skin tab; core/SkinSetup.lua's NS.Skin, over
-- LibKa0s-Skin-1.0) -- the edge, the title bar, the close control, the tabs and the rule under them, the
-- buttons, the footer band and every tooltip line read its tokens, and a skin switch repaints them
-- live (anti-pattern #107: no typed look value). `titleBarH` is what the layout below measures from:
-- the bars themselves take the skin's `title.height`, which skinning-§4 holds the same in every skin.
local SKIN = {
  titleBarH   = 30,
  tabStripH   = 26,
  contentGap  = 14,
  defaultH    = 660,
  minH        = 440,
}
B.SKIN = SKIN

-- ── Toolbar geometry (single source of truth) ──────────────────────────────────
-- The row-2 filter dropdowns pack left from the pane's left edge; their combined span never
-- changes. The Export button fills the slack from the last dropdown to the window's right edge AT
-- MIN WIDTH and is static — it does not grow when the window widens. EnsureFrame (the window floor)
-- and BuildFilterBar (Export sizing) both read the helpers below, so the two can never drift.
--   Row-2 dropdowns: Date 110 · Direction 110 · Store 130 · Quality 100 · Type 110 ·
--                    Sub-type 110 · Character 140 (Retail) / 180 (WoW Forever)
-- The Character width is per client, picked ONCE at load by ClientKey() (WoW Forever port, design
-- D12; clients-§5): a WoW Forever key is the whole "First Surname" (forever-quirks-§4), which with
-- its class icon outgrows Retail's 140 px closed label. Retail keeps 140, so its toolbar is unchanged.
local CHAR_DD_W_BY_CLIENT = { retail = 140, forever = 180 }
local CHAR_DD_W = CHAR_DD_W_BY_CLIENT[(NS.Compat and NS.Compat.ClientKey and NS.Compat.ClientKey())
                                      or "retail"] or CHAR_DD_W_BY_CLIENT.retail
local DD_W = { date = 110, direction = 110, store = 130, quality = 100, type = 110,
               subtype = 110, char = CHAR_DD_W }
local DD_GAP = 8
-- Row 1's Group dropdown. The library's collapsed label sits 6 px in from the left and 16 px in from
-- the right (the arrow) and never wraps, so the longest label, "Group: Type & SubType" (21 chars),
-- needs ~6 px a character + 22 px of inset: 150. It is NOT part of DROPDOWNS_W: row 1 spans exactly
-- the row-2 dropdowns (Search's right edge is pinned to Character's), so a wider Group only narrows
-- Search, and SEARCH_MIN is the floor the suite holds that to at the window's minimum width.
local GROUP_W, SEARCH_MIN = 150, 120
local DROPDOWNS_W = DD_W.date + DD_W.direction + DD_W.store + DD_W.type + DD_W.subtype
                  + DD_W.quality + DD_W.char + 6 * DD_GAP
local EXPORT_MIN  = 110
local TOOLBAR_MIN = DROPDOWNS_W + 8 + EXPORT_MIN + 12

-- Minimum (and default-open) window width: the wider of the column-derived table floor and the
-- toolbar-fit floor, so neither the columns nor the toolbar can ever overflow.
function B:MinWidth()
  local colW = (NS.LedgerTable and NS.LedgerTable.MinFrameWidth and NS.LedgerTable:MinFrameWidth())
    or 900
  return math.max(colW, TOOLBAR_MIN)
end

-- Static Export width: from the last dropdown's right edge (+8px gap) to the bar's right edge at
-- min width, never narrower than EXPORT_MIN.
function B:ExportWidth()
  return math.max(EXPORT_MIN, (self:MinWidth() - 12) - (DROPDOWNS_W + DD_GAP))
end

-- ── Tabs ──────────────────────────────────────────────────────────────────────
local TABS = { "History", "Insights" }
local lastTab = "History"   -- remembered within a session

--- The tab on screen (or the one the window will reopen on): the tab whose filter state the bar
--- holds, whose saved view Save · Reset · Clear act on.
function B:ActiveTab() return lastTab end

-- Let the owning module build its pane content the first time the tab is shown (lazy per-tab build,
-- standalone-windows). The filter bar and footer are NOT here — they are shared window chrome built
-- once in EnsureFrame; what each pane renders off is the active tab's filter (B:SwapTabState).
local function BuildPane(name)
  local pane = frame.panes[name]
  if pane._built then return end
  pane._built = true
  if name == "History" then
    if NS.LedgerTable and NS.LedgerTable.Attach then NS.LedgerTable:Attach(pane) end
  elseif name == "Insights" then
    -- Built unpainted: whoever selected the tab paints it once (SwapTabState's ApplyView on a
    -- switch, paintIncoming on a re-select), so the build adds no Stats pass of its own (item 2).
    if NS.Insights and NS.Insights.Attach then NS.Insights:Attach(pane, true) end
  end
end

-- The incoming pane's own refresh. On a real switch SwapTabState's ApplyView has just painted it,
-- so painting it again would be a second full query (History) or Stats pass (Insights): only a
-- re-select of the tab on screen (B:Show, the first build), which swaps nothing, repaints here.
-- History's filter options are rebuilt either way.
local function paintIncoming(name, repaint)
  if name == "History" and NS.LedgerTable and NS.LedgerTable.Refresh then
    if repaint then NS.LedgerTable:Refresh() end
    B:RefreshFilterOptions()
  elseif name == "Insights" and repaint and NS.Insights and NS.Insights.Refresh then
    NS.Insights:Refresh()
  end
end

-- The [TIMING] lines the in-game budgets are read from (DebugLogTiming 1, LibKa0s v1.137.0): one per
-- window open and one per tab switch, through D:OpenTimer. A switch inside B:Show is part of the
-- open's line, not a line of its own (`opening`).
local opening = false
local NO_TIMER = { Mark = function() end, Done = function() end }
local function openTimer(label, kind)
  local D = NS.DebugLog
  return (D and D.OpenTimer and D:OpenTimer(label, kind)) or NO_TIMER
end
B._openTimer = openTimer

function B:SelectTab(name)
  if not frame then return end
  local timer = (not opening) and openTimer("tab " .. tostring(name), "transition") or NO_TIMER
  local prev = lastTab
  lastTab = name
  -- A folded window keeps every pane down (MIN-BL): the expand shows the active one (foldLayout).
  local folded = B:IsMinimized()
  for _, t in ipairs(TABS) do
    local active = (t == name)
    frame.panes[t]:SetShown(active and not folded)
    NS.Skin.SetTabSelection(frame.tabs[t], active)
  end
  BuildPane(name)
  -- A stepped Insights pass belongs to the tab it was started for (PL-R-BankLedger item 4).
  if name ~= "Insights" and NS.Insights and NS.Insights.CancelStepped then
    NS.Insights:CancelStepped()
  end
  -- After lastTab moves, so the incoming tab's filter is applied as that tab's (ApplyFilter reads
  -- lastTab), and after the pane is built, so Insights has somewhere to paint it.
  B:SwapTabState(prev, name)
  -- A list left open from the other tab would sit over this one's first rows.
  if B._autocomplete then B._autocomplete:Close() end
  paintIncoming(name, prev == name)
  B:UpdateFooter()
  B:UpdateDbSize()
  if NS.State.debug and NS.Debug then NS.Debug("UI", "tab -> %s", tostring(name)) end
  timer:Done()
end

local function CreateTabStrip()
  local strip = CreateFrame("Frame", nil, frame)
  strip:SetPoint("TOPLEFT", frame.dividerBar, "BOTTOMLEFT", 6, -2)
  strip:SetPoint("TOPRIGHT", frame.dividerBar, "BOTTOMRIGHT", -6, -2)
  strip:SetHeight(SKIN.tabStripH)
  frame.tabStrip = strip
  frame.tabs = {}

  local x = 0
  for _, name in ipairs(TABS) do
    local tab = CreateFrame("Button", nil, strip)
    tab:SetSize(90, SKIN.tabStripH)
    tab:SetPoint("LEFT", x, 0)
    local label = tab:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("CENTER")
    label:SetText(name)
    tab.label = label
    NS.Skin.Tab(tab, { text = label, selected = name == lastTab })
    tab:SetScript("OnClick", function() B:SelectTab(name) end)
    frame.tabs[name] = tab
    x = x + 94
  end

  -- The rule the tabs stand on: a 1px frame inside the gap under the strip, so the layout does not
  -- move. Never a direct region of this window: EllesmereUI's FadeRegions fades every direct region
  -- of the frame it skins, and a texture here would be erased with them. A body rule, not a header
  -- line, so it stays (R4-SEP).
  local rule = CreateFrame("Frame", nil, frame)
  rule:SetPoint("TOPLEFT", strip, "BOTTOMLEFT", 0, 0)
  rule:SetPoint("TOPRIGHT", strip, "BOTTOMRIGHT", 0, 0)
  rule:SetHeight(1)
  NS.Skin.Divider(rule, { token = "tab.rule" })
  frame.tabRule = rule
end

-- ── Filter bar ────────────────────────────────────────────────────────────────
-- Compact custom dropdowns + a search box matching the flat skin. Deliberately not Blizzard's
-- UIDropDownMenu: the look stays consistent and there is no protected-call surface to taint.

B.activeFilter = {}

-- The flat dropdown is LibKa0s-Widgets-1.0's now. What stays here is the INJECTION, and it stays
-- here because it cannot live there: the library builds no path of its own -- Media.Icon needs the
-- consuming addon's name, and a vendored copy does not know which folder it was copied into. So the
-- three pieces of art a Bank Ledger dropdown wears are resolved on this side and handed over.
--
-- FONT_MONO for the glyph because the row font has no ▲/▼: the same debug-logging-§2 mono-face
-- exception the Direction column in modules/LedgerTable.lua uses, for the same reason.
--
-- THE SKIN OWNER. Every factory below (the dropdown and its shared menu, the search box, its
-- suggestion list, the mode strips) names this addon's folder as the widget's skin `owner`
-- (LibKa0s-Widgets-1.0 minor 16): the library paints it for the owner core/SkinSetup.lua
-- registered, so it wears the player's skin and follows a switch. Without the Skin major the
-- field is ignored.
function B:MakeDropdown(parent, width)
  if not W then return nil end
  return W.Dropdown(parent, width, {
    chevron   = NS.Icon and NS.Icon("chevron-down"),
    check     = NS.Icon and NS.Icon("confirm"),
    glyphFont = C.FONT_MONO,
    owner     = addonName,
  })
end

-- The item-name search box is LibKa0s-Widgets-1.0's SearchBox (minor 13, LibKa0s#52), and this is
-- its seam, beside the dropdown's: the dropdown's flat skin, a gray hint while empty, Escape and
-- Enter to let go of the keys, and the gold focus line. No width: the filter bar anchors both of
-- its edges. The magnifier is HOST-PASSED art, resolved at the call site so the mark scan in
-- tests/test_marks.lua still reads its name; `search` is declared on CLAUDE.md's icon line.
--
-- The caller's opts are COPIED, the same as MakeAutocomplete below, and nil without the library
-- (the filter bar refuses to build without it anyway).
function B:MakeSearchBox(parent, opts)
  if not (W and W.SearchBox) then return nil end
  local o = {}
  for k, v in pairs(opts or {}) do o[k] = v end
  o.owner = addonName
  return W.SearchBox(parent, nil, o)
end

-- The search box's suggestion list (P9) is LibKa0s-Widgets-1.0's Autocomplete, and this is its seam,
-- beside the dropdown's for the same reason: the library is reached here and nowhere else in the
-- filter bar. It hangs directly under the box, as wide as it and in the box's own gray skin, so it
-- follows the box through every window resize with no handler of its own. What the rows say and
-- what a pick does stay on this side (B.SuggestNames / B.PickName below).
--
-- The caller's opts are COPIED, so the library never holds a table this file goes on to edit. NIL
-- IS A REAL ANSWER -- no library, or a Widgets shell from another addon's older copy that refused
-- this file's pairing -- and the box simply stays a plain filter box: typing still filters.
function B:MakeAutocomplete(editBox, opts)
  if not (W and W.Autocomplete) then return nil end
  local o = {}
  for k, v in pairs(opts or {}) do o[k] = v end
  o.owner = addonName
  return W.Autocomplete(editBox, o)
end

-- A small flat-skin text button for the filter bar.
--
-- WORDS ONLY, and that is a decision rather than an omission. This factory did take an optional
-- RESOLVED PATH for a mark drawn BESIDE the label, and the filter bar's Export button was the one
-- caller wide enough to pass one. It does not any more: four buttons sit in a row here, three of
-- them too narrow for art beside a centered label (see the note in BuildFilterBar), and one marked
-- button among four unmarked ones read as an odd one out rather than as an affordance. The MODAL's
-- "Export to CSV" keeps its mark — that button is alone in its window, where the mark is the only
-- art on the surface and has nothing to be inconsistent with.
--
-- So a mark added back here belongs on ALL of these or none of them, and the tripwire in
-- tests/test_marks.lua pins the current answer: nothing under this factory resolves NS.Icon.
--
-- THE SKIN. The box, the label and its hover are the skin's Button primitive (NS.Skin.Button), from
-- the `btn.*` tokens, following a skin switch with no reload. On Ka0s Default that is the box this
-- drew: the WHITE8X8 backdrop at edgeSize 1 with 1px insets, the .1/.1/.12/.9 fill, the
-- .24/.24/.27/.9 edge, a white label that turns gold under the pointer. The scripts are set BEFORE
-- the primitive runs (it HookScripts its hover pair); its label is `b.text`, the field it reads. The
-- tooltip line is the skin's gtip.body, read at each hover.
local function makeBarButton(parent, text, width, onClick, tooltip)
  local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
  b:SetSize(width, 20)

  local fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  NS.Skin.Font(fs)
  fs:SetPoint("CENTER")
  fs:SetText(text)
  b.text = fs
  -- Exposed the same way LibKa0s-Widgets-1.0's own row builder exposes its own, and for the same kind of reason: the WORDS are
  -- the half of a BESIDE button that no other assertion can reach. Without this the mark suite can
  -- see the art and the anchors but not the label, so a call site that passed "" would ship a
  -- wordless glyph button — and an install without LibKa0s an entirely empty one — while every
  -- headless instrument in the repo stayed green.
  b.fs = fs
  b:SetScript("OnEnter", function(self2)
    local tip = tooltip and NS.Util.TipOwn(self2)
    if tip then
      local r, g, bl = NS.SkinColor("gtip.body")
      tip:AddLine(tooltip, r, g, bl, true)
      tip:Show()
      NS.Util.TipAttached(tip, self2)   -- chrome: a filter-bar control, above it (AD-92-BL)
    end
  end)
  b:SetScript("OnLeave", function(self2) NS.Util.TipHide(self2) end)
  b:SetScript("OnClick", onClick)
  NS.Skin.Button(b)
  return b
end

-- The dataset the filter bar reflects: whatever the table is currently showing (test data or the
-- live ledger), so the dropdown options and the footer always match what is on screen.
local function dataset()
  if NS.LedgerTable and NS.LedgerTable.CurrentEntries then
    return NS.LedgerTable:CurrentEntries()
  end
  return NS.Database:Ledger()
end

local GROUP_OPTIONS = {
  { value = "none",      label = "Group: None" },
  { value = "day",       label = "Group: Day" },
  { value = "store",     label = "Group: Store" },
  { value = "direction", label = "Group: Direction" },
  { value = "kind",      label = "Group: Item/Gold" },
  { value = "type",      label = "Group: Type" },
  { value = "subtype",   label = "Group: Sub-type" },
  { value = "typesub",   label = "Group: Type & SubType" },
  { value = "quality",   label = "Group: Quality" },
  { value = "char",      label = "Group: Character" },
}
local DATE_OPTIONS = {
  { value = "all",   label = "Date: All" },
  { value = "today", label = "Today" },
  { value = "7d",    label = "Last 7 days" },
  { value = "30d",   label = "Last 30 days" },
}

-- The Character dropdown's "Current" sentinel. \001 is unprintable and illegal in a character name,
-- so this value can never collide with a real Name-Realm key.
local CURRENT_CHAR = "\001current"

-- Sort distinct options by label and prefix the "All" sentinel (kept first regardless of sort).
local function withAll(allLabel, items)
  table.sort(items, function(a, b) return a.label < b.label end)
  table.insert(items, 1, { value = "all", label = allLabel })
  return items
end

-- Data-driven option lists: only the values the dataset actually contains are offered, so an empty
-- ledger doesn't show five stores you've never used.
-- Direction and Store options carry the same colors (and, for a direction, the same ▲/▼ glyph) the
-- table paints those values with, straight out of the shared palette in Constants — so the menu
-- reads as the column it filters.
local function directionOptions()
  local present = {}
  for _, e in ipairs(dataset()) do present[e.direction or "DEPOSIT"] = true end
  local items = { { value = "all", label = "Direction: All" } }
  for _, k in ipairs(C.DirectionOrder) do
    if present[k] then
      items[#items + 1] = { value = k, label = C.DirectionLabel[k],
                            color = C.DirectionColor(k), glyph = C.DirectionGlyph[k] }
    end
  end
  return items
end
local function storeOptions()
  local present = {}
  for _, e in ipairs(dataset()) do if e.store then present[e.store] = true end end
  local items = { { value = "all", label = "Store: All" } }
  for _, k in ipairs(C.StoreOrder) do
    if present[k] then
      items[#items + 1] = { value = k, label = C.StoreLabel[k], color = C.StoreRGB[k] }
    end
  end
  return items
end
-- Type and Sub-type both list EFFECTIVE types (NS.Util.EntryType), so "Gold" is offered whenever the
-- data holds a gold movement — the dropdown can list everything the column can show.
local function typeOptions()
  local seen, items = {}, {}
  for _, e in ipairs(dataset()) do
    local ty = NS.Util.EntryType(e)
    if ty ~= "" and not seen[ty] then
      seen[ty] = true
      items[#items + 1] = { value = ty, label = ty }
    end
  end
  return withAll("Type: All", items)
end
local function subTypeOptions()
  local seen, items = {}, {}
  for _, e in ipairs(dataset()) do
    local st = NS.Util.EntrySubType(e)
    if st ~= "" and not seen[st] then
      seen[st] = true
      items[#items + 1] = { value = st, label = st }
    end
  end
  return withAll("Sub-type: All", items)
end
-- Quality is the one data-driven list NOT sorted by label: Poor→Legendary is a meaningful order, so
-- the options stay in ascending quality id and carry the quality color. Gold rows have no quality
-- and so contribute no option — filtering on quality is, by definition, an item question.
local function qualityOptions()
  local present = {}
  for _, e in ipairs(dataset()) do
    if type(e.quality) == "number" then present[e.quality] = true end
  end
  local ids = {}
  for q in pairs(present) do ids[#ids + 1] = q end
  table.sort(ids)
  local items = { { value = "all", label = "Quality: All" } }
  for _, q in ipairs(ids) do
    -- The skin's q.* where it sets one, else the client's color (NS.QualityColor): game meaning.
    local r, g, b = NS.QualityColor(q)
    items[#items + 1] = { value = q, label = NS.Item.QualityLabel(q),
                          color = r and { r, g, b } or nil }
  end
  return items
end
local function charOptions()
  local seen, items = {}, {}
  for _, e in ipairs(dataset()) do
    local ch = e.char
    if ch and not seen[ch] then
      seen[ch] = true
      local cc = e.classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[e.classFile]
      items[#items + 1] = { value = ch, label = NS.Util.ClassIconMarkup(e.classFile) .. ch,
                            color = cc and { cc.r, cc.g, cc.b } or nil }
    end
  end
  -- Sorted on the label, which now begins with icon markup — identical for every row of one class,
  -- so it would sort by class and then name. Sort on the bare name instead.
  table.sort(items, function(a, b) return a.value < b.value end)
  table.insert(items, 1, { value = "all", label = "Character: All" })
  -- "Current" is a standing intent, not a name: it always means whoever is logged in right now, so
  -- it survives an alt swap where a hard-coded Name-Realm would not. Slotted directly under the
  -- "All" sentinel (Loot History puts it in the same place) and outside the alphabetical sort. It
  -- carries NO class icon — the icons mark the real character rows, and one here would read as a
  -- seventh character in the list rather than as the sentinel it is.
  table.insert(items, 2, { value = CURRENT_CHAR, label = "Character: Current" })
  return items
end

-- Copy a multi-select set into a plain filter value: a fresh set when non-empty, else nil (no
-- filter). Copied — never aliased to the dropdown's live set — so a later toggle can't mutate the
-- filter behind the table's back.
local function setToFilter(set)
  local copy, n = {}, 0
  if type(set) == "table" then for k in pairs(set) do copy[k] = true; n = n + 1 end end
  return n > 0 and copy or nil
end

-- Same, for the Character dropdown, resolving the CURRENT_CHAR sentinel to the logged-in character's
-- key on the way out — the filter that reaches Database:QueryList only ever holds real Name-Realm
-- keys, so nothing downstream has to know the sentinel exists. Resolved at apply time, not at build
-- time, so it still means "me" after a /reload on another character. `playerKey` is injectable for
-- the tests; production passes nothing and gets the live player.
function B.ResolveCharFilter(set, playerKey)
  local copy, n = {}, 0
  if type(set) == "table" then
    for k in pairs(set) do
      if k == CURRENT_CHAR then k = playerKey or NS.Util.PlayerKey() end
      if not copy[k] then n = n + 1 end
      copy[k] = true
    end
  end
  return n > 0 and copy or nil
end

-- Push the current filter to the view on screen and refresh the footer. B.activeFilter is the
-- ACTIVE TAB's filter (each tab keeps its own; B:SwapTabState trades them on a switch). On History
-- it repaints the table. On Insights it drives the charts, and the table underneath only STORES it
-- (LT:StoreFilter): repainting a table nobody can see cost a full query, decorate-sort and group on
-- every Insights filter (the audit's T1/T4, PL-R-BankLedger item 2). Switching back to History
-- re-applies History's own filter, which repaints it then; the footer reads Insights' own count.
local function insightsOnScreen()
  return lastTab == "Insights" and NS.Insights and NS.Insights.Refresh and NS.Insights.pane
end

local function ApplyFilter()
  -- A COPY, not the live table. Handing over B.activeFilter itself meant a later dropdown toggle
  -- mutated the filter the table was already painting under, so the table could show results for
  -- criteria that had never been applied (F-013). Insights always got a copy; both consumers now
  -- have the same guarantee.
  local LT = NS.LedgerTable
  if insightsOnScreen() then
    if LT then LT:StoreFilter(B:CurrentFilter()) end
    NS.Insights:Refresh()
  elseif LT then
    LT:SetFilter(B:CurrentFilter())
  end
  B:UpdateFooter()
end

-- The immediate path, by name — what a dropdown selection, the search box's onChange and the tests
-- use.
function B:ApplyFilterNow()
  ApplyFilter()
end

-- A BURST of typed keys costs one recompute. Applying a filter costs a full Database:Query on
-- History and a full Database:Stats (roughly twenty sorts) on Insights, and the search box fires
-- OnTextChanged per keystroke, so typing "linen" once paid that five times (F-004). The coalescing
-- is the search box's own since LibKa0s v1.137.0 (Widgets SearchBox, PL-LK-X2): a typed change
-- reaches onChange once, SEARCH_BOX.DEBOUNCE (0.15 s) after the last key, and Enter, the clear mark
-- and a SetText reach it at once. So onChange applies at once. This file's own 0.2 s timer stacked
-- a second delay behind the box's, and the clear mark waited on it (PL-R-BankLedger).
--
-- A dropdown selection is a single deliberate act and is immediate too (C3).
--
-- Code that sets the box itself (a view swap, a picked name) resolves the filter and applies it
-- once; the box's echo of that SetText must not apply a second time, so it goes through
-- setSearchQuiet, which mutes onChange for the one call. The library's SetText path drops any
-- typed change still waiting, so nothing stale runs later either.
local searchMuted = false
-- A typed change that landed while stood down: applied by the next B:Show.
local searchDeferred = false

local function setSearchQuiet(box, text)
  if not box then return end
  searchMuted = true
  local ok, err = pcall(box.SetText, box, text)
  searchMuted = false
  if not ok then error(err, 0) end
end

-- One repaint per burst of recorded entries. A reconcile pass records one entry per moved stack, so
-- emptying a 20-slot bag into the bank fans out 20 EntryAdded messages and, before this, 20 full
-- repaints of a window showing the same data each time. The ledger is fully written by the time the
-- timer runs, so the single repaint sees all of them.
local pendingRefreshTimer

function B:ScheduleLedgerRefresh()
  local addon = NS.addon
  if not (addon and addon.ScheduleTimer) then return self:OnLedgerChanged() end
  if pendingRefreshTimer then return end   -- already queued; the one pass will cover this entry too
  pendingRefreshTimer = addon:ScheduleTimer(function()
    pendingRefreshTimer = nil
    B:OnLedgerChanged()
  end, 0)
end

-- The active filter as a plain copy, for Insights. It shares the exact field shape
-- Database:QueryList consumes, so the two views can never filter by different criteria.
--- The stand-down's uniform name (core/BankLedger.lua): drop the repaint debounce handle so the
--- next stand-up can schedule again. The handle is a file local, so AceTimer's own cancel-all cannot
--- reach it and a handle left behind is a debounce that never fires for the rest of the session.
function B:CancelPending()
  local addon = NS.addon
  if pendingRefreshTimer and addon and addon.CancelTimer then addon:CancelTimer(pendingRefreshTimer) end
  pendingRefreshTimer = nil
end

function B:CurrentFilter()
  local out = {}
  for k, v in pairs(self.activeFilter or {}) do out[k] = v end
  return out
end

-- ── Search suggestions (P9) ───────────────────────────────────────────────────
-- What the search box's autocomplete offers, and what a pick does. ONE provider for both tabs,
-- reading the active tab's filter: the distinct item names among the rows the other filters let
-- through, from whatever the table is showing (the synthetic dataset in test mode).
local SUGGEST_MAX = 8

local function trimLower(text)
  return ((text or ""):match("^%s*(.-)%s*$") or ""):lower()
end

-- The search box's text as a filter clause: trimmed exactly as trimLower trims (case kept, since the
-- query lowers it), nil when nothing is left. The suggestions and the query then read one string,
-- so ' linen' cannot offer Linen Cloth over an empty table. The box itself keeps the raw text.
local function searchClause(text)
  local t = (text or ""):match("^%s*(.-)%s*$") or ""
  if t == "" then return nil end
  return t
end

--- `items` ({ text, ... }) narrowed to the names containing `text`, names that START with it first,
--- then alphabetical, at most `limit`. Pure.
function B._rankSuggestions(items, text, limit)
  local t, out, prefix = trimLower(text), {}, {}
  if t == "" then return out end
  for _, it in ipairs(items) do
    local at = it.text:lower():find(t, 1, true)
    if at then prefix[it] = (at == 1); out[#out + 1] = it end
  end
  table.sort(out, function(a, b)
    if prefix[a] ~= prefix[b] then return prefix[a] end
    local la, lb = a.text:lower(), b.text:lower()
    if la ~= lb then return la < lb end
    return a.text < b.text
  end)
  for i = #out, (limit or SUGGEST_MAX) + 1, -1 do out[i] = nil end
  return out
end

-- A row's suggestion color is the color its name wears in the table: the quality color for an item
-- (the skin's q.* where it sets one, NS.QualityColor), the table's pale gold (the owner token
-- bl.gold) for a gold movement, which has no quality; none when the quality is unknown. Read when the
-- list is built, so a skin switch reaches the next suggestion.
local function suggestColor(e)
  if e.kind == C.Kind.MONEY then return NS.SkinRGB("bl.gold") end
  if type(e.quality) ~= "number" then return nil end
  local r, g, b = NS.QualityColor(e.quality)
  return r and { r, g, b } or nil
end

--- The search box's suggestions: the distinct item names (and "Gold", when a gold movement is in
--- the slice) among the rows the active tab's filter shows with the typed text set aside, each in the
--- color the table paints it. A name is offered once, colored by the first row that carries it.
---
--- The distinct names are kept for the slice they came from (PL-R-BankLedger item 7): while only the
--- typed text changes, a suggestion ask ranks the kept names instead of walking the slice again. The
--- key is the filter with the text set aside, under the ledger's revision stamp; a skin switch drops
--- them, since each carries the color it was built with. The library's list already asks once per
--- burst of keys, after its own debounce.
local suggestMemo = {}

function B.SuggestNames(text)
  if trimLower(text) == "" then return {} end
  local f = B:CurrentFilter()
  f.text = nil
  local DB, set = NS.Database, dataset()
  local key = DB.FilterKey(f)
  if suggestMemo.key ~= key or not DB:Fresh(suggestMemo, set) then
    local seen, items = {}, {}
    for _, e in ipairs(DB:QueryList(set, f)) do
      local name = e.itemName
      if type(name) == "string" and name ~= "" and not seen[name] then
        seen[name] = true
        items[#items + 1] = { text = name, value = name, color = suggestColor(e) }
      end
    end
    suggestMemo.items, suggestMemo.key = items, key
    DB:Stamp(suggestMemo, set)
  end
  return B._rankSuggestions(suggestMemo.items, text, SUGGEST_MAX)
end

if NS.Skin then NS.Skin.OnLooksChanged(function() suggestMemo.key = nil end) end

--- A picked name: the search box reads exactly that name and the filter applies.
function B.PickName(item)
  B:SetSearchText(item and item.text or "")
end

--- Put `text` in the search box and apply it NOW, once. In the client SetText fires the box's
--- OnTextChanged, which the box hands to onChange at once; setSearchQuiet mutes that echo, so a pick
--- pays for one query, not two.
function B:SetSearchText(text)
  text = text or ""
  setSearchQuiet(self._search, text)
  self.activeFilter.text = searchClause(text)
  ApplyFilter()
end

B._SUGGEST_MAX = SUGGEST_MAX
B._GROUP_W, B._SEARCH_MIN, B._DROPDOWNS_W, B._DD_GAP = GROUP_W, SEARCH_MIN, DROPDOWNS_W, DD_GAP
B._CHAR_DD_W, B._CHAR_DD_W_BY_CLIENT = CHAR_DD_W, CHAR_DD_W_BY_CLIENT

-- The "X" of "Showing X of Y": the slice the tab on screen shows. Insights counts its own Stats pass,
-- since the table underneath is not re-queried while Insights is up (ApplyFilter above).
local function shownCount()
  local I = NS.Insights
  if insightsOnScreen() and I.stats and I.stats.totals then return I.stats.totals.entries or 0 end
  return (NS.LedgerTable and NS.LedgerTable.matchCount) or 0
end

function B:UpdateFooter()
  if not self._foot then return end
  local shown = shownCount()
  local total = #dataset()
  self._foot:SetLeft(("Showing %d of %d"):format(shown, total))
end

-- Estimated SavedVariables size of the stored ledger (the same estimate the settings panel shows).
-- Recomputed only when the ledger changes or the window (re)opens — never on a filter keystroke,
-- since filtering cannot change what is stored. "~" is the hedge, in ASCII: "≈" (U+2248) drew as
-- a box under Obsidian, whose Expressway has no such glyph (ruling D-19, the kit's glyph guard).
function B:UpdateDbSize()
  if not self._foot then return end
  local bytes = (NS.Database and NS.Database.StorageStats and NS.Database:StorageStats().bytes) or 0
  self._foot:SetRight(("Database ~%s"):format(NS.Util.FormatBytes(bytes)))
end

-- Recompute the data-driven dropdowns from the current dataset: six walks of it and four sorts. Kept
-- under the ledger's revision stamp (PL-R-BankLedger item 3), so an open, a tab switch or a ledger
-- message with nothing written since the last build keeps the lists it has. A skin switch repaints
-- the two colored lists itself (below), whatever the stamp says.
local optionsMemo = {}

function B:RefreshFilterOptions()
  local dd = self._dd
  if not dd then return end
  local set = dataset()
  if NS.Database:Fresh(optionsMemo, set) then return end
  NS.Database:Stamp(optionsMemo, set)
  dd.direction:SetOptions(directionOptions())
  dd.store:SetOptions(storeOptions())
  dd.type:SetOptions(typeOptions())
  dd.subtype:SetOptions(subTypeOptions())
  dd.quality:SetOptions(qualityOptions())
  dd.char:SetOptions(charOptions())
end

-- The Direction and Quality options carry their colors, baked when each list is built, so a skin
-- switch rebuilds the built bar's lists (the dropdowns themselves are the library's, painted for
-- this owner). Nothing to do before the bar exists.
if NS.Skin then
  NS.Skin.OnLooksChanged(function()
    if B._dd then
      B._dd.direction:SetOptions(directionOptions())
      B._dd.quality:SetOptions(qualityOptions())
    end
  end)
end

-- The view machinery (the views, Save · Reset · Clear, the per-tab live state) lives in
-- modules/Browser_Views.lua, which loads straight after this file. These are the file locals it
-- needs, handed over by name through one explicit table rather than as globals; lastTab is not
-- among them -- that file reads it through B:ActiveTab(), so only this file ever writes it.
B._viewSeam = {
  CURRENT_CHAR   = CURRENT_CHAR,
  setToFilter    = setToFilter,
  searchClause   = searchClause,
  setSearchQuiet = setSearchQuiet,
}

-- ── The mode strips' body offset (BankLedger#23, #24; LibKa0s#88) ─────────────────────────────
-- One strip per kind: the test strip (frame.testStrip) and the simulation strip (frame.simStrip),
-- both docked in the same place, directly under the title bar (dock = "title", Widgets minor 27;
-- preview-mode, *Where the strip sits*), and at most one shown. The library places the strip; the
-- host never anchors it. While one shows, everything below the title bar moves down by that strip's
-- strip:BodyOffset() (its height, TEST_STRIP.HEIGHT), and by 0 when both are hidden or were never
-- built (no Widgets library).
local function stripOffset()
  if not frame then return 0 end
  for _, strip in ipairs({ frame.testStrip or false, frame.simStrip or false }) do
    if strip and strip:IsShown() and strip.BodyOffset then return strip:BodyOffset() end
  end
  return 0
end

-- The chrome under the title bar, in the stack's order: the tab strip (2 px under the 1px
-- dividerBar it hangs from), the filter bar and both panes, each moved down by the strip's offset.
-- The panes' BOTTOMRIGHT never moves: FOOTER.HEIGHT above the window's bottom edge, over the
-- footer's hairline. EnsureFrame records `_paneTop` and `_barTop` before the first call; a band not
-- built yet is skipped.
local function anchorPanes()
  if not (frame and frame.panes and frame._paneTop) then return end
  local off = stripOffset()
  if frame.tabStrip and frame.dividerBar then
    frame.tabStrip:ClearAllPoints()
    frame.tabStrip:SetPoint("TOPLEFT", frame.dividerBar, "BOTTOMLEFT", 6, -2 - off)
    frame.tabStrip:SetPoint("TOPRIGHT", frame.dividerBar, "BOTTOMRIGHT", -6, -2 - off)
  end
  if frame.filterHost and frame._barTop then
    frame.filterHost:ClearAllPoints()
    frame.filterHost:SetPoint("TOPLEFT",  frame, "TOPLEFT",   6, -(frame._barTop + off))
    frame.filterHost:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -6, -(frame._barTop + off))
  end
  local top = frame._paneTop + off
  for _, pane in pairs(frame.panes) do
    pane:ClearAllPoints()
    pane:SetPoint("TOPLEFT", frame, "TOPLEFT", 6, -top)
    pane:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -6, frame._footerH)
  end
end

-- A synthetic dataset (Database:DatasetKind ~= "live") is marked by one strip per kind under the
-- title bar: the amber test strip, which always says TEST_LINE, or under a simulation
-- (BankLedger#24) the cyan simulation strip, saying `SIM: <scenario>. Nothing here is saved.
-- /bl sim stop ends it.` (NS.SimHost.MarkerText). Folded to its title bar, the window hides the
-- strip with the body and the fold's own marker says the mode in the title bar (FF-3: W.Fold's
-- `spec.marker`, B.FoldMarker; preview-mode, *A minimized window keeps a marker*); this repaints it
-- on every dataset change. The red title badge is the library-absent marker alone: test mode where
-- no strip was built (no Widgets library, so no fold either). All follow the dataset, and the panes
-- make room for the shown strip in the same breath.
local TEST_LINE = NS.L["TEST MODE: a sample ledger, not your bank. Combat ends it."]

function B:UpdateTestStrip()
  if not frame then return end
  local kind = NS.Database:DatasetKind()
  local folded = B:IsMinimized()
  if frame.testStrip then frame.testStrip:SetShown(kind == "test" and not folded) end
  local sim = frame.simStrip
  if sim then
    if kind == "sim" then
      local host = NS.SimHost
      sim.text:SetText(host and host.MarkerText and host.MarkerText() or "")
    end
    sim:SetShown(kind == "sim" and not folded)
  end
  if frame.testBadge then frame.testBadge:SetShown(kind == "test" and frame.testStrip == nil) end
  if frame.fold and frame.fold.RefreshMarker then frame.fold:RefreshMarker() end
  anchorPanes()
end

-- The fold's layout (MIN-BL; B:NewFold, modules/Browser_Chrome.lua): the height (B.FoldHeight), the
-- active tab's pane (the fold's `body` takes the tab strip, the filter bar and the footer, but a pane
-- is the active tab's alone, so it is laid here), and the mode strip, which hides with the body while
-- the fold's marker says the mode. Folding closes the popups the body opened. An expand repaints the
-- Insights pane when it is the active tab: it refreshes only while shown (modules/Insights.lua), so a
-- ledger change or a skin switch while folded would otherwise leave it stale (BL-M6REV).
local function foldLayout(_, down, changed)
  if not frame then return end
  B.FoldHeight(frame, down)
  for _, t in ipairs(TABS) do frame.panes[t]:SetShown(not down and t == lastTab) end
  if not down and changed and lastTab == "Insights" and NS.Insights and NS.Insights.Refresh then
    NS.Insights:Refresh()
  end
  if down then
    if W then W.CloseMenu() end
    if NS.LedgerTable and NS.LedgerTable.HideRowMenu then NS.LedgerTable:HideRowMenu() end
    if B._autocomplete then B._autocomplete:Close() end
  end
  B:UpdateTestStrip()
end

--- The strip's tooltip, for the dataset it marks: a title line, then what it shows and what ends it.
--- The session window's strip (modules/SessionWindow.lua) reads the same lines.
function B.StripTipLines()
  if NS.Database:DatasetKind() == "sim" then
    return { NS.L["SIM"], NS.L["Shows: a simulated bank visit; nothing here is saved"],
      NS.L["Ended by: /bl sim stop, combat, a real bank window"] }
  end
  return { NS.L["Test mode"], NS.L["Shows: a sample ledger, not your bank"],
    NS.L["Ended by: combat, /bl test, the launcher menu"] }
end

-- One mode strip of the given kind ("test" or "sim"), docked by the library directly under the
-- title bar, with the mouse on and the dataset's tooltip (B.StripTipLines). nil without the Widgets
-- library.
--- The strip tooltip's lines (B.StripTipLines) onto GameTooltip: the first in gtip.title, the rest
--- (wrapped) in gtip.body. Shared by both windows' strips (modules/SessionWindow.lua) and read at each
--- hover, so a skin switch needs no repaint.
function B.AddStripTip()
  for i, line in ipairs(B.StripTipLines()) do
    if i == 1 then
      local r, g, b = NS.SkinColor("gtip.title")
      GameTooltip:AddLine(line, r, g, b)
    else
      local r, g, b = NS.SkinColor("gtip.body")
      GameTooltip:AddLine(line, r, g, b, true)
    end
  end
end

local function buildModeStrip(kind, text)
  if not (W and W.TestStrip) then return nil end
  -- sim / onEnd (LibKa0s Widgets minor 21, SF-F1): the strip's right-click menu ends the mode.
  -- dock (Widgets minor 27, LibKa0s#88): the library anchors it under the title bar, and tells
  -- anchorPanes the body offset on each show and hide.
  local isSim = kind == "sim"
  local strip = W.TestStrip(frame, { kind = kind, text = text, icon = NS.Icon and NS.Icon("info"),
    owner = addonName, sim = isSim and NS.Sim or nil,
    onEnd = (not isSim) and function() NS.LedgerTable:SetTestMode(false) end or nil,
    dock = "title", titleBar = frame.titleBar, window = frame, onOffset = function() anchorPanes() end })
  strip:EnableMouse(true)
  strip:HookScript("OnEnter", function(self2)
    local tip = NS.Util.TipOwn(self2)
    if not tip then return end
    B.AddStripTip()
    tip:Show()
    NS.Util.TipAttached(tip, self2)   -- chrome: the strip, above it (AD-92-BL)
  end)
  strip:HookScript("OnLeave", function(self2) NS.Util.TipHide(self2) end)
  return strip
end

--- The footer of a degraded install (no Widgets library; with it the footer is always W.Footer):
--- a bare frame `h` tall across `parent`'s bottom edge with W.Footer's two lines and setters, in
--- the skin's `text.muted`, and no hairline. Its right line clears the grip as the library's does.
--- @param parent table
--- @param h number
--- @return table { left, right, SetLeft, SetRight }
function B.BareFooter(parent, h)
  local foot = CreateFrame("Frame", nil, parent)
  foot:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
  foot:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
  foot:SetHeight(h)
  foot.left = foot:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  foot.left:SetPoint("LEFT", foot, "LEFT", 8, 0)
  foot.right = foot:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  foot.right:SetPoint("RIGHT", foot, "RIGHT", -22, 0)
  foot.right:SetJustifyH("RIGHT")
  for _, fs in ipairs({ foot.left, foot.right }) do NS.Skin.Text(fs, "muted") end
  foot.SetLeft = function(self, text) self.left:SetText(type(text) == "string" and text or "") end
  foot.SetRight = function(self, text) self.right:SetText(type(text) == "string" and text or "") end
  return foot
end

-- Build the SHARED, singleton filter bar into `bar` — a window-level host anchored once in
-- EnsureFrame, above both tab panes. Its widgets show the ACTIVE tab's filter state; each tab keeps
-- its own (B:SwapTabState).
--   Row 1: Group by · [search…] · Clear
--   Row 2: Date · Direction · Store · Type · Character · Export
function B:BuildFilterBar(bar)
  -- No dropdown widget, no filter bar. Seven controls that open nothing is a browser that looks
  -- broken; the ledger table underneath still works, and the absence is legible.
  if not W then
    if NS.Print then NS.Print("Filters need LibKa0s. The ledger itself is unaffected.") end
    return
  end

  local ROW1, ROW2 = 0, -24
  local dd = {}
  self._dd = dd

  dd.group = self:MakeDropdown(bar, GROUP_W)
  dd.group:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, ROW1)
  dd.group:SetOptions(GROUP_OPTIONS)
  dd.group:SetValue("none", "Group: None")
  dd.group.onSelect = function(v) if NS.LedgerTable then NS.LedgerTable:SetGroupBy(v) end end

  -- Export is created here (ahead of its row-2 position) so the row-1 Clear button can anchor to
  -- it; SetPoint only needs the frame to exist, not to be positioned yet. Its own anchor (to the
  -- Character dropdown) is set at the end of the Row 2 block below.
  --
  -- It carries NO mark, and neither does anything else on this bar. Export briefly did, on the
  -- arithmetic that it was the only button wide enough: it is exportW wide (166 at the window's
  -- floor) while the Save · Reset · Clear cluster below splits exportW - 12 three ways, 51px a
  -- button, and "Clear" in GameFontHighlightSmall is most of thirty of those CENTERED pixels — a
  -- 12px mark at an 8px inset would sit under its first letter. But "the only one that fits" is not
  -- the same as "the one that should have it", and a single marked button in a row of four read as
  -- an inconsistency rather than an affordance. Words for all four.
  local exportW = B:ExportWidth()
  local exportBtn = makeBarButton(bar, "Export", exportW, function() B:OpenExport() end,
    "Export the current tab — ledger rows (History) or the summary (Insights).")
  self._exportBtn = exportBtn   -- the mark suite reads it back to prove it stayed words-only

  -- Right cluster: Save · Reset · Clear, spanning exactly exportW so its right edge sits flush above
  -- Export's and both stay static as the window widens. Three buttons + two 6px gaps = exportW:
  -- Clear and Reset each take floor((exportW - 12) / 3), Save absorbs the rounding remainder so the
  -- widths sum exactly.
  local btnW = math.floor((exportW - 12) / 3)
  local clear = makeBarButton(bar, "Clear", btnW, function() B:ClearFilters() end,
    "Return this tab's filters, grouping and sort to its saved view "
    .. "(or the stock defaults when nothing is saved). Character goes back to Current, not All.")
  clear:SetPoint("TOPRIGHT", exportBtn, "TOPRIGHT", 0, ROW1 - ROW2)

  local resetBtn = makeBarButton(bar, "Reset", btnW, function() B:ResetView() end,
    "Discard this tab's saved view, returning its defaults to stock. The other tab keeps its own.")
  resetBtn:SetPoint("RIGHT", clear, "LEFT", -6, 0)

  local saveBtn = makeBarButton(bar, "Save", exportW - 12 - 2 * btnW, function() B:SaveView() end,
    "Save the current grouping, sort and filters as this tab's default view. "
    .. "Character scope is not saved \226\128\148 it always starts at Current.")
  saveBtn:SetPoint("RIGHT", resetBtn, "LEFT", -6, 0)

  -- Item-name search. Its LEFT sits beside Group; its RIGHT is pinned to the row-2 Character
  -- dropdown below it (set once that exists), so the two right edges stay aligned at every window
  -- width. Top-corner anchoring keeps the box in row 1 despite the row-2 reference.
  local search = self:MakeSearchBox(bar, {
    -- "Search items…" is unchanged and stays a sentence: the magnifier says what the box is, it
    -- does not replace what it says. The library sets the text and hint insets to clear it (21,
    -- or 6 with no icon), so one decision still owns both numbers.
    hint     = "Search items…",
    icon     = NS.Icon and NS.Icon("search"),
    onChange = function(t)
      if searchMuted then return end
      B.activeFilter.text = searchClause(t)
      -- The box's debounce is a library timer the stand-down's CancelPending cannot reach: a change
      -- typed just before it keeps the text and skips the query on a stood-down addon; the next
      -- B:Show applies it (PL-R-BankLedger review fixes).
      if NS.IsStoodDown and NS.IsStoodDown() then searchDeferred = true; return end
      ApplyFilter()
    end,
  })
  search:SetPoint("TOPLEFT", dd.group, "TOPRIGHT", 8, 0)
  self._search = search
  -- The suggestion list under the box (P9). AFTER construction, because the library HOOKS the
  -- scripts SearchBox set: the box's own hint, filter, Enter and Escape run first and keep
  -- running. nil without the Autocomplete member, where the box stays a plain filter box.
  self._autocomplete = self:MakeAutocomplete(search, {
    maxRows  = SUGGEST_MAX,
    provider = function(text) return B.SuggestNames(text) end,
    onPick   = function(item) B.PickName(item) end,
  })

  -- Row 2, left→right in the same order the columns appear in the table.
  dd.date = self:MakeDropdown(bar, DD_W.date)
  dd.date:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, ROW2)
  dd.date:SetOptions(DATE_OPTIONS)
  dd.date:SetValue("all", "Date: All")
  dd.date.onSelect = function(v)
    B.activeFilter.from = (v ~= "all") and NS.Util.RangeFrom(v) or nil
    B:ApplyFilterNow()
  end

  dd.direction = self:MakeDropdown(bar, DD_W.direction)
  dd.direction:SetPoint("LEFT", dd.date, "RIGHT", DD_GAP, 0)
  dd.direction:SetMulti(true)
  dd.direction:SetOptions(directionOptions())
  dd.direction.onMultiSelect = function(set)
    B.activeFilter.direction = setToFilter(set)
    B:ApplyFilterNow()
  end

  dd.store = self:MakeDropdown(bar, DD_W.store)
  dd.store:SetPoint("LEFT", dd.direction, "RIGHT", DD_GAP, 0)
  dd.store:SetMulti(true)
  dd.store:SetOptions(storeOptions())
  dd.store.onMultiSelect = function(set)
    B.activeFilter.store = setToFilter(set)
    B:ApplyFilterNow()
  end

  dd.quality = self:MakeDropdown(bar, DD_W.quality)
  dd.quality:SetPoint("LEFT", dd.store, "RIGHT", DD_GAP, 0)
  dd.quality:SetMulti(true)
  dd.quality.onMultiSelect = function(set)
    B.activeFilter.quality = setToFilter(set)
    B:ApplyFilterNow()
  end

  dd.type = self:MakeDropdown(bar, DD_W.type)
  dd.type:SetPoint("LEFT", dd.quality, "RIGHT", DD_GAP, 0)
  dd.type:SetMulti(true)
  dd.type.onMultiSelect = function(set)
    B.activeFilter.itemType = setToFilter(set)
    B:ApplyFilterNow()
  end

  dd.subtype = self:MakeDropdown(bar, DD_W.subtype)
  dd.subtype:SetPoint("LEFT", dd.type, "RIGHT", DD_GAP, 0)
  dd.subtype:SetMulti(true)
  dd.subtype.onMultiSelect = function(set)
    B.activeFilter.itemSubType = setToFilter(set)
    B:ApplyFilterNow()
  end

  dd.char = self:MakeDropdown(bar, DD_W.char)
  dd.char:SetPoint("LEFT", dd.subtype, "RIGHT", DD_GAP, 0)
  dd.char:SetMulti(true)
  dd.char.onMultiSelect = function(set)
    B.activeFilter.char = B.ResolveCharFilter(set)
    B:ApplyFilterNow()
  end

  -- Pin the row-1 search box's right edge to the Character dropdown's; -ROW2 lifts the top-right
  -- corner from row 2 back up into row 1.
  search:SetPoint("TOPRIGHT", dd.char, "TOPRIGHT", 0, -ROW2)
  exportBtn:SetPoint("LEFT", dd.char, "RIGHT", DD_GAP, 0)
end

-- Route the Export button to the right dataset for the active tab. History exports the ledger rows;
-- Insights exports the summary computed off the Insights tab's own filter.
-- `job` is the build the modal runs (PL-R-BankLedger item 6): a kept Stats pass or a stepped one
-- under the Insights CSV, and a stepped serialization of the rows under the ledger CSV. All Data
-- reads the dataset's own rows, the same rows and fields Database:Export copies, with no copy.
-- `providers` and `csv` stay the one-pass path the modal takes without a job.
local function currentViewRows()
  return (NS.LedgerTable and NS.LedgerTable.OrderedFilteredEntries
    and NS.LedgerTable:OrderedFilteredEntries()) or {}
end

function B:OpenExport()
  local title = "Export " .. tostring(lastTab)
  local E = NS.Export
  if lastTab == "Insights" then
    E:Open({
      title = title,
      providers = {
        allData     = function() return NS.Database:StatsCached({}) end,
        currentView = function() return NS.Database:StatsCached(B:CurrentFilter()) end,
      },
      csv = function(stats) return E:InsightsCSV(stats) end,
      job = function(which)
        return E:InsightsJob(which == "currentView" and B:CurrentFilter() or {})
      end,
    })
  else
    E:Open({
      title = title,
      providers = {
        allData     = function() return NS.Database:Export({}) end,
        currentView = currentViewRows,
      },
      csv = function(entries) return E:CSV(entries) end,
      job = function(which)
        return E:CSVJob(which == "currentView" and currentViewRows() or NS.Database:Query({}))
      end,
    })
  end
end

-- ── Frame construction ────────────────────────────────────────────────────────

local function EnsureFrame()
  if frame then return frame end

  frame = CreateFrame("Frame", "BankLedgerWindow", UIParent, "BackdropTemplate")
  -- Default size == minimum size: wide enough for every column and the whole toolbar, so the window
  -- can grow but never shrink into overflow. B:MinWidth() is the single source of truth, and the
  -- filter bar reads the same helper, so the two can't drift.
  local minW, minH = B:MinWidth(), SKIN.minH
  B._minW, B._minH = minW, minH
  frame:SetSize(minW, SKIN.defaultH)
  -- WINDOW (HIGH): an on-demand browser, above the bank frames and below every dialog. Toplevel,
  -- so a click raises it over the session window and the Settings panel, its two strata peers
  -- (frame-layering-§4). Every popup it opens sits higher (export DIALOG, menus FULLSCREEN_DIALOG),
  -- so the raise can never bury one of its own.
  frame:SetFrameStrata(C.LAYERS.STRATA.WINDOW)
  frame:SetToplevel(true)
  frame:EnableMouse(true)   -- capture clicks over the whole window; no click-through to the world
  frame:SetMovable(true)
  frame:SetClampedToScreen(true)

  local titleBar = CreateFrame("Frame", nil, frame)
  titleBar:SetPoint("TOPLEFT", 1, -1)
  titleBar:SetPoint("TOPRIGHT", -1, -1)
  titleBar:SetHeight(SKIN.titleBarH)
  titleBar:EnableMouse(true)
  titleBar:RegisterForDrag("LeftButton")
  titleBar:SetScript("OnDragStart", function() frame:StartMoving() end)
  titleBar:SetScript("OnDragStop", function()
    frame:StopMovingOrSizing()
    B:SaveGeometry()
  end)
  frame.titleBar = titleBar

  local title = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("CENTER")
  title:SetText(NS.BRAND_SHORT)
  frame.title = title

  local testBadge = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  testBadge:SetPoint("LEFT", title, "RIGHT", 10, 0)
  testBadge:SetText(NS.L["TEST MODE"])
  NS.Skin.Text(testBadge, "sem.modeTest")
  testBadge:Hide()
  frame.testBadge = testBadge

  -- The title bar through the skin's TitleBar: its title.bg band (the rollout's D6). Where the bar
  -- and the title stand is S.Header's, below.
  NS.Skin.TitleBar(titleBar, { text = title })

  -- A 1px FRAME under the title bar, with nothing drawn on it: no window has a line under its
  -- title band (R4-SEP, the owner's round 4 sign-off, as the Skin Tester's showroom). It stays as
  -- the anchor the tab strip hangs from (CreateTabStrip), so the layout does not move. Held as
  -- `dividerBar` rather than the edge's `divider` field, which names a texture ApplySkin would hide.
  local divider = CreateFrame("Frame", nil, frame)
  divider:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 0, 0)
  divider:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", 0, 0)
  divider:SetHeight(1)
  frame.dividerBar = divider

  -- Lock · minimize · settings · close, through HeaderButtons (B:HeaderMarks, modules/Browser_Chrome.lua;
  -- LibKa0s#86). The lock because this is the primary window (AF-HDR-BL; standalone-windows, *Which
  -- marks a window owes*, v2.115.0); the minimize mark and its fold because every titled window folds
  -- to its title bar (MIN-BL, standalone-windows, *The minimize mark*), the state in
  -- settings.windowMinimized. The fold's body and grip are filled in once they are built, below. No
  -- hideOnSettings: the window and the settings panel are HIGH peers, and the panel raises over it.
  -- The folded mode word is the fold's (FF-3): TEST MODE or SIM, whichever dataset is on screen.
  local fold = B:NewFold(frame, "windowMinimized", { onFold = foldLayout, marker = B.FoldMarker(
    function()
      local kind = NS.Database:DatasetKind()
      return kind ~= "live" and kind or nil
    end,
    function(kind) return kind == "sim" and NS.L["SIM"] or NS.L["TEST MODE"] end) })
  local close, marks = B:HeaderMarks(frame, titleBar, function() B:Hide() end, { lock = true, fold = fold })
  frame.closeButton = close
  -- The header on the window's band (S.Band, R5-WIN of the smoke round 5): the bar takes the band's
  -- rect, Shell's own inset and title.height in every skin, so no body color shows between the edge
  -- and the band; the title (by title.align) and the marks (at the strip's own offsets) are anchored
  -- to the band at y 0, its middle. The badge rides the title's right edge, so it is on the same
  -- middle. Degraded, Header is a no-op and the anchors above stand.
  NS.Skin.Header(frame, { title = title, right = marks, bars = { titleBar } })

  -- Shared window chrome: one filter bar above both panes (each tab's own state painted onto it),
  -- one shared footer below them.
  -- Layout, top to bottom (standalone-windows, *Window chrome geometry*): title bar · the mode
  -- strip while one shows · tab strip · gap · FILTER BAR · panes · FOOTER. The footer's height is
  -- the library's published FOOTER.HEIGHT (24); the 24 below is only the degraded install's, which
  -- has no Widgets library to read it from.
  local FILTERBAR_H, FILTER_GAP = 46, 8
  local FOOTER_H = (W and W.FOOTER and W.FOOTER.HEIGHT) or 24
  local barTop  = SKIN.titleBarH + SKIN.tabStripH + SKIN.contentGap
  local paneTop = barTop + FILTERBAR_H + FILTER_GAP

  -- The tab strip, the filter bar and the panes are anchored by anchorPanes() (above
  -- B:UpdateTestStrip), which adds the shown strip's body offset to these tops.
  frame._paneTop, frame._barTop, frame._footerH = paneTop, barTop, FOOTER_H
  frame.panes = {}
  for _, name in ipairs(TABS) do
    local pane = CreateFrame("Frame", nil, frame)
    pane:Hide()
    frame.panes[name] = pane
  end
  anchorPanes()

  CreateTabStrip()

  local filterHost = CreateFrame("Frame", nil, frame)
  filterHost:SetHeight(FILTERBAR_H)
  frame.filterHost = filterHost
  anchorPanes()

  -- One mode strip per kind (LibKa0s-Widgets-1.0's TestStrip, BankLedger#23/#24): the test
  -- flavor and the simulation flavor (kind = "sim"), each born hidden and mouse-off. Both are docked
  -- by the library directly under the title bar (LibKa0s#88); B:UpdateTestStrip shows the dataset's
  -- one and moves the tab strip, the filter bar and the panes down by its body offset, and the
  -- tooltip says what the data is and what ends it. Without the library neither is built, and the
  -- title badge marks test mode instead.
  frame.testStrip = buildModeStrip("test", TEST_LINE)
  frame.simStrip = buildModeStrip("sim", "")
  if fold then fold.spec.marker.strips = { frame.testStrip, frame.simStrip } end

  -- Shared footer (LibKa0s#89): LibKa0s-Widgets-1.0's Footer (standalone-windows, *The footer*),
  -- FOOTER.HEIGHT (24) tall along the window's bottom edge, with no fill of its own, a hairline in
  -- the skin's `divider` and both lines in `text.muted`: "Showing X of Y" on the left, the estimated
  -- DB size on the right. `grip`: the resize grip is built on the footer, in its corner
  -- (NS.MakeResizable's gripParent, below), and the right line starts FOOTER.GRIP in, clear of it.
  -- Without the library it is a bare frame of the same height with the same two lines and setters.
  local foot = (W and W.Footer) and W.Footer(frame, { owner = addonName, grip = true })
    or B.BareFooter(frame, FOOTER_H)
  frame.footer = foot
  B._foot, B._footer, B._dbFooter = foot, foot.left, foot.right

  B:BuildFilterBar(filterHost)
  B:RefreshFilterOptions()
  -- Options first, THEN the defaults: SetSelected repaints the collapsed label off the option list,
  -- so an empty list here would leave the Character button reading "All" while Current is applied.
  B:ClearFilters()
  B:UpdateDbSize()

  -- The resize grip is LibKa0s-Core's, through core/CoreSetup.lua's NS.MakeResizable seam: it makes
  -- the frame resizable, bounds it at the window floor and sets frame.resizeGrip. The save and the
  -- table refresh run in `onResizeStop`, once per release. Not in `onResize`: that also runs on
  -- every OnSizeChanged, so it would rebuild the display list on every drag tick and make
  -- ApplyGeometry write geometry (docs/schema.md). The table re-flows live without it, through the
  -- scroll frame's own OnSizeChanged (modules/LedgerTable.lua).
  -- `isLocked`: Lock frame hides the grip and refuses a press (R8B-GRIP, Core minor 22), reading the
  -- same state the drag does; NS.Util.ApplyMasterFrame re-syncs it on every lock route. W.Fold keeps
  -- a locked grip hidden on expand, and W.Footer's right inset follows the grip's shown state.
  NS.MakeResizable(frame, {
    minWidth = minW, minHeight = minH, owner = addonName, gripParent = foot,
    isLocked = NS.Util.IsFrameLocked,
    onResizeStop = function()
      B:SaveGeometry()
      if NS.LedgerTable and NS.LedgerTable.Refresh then NS.LedgerTable:Refresh() end
    end,
  })
  -- What the fold hides besides the active pane (foldLayout): the tab strip, the filter bar and the
  -- footer, with the grip it carries.
  if fold then
    fold.spec.body = { frame.tabStrip, filterHost, foot }
    fold.spec.grip = frame.resizeGrip
  end

  -- The single seam for the [UI] show/hide trace, so it fires once per visibility change whatever
  -- the call path. The dropdown popup is LibKa0s-Widgets-1.0's process-wide singleton, parented to
  -- UIParent rather than to this frame, so this frame's own OnHide does not reach it -- CloseMenu()
  -- is the library's seam for exactly that, and it is a safe no-op when no menu is open.
  frame:HookScript("OnShow", function()
    if NS.State.debug and NS.Debug then NS.Debug("UI", "window shown") end
  end)
  frame:HookScript("OnHide", function()
    if W then W.CloseMenu() end
    -- The row context menu is UIParent's too (modules/LedgerTable.lua), so it closes here with its
    -- window: Escape, the key binding and a visibility change all land on this OnHide
    -- (frame-layering-§4, a popup closes on every path its opener closes).
    if NS.LedgerTable and NS.LedgerTable.HideRowMenu then NS.LedgerTable:HideRowMenu() end
    -- The save that actually carries geometry across a game session: closing the window is
    -- guaranteed to happen, where the drag/resize handlers may never have fired.
    B:SaveGeometry()
    if NS.State.debug and NS.Debug then NS.Debug("UI", "window hidden") end
  end)

  -- `noTopBar`: the title bar paints its own fill (TitleBar, above).
  B:ApplySkin(frame, { noTopBar = true })
  B:ApplyGeometry()
  -- Master scale, master alpha and Lock frame in one read (options-ui-§15). It replaced a bare
  -- SetScale here; the other two rows are new and this is where the window first honors them.
  NS.Util.ApplyMasterFrame(frame)
  frame:Hide()

  -- ESC closes the window and it joins the standard close-stack (standalone-windows).
  if type(UISpecialFrames) == "table" then
    table.insert(UISpecialFrames, "BankLedgerWindow")
  end
  return frame
end

function B:Show()
  -- General visibility (options-ui-§15). Refused rather than deferred: a window that pops itself
  -- open the moment combat drops is the behavior options-ui-§2 refuses for the settings panel, and
  -- for the same reason. NS.Util.ApplyVisibility is what puts it back on the transition. The
  -- refusal is traced with its guard: `/bl show` doing nothing is the report, the guard the answer.
  if not NS.Util.VisibilityAllows() then
    if NS.State.debug and NS.Debug then
      NS.Debug("UI", "window show refused: %s", tostring(NS.Util.VisibilityRefusal()))
    end
    return
  end
  local timer = openTimer("ledger window open", "open")
  local f = EnsureFrame()
  timer:Mark("frame")
  -- Through the fader (FF-2, LibKa0s#98): a fade-in, or the reversal of a fade-out under way.
  NS.Util.FadeShow(f)
  -- Eager-build the History pane so the table attaches and matchCount is fresh — the shared footer
  -- then reads correctly even when the window opens straight onto the Insights tab.
  BuildPane("History")
  timer:Mark("history")
  opening = true
  local ok, err = pcall(B.SelectTab, B, lastTab)
  opening = false
  if not ok then error(err, 0) end
  timer:Mark("tab")
  if searchDeferred then searchDeferred = false; ApplyFilter() end
  B:UpdateTestStrip()
  timer:Done()
end

function B:Hide()
  if W then W.CloseMenu() end
  -- Nothing paints a closed window: the reopen's re-select starts the pass again, or paints from
  -- the cache (PL-R-BankLedger item 4).
  if NS.Insights and NS.Insights.CancelStepped then NS.Insights:CancelStepped() end
  if NS.LedgerTable and NS.LedgerTable.HideRowMenu then NS.LedgerTable:HideRowMenu() end
  if self._autocomplete then self._autocomplete:Close() end
  -- A fade-out, then the real Hide, whose OnHide saves the geometry (FF-2).
  if frame then NS.Util.FadeHide(frame) end
end

-- Reads the LOGICAL state (FF-2, call C5): a window fading out counts as hidden, so a second press
-- during the fade-out reverses it rather than hiding it again.
function B:Toggle()
  local f = EnsureFrame()
  if NS.Util.FadeShown(f) then B:Hide() else B:Show() end
end

-- The ledger window frame (or nil if never built). Lets sibling modules anchor popups to it.
function B:GetWindow() return frame end

function B:SetScale(v)
  if frame then frame:SetScale(v) end
end

-- NOTHING ABOUT THE MINIMAP BUTTON HERE ANY MORE. This used to re-read
-- `db.global.minimap.hide` on every settings change and push it at LibDBIcon, which was a second
-- route to a state the row already owned. The button is NS.Launcher's now and moves from the
-- write seam the moment the row is written (launcher-§3), so a broadcast is no longer how it
-- finds out.
function B:OnSettingsChanged()
  if frame then NS.Util.ApplyMasterFrame(frame) end
end

-- Keep the window current when the ledger changes underneath it. The filter bar's options and footer
-- refresh on either tab; the table repaints only when History is the visible tab, and Insights
-- live-refreshes itself through its own bus subscription.
function B:OnLedgerChanged()
  if not (frame and frame:IsShown()) then return end
  if lastTab == "History" and NS.LedgerTable and NS.LedgerTable.Refresh then
    NS.LedgerTable:Refresh()
  end
  self:RefreshFilterOptions()
  self:UpdateFooter()
  self:UpdateDbSize()
end

function B:Enable()
  if self._enabled then return end
  self._enabled = true
  if NS.Insights and NS.Insights.Enable then NS.Insights:Enable() end

  -- A private bus target, never the shared bus-as-self: CallbackHandler keys callbacks by
  -- (message, target), so sharing one would silently clobber the Ledger's SettingsChanged handler
  -- and the Insights consumers of the same messages (architecture-§4).
  --
  -- There is deliberately NO fallback to NS.bus. A nil here means AceEvent is missing, and
  -- registering on the shared bus is exactly the receiver-clobber this factory exists to prevent —
  -- the "safety" fallback would have caused the failure it was written to avoid (F-010). Live
  -- refresh simply stays inert, as it already does in SessionWindow and Insights. The window itself
  -- and the tabs above still work, which is why they are set up first. The minimap button is NOT in
  -- this list any more -- core/LauncherSetup.lua owns it and core/BankLedger.lua registers it.
  B.__ev = NS.NewBusTarget()
  if not B.__ev then return end
  B.__ev:RegisterMessage(NS.MSG.SETTINGS_CHANGED, function() B:OnSettingsChanged() end)
  B.__ev:RegisterMessage(NS.MSG.LEDGER_CHANGED, function() B:OnLedgerChanged() end)
  B.__ev:RegisterMessage(NS.MSG.ENTRY_ADDED, function() B:ScheduleLedgerRefresh() end)
  -- The last belt on geometry: a /reload with the window on screen tears the frame down without
  -- running OnHide, so PLAYER_LOGOUT is the only remaining chance to write the position out.
  if B.__ev.RegisterEvent then
    NS.RegisterEventSafely(B.__ev, "PLAYER_LOGOUT", function() B:OnLogout() end)
  end
end
