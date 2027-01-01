local _, NS = ...
NS.Panel = NS.Panel or {}
local P = NS.Panel

-- The LibKa0s-Options-1.0 instance, built in settings/OptionsSetup.lua, which the TOC loads just
-- above this file. Captured at file scope but never CALLED at file scope: everything below runs at
-- registration or render time, which is what lets the degraded stub be load-completing with an
-- empty member set (options-ui-§1).
--
-- AceGUI is reached through the instance's `O.AceGUI` field rather than a second LibStub call
-- (library-stack-§4). It is read at CALL time, not hoisted: the library re-resolves it at
-- CreateOptionsPanel, by which point an AceGUI absent at load may be present.
local O = NS.Helpers

-- The Ka0s settings-panel pattern (options-ui):
--   * A parent canvas category renders the LANDING PAGE — logo, one-liner, slash-command list —
--     with the same gold header every subcategory uses.
--   * Each settings group is a canvas SUBCATEGORY with a breadcrumb header
--     ("Ka0s Bank Ledger ▸ General"), a Defaults button, and a gold divider.
--   * The one settings page is TABBED (options-ui-§13): a strip pinned in the page's chrome band,
--     one tab per subject, and the active tab's rows drawn into a TWO-COLUMN grid below it. It
--     partitions on the rows' own `group` field through O.RenderTabbedSchema — including the
--     host-drawn Filters tab, whose row carries a `group` and nothing else and whose body is a
--     secondary strip over the two id lists.
--   * A tabbed page draws NO section headings — the tab is the heading. A tab that mixes KINDS of
--     control carries a subsection heading per kind instead, declared by `subgroup` (options-ui-§7).
-- The category is registered EAGERLY at load so the entry is always in the options list; each
-- body is built LAZILY on its first OnShow, because O.AceGUI lays out against the panel's current
-- width, which is 0 before the panel is first shown.
-- Every settings write routes through NS.Schema:Set (validate → write → onChange); reads via :Get.
-- The Filters tab is the exception: its id-lists are an architecture-§5 registry, and it writes
-- them only through their one writer, NS.Filters.

local ADDON_TAGLINE =
  "Keeps a passbook of every item and every coin that moves between your bags and your banks."

-- The layout constants are the LIBRARY's now (options-ui-§8): a host copy is the copy that goes
-- stale, and five addons drifting apart is exactly what the shared table exists to stop. The three
-- a host page legitimately needs are published on the instance — O.ROW_VSPACER,
-- O.SECTION_HEADING_H, O.BUTTON_PAIR_REL — and are read from there below.
--
-- The landing page passes no `logoSize`: the library's default, lib.LAYOUT.LANDING_LOGO, is
-- published, and options-ui-§5 has a host omit it rather than restate it.

local registered

-- Every AceGUI widget this file acquires itself, painted for this addon's skin (skinning-§3; Ka0s
-- Loot History's acquire). O.AceGUI is normally the Options instance's owner proxy, which paints on
-- Create already; the explicit NS.SkinPaintAce repaints in place for the same owner, so the page
-- does not depend on which handle it was given. Nothing is painted while the Scope's Ignore
-- settings panel is on (a new profile's default), and the release puts the widget back in
-- AceGUI's shared pool stock (the library chains its restore onto the widget's OnRelease). No
-- widget here sets a host OnRelease, so none needs NS.SkinOnRelease.
local function acquire(wtype)
  local w = O.AceGUI:Create(wtype)
  NS.SkinPaintAce(w)
  return w
end

-- One defaults action per page, reachable from BOTH routes — the header Defaults button and
-- Blizzard's own Settings-window footer control — and parked rather than wired, because the button
-- does not exist yet: the library builds it on the panel's first OnShow.
--
-- Only `defaultsOnClick` is set. The library's CreatePanel stamps an `OnDefault` that FORWARDS here
-- (Options minor 5), so the two routes cannot drift by construction and the host no longer has to
-- remember to set both. Setting OnDefault as well would replace that forwarder with a copy — the
-- exact duplication the forwarder removes.
local function setDefaultsAction(panel, fn)
  panel.defaultsOnClick = fn
end

-- ── createPanel — a Frame for RegisterCanvasLayout(Sub)category, plus its render context ──
-- Depth counter for P:Batch, a test seam (see P:Batch below). While it is above zero P:Refresh does
-- nothing, so a batch of writes through the seam pays one refresh at the end, not one per row.
local bulkDepth = 0

-- The host copy of "a paired action button" is GONE. It existed to inset a button to
-- O.BUTTON_PAIR_REL so the ScrollFrame clip would not shave its right border; the page's only two
-- such buttons — Purge history and Reset all — now go through the library's own O.InlineButtonPair,
-- which owns that inset, the pcall around a host onClick and the tooltip in one place.

-- A set-map rendered full-width as a wrapping checkbox grid. With row.invert, a CHECKED box means
-- the store is recorded (i.e. NOT in the muted set), so the stored value is the logical inverse of
-- the checkbox state.
--
-- UNBOXED and untitled (item 020, BAN-L07): a plain Flow SimpleGroup. Its heading is the row's own
-- `subgroup`, which the flow engine draws just above it, so the tab mixes no bordered box with its
-- flow rows and no builder draws a heading (options-ui-§7).
local function makeMultiCheck(ctx, row, scroll)
  local invert = row.invert
  local group = acquire("SimpleGroup")
  group:SetFullWidth(true); group:SetLayout("Flow")
  local boxes = {}
  for _, opt in ipairs(row.values) do
    local cb = acquire("CheckBox")
    cb:SetLabel(opt.text); cb:SetWidth(170)
    O.AttachTooltip(cb, opt.text, row.tooltip)   -- no maker draws these boxes, so nothing else would
    cb:SetCallback("OnValueChanged", function(_, _, v)
      local cur = NS.Schema:Get(row.path) or {}
      local copy = {}
      for k, val in pairs(cur) do copy[k] = val end
      copy[opt.value] = ((invert and not v) or (not invert and v)) or nil
      NS.Schema:Set(row.path, copy)
    end)
    group:AddChild(cb)
    boxes[opt.value] = cb
  end
  scroll:AddChild(group)

  -- Registered AND run once, which is what every library maker does with its own refresh closure.
  -- This used to be registration alone, and it worked only because the old OnShow handler ended in
  -- a P:Refresh() that ran every refresher after the build. The library's renderer does not — a
  -- maker owns seeding its own widget — so without the call the grid drew every box unticked no
  -- matter what was stored, and only corrected itself on the next unrelated write.
  local function refresh()
    local cur = NS.Schema:Get(row.path) or {}
    for value, cb in pairs(boxes) do
      local muted = cur[value] and true or false
      cb:SetValue(invert and not muted or (not invert and muted))
    end
  end
  ctx.refreshers[#ctx.refreshers + 1] = refresh
  refresh()
end

-- ── The History tab's tail: the live storage read-out and the Purge button ────────────────────
--
-- Drawn from the History tab's `afterGroup` hook, NOT from the page renderer. A tab click
-- re-renders the SCHEMA and nothing else (options-ui-§13: RenderTabbedSchema clears the scroll and
-- calls itself), so anything the page body drew by hand would be on the page exactly once — until
-- the player clicked another tab and came back, and then never again.
--
-- "Reset all" IS NO LONGER HERE. It is the Master controls tab's closing button pair
-- (options-ui-§15), which the composer draws, and it was the SAME ACT this button used to raise —
-- the KA0S_BANKLEDGER_RESETALL popup, which the page's Defaults button and `/bl resetall` raise
-- too (options-ui-§12). Two controls over one act is what this pass exists to remove,
-- so the button moved rather than being duplicated, and Purge is now alone in its pair. Purge stays
-- confirm-gated; the button only raises a StaticPopup.
local function renderStorage(ctx)
  local scroll = O.EnsureScroll(ctx)
  if not scroll then return end
  O.AddSpacer(scroll, O.ROW_VSPACER)

  -- gapBelow (LibKa0s#127): the row gap under the read-out, so it does not sit flush on the Purge
  -- history... button pair below it.
  local statsLabel = O.TextRow(ctx, "", { gapBelow = true })
  if not statsLabel then return end

  local function refreshStats()
    local s = NS.Database:StorageStats()
    local line1
    if s.count == 0 then
      line1 = "No movements recorded yet."
    else
      local count = (BreakUpLargeNumbers and BreakUpLargeNumbers(s.count)) or s.count
      line1 = string.format("%s %s recorded over %d %s.",
        tostring(count), s.count == 1 and "movement" or "movements",
        s.days, s.days == 1 and "day" or "days")
    end
    -- The real SavedVariables file size can't be read in-game, so it's estimated, and the "~" alone
    -- says so, as the ledger window's footer does (item 020, BAN-L09). ASCII, not "≈" (U+2248),
    -- which some skin faces cannot draw (ruling D-19).
    statsLabel:SetText(line1 .. "\nDatabase size: ~" .. NS.Util.FormatBytes(s.bytes))
  end
  ctx.refreshers[#ctx.refreshers + 1] = refreshStats
  refreshStats()
  -- Parked so the bus handler below can reach the CURRENT read-out. The handler is registered once
  -- and lives for the session, while `statsLabel` is released and rebuilt on every render of this
  -- tab — a handler closing over the first one would go on writing into a released widget the
  -- moment the player clicked away and back.
  P.__storageRefresh = refreshStats

  -- The ellipsis says it: the click opens a confirm dialog, it does not do the deed. A single spec
  -- with no right-hand half is the shape InlineButtonPair takes for a lone button. "Purge
  -- history…" is the collection's one name for this act on a History tab (options-ui-§21).
  O.InlineButtonPair(ctx,
    { text = "Purge history\226\128\166",
      tooltip = "Delete every recorded movement on this account. Your settings are left alone. "
        .. "Asks first.",
      onClick = function()
        -- Refused during a simulation BEFORE the confirm opens (OWNER_SCOPE C.13). In combat the
        -- library has already refused this click (an InlineButtonPair is library-drawn); the
        -- popup carries the page's origin so its accept refuses too (options-ui-§2).
        if NS.Database and NS.Database:PurgeRefused() then return end
        if type(StaticPopup_Show) == "function" then
          StaticPopup_Show("KA0S_BANKLEDGER_PURGE", nil, nil, NS.Slash.FROM_PANEL)
        elseif NS.Database and NS.Database.Purge then NS.Database:Purge() end
      end })

  -- Live-refresh while the panel is open, on a private bus target (NOT NS.bus-as-self) so it can't
  -- clobber the Browser/Insights consumers of the same messages (architecture-§4).
  if not P.__ev then
    local ev = NS.NewBusTarget()
    if ev then
      local onChange = function()
        if ctx.panel:IsShown() and P.__storageRefresh then P.__storageRefresh() end
      end
      ev:RegisterMessage(NS.MSG.LEDGER_CHANGED, onChange)
      ev:RegisterMessage(NS.MSG.ENTRY_ADDED, onChange)
      P.__ev = ev
    end
  end
end

-- ── The Capture tab's tail: the inverted per-store grid ───────────────────────
--
-- The row declares `skipRender = true` so the flow engine walks past it; this emits the grid into
-- the same scroll, from the Capture tab's `afterGroup` hook, for the same reason renderStorage
-- hangs off History's. No library maker draws a multi-select set picker, let alone an inverted one.
local function renderStoreGrid(ctx)
  local storesRow = NS.Schema:FindRow("settings.excludedStores")
  if not storesRow then return end
  local scroll = O.EnsureScroll(ctx)
  if not scroll then return end
  makeMultiCheck(ctx, storesRow, scroll)
  O.AddSpacer(scroll, O.ROW_VSPACER)
end

-- The General page's tab hooks, by tab name. Hoisted to file scope deliberately: the library's
-- RenderRows keeps its own call-local "already fired" ledger rather than consuming the host's
-- entries, precisely so a shared table survives a second render.
--
-- The GROUP NAME IS THE KEY, for the composed tab as much as for the hand-declared ones: renaming
-- "Master controls" detaches its closing button pair and nothing errors (options-ui-§15). It is
-- reached through NS.Schema.masterTail at CALL time rather than captured here, because
-- settings/OptionsSetup.lua composes it one file earlier and a degraded install composes nothing.
--
-- The Filters entry is appended below, once buildFiltersTab exists.
local GENERAL_AFTER_TAB = {
  ["Master controls"] = function(ctx)
    if NS.Schema.masterTail then NS.Schema.masterTail(ctx) end
  end,
  ["Capture"] = renderStoreGrid,
  ["History"] = renderStorage,
}

-- ── The Filters tab: item-id management ────────────────────────────────────────
--
-- This was a SEPARATE "Filters" sub-page until the settings revamp (R3). It held no schema rows at
-- all, so the merge is not a `group` rename: the lists are a tab of the General page's own strip,
-- declared by the renderer-only row in settings/Schema.lua (S.BespokeRows) and drawn from this
-- file's `afterGroup` hook — the same seam the Capture store grid and the History read-out already
-- use. The alternative was hand-drawing General's strip with O.TabStrip over a combined list and
-- dispatching per tab, which would have meant re-implementing the partition, the stale-pointer heal
-- and the noHeadings render that RenderTabbedSchema already owns.
--
-- ONE TAB, TWO SUB-TABS, and it used to be two primary tabs. Ka0s Loot History holds three of these
-- lists and had already put them under one Filters tab with a SECONDARY strip; converging the two
-- panels on one set of tab names (see settings/Schema.lua's header) made this the shape to keep,
-- and it is the one that scales — a third list here would otherwise be a third primary tab pushing
-- Capture, Interface and History along the band for a subject that is not their peer.

-- Each list's reader, its two writers and its Clear-all confirm, by STORED key. NS.Filters is the
-- lists' one writer (architecture-§5), so the widget below only ever calls these: an add still goes
-- through F:_move, which is what keeps the two lists exclusive.
local FILTER_LISTS = {
  blacklist = { read = "Blacklist", add = "AddBlacklist", remove = "RemoveBlacklist",
                popup = "KA0S_BANKLEDGER_CLEAR_BLACKLIST" },
  whitelist = { read = "Whitelist", add = "AddWhitelist", remove = "RemoveWhitelist",
                popup = "KA0S_BANKLEDGER_CLEAR_WHITELIST" },
}

-- The ids on a list as IdList's entries, in the stable sorted order the old list drew.
local function filterEntries(list)
  local F = NS.Filters
  local out = {}
  for i, id in ipairs(F:SortedIDs(F[list.read](F))) do out[i] = { id = id } end
  return out
end

-- Clear all… stays the HOST'S button: it is a bulk act behind a confirm, and IdList draws per-entry
-- Remove only. Without StaticPopup_Show (a headless run) it clears directly, as it always has. The
-- ellipsis says the click opens a confirm (options-ui-§21). It is drawn LAST, after the list, on a
-- line of its own: the destructive act ends its tab, as Purge history… and Reset all settings do.
--
-- A plain AceGUI button, so the library's button refusal never sees its click: it asks the
-- library's combat refusal itself on the press, and hands the popup the page's origin so the
-- accept asks again (options-ui-§2, LibKa0s v1.130.0 Options minor 41).
local function makeClearAll(ctx, listKey, list)
  local scroll = O.EnsureScroll(ctx)
  local clearRow = acquire("SimpleGroup")
  clearRow:SetLayout("Flow"); clearRow:SetFullWidth(true)
  local clearBtn = acquire("Button")
  clearBtn:SetText("Clear all\226\128\166"); clearBtn:SetRelativeWidth(0.30)
  clearBtn:SetCallback("OnClick", function()
    if O.RefuseInCombat("clear", listKey) then return end
    if type(StaticPopup_Show) == "function" then
      StaticPopup_Show(list.popup, nil, nil, NS.Slash.FROM_PANEL)
    elseif NS.Filters then
      NS.Filters:ClearList(listKey)
    end
  end)
  clearRow:AddChild(clearBtn)
  scroll:AddChild(clearRow)
  O.AddSpacer(scroll, 4)
end

-- Call one NS.Filters writer with the Filters tab's LedgerChanged repaint held off.
--
-- The writer fires LedgerChanged SYNCHRONOUSLY, and the listener in buildFiltersTab repaints the page
-- on it — releasing the very edit box and status line IdList clears once onAdd returns, just before
-- IdList asks for its own redraw through ctx.rebuild anyway. Held off for the call, one click costs
-- exactly one repaint: the widget's, after it has finished with its widgets (anti-pattern #39). A
-- raise is re-raised, so IdList still keeps the typed text and reports the failure.
local function filterWrite(ctx, verb, id)
  ctx.__filterWrite = true
  local ok, err = pcall(NS.Filters[verb], NS.Filters, id)
  ctx.__filterWrite = nil
  if not ok then error(err, 0) end
end

-- Where a typed item NAME can come from, said once: the add box's refusal ends with it (IdList's
-- `nameHint`, filling `{hint}` in its notFound) and its tooltip repeats it. The client has no
-- item-name search — C_Item's name lookups answer only for an item the player carries or carried
-- this session — so beyond that a name can only match an id this tab hands the widget as a
-- candidate (filterCandidates below). The library's own default says "ones this list knows",
-- which undersells this tab: the ledger's items count too.
local ITEM_NAME_HINT = "Names work for items you carry (or carried this session), items on either "
  .. "list and items your ledger has recorded; otherwise use the id or shift-click a link."

-- The ids a typed name may match beyond the client's own lookup: both lists' ids, then every item
-- the ledger has recorded, newest first, each once. Read-only over state that already exists —
-- NS.Filters' two sets and the live ledger (NS.Database:Ledger(), not the `/bl test` dataset) — so
-- it stores nothing. IdList calls it at every draw and every submit; it names the ids itself
-- (pre-warming the uncached ones), lists them as the player types, and a name several of them
-- share (an item's crafted-quality ranks) is listed rank by rank and refused unpicked.
--
-- MEMOIZED, because the walk grows with ledger ROWS, not distinct items. The list is kept until
-- the state it read moves: a different ledger or list table (Delete, Purge and Defaults swap them),
-- a longer or shorter ledger (Add appends in place, firing EntryAdded, not LedgerChanged), or any
-- LedgerChanged (an in-place DeleteAt, a list write), which bumps `version` in buildFiltersTab's
-- listener. With no listener (no bus target) nothing could say so, and the memo stays off. The
-- library only reads the list it is handed, so sharing it is safe.
local candidateMemo = { version = 0, listening = false }

local function candidateState()
  local F = NS.Filters
  local ledger = NS.db and NS.Database and NS.Database:Ledger()
  return {
    ledger = ledger, n = type(ledger) == "table" and #ledger or 0, at = candidateMemo.version,
    black = F and F:Blacklist(), white = F and F:Whitelist(),
  }
end

local function sameState(a, b)
  return a.ledger == b.ledger and a.n == b.n and a.at == b.at
    and a.black == b.black and a.white == b.white
end

local function filterCandidates()
  local state, memo = candidateState(), candidateMemo
  if memo.listening and memo.state and sameState(memo.state, state) then return memo.ids end
  local out, seen = {}, {}
  local function take(id)
    if type(id) == "number" and not seen[id] then
      seen[id] = true
      out[#out + 1] = id
    end
  end
  local F = NS.Filters
  if F then
    for _, id in ipairs(F:SortedIDs(state.black)) do take(id) end
    for _, id in ipairs(F:SortedIDs(state.white)) do take(id) end
  end
  local ledger = state.ledger
  if type(ledger) == "table" then
    for i = #ledger, 1, -1 do
      local e = ledger[i]
      if type(e) == "table" then take(e.itemID) end
    end
  end
  memo.state, memo.ids = state, out
  return out
end

-- One list (blacklist or whitelist): description, the LibKa0s id list — its add box and one line
-- per id (icon, item name and id, Remove) — then Clear all… (item 020, BAN-L11).
--
-- The add box takes an item id, a shift-clicked item link or an item's NAME (O.ResolveId, kind
-- "item"). As the player types it lists the matching names — the bags' items and filterCandidates'
-- — one row per crafted-quality rank; a click (or Up/Down and Enter) adds that row's id. A typed
-- name resolves through the client's lookup or the candidates, and a name several ids share is
-- refused until one is picked. Anything that resolves to nothing adds nothing and says why under
-- the box, ending with ITEM_NAME_HINT. The widget never writes a path: onAdd / onRemove
-- call the writers above (through filterWrite), and the list keeps its [itemID] = true shape. After
-- an add or a remove IdList redraws through ctx.rebuild, which buildFiltersTab points at THIS page
-- alone, and an entry the client cannot name yet is loaded through LibKa0s-Item-1.0 and redrawn the
-- same way when it lands.
--
-- It draws NO heading. It used to, because both lists were stacked down one scroll and the heading
-- was the only thing telling them apart; the sub-strip above IS the heading now, so a "Blacklist"
-- heading under a sub-tab labeled Blacklist would say the word twice — which is the same rule the
-- library applies to a tabbed schema page (RenderRows' `noHeadings`).
local function makeFilterSection(ctx, listKey, desc)
  local list = FILTER_LISTS[listKey]

  -- The note, with the row gap under it (TextRow's gapBelow, LibKa0s#127) where a copied 6 stood,
  -- painted for this owner as acquire() paints the page's other widgets.
  local note = O.TextRow(ctx, desc, { gapBelow = true })
  if note then NS.SkinPaintAce(note) end

  -- TWO ENTRIES TO A LINE (`columns`, LibKa0s v1.47.0 / OptionsWidgets minor 24; fitted to the
  -- canvas since v1.50.0, minor 27). Both lists this call draws are ITEM lists fed one id at a
  -- time out of a long ledger, so one entry per line is a scroll the player re-reads on every
  -- visit; two a line halves it. Ka0s Loot History took the same option on the same shape of
  -- page.
  --
  -- WHAT IT COSTS, so the trade is stated where it is taken. Above one column the library turns
  -- word wrap OFF on an entry's label, because one name wrapping in the left column pushes the
  -- whole right column down and the grid stops lining up. The client truncates the TAIL instead,
  -- and an entry's name and its gray `(id)` are ONE FontString -- so an entry too long for its
  -- column loses the id ENTIRELY rather than shortening it. The entry's tooltip still carries the
  -- full name, which is where a cut one is read.
  --
  -- IT IS A MAXIMUM, NOT A COUNT. From v1.50.0 the list measures the content width it actually has
  -- and drops back toward one column when two cannot be paid for (520px of content in the icon
  -- style), so a narrow settings canvas returns the old layout on its own and nothing here has to
  -- know how wide Blizzard's canvas is.
  O.IdList(ctx, {
    kind      = "item",
    columns   = 2,
    label     = "Add an item by id, link or name",
    tooltip   = "Type an item id or an item's name, or shift-click an item link into the box. "
      .. ITEM_NAME_HINT,
    candidates = filterCandidates,
    strings   = { nameHint = ITEM_NAME_HINT },
    entries   = function() return filterEntries(list) end,
    onAdd     = function(id) filterWrite(ctx, list.add, id) end,
    onRemove  = function(id) filterWrite(ctx, list.remove, id) end,
    -- The skin's text.disabled (808080 under Ka0s Default), read when the page renders; a skin
    -- switch or a Scope change re-renders the shown pages. NS.SkinPanelEscape, not SkinEscape: while
    -- the settings panel is ignored the page is stock, and so is this gray (D-03).
    emptyText = (NS.SkinPanelEscape("text.disabled") or "") .. "(none)|r",
    removeStyle = "icon",
  })

  -- No spacer of our own: IdList ends with O.ROW_VSPACER, which is Clear all's gap (LibKa0s#127).
  makeClearAll(ctx, listKey, list)
end

-- The PRIMARY tab's key, spelled once: it is both this tab's `group` in settings/Schema.lua and the
-- key `ctx.activeSubTab` is filed under, and the convention only works while the two agree.
local FILTERS_TAB = "Filters"

-- The sub-strip, in order — which is the order the capture gate consults the lists: an item is
-- refused by the blacklist first, and the whitelist is the exception that overrides the quality gate
-- afterwards. The `key` is the STORED list name and the `label` is what the sub-tab reads; neither
-- repeats the word Filters, because the tab above them already says it.
--
-- Both blurbs close with the same two sentences, word for word the ones Ka0s Loot History's Filters
-- blurbs close with (item 020, BAN-L12 / LOO-L16): the lists exclude each other both ways
-- (F:_move), so the rule is said on both.
local FILTERS_SHARED_CLOSE = "Applies to future movements only; rows already recorded stay. "
  .. "An item can be on one list only; adding it here takes it off the other."
local FILTER_TABS = {
  { key = "blacklist", label = "Blacklist",
    desc = "Never recorded. " .. FILTERS_SHARED_CLOSE },
  { key = "whitelist", label = "Whitelist",
    desc = "Always recorded, even below your Minimum quality (General > Capture). " .. FILTERS_SHARED_CLOSE },
}

-- The Filters tab's whole body, from its group's `afterGroup` hook: a secondary strip over the two
-- lists, then the selected one.
--
-- THE SUB-TAB SELECTION IS THE HOST'S STATE. The library's SubTabStrip reads `spec.value` and calls
-- `spec.onSelect` and never looks at either again, and the convention across the collection is
-- `ctx.activeSubTab` as a TABLE keyed by the PRIMARY tab's key — so leaving Filters for another tab
-- and coming back returns to the list you were on, and a stale pointer heals per category. Session
-- state, never persisted (options-ui-§13), exactly like `ctx.activeTab`.
local function buildFiltersTab(ctx)
  local scroll = O.EnsureScroll(ctx)
  if not scroll then return end

  ctx.activeSubTab = ctx.activeSubTab or {}
  local listKey = ctx.activeSubTab[FILTERS_TAB]
  -- A pointer naming a list this tab no longer has would render blank, so a stale one heals to the
  -- first rather than being trusted — the same cheap check the library's own strip does.
  local known = false
  for _, tab in ipairs(FILTER_TABS) do if tab.key == listKey then known = true end end
  if not known then listKey = FILTER_TABS[1].key end
  ctx.activeSubTab[FILTERS_TAB] = listKey

  -- The strip's buttons are raw frames, so they need a frame to live on: a layout-suppressed
  -- SimpleGroup added as an ordinary scroll child, sized to whatever height the strip reports.
  -- ClearScroll drains the library's __subTabKids ledger BEFORE it releases this group, which is
  -- what stops the buttons riding a pooled frame into somebody else's page.
  local host = acquire("SimpleGroup")
  host:SetLayout(nil); host:SetFullWidth(true)
  scroll:AddChild(host)

  local tabs = {}
  for i, tab in ipairs(FILTER_TABS) do tabs[i] = { key = tab.key, label = tab.label } end
  local _, height = O.SubTabStrip(ctx, host.frame, {
    tabs  = tabs,
    value = listKey,
    onSelect = function(k)
      if k == ctx.activeSubTab[FILTERS_TAB] then return end
      ctx.activeSubTab[FILTERS_TAB] = k
      -- Structural: re-enter the page renderer, which clears the scroll and draws the newly
      -- selected list. A sub-tab click inside an already-open panel was never a protected action,
      -- so it needs no combat guard of its own (options-ui-§13).
      O.RefreshPanel(ctx, true)
    end,
  })
  host:SetHeight(height or 0)
  O.AddSpacer(scroll, 6)

  -- ONE list, the selected one. Both stacked down the same scroll was two AceGUI teardown-and-
  -- rebuilds on every paint for a page showing one of them.
  for _, tab in ipairs(FILTER_TABS) do
    if tab.key == listKey then makeFilterSection(ctx, tab.key, tab.desc) end
  end

  -- Where IdList redraws after an add, a remove, or an item load landing: this page, re-rendered
  -- structurally, with the library's own shown / mark-dirty split. Left unset, the widget falls back
  -- to O.RefreshAllPanels and repaints every rendered page to service this one.
  ctx.rebuild = function() O.RefreshPanel(ctx, true) end

  -- Live-update both lists when they change from elsewhere (the ledger table's right-click menu),
  -- on a private bus target. While the page is on screen we repaint immediately; while it is hidden
  -- we only flag it dirty, so the next OnShow repaints once instead of every tab click paying an
  -- O.AceGUI teardown+rebuild (options-ui-§11). A change this page's own IdList made is skipped
  -- here: the widget repaints for it once it is done with its widgets (filterWrite).
  if not P.__evFilters then
    local ev = NS.NewBusTarget()
    if ev then
      -- A list change is STRUCTURAL — rows appear and disappear — so it is a re-render rather
      -- than a scalar refresh. RefreshAllPanels re-runs each page's renderer, and the library
      -- already does the on-screen / mark-dirty split this used to do by hand: a hidden page is
      -- flagged and repaints once on its next show, instead of every tab click paying an AceGUI
      -- teardown (options-ui-§11).
      -- Every LedgerChanged also retires the add box's name candidates (filterCandidates' memo),
      -- this page's own writes included.
      ev:RegisterMessage(NS.MSG.LEDGER_CHANGED, function()
        candidateMemo.version = candidateMemo.version + 1
        if not ctx.__filterWrite then O.RefreshAllPanels() end
      end)
      candidateMemo.listening = true
      P.__evFilters = ev
    end
  end
end

-- Appended rather than declared with the other two: buildFiltersTab is defined between them, and a
-- forward local would be a second name for one function.
GENERAL_AFTER_TAB[FILTERS_TAB] = buildFiltersTab

-- ── Landing page: logo + tagline + slash-command list (options-ui-§5) ───────────
-- Drawn by the library's builder, O.BuildLandingPage, which also owns the ClearScroll. It replaced a
-- private body that drew the logo as a texture straight on a pooled AceGUI SimpleGroup frame and
-- never took it off: after a re-render the frame came back as another SimpleGroup (the spacer under
-- the Slash Commands heading) still carrying the logo, so the page showed it twice. The builder
-- keeps one texture per frame and hides it in the group's OnRelease.
--
-- The command rows come from NS.Slash:LandingRows(), which is LibKa0s-Slash-1.0's ONE command-row
-- formatter — the same one `/bl help` uses, un-indented because here each row is its own label
-- (options-ui-§5, slash-commands-§4). This page used to carry a SECOND formatter for the same
-- data; collapsing them was a deliberate, user-visible convergence, recorded in this repo's GitHub
-- issues rather than left to look like an accident.
local function buildMainContent(ctx)
  O.BuildLandingPage(ctx, {
    logo     = NS.Constants.LOGO_PATH,
    notes    = ADDON_TAGLINE,
    sections = { {
      heading = "Slash Commands",
      rows    = function()
        return (NS.Slash and NS.Slash.LandingRows and NS.Slash:LandingRows()) or {}
      end,
    } },
  })
end

-- ── Diagnostics ────────────────────────────────────────────────────────────────
-- `/bl debug panel` — a structured dump of what the header's Defaults button ACTUALLY is at
-- runtime (debug-logging-§4, the same shape as Ledger:Diagnose). Kept because it is the tool that
-- found the load-order skinning race (see ensureDefaultsButton): a widget's region list is what
-- distinguishes "stock Blizzard art" from "restyled by a UI skin", and that is invisible in code.
-- A skinned button carries extra BORDER/BACKGROUND regions; an unskinned one is the bare 5-region
-- UI-Panel-Button-Up (fileID 130828 — the red stone button).
-- Every reporter below takes the `add` sink as its first argument, because the sink is the one thing
-- that genuinely has to be built per call (it captures the `out` array). Everything else is a
-- file-local, and every accessor stays guarded — this runs precisely when the widget is broken.

-- One texture's art — an atlas name or a texture path is the direct answer to "why is it red".
local function describeTexture(add, tex, label)
  if not tex then add("%s: none", label); return end
  local atlas = tex.GetAtlas and tex:GetAtlas()
  local path = tex.GetTexture and tex:GetTexture()
  local r, g, b, a = 1, 1, 1, 1
  if tex.GetVertexColor then r, g, b, a = tex:GetVertexColor() end
  add("%s: atlas=%s texture=%s vertex=%.2f/%.2f/%.2f/%.2f",
    label, tostring(atlas), tostring(path), r or 1, g or 1, b or 1, a or 1)
end

-- A modern UIPanelButtonTemplate draws its face from CHILD REGIONS (a 3-slice or a NineSlice),
-- not from a NormalTexture — so "normal: none" means the color is in one of these.
local function dumpRegions(add, frame, tag)
  if not frame.GetRegions then return end
  local n = select("#", frame:GetRegions())
  add("%s: %d regions", tag, n)
  for i = 1, n do
    local reg = select(i, frame:GetRegions())
    if reg and reg.GetObjectType and reg:GetObjectType() == "Texture" then
      describeTexture(add, reg, ("  %s[%d] %s"):format(tag, i, tostring(reg:GetDrawLayer())))
    end
  end
  -- The NineSlice is a child FRAME, so it is not in GetRegions.
  if frame.NineSlice then dumpRegions(add, frame.NineSlice, tag .. ".NineSlice") end
end

-- Which O.AceGUI actually served the widget: with several addons loaded, the FIRST copy to load
-- wins for all of them, so this may not be the copy this addon vendors.
local function reportAceGUI(add)
  -- The registered major is `AceGUI-3.0`. The key is NOT reached through the O.AceGUI instance:
  -- LibStub.minors is keyed by the MAJOR STRING, and a v2.17.1 dialect sweep had rewritten this
  -- one to "O.AceGUI-3.0", a name nothing has ever registered, so the line always printed nil.
  local minor = LibStub and LibStub.minors and LibStub.minors["AceGUI-3.0"]
  add("AceGUI=%s minor=%s", O.AceGUI and "yes" or "NO", tostring(minor))
  if O.AceGUI then
    local wv = O.AceGUI.WidgetVersions and O.AceGUI.WidgetVersions["Button"]
    add("Button widget registered=%s version=%s",
      (O.AceGUI.WidgetRegistry and O.AceGUI.WidgetRegistry["Button"]) and "yes" or "NO", tostring(wv))
  end
end

-- What the frame is, and the parent chain — which proves whether it really ended up on our canvas
-- panel. The chain stays capped at depth 6.
local function reportFrame(add, f)
  add("frame objectType=%s shown=%s size=%.0fx%.0f",
    f.GetObjectType and f:GetObjectType() or "?", tostring(f:IsShown()),
    f:GetWidth() or 0, f:GetHeight() or 0)

  local chain, node, depth = {}, f:GetParent(), 0
  while node and depth < 6 do
    chain[#chain + 1] = (node.GetName and node:GetName()) or
      ((node.GetObjectType and node:GetObjectType() or "?") .. "(anon)")
    node = node.GetParent and node:GetParent()
    depth = depth + 1
  end
  add("parent chain: %s", table.concat(chain, " < "))
end

-- The button's whole art: the three state textures, the full region tree, and the label.
local function reportArt(add, f)
  describeTexture(add, f.GetNormalTexture and f:GetNormalTexture(), "normal")
  describeTexture(add, f.GetHighlightTexture and f:GetHighlightTexture(), "highlight")
  describeTexture(add, f.GetPushedTexture and f:GetPushedTexture(), "pushed")
  dumpRegions(add, f, "btn")

  local fs = f.GetFontString and f:GetFontString()
  if fs then
    local r, g, b = fs:GetTextColor()
    add("label=%q color=%.2f/%.2f/%.2f", tostring(fs:GetText()), r or 0, g or 0, b or 0)
  end
end

function P:Diagnose()
  local out = {}
  local function add(fmt, ...)
    out[#out + 1] = select("#", ...) > 0 and fmt:format(...) or fmt
  end

  reportAceGUI(add)

  local btn = P.general and P.general.panel and P.general.panel.defaultsBtn
  if not btn then
    add("defaultsBtn=NIL \226\128\148 no button was built; anything on screen is not ours")
    return out
  end
  add("defaultsBtn type=%s aceType=%s", type(btn), tostring(btn.type))

  local f = btn.frame
  if not f then add("defaultsBtn.frame=NIL"); return out end
  reportFrame(add, f)
  reportArt(add, f)
  return out
end

-- ── Refresh / Defaults ─────────────────────────────────────────────────────────

-- Test seam over the library's page registry. The page bodies are lazy, so a suite otherwise has no
-- handle on a live ctx — and a refresh path no case could reach is how this one shipped walking a
-- single page for so long.
function P.__pagesForTest() return O.__panels and O.__panels() or {} end

-- Scalar re-sync only: run each rendered widget's updater closure. Structural rebuilds are the
-- rebuilders' job and are gated separately (options-ui-§11).
function P:Refresh()
  if bulkDepth > 0 then return end
  -- Delegated. The library keeps the registry now, and its refreshCtx already does the two things
  -- this function used to do by hand: skip a page that is not on screen (the Blizzard window shows
  -- one subcategory at a time, and one of General's refreshers walks the whole ledger to estimate
  -- the SavedVariables size — F-018), and mark a hidden page dirty so it repaints once on its next
  -- show instead of on every tab click.
  --
  -- SCALAR, not structural: writing a value does not change which rows exist. The Blacklist and
  -- Whitelist tabs' id-lists DO change shape, and their bus handler calls RefreshAllPanels instead.
  if O.RefreshScalars then O.RefreshScalars() end
end

--- Run `fn` with panel refreshes coalesced into exactly ONE, at the end.
---
--- TEST SEAM: no production code calls it. The global reset (Sl:ResetEverything) is one
--- db:ResetProfile() that walks no schema rows, and NS.OnProfileEvent refreshes the panel once
--- after it. Only tests/test_panel.lua calls this, to pin that a row walk through the write seam
--- can be coalesced. Re-entrant, and the depth is unwound on the error path too: latched above
--- zero, the panel would silently stop refreshing for the rest of the session.
function P:Batch(fn)
  bulkDepth = bulkDepth + 1
  local ok, err = pcall(fn)
  bulkDepth = bulkDepth - 1
  if bulkDepth == 0 then P:Refresh() end
  if not ok then error(err, 0) end
end

--- The General page's Defaults action, from the header button and Blizzard's footer control alike.
--- It is the ONE global reset (options-ui-§12): it asks through the confirm popup, and Yes runs
--- Sl:ResetEverything, whose refresh fan-out recenters both windows and repaints this panel. Nothing
--- happens on the click itself, which is what makes it safe behind the un-gated footer control.
--- Both controls are refused in combat by the library before they reach here; the confirm carries
--- the page's origin so its accept refuses too (options-ui-§2).
function P:RestoreDefaults()
  if NS.Slash and NS.Slash.RequestResetAll then NS.Slash:RequestResetAll(NS.Slash.FROM_PANEL) end
end

-- ── Registration ───────────────────────────────────────────────────────────────
--
-- THREE pages now: the landing page, General and Profiles. The Filters sub-page is GONE — its two lists are two
-- of General's tabs (R3), and the registration was removed rather than left registered-and-empty.
-- The library owns the shell and the TIMING of every body — first show, and again
-- after a refresh marked the page dirty while it was hidden, because those are the two moments only
-- its registry can see. It builds each page's Defaults button on that first show (the O.AceGUI
-- skinning race) and owns the combat lock: a page shown in combat, whichever route reached it
-- (the Blizzard AddOns sidebar included), is covered with "Settings are locked during combat.",
-- every write, Defaults press and tab switch is refused, and the Settings window is never closed;
-- PLAYER_REGEN_ENABLED draws the page from current state. `/bl config` still refuses to open in
-- combat, through O.OpenOptionsPanel.
--
-- Every renderer starts with O.ClearScroll. A re-render releases the previous widgets and, with
-- them, the refresher closures that captured them; keeping those would pcall an ever-growing pile
-- of dead closures on every later write (options-ui-§11).

function P:Register()
  if registered then return end
  registered = true

  -- The landing page's body. Handed over rather than registered as a page: it belongs to the parent
  -- category, which the library creates itself from the descriptor's `mainPanelName`.
  O.SetMainBuilder(function(ctx)
    buildMainContent(ctx)
    if ctx.scroll and ctx.scroll.DoLayout then ctx.scroll:DoLayout() end
  end)

  -- General = the whole panel now, on eight tabs: Master controls (the addon as a whole), Capture
  -- (what is recorded, with the store grid hanging off it), Filters (the two item-id lists,
  -- which were their own page until R3 and were two top-level tabs until 1.1.0 folded them behind
  -- one tab with a secondary strip; third since item 020, after the Capture rules they refine),
  -- Interface (what is on screen), History (how much is kept, plus the storage read-out and Purge),
  -- Window (the fade's three rows and Tool window scale), Skin (the library's skin entry) and Keybindings (the library's
  -- key editor, options-ui-§20).
  -- Every bespoke block is an afterGroup hook, because a tab click re-renders the schema alone.
  O.RegisterOptionsPage("general", "General", function(mainCategory)
    if not (Settings and Settings.RegisterCanvasLayoutSubcategory) then return end
    local ctx = O.CreatePanel("BankLedgerGeneralPanel", "General", {
      pageKey = "general",
      defaultsButton = true,
      -- The global reset (options-ui-§12): P:RestoreDefaults raises the same confirm popup as
      -- Reset all settings, so the button carries that button's own words, read from the library
      -- exactly as the composer reads them, with options-ui-§20's Keybindings tail. The host writes
      -- no wording around it (item 020, BAN-L-new3; U-04), so two controls for one act cannot
      -- describe it two ways.
      defaultsTooltip = O.ResetAllTooltip(O.KEYBINDS_UNCHANGED),
    })
    P.general = ctx
    -- Confirm-gated on both routes: the action only raises KA0S_BANKLEDGER_RESETALL, the same popup
    -- the Master controls tab's "Reset all settings" button raises, so it is safe behind Blizzard's
    -- own un-gated footer control.
    setDefaultsAction(ctx.panel, function() P:RestoreDefaults() end)

    -- ONE LINE of adoption (options-ui-§13). The schema's `group` field already declared the
    -- sections; RenderTabbedSchema partitions on it in declaration order and pins a tab strip in
    -- the page's chrome band instead of stacking headed sections down one scroll. Every bespoke
    -- block is in GENERAL_AFTER_TAB above, because a tab click re-renders only what this call
    -- draws. `rowsForPage` (settings/OptionsSetup.lua) is what adds the one host-drawn Filters tab
    -- (its blacklist and whitelist sub-lists) to the partition.
    --
    -- The Keybindings tab (options-ui-§20) is the one HOST tab: the library draws it from
    -- NS.BINDINGS (core/LauncherSetup.lua) and, with no `before`, puts it after every schema tab, so
    -- it is the strip's last. Its rows edit the client's own binding store, never the profile, so
    -- the page's Defaults and Reset all settings never reach a key.
    --
    -- The Skin tab (skinning-§3) is the other: the library's own entry (O.AppearanceTab), the skin
    -- source, the nine skins, the Font and texture overrides, the Scope and "Copy to every Ka0s
    -- addon...", drawn from LibKa0s-Skin-1.0 for the owner core/SkinSetup.lua registered. Its key is
    -- the group of the skipRender Appearance rows (settings/Schema.lua), declared after History, so
    -- the entry takes that group's place: after History, before Keybindings. `get` and `set` are
    -- core/SkinSetup.lua's read and write seams, so a pick lands through NS.Schema:Set like every
    -- other setting; the tab calls Skin:SetChoice first, so the live repaint is the library's and
    -- the rows' onChange finds nothing left to apply. Eight tabs, inside options-ui-§13's budget.
    local generalTabs = {}
    local appearance = O.AppearanceTab({ owner = NS.Skin and NS.Skin.owner, get = NS.SkinChoice,
      set = NS.WriteSkinChoice })
    if appearance then generalTabs[#generalTabs + 1] = appearance end
    generalTabs[#generalTabs + 1] = O.KeybindingsTab({ bindings = NS.BINDINGS })
    local generalOpts = { tabs = generalTabs }
    O.SetRenderer(ctx, function(c)
      O.ClearScroll(c)
      O.RenderTabbedSchema(c, "general", GENERAL_AFTER_TAB, nil, generalOpts)
      if c.scroll and c.scroll.DoLayout then c.scroll:DoLayout() end
    end)

    Settings.RegisterCanvasLayoutSubcategory(mainCategory, ctx.panel, "General")
  end)

  -- The Profiles sub-page (options-ui-§3), registered LAST so the Settings tree reads General,
  -- Profiles: the library builds pages in registration order. Its builder is settings/Profiles.lua's.
  if NS.ProfilesPage and NS.ProfilesPage.Build then
    O.RegisterOptionsPage("profiles", "Profiles", NS.ProfilesPage.Build)
  end

  O.CreateOptionsPanel()
end

function P:Open()
  -- options-ui-§2: REFUSE in combat. The library's OpenOptionsPanel carries the same refusal and
  -- the same reasoning (never defer-and-replay: a panel that pops itself open the instant combat
  -- drops steals focus during post-pull recovery), so this delegates rather than duplicating it.
  O.OpenOptionsPanel()
end
