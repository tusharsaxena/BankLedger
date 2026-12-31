local _, NS = ...
NS.Ledger = NS.Ledger or {}
local L = NS.Ledger
local C = NS.Constants

-- The capture engine: a snapshot differ.
--
-- WoW fires no "you deposited this" event, so a bank movement has to be *derived*. While a store's
-- UI is open the addon holds a snapshot of the player's bags + that store's contents; every time the
-- client says something changed it takes a fresh snapshot and diffs the two. An item that left the
-- bags AND arrived in the store is a deposit; the reverse is a withdrawal. Anything that moved on
-- only one side (loot landing in your bags, a stack destroyed) is deliberately NOT a movement.
--
-- Diff is pure — two snapshots in, movements out — which is what makes the whole feature testable
-- headlessly (tests/test_ledger.lua). Everything else in this file is the event shell around it.

-- Stores that actually hold gold. A character-bank money delta came from something else entirely
-- (a vendor sale, a quest turn-in that happened to land while the window was open), so logging it
-- as a deposit would be a lie. Guild and Warband banks are the only stores with a money slot, and the
-- Warband Bank is Retail's alone (C.FEATURE.warbandBank; absent on WoW Forever, ruling R1).
local WARBAND = C.FEATURE.warbandBank
L.MONEY_STORES = { GUILD_BANK = true, WARBAND_BANK = WARBAND or nil }

-- Which stores a given open FRAME can reach.
--
-- The retail bank frame is one window with tabs — "Bank" and "Warband Bank" along the bottom — all
-- behind a single BANKFRAME_OPENED, and switching tabs fires nothing. There
-- is therefore no event that says "the warband bank is now open", so an addon cannot track which
-- tab you are looking at. It doesn't need to: on every pass it diffs the bags against EVERY store
-- the open frame can reach, and the "both sides must change" rule sorts out which one you actually
-- used. A store you didn't touch shows no change on its side and produces no row. On WoW Forever the
-- bank frame reaches the character bank alone: the Warband Bank is absent there (C.FEATURE).
L.CONTEXT_STORES = {
  [C.Context.BANK_FRAME] = WARBAND and { C.Store.BANK, C.Store.WARBAND_BANK } or { C.Store.BANK },
  [C.Context.GUILD_BANK] = { C.Store.GUILD_BANK },
}

-- The stores a frame can reach ON THIS CLIENT. A container-backed store whose id group came back
-- empty does not exist on this build, so it is dropped rather than scanned as a permanently empty
-- store that clutters every debug line with `<STORE> 0`. Blizzard renumbers and retires containers
-- between expansions, so this stays as a general guard even when every declared store resolves.
-- Stores with their own API family (the guild bank) have no id group and are always reachable.
function L:StoresFor(context)
  local out = {}
  for _, store in ipairs(L.CONTEXT_STORES[context] or {}) do
    local ids = C.STORE_CONTAINERS[store]
    if ids == nil or #ids > 0 then out[#out + 1] = store end
  end
  return out
end

-- Hot-path upvalues, re-cached whenever the settings or the filter lists change
-- (events-frames-taint-§7). The capture gate runs once per moved item, so it must not walk AceDB.
local DB_ENABLED, DB_TRACK_ITEMS, DB_TRACK_MONEY = true, true, true
local DB_QUALITY, DB_EXCLUDED = 0, {}
local DB_BLACKLIST, DB_WHITELIST = {}, {}

local function countKeys(t)
  local n = 0
  for _ in pairs(t) do n = n + 1 end
  return n
end

function L:RefreshUpvalues()
  local s = (NS.db and NS.db.profile and NS.db.profile.settings) or {}
  DB_ENABLED      = s.enabled ~= false
  DB_TRACK_ITEMS  = s.trackItems ~= false
  DB_TRACK_MONEY  = s.trackMoney ~= false
  DB_QUALITY      = s.qualityThreshold or 0
  DB_EXCLUDED     = s.excludedStores or {}
  DB_BLACKLIST    = (NS.Filters and NS.Filters:Blacklist()) or {}
  DB_WHITELIST    = (NS.Filters and NS.Filters:Whitelist()) or {}
end

--- The cached gate, READ-ONLY, for the diagnostics report (modules/Diagnostics.lua). The upvalues
--- above are what GateReason actually judges by, and they can disagree with the store: a settings
--- change that never reached RefreshUpvalues is exactly the bug the report exists to show. A fresh
--- table of plain values and counts, so a reader can neither mutate the gate nor hold its sets.
function L:GateState()
  local excluded = {}
  for store, on in pairs(DB_EXCLUDED) do
    if on then excluded[#excluded + 1] = tostring(store) end
  end
  table.sort(excluded)
  return {
    enabled = DB_ENABLED, trackItems = DB_TRACK_ITEMS, trackMoney = DB_TRACK_MONEY,
    quality = DB_QUALITY, excluded = excluded,
    blacklist = countKeys(DB_BLACKLIST), whitelist = countKeys(DB_WHITELIST),
  }
end

-- ── Pure diff ───────────────────────────────────────────────────────────────────

-- Compare two snapshots and return the movements between the bags and `store`.
--
-- A snapshot is { bags = { [itemID] = count }, store = { [itemID] = count }, money = <copper> },
-- optionally carrying `links = { [itemID] = hyperlink }` from the scan.
-- Each movement is { kind, direction, store, itemID, quantity, link } — no item names, no
-- timestamps: enrichment is BuildEntry's job, so this stays pure and cheap. `link` is passed
-- through rather than derived: it is the observation that carries the item's bonus IDs.
--
-- Item movements come back in ascending itemID order and the money movement (if any) last, so the
-- output is deterministic run to run — which is what lets the tests assert on it by index.

-- The three per-store maps a snapshot view carries, each defaulted so a missing (or entirely
-- absent) snapshot reads as "nothing on this side" rather than raising.
local function snapMaps(s)
  s = s or {}
  return s.bags or {}, s.store or {}, s.links or {}
end

-- Every id that appears in any of the given maps, sorted ascending — the sort is what makes Diff's
-- output deterministic run to run.
local function unionIDs(maps)
  local ids, seen = {}, {}
  for _, map in ipairs(maps) do
    for id in pairs(map) do
      if not seen[id] then seen[id] = true; ids[#ids + 1] = id end
    end
  end
  table.sort(ids)
  return ids
end

-- A movement needs BOTH sides to have changed, in opposite directions. The quantity is the
-- smaller of the two: if 5 left the bags but only 3 landed, only 3 actually moved.
local function itemMove(id, bagDelta, storeDelta, store, link)
  if storeDelta > 0 and bagDelta < 0 then
    return { kind = C.Kind.ITEM, direction = C.Direction.DEPOSIT, store = store,
             itemID = id, quantity = math.min(storeDelta, -bagDelta), link = link }
  elseif storeDelta < 0 and bagDelta > 0 then
    return { kind = C.Kind.ITEM, direction = C.Direction.WITHDRAW, store = store,
             itemID = id, quantity = math.min(-storeDelta, bagDelta), link = link }
  end
end

-- Gold, at the stores that hold it — under the SAME rule as items: both sides must change, in
-- opposite directions, and the amount is the smaller of the two.
--
-- The purse alone proves nothing. The retail bank frame reaches the warband bank, so a bank-tab
-- purchase, a repair or a mail COD landing mid-visit all look identical to a deposit if you only
-- watch the player's balance — and each one used to be written to permanent history as a warband
-- deposit (F-001). Requiring the store's own balance to mirror the change makes a money row as
-- evidence-backed as an item row. A store whose balance cannot be read on BOTH snapshots
-- contributes nothing: half an observation is not an observation.
local function moneyMove(before, after, store)
  if not (L.MONEY_STORES[store] and before.storeMoney and after.storeMoney) then return nil end
  local purseDelta = (after.money or 0) - (before.money or 0)
  local storeDelta = after.storeMoney - before.storeMoney
  if purseDelta ~= 0 and storeDelta ~= 0 and (purseDelta < 0) ~= (storeDelta < 0) then
    local amount = math.min(math.abs(purseDelta), math.abs(storeDelta))
    return {
      kind = C.Kind.MONEY, store = store, quantity = amount,
      direction = purseDelta < 0 and C.Direction.DEPOSIT or C.Direction.WITHDRAW,
    }
  end
end

function L.Diff(before, after, store)
  local moves = {}
  before = before or {}
  after = after or {}
  -- Either snapshot's link for an id will do: a deposit is only in the "before" bags, a withdrawal
  -- only in the "before" store, and both are gone from one side by the time we look.
  local bagsBefore, storeBefore, linksBefore = snapMaps(before)
  local bagsAfter, storeAfter, linksAfter = snapMaps(after)

  local ids = unionIDs({ bagsBefore, bagsAfter, storeBefore, storeAfter })
  for _, id in ipairs(ids) do
    local bagDelta   = (bagsAfter[id] or 0) - (bagsBefore[id] or 0)
    local storeDelta = (storeAfter[id] or 0) - (storeBefore[id] or 0)
    local link       = linksAfter[id] or linksBefore[id]
    local m = itemMove(id, bagDelta, storeDelta, store, link)
    if m then moves[#moves + 1] = m end
  end

  -- The money movement is appended last, so it is always the final index.
  local mm = moneyMove(before, after, store)
  if mm then moves[#moves + 1] = mm end

  return moves
end

-- One-line render summary for the [Move] trace: a bag scan touches dozens of slots, so the sink
-- emits ONE summary per pass carrying the counts, never a line per item (debug-logging-§9).
function L.MoveSummary(store, recorded, skipped)
  return ("%s: recorded %s, skipped %s"):format(
    tostring(store), tostring(recorded), tostring(skipped))
end

-- One-line summary of what a reconcile pass actually saw, emitted on EVERY pass — including a pass
-- that found nothing. A pass that produces no ledger row is the case that most needs explaining
-- (debug-logging-§8: log the not-recorded decisions too), and "silence" is not a diagnosis: it
-- cannot distinguish "the scan found no items in the store" from "the diff found no movement".
function L.DiffSummary(store, bagKinds, storeKinds, moveCount)
  return ("%s: bags %s kinds, store %s kinds -> %s moves"):format(
    tostring(store), tostring(bagKinds), tostring(storeKinds), tostring(moveCount))
end

-- Number of distinct item ids in a count map.
local function countKinds(map)
  local n = 0
  for _ in pairs(map or {}) do n = n + 1 end
  return n
end
L.CountKinds = countKinds

-- ── Snapshot scanning ───────────────────────────────────────────────────────────

-- Total count of each itemID across every container id belonging to `store`. Stores with their own
-- API family (the guild bank) are scanned through their Compat readers instead.
--
-- `links` is an optional accumulator the caller owns: the first hyperlink seen for an id is kept in
-- it. The counts map stays a pure { [itemID] = count } — the diff, the settle check and their tests
-- all read that shape and must not learn about links — but the live link is the ONLY place an
-- item's bonus IDs exist. Re-deriving one later from the id (GetItemInfo) yields the base item, so
-- if the scan drops it, the variant that actually moved is gone for good.
--
-- `shape` is a second optional accumulator: each container's slot count, { [bagID] = slots }, which
-- the readiness guard (L:CheckReady) judges. The slot count is read here anyway, so it costs nothing.
function L:ScanStore(store, links, shape)
  local counts = {}
  if store == C.Store.GUILD_BANK then return self:ScanGuildBank(links) end
  for _, bagID in ipairs(C.STORE_CONTAINERS[store] or {}) do
    local slots = NS.Compat.GetContainerNumSlots(bagID)
    if shape then shape[bagID] = slots end
    for slot = 1, slots do
      local info = NS.Compat.GetContainerSlot(bagID, slot)
      if info then
        counts[info.itemID] = (counts[info.itemID] or 0) + (info.count or 1)
        if links and info.link and links[info.itemID] == nil then links[info.itemID] = info.link end
      end
    end
  end
  return counts
end

-- Ask the server for every guild-bank tab's contents. Cheap and idempotent; the data lands later.
function L:QueryGuildBankTabs()
  local tabs = NS.Compat.GetNumGuildBankTabs()
  for tab = 1, tabs do NS.Compat.QueryGuildBankTab(tab) end
  if NS.State.debug and NS.Debug then
    NS.Debug("Store", "queried %s guild bank tabs", tabs)
  end
  return tabs
end

function L:ScanGuildBank(links)
  local counts = {}
  local tabSize = NS.Compat.GuildBankTabSize()
  for tab = 1, NS.Compat.GetNumGuildBankTabs() do
    for slot = 1, tabSize do
      local info = NS.Compat.GetGuildBankSlot(tab, slot)
      if info then
        counts[info.itemID] = (counts[info.itemID] or 0) + (info.count or 1)
        if links and info.link and links[info.itemID] == nil then links[info.itemID] = info.link end
      end
    end
  end
  return counts
end

-- The stores of `context` this banker lets the player READ: StoresFor, less the character bank when
-- C_Bank.CanViewBank(Character) answers false (a warband-only banker; ruling R8, both clients). Only
-- an explicit false drops it: nil means this build cannot tell, and the bank is read as before.
function L:ReadableStores(context)
  local stores = self:StoresFor(context)
  if NS.Compat.CanViewCharacterBank() ~= false then return stores end
  local out = {}
  for _, store in ipairs(stores) do
    if store ~= C.Store.BANK then out[#out + 1] = store end
  end
  return out
end

-- Full snapshot: the bags, every store the open frame can reach and the banker lets the player
-- read, and the money balance, as one comparable value. Scanning all of a frame's stores together
-- is what makes tab switching a non-event — there is nothing to detect, because every tab was
-- already measured. `readable` is the store list the snapshot was taken over, and `shape` the bank
-- containers' slot counts the readiness guard judges (the bags have no guard, so none of theirs).
function L:Snapshot(context)
  local stores, storeMoney, shape = {}, {}, {}
  -- One link table for the whole snapshot, not one per store: an id is the same item wherever it
  -- sits, and a withdrawal must still find a link after the item has left the store it came from.
  local links = {}
  local readable = self:ReadableStores(context)
  for _, store in ipairs(readable) do
    stores[store] = self:ScanStore(store, links, shape)
    -- The store's own coin balance, where it has one and this build can read it. nil is a real and
    -- expected answer — Diff treats it as "no money movement provable here" (see C-001).
    if L.MONEY_STORES[store] then
      storeMoney[store] = NS.Compat.GetStoreMoney(store)
    end
  end
  return {
    bags = self:ScanStore(C.Store.BAGS, links),
    stores = stores,
    money = NS.Compat.GetMoney(),
    storeMoney = storeMoney,
    links = links,
    readable = readable,
    shape = shape,
  }
end

-- The single-store view Diff consumes, pulled out of a whole-frame snapshot. Keeping Diff on the
-- narrow { bags, store, money, storeMoney } shape keeps it pure and keeps its tests readable.
local function storeView(snapshot, store)
  return {
    bags = snapshot.bags,
    store = (snapshot.stores or {})[store] or {},
    money = snapshot.money,
    storeMoney = (snapshot.storeMoney or {})[store],
    links = snapshot.links,
  }
end

-- ── Capture gate ────────────────────────────────────────────────────────────────

-- Why a movement was NOT recorded, or nil when it passes. Returning a *reason* rather than a
-- boolean is deliberate: the debug console logs the skips too, so a missing ledger row can be
-- explained without guessing (debug-logging-§8).
function L:GateReason(move)
  if not DB_ENABLED then return "disabled" end
  if move.kind == C.Kind.MONEY then
    if not DB_TRACK_MONEY then return "kind" end
  elseif not DB_TRACK_ITEMS then
    return "kind"
  end
  if DB_EXCLUDED[move.store] then return "store" end
  if move.kind == C.Kind.ITEM then
    local id = move.itemID
    if id and DB_BLACKLIST[id] then return "blacklist" end
    if id and DB_WHITELIST[id] then return nil end   -- whitelist bypasses the quality gate
    -- An id the client has not cached has NO quality, so it cannot be judged against the user's
    -- minimum — and "cannot be judged" is not "passes" (F-006). Ask the client to cache it so the
    -- next move of that id can be judged properly, and report the skip honestly: the console says
    -- "uncached", rather than the row silently appearing under a threshold that should have
    -- excluded it. At the default threshold of 0 this branch is unreachable (every quality clears
    -- 0), so nothing changes for a user who never set one.
    -- The observed link first, exactly as BuildEntry enriches: the id alone answers with the BASE
    -- item, so a drop whose bonus IDs upgraded it to Epic would be judged as the Rare it started
    -- as — and silently dropped by an Epic threshold that should have kept it.
    local _, quality = NS.Compat.ItemNameQuality(move.link or id)
    if quality == nil then
      if DB_QUALITY > 0 then
        NS.Item.LoadItem(id)
        return "uncached"
      end
    elseif quality < DB_QUALITY then
      return "quality"
    end
  end
  return nil
end

-- ── Entry construction ──────────────────────────────────────────────────────────

-- Turn a movement into a stored ledger entry: stamp who/where/when and, for an item, whatever the
-- client has cached about it. An item the client hasn't cached yet stores its id alone and the
-- table shows "Item <id>" until the login backfill (modules/Backfill.lua) fills its nil fields in
-- on a later login, resolving through the same link-first rule as here. GateReason still refuses to
-- admit an uncached item under a non-zero quality threshold: a row the threshold cannot judge now
-- is not one it asked for, whatever a later login learns about it.
function L:BuildEntry(move)
  local zone, subzone = NS.Zone()
  local classFile = NS.Compat.PlayerClass()
  local entry = {
    ts = time(),
    char = NS.Util.PlayerKey(),
    classFile = classFile,
    kind = move.kind,
    direction = move.direction,
    store = move.store,
    quantity = move.quantity,
    zone = zone ~= "" and zone or nil,
    subzone = subzone ~= "" and subzone or nil,
    mapID = NS.PlayerMapID(),
  }

  if move.store == C.Store.GUILD_BANK then
    entry.guild = NS.Compat.GetGuildName()
  end

  if move.kind == C.Kind.MONEY then
    -- A money row has no item, but the table and the filters read `itemName`, so give gold a name.
    entry.itemName = "Gold"
    return entry
  end

  entry.itemID = move.itemID
  -- Enrich from the OBSERVED LINK where the scan captured one, falling back to the id otherwise.
  -- GetItemInfo(itemID) can only answer with the base item, and quality is the field that hurts:
  -- an upgraded drop whose bonus IDs made it Epic reads back as the Rare its base id is, and that
  -- verdict is permanent — the stored row is what the table colors, the filters match and the
  -- stats count, and nothing re-resolves it later.
  local name, quality, itemType, itemSubType, link =
    NS.Compat.GetItemDetails(move.link or move.itemID)
  entry.itemName = name
  entry.quality = quality
  entry.itemType = itemType
  entry.itemSubType = itemSubType
  -- The scanned link first: GetItemInfo(itemID) can only ever answer with the BASE item, so it
  -- would silently flatten a 483 socketed drop back to its plain form (and with it the wowhead URL
  -- the export builds). The derived link is the fallback for a movement observed without one.
  entry.itemLink = move.link or link
  return entry
end

-- Gate, build, store. Returns the new entry's index, or nil and the gate's reason when the gate
-- dropped it. The skip is traced by the caller, once per pass (recordMoves), never here: a pass
-- that moves thirty blacklisted stacks is one [Skip] line, not thirty (debug-logging-§9).
function L:Record(move)
  local reason = self:GateReason(move)
  if reason then return nil, reason end
  return NS.Database:Add(self:BuildEntry(move))
end

-- One skipped movement, as the [Skip] line lists it: the item id (or `gold`), the direction and the
-- gate's reason. Only ever called behind the gate.
function L.SkipItem(move, reason)
  return ("%s %s (%s)"):format(tostring(move.itemID or "gold"), tostring(move.direction),
    tostring(reason))
end

-- A BANKING SESSION is exactly the span an open storage frame is armed for — the same span
-- openContext tracks — so the session window rides this seam rather than re-deriving it from the
-- open/close events (which would miss the guild bank, armed by tab data rather than by an event).
-- Ledger is the ONLY sender of this message (architecture-§4). Declared here, above Reconcile, so
-- every session boundary in this file can reach it — including the guild bank's self-disarm.
local function fireSessionChanged(active, context)
  if NS.bus then
    NS.bus:SendMessage(NS.MSG.SESSION_CHANGED, active and true or false, context)
  end
end

-- ── Event shell ─────────────────────────────────────────────────────────────────
-- A store's UI opening arms the differ (take the baseline snapshot); every change event while it is
-- open re-snapshots and records what moved; closing disarms it. Capture is entirely inert outside
-- an open store, which is what keeps a loot or a vendor purchase out of the ledger.

-- Re-snapshot against the baseline, record everything that moved, and make the new snapshot the
-- baseline. One summary debug line per pass, never one per item (debug-logging-§9).
-- Do two snapshots differ anywhere — bags, any store, or the money balance?
function L.SnapshotsDiffer(a, b)
  local function mapsDiffer(x, y)
    x, y = x or {}, y or {}
    for id, count in pairs(x) do if (y[id] or 0) ~= count then return true end end
    for id, count in pairs(y) do if (x[id] or 0) ~= count then return true end end
    return false
  end
  if (a.money or 0) ~= (b.money or 0) then return true end
  if mapsDiffer(a.bags, b.bags) then return true end
  local stores = {}
  for store in pairs(a.stores or {}) do stores[store] = true end
  for store in pairs(b.stores or {}) do stores[store] = true end
  for store in pairs(stores) do
    if mapsDiffer((a.stores or {})[store], (b.stores or {})[store]) then return true end
  end
  return false
end

-- How long to keep waiting for a half-finished movement to complete, and how often to look.
--
-- The two sides of one deposit can be **seconds** apart, not milliseconds: the bags update
-- immediately while a warband tab waits on a server round-trip. Debouncing alone cannot cover that
-- — pick any window and a slower round-trip beats it — so the baseline is *held* until the change
-- balances out instead of being advanced past a transaction that is still in flight.
-- The wait is **event-driven, not polled**. The other half of a movement cannot arrive silently: a
-- warband tab is a container, so the client updating it fires BAG_UPDATE_DELAYED and drives a
-- reconcile on its own. The timer here is only a give-up deadline for a change that will never
-- balance — an item deleted or looted while the bank is open. Polling for it instead burned a dozen
-- full rescans (bags + 6 bank tabs + 5 warband tabs, ~1600 slot reads each) to learn nothing.
L.SETTLE_TIMEOUT_SECONDS = 6
-- Floor for the deadline, so a re-arm late in the window can't schedule a near-zero timer.
L.SETTLE_MIN_RECHECK_SECONDS = 0.5

-- Re-snapshot against the baseline and record what moved, for EVERY store the open frame reaches.
-- Returns the total number of entries written.
--
-- The baseline advances only where the world is **settled**: an item id (or the gold pair) settles
-- when a movement of it was found (recorded, or complete and refused by the capture gate), or when
-- it did not change at all. A one-sided change has caught a transaction mid-flight, so THAT id keeps
-- the old baseline's counts and the pass looks again shortly. Advancing there was the bug that lost
-- every warband movement — the pass that saw "bags −1, warband unchanged" moved the goalposts, so
-- the pass a second later saw "warband +1, bags unchanged" and rejected that half too. The hold is
-- per id, not wholesale (BLS-1): one completed movement used to advance the whole snapshot and wipe
-- another item's lagged half, so two overlapping moves recorded one row.

-- Write every movement of one pass through the capture gate, counting what stuck and what the gate
-- rejected (the [Move] trace reports both). With logging on it also answers the skipped movements,
-- each with its reason, for the pass's one [Skip] line; with it off it builds nothing.
local function recordMoves(self, moves)
  local recorded, skipped, why = 0, 0, nil
  local tracing = NS.State.debug and NS.Debug
  for _, move in ipairs(moves) do
    local index, reason = self:Record(move)
    if index then
      recorded = recorded + 1
    else
      skipped = skipped + 1
      if tracing and reason then
        why = why or {}
        why[#why + 1] = L.SkipItem(move, reason)
      end
    end
  end
  return recorded, skipped, why
end

-- The quiet-steady-state gate (debug-logging-§9) is THE CONSOLE'S change gate, keyed per store:
-- a pass whose summary matches the last one written for that store, and which found no movement,
-- writes nothing. An open bank sees many passes that change nothing it reports (the settle deadline
-- re-checking, a guild member's deposit landing in a tab, PLAYER_MONEY at a vendor window beside
-- the bank) and each used to repeat the same line per store. A pass that found a movement always
-- writes (its key is forgotten first), and so does the first pass after an open (OpenContext
-- forgets the context's keys). The one-sided change such a pass cannot show (a stack count moving,
-- the kinds unchanged) has its own hold line in settleBaseline. It replaced a hand-rolled memo a
-- Clear never re-armed; D.DebugChanged is re-armed by Clear and by turning logging on.
function L.DiffGateKey(store) return "Diff:" .. tostring(store) end

-- The pass's [Diff] line for one store. Emitted before reconcileStore's skip, so a store that found
-- nothing still says what it saw. Silence is not a diagnosis: it cannot distinguish "this store
-- scanned empty" from "nothing moved".
local function traceDiff(store, after, moveCount)
  if not (NS.State.debug and NS.DebugLog) then return end
  local D, key = NS.DebugLog, L.DiffGateKey(store)
  if moveCount > 0 then D.DebugForget(key) end
  D.DebugChanged(key, "Diff", "%s", L.DiffSummary(store, countKinds(after.bags),
    countKinds((after.stores or {})[store]), moveCount))
end

-- Diff one store between the two snapshots and record what moved. Returns the entries written and
-- the movements found (the gate's refusals included), and marks what they settle in `settled`.
local function reconcileStore(self, before, after, store, settled)
  local moves = L.Diff(storeView(before, store), storeView(after, store), store)
  traceDiff(store, after, #moves)
  -- Every movement found settles its item id (or the gold pair), recorded or refused (BL-11).
  for _, m in ipairs(moves) do
    if m.kind == C.Kind.MONEY then settled.money = true else settled.items[m.itemID] = true end
  end
  if #moves == 0 then return 0, 0 end
  local recorded, skipped, why = recordMoves(self, moves)
  if NS.State.debug and NS.Debug then
    -- The skips first, as one line for the pass, so a missing row's reason sits above the count.
    if why then NS.Debug("Skip", "%s: %s", tostring(store), table.concat(why, ", ")) end
    NS.Debug("Move", "%s", L.MoveSummary(store, recorded, skipped))
  end
  return recorded, #moves
end

-- The held baseline's two edges (debug-logging-§8, deferred work): one line when a one-sided change
-- starts a hold, one when a hold ends by settling. The third way a hold ends, the timeout, keeps its
-- own re-anchor line below, and a close or a stand-down that drops a hold says so on its own line.
-- A hold line with nothing after it is the evidence of a change that never balanced. The hold and
-- the lines that drop it name what is held (L.HeldSummary, modules/Ledger_Diagnose.lua).
local function traceHoldStart(held, after)
  if not (NS.State.debug and NS.Debug) then return end
  NS.Debug("Diff", "one-sided change held up to %ss: %s", L.SETTLE_TIMEOUT_SECONDS,
    L.HeldSummary(held, after))
end

local function traceHoldSettled(since, now, recorded)
  if not (NS.State.debug and NS.Debug) then return end
  NS.Debug("Diff", "held change settled after %ss, %s recorded", ("%.1f"):format(now - since), recorded)
end

-- The hold's own state: when it started, and the newest snapshot it was held against (a reference,
-- for the names in the lines that drop it; nothing in the capture reads it).
local function clearHold()
  L._settleSince, L._heldAfter = nil, nil
end

-- The suffix of a line that throws a hold away, "" with none. Only ever called behind the gate.
local function droppedHold()
  if L._settleSince == nil then return "" end
  if not (NS.State.lastSnapshot and L._heldAfter) then return ", held change dropped" end
  return ", held change dropped: " .. L.HeldSummary(NS.State.lastSnapshot, L._heldAfter)
end

-- Every item id any of the two snapshots' count maps names (the bags and every store).
local function snapshotIDs(a, b)
  local maps = { a.bags or {}, b.bags or {} }
  for _, snap in ipairs({ a, b }) do
    for _, map in pairs(snap.stores or {}) do maps[#maps + 1] = map end
  end
  return unionIDs(maps)
end

-- Item `id`'s count in one count map, 0 when the map or the id is absent.
local function countIn(map, id)
  return (map or {})[id] or 0
end

-- Snapshot `snap`'s count map for `store`, or nil.
local function storeMap(snap, store)
  return (snap.stores or {})[store]
end

-- Did item `id` change anywhere between the two snapshots?
local function idChanged(a, b, id)
  if countIn(a.bags, id) ~= countIn(b.bags, id) then return true end
  local stores = {}
  for store in pairs(a.stores or {}) do stores[store] = true end
  for store in pairs(b.stores or {}) do stores[store] = true end
  for store in pairs(stores) do
    if countIn(storeMap(a, store), id) ~= countIn(storeMap(b, store), id) then return true end
  end
  return false
end

-- `after`'s count maps, with each held id put back to `before`'s counts.
local function mergeHeld(before, after, heldIDs)
  local function merged(fromAfter, fromBefore)
    local out = {}
    for id, count in pairs(fromAfter or {}) do out[id] = count end
    for _, id in ipairs(heldIDs) do out[id] = (fromBefore or {})[id] end
    return out
  end
  local stores = {}
  for store, map in pairs(after.stores or {}) do
    stores[store] = merged(map, (before.stores or {})[store])
  end
  return merged(after.bags, before.bags), stores
end

-- The baseline the next pass diffs against, or nil when everything settled (BLS-1). An item id
-- settles when this pass found a movement of it (`settled.items[id]`) or it did not change; the gold
-- pair settles when a money movement was found or the purse did not change. Anything else is a half
-- still in flight, and keeps `before`'s counts while the rest advances to `after`. When nothing at
-- all settled, `before` itself is the held baseline, as it always was.
function L.HeldBaseline(before, after, settled)
  local heldIDs = {}
  for _, id in ipairs(snapshotIDs(before, after)) do
    if not settled.items[id] and idChanged(before, after, id) then heldIDs[#heldIDs + 1] = id end
  end
  local holdMoney = not settled.money and (before.money or 0) ~= (after.money or 0)
  if #heldIDs == 0 and not holdMoney then return nil end
  if not settled.money and next(settled.items) == nil then return before end
  local held = {}
  for k, v in pairs(after) do held[k] = v end
  held.bags, held.stores = mergeHeld(before, after, heldIDs)
  if holdMoney then held.money, held.storeMoney = before.money, before.storeMoney end
  return held
end

-- Advance the baseline, or hold it because a transaction is still in flight. `settled` names the
-- movements the pass found, recorded or not: a movement the capture gate refuses (the blacklist, a
-- quality threshold, an item too uncached to judge under one, an excluded store, a Track toggle) has
-- both halves, so nothing of it is in flight. Counting only what was RECORDED held such a pass as a
-- one-sided change for the whole settle window, which closed the simulator's gate for ~6 s on a
-- step that moved a blacklisted item (BL-11), and in a real visit re-diffed the refusal on every
-- event of that window to no end.
local function settleBaseline(self, before, after, settled, totalRecorded, now)
  local held = L.HeldBaseline(before, after, settled)
  if not held then
    -- Settled: every change belonged to a completed movement, or nothing is in flight.
    if L._settleSince then traceHoldSettled(L._settleSince, now, totalRecorded) end
    NS.State.lastSnapshot = after
    clearHold()
    return
  end
  -- A one-sided change: the other half may still be on its way from the server. HOLD the unsettled
  -- ids at the old baseline so the next pass can still see this half, and look again shortly.
  NS.State.lastSnapshot, L._heldAfter = held, after
  if not L._settleSince then
    traceHoldStart(held, after)
    L._settleSince = now
  end
  if now - L._settleSince >= L.SETTLE_TIMEOUT_SECONDS then
    -- It never balanced, so it was never a movement (an item looted into the bags while the bank
    -- happened to be open, say). Accept the new state as the baseline and stop waiting, otherwise
    -- a stale delta would sit there and eventually pair with something unrelated.
    NS.State.lastSnapshot = after
    clearHold()
    if NS.State.debug and NS.Debug then
      NS.Debug("Diff", "one-sided change never settled; baseline re-anchored: %s", L.HeldSummary(held, after))
    end
  else
    -- Arm the deadline for whatever is LEFT of the window, not a fixed retry interval: events
    -- drive the real re-checks, so with nothing in flight this fires exactly once. Re-arming on
    -- the remainder each time keeps the deadline alive across event-driven rescheduling, which
    -- cancels the pending timer.
    self:ScheduleReconcile(math.max(L.SETTLE_MIN_RECHECK_SECONDS,
      L.SETTLE_TIMEOUT_SECONDS - (now - L._settleSince)))
  end
end

-- Armed by data rather than by an open event, the guild bank has to disarm itself too, or it
-- would keep rescanning six 98-slot tabs on every bag update for the rest of the session. Only an
-- explicit false counts: nil means this build cannot tell, and a false negative must not disarm.
--
-- A close's own final pass lands here as well, because the frame is hidden by then. L:CloseContext
-- writes that visit's one line, so this one leaves it the held suffix in `closingHold` and stays
-- quiet; its own line is for a window that vanished without a close.
local closingHold   -- nil outside a close; during one, the held suffix the disarm found, or ""
local function disarmGuildBankIfGone(context)
  if not (context == C.Context.GUILD_BANK and NS.Compat.IsGuildBankVisible() == false) then return end
  if NS.State.debug and NS.Debug then
    if closingHold then
      closingHold = droppedHold()
    else
      NS.Debug("Store", "GUILD_BANK disarmed (window gone)%s", droppedHold())
    end
  end
  clearHold()
  NS.State.openContext, NS.State.lastSnapshot, L._unreadySince = nil, nil, nil
  -- Disarming here ends the session as surely as CloseContext does; the guild bank never gets a
  -- close event, so without this the session window would sit open after the frame vanished.
  fireSessionChanged(false, context)
end

-- ── Bank readiness (ruling R8, both clients) ────────────────────────────────────
--
-- A bank that is still loading must never be diffed. The client fills bank containers lazily: on
-- WoW Forever the character bank's tabs 2..9 are real bags socketed into the bank, and BagSync saw
-- tab slot counts read 0 at the moment of the open (docs/forever-quirks.md). A baseline taken then, or
-- a pass read then, turns the tab's arrival or its momentary absence into a one-sided change, and a
-- one-sided change that happens to meet a bag change of the same item reads as a deposit or a
-- withdrawal nobody made. Rows are append-only history, so the guard errs toward recording nothing.
--
-- PER CONTAINER. A bank container that reported slots on the last ready read and now reports 0 is
-- not ready. "Every bank id reads 0" is too weak: a partly loaded bank (tab 1 ready, the socketed
-- tabs still 0) passes it. The memory is kept per world (the live client, or one simulated world:
-- the seam answers a simulation's slot counts, and the two must never be judged against each other).
--
-- THE LIVE MEMORY OUTLIVES THE SESSION (BL-REV). The documented WoW Forever case is the FIRST open
-- after a login or a /reload, so a memory that died with the Lua state guarded every visit but that
-- one. The live world's shape is kept in SavedVariables, db.global.bankShape[<record key>] (per
-- character: the character bank is the character's), written on every ready read. A simulated
-- world's stays runtime-only. Only a character's first visit ever, with no stored shape, takes its
-- baseline as it finds it.
--
-- NOT READY. At the open, no baseline is taken; mid-visit, the held baseline stays. A re-read comes
-- from the cue events (BAG_UPDATE_DELAYED, BAG_CONTAINER_UPDATE, BANK_TABS_CHANGED,
-- PLAYERBANKSLOTS_CHANGED), and a deadline pass is armed for L.READY_TIMEOUT_SECONDS. A read still
-- not ready at the deadline is the bank's new shape (on WoW Forever a player can take an empty bag
-- out of a tab), so it is accepted as a fresh baseline and never diffed.
L.READY_TIMEOUT_SECONDS = 6

local LIVE = {}
local shapes = setmetatable({}, { __mode = "k" })

-- The world the slot counts come from: a running simulation's world table, else the live client.
local function shapeKey()
  local sim, world = NS.Sim, NS.SimHost and NS.SimHost.world
  if world and sim and sim.IsActive and sim:IsActive() then return world end
  return LIVE
end

-- The live world's stored shape, db.global.bankShape[<record key>], created on first use. Nil
-- before the database exists or without a record key; the live memory is then runtime-only.
local function storedShape(create)
  local g = NS.db and NS.db.global
  local key = type(g) == "table" and NS.Util and NS.Util.PlayerKey and NS.Util.PlayerKey()
  if not key then return nil end
  local all = g.bankShape
  if type(all) ~= "table" then
    if not create then return nil end
    all = {}
    g.bankShape = all
  end
  local memory = all[key]
  if type(memory) ~= "table" and create then
    memory = {}
    all[key] = memory
  end
  return memory
end

--- The remembered bank shape of the current world, { [bagID] = slots } from the last ready read.
--- The live world's is the stored one (it survives a reload); a simulated world's is runtime-only.
function L:ShapeMemory()
  local key = shapeKey()
  if key == LIVE then
    local stored = storedShape(true)
    if stored then return stored end
  end
  local memory = shapes[key]
  if not memory then
    memory = {}
    shapes[key] = memory
  end
  return memory
end

--- Forgets the current world's remembered bank shape and any wait in progress (the test fixture's
--- reset; a new world has no history).
function L:ForgetBankShape()
  local key = shapeKey()
  shapes[key] = nil
  if key == LIVE and storedShape(false) then NS.db.global.bankShape[NS.Util.PlayerKey()] = nil end
  L._unreadySince = nil
end

local function rememberShape(snap)
  local memory = L:ShapeMemory()
  for bagID, slots in pairs(snap.shape or {}) do memory[bagID] = slots end
end

local function traceUnready(missing)
  if not (NS.State.debug and NS.Debug) then return end
  local ids = {}
  for i, id in ipairs(missing) do ids[i] = tostring(id) end
  NS.Debug("Store", "bank not ready: containers %s read 0 slots; waiting up to %ss",
    table.concat(ids, ", "), tostring(L.READY_TIMEOUT_SECONDS))
end

local function traceReadyEnd(line, waited)
  if NS.State.debug and NS.Debug then NS.Debug("Store", line, ("%.1f"):format(waited)) end
end

-- Arm the deadline pass for what is left of the wait. Only with a timer library: a headless
-- ScheduleReconcile reconciles inline, which here would only re-read the same unready bank.
local function armReadyDeadline(self, waited)
  local addon = NS.addon
  if not (addon and addon.ScheduleTimer) then return end
  self:ScheduleReconcile(math.max(L.SETTLE_MIN_RECHECK_SECONDS, L.READY_TIMEOUT_SECONDS - waited))
end

--- Judges a fresh snapshot. Answers "ready" (remembered as the bank's shape), "wait" (not ready:
--- take no baseline, keep the held one) or "reanchor" (not ready past the deadline: accept it as
--- the bank's new shape and the new baseline, with no diff).
function L:CheckReady(snap, now)
  -- The judgment is LibKa0s-Compat-1.0's UnreadyBankContainers (LibKa0s#101): the sorted ids of the
  -- snapshot that read 0 after reporting slots in the memory. No purchased-tab count is passed, so a
  -- first visit (no memory) takes its read as it finds it.
  local missing = NS.Compat.UnreadyBankContainers(snap.shape or {}, self:ShapeMemory())
  local since = L._unreadySince
  if not missing then
    if since then traceReadyEnd("bank ready after %ss", now - since) end
    L._unreadySince = nil
    rememberShape(snap)
    return "ready"
  end
  if not since then
    traceUnready(missing)
    since = now
    L._unreadySince = now
  end
  if now - since >= L.READY_TIMEOUT_SECONDS then
    traceReadyEnd("bank still not ready after %ss; its shape is accepted and re-anchored", now - since)
    L._unreadySince = nil
    rememberShape(snap)
    return "reanchor"
  end
  armReadyDeadline(self, now - since)
  return "wait"
end

local function clock() return (GetTime and GetTime()) or 0 end

function L:Reconcile()
  local context = NS.State.openContext
  if not context then return 0 end
  local before = NS.State.lastSnapshot
  local after = self:Snapshot(context)
  local verdict = self:CheckReady(after, clock())
  if verdict == "wait" then return 0 end
  if not before or verdict == "reanchor" then
    clearHold()
    NS.State.lastSnapshot = after
    return 0
  end

  local totalRecorded, settled = 0, { items = {}, money = false }
  for _, store in ipairs(after.readable) do
    totalRecorded = totalRecorded + reconcileStore(self, before, after, store, settled)
  end

  settleBaseline(self, before, after, settled, totalRecorded, clock())
  -- After the settle logic: the disarm clears the baseline the settle just wrote.
  disarmGuildBankIfGone(context)
  return totalRecorded
end

-- Coalesce change events into ONE reconcile pass per user action.
--
-- A single deposit reports itself through more than one event, and they do not arrive together: the
-- bags update on `BAG_UPDATE_DELAYED` while the warband tabs update on their own beat a moment
-- later. Reconciling per event therefore splits one movement across two passes — the first sees
-- bags −1 with the store unchanged, the second sees store +1 with the bags unchanged, and the
-- "both sides must change" rule correctly rejects both halves. The movement vanishes.
--
-- Debouncing lines the passes up with user actions instead of with events, which is the unit the
-- rule is actually about. It also collapses the several full container scans one action used to
-- trigger into one. (Blizzard does exactly this themselves: `BAG_UPDATE_DELAYED` is a debounced
-- `BAG_UPDATE`.) Two genuinely separate actions stay separate, because they are further apart than
-- the window — which is what keeps "looted, then deposited later" from pairing up into a phantom row.
L.DEBOUNCE_SECONDS = 0.35

function L:ScheduleReconcile(delay)
  if not NS.State.openContext then return end
  local addon = NS.addon
  -- No timer library (a headless run): reconcile inline rather than silently drop the change.
  if not (addon and addon.ScheduleTimer) then return self:Reconcile() end
  self:CancelPendingReconcile()
  L._pendingTimer = addon:ScheduleTimer(function()
    L._pendingTimer = nil
    L:Reconcile()
  end, delay or L.DEBOUNCE_SECONDS)
end

--- The stand-down's uniform name for "drop the handle you are holding" (core/BankLedger.lua).
--- Every module that debounces answers to it, so the teardown walks a list of module names rather
--- than a list of per-module spellings that goes stale on the next debounce added.
function L:CancelPending() return self:CancelPendingReconcile() end

function L:CancelPendingReconcile()
  local addon = NS.addon
  if L._pendingTimer and addon and addon.CancelTimer then
    addon:CancelTimer(L._pendingTimer)
  end
  L._pendingTimer = nil
end

-- Notice the guild bank OPENING and CLOSING.
--
-- Every other frame announces its own close and `CloseContext` runs off that event. The guild bank
-- announces nothing: `GUILDBANKFRAME_CLOSED` registers without complaint and never fires on 12.0.7,
-- exactly like its `_OPENED` sibling, so neither name is registered any more (they only inflated
-- `/bl debug scan`). The `IsGuildBankVisible()` check in `disarmGuildBankIfGone`,
-- which `Reconcile` calls on every pass, is not a
-- substitute, because closing the window changes no container and moves no money — so no event
-- fires, no reconcile pass runs, and the context stays armed until some unrelated bag update happens
-- along. That check is the backstop for a frame that vanished without hiding; this is the close.
--
-- The frame's own `OnShow`/`OnHide` are the notices the client does give, and they are the guild
-- bank's ONLY open and close — the whole of what this addon knows about a guild bank visit. `OnShow`
-- is the open the dead `GUILDBANKFRAME_OPENED` was supposed to be: it fires when the player is
-- demonstrably looking at the vault, which tab data arriving does NOT establish (see
-- `L:OnGuildBankData` and issue #12).
--
-- `GuildBankFrame` lives in Blizzard_GuildBankUI, loaded on demand, so the hooks go on the first
-- time the guild bank is actually in play rather than at load — and once only, because a hook
-- cannot be removed and this runs from several places. Hooking a plain non-secure frame taints
-- nothing.
function L:HookGuildBankFrame()
  if L._guildHooked then return true end
  local frame = GuildBankFrame
  if not (frame and type(frame.HookScript) == "function") then return false end
  L._guildHooked = true
  -- THE ONE SANCTIONED GATE (slash-commands-§7). `HookScript` has no un-hook, so these two bodies
  -- cannot be taken off the frame on a stand-down the way every registration above can — the only
  -- move available is for each to check the latch and return. That carve-out exists because the API
  -- is one-way, and it MUST NOT be generalized to anything that has a real unregister.
  -- Past the gate each hook only delivers its pseudo-event; what a guild-bank show or hide MEANS is
  -- the GUILDBANK_FRAME_SHOWN / GUILDBANK_FRAME_HIDDEN entry of L.HANDLERS, below.
  frame:HookScript("OnShow", function()
    if NS.IsStoodDown and NS.IsStoodDown() then return end
    L:Dispatch("GUILDBANK_FRAME_SHOWN")
  end)
  frame:HookScript("OnHide", function()
    if NS.IsStoodDown and NS.IsStoodDown() then return end
    L:Dispatch("GUILDBANK_FRAME_HIDDEN")
  end)
  if NS.State.debug and NS.Debug then NS.Debug("Store", "GUILD_BANK frame hooks installed") end
  return true
end

-- Blizzard_GuildBankUI landing is the earliest moment `GuildBankFrame` exists to be hooked at all.
-- It is load-on-demand, so on a fresh session there is no frame until the player opens a guild bank
-- for the first time — and that first open is precisely the one whose `OnShow` would otherwise be
-- missed. `ADDON_LOADED` fires for every addon, hence the name test and the already-hooked
-- short-circuit ahead of any work.
L.GUILD_BANK_UI = "Blizzard_GuildBankUI"

function L:OnAddonLoaded(name)
  if L._guildHooked or name ~= L.GUILD_BANK_UI then return false end
  return self:HookGuildBankFrame()
end

-- The open line. The baseline counts go in it, per store: a store that scans as empty here can never
-- produce a movement, so that shows up immediately rather than as unexplained silence later. A
-- character bank this banker does not let the player view, and a baseline deferred because the bank
-- is still loading, each say so on their own line.
local function traceOpen(self, context, snap, ready)
  local parts = {}
  for _, store in ipairs(snap.readable) do
    parts[#parts + 1] = ("%s %s"):format(store, countKinds(snap.stores[store]))
  end
  NS.Debug("Store", "%s opened (baseline: bags %s kinds; stores %s)",
    tostring(context), countKinds(snap.bags), table.concat(parts, ", "))
  if #snap.readable < #self:StoresFor(context) then
    NS.Debug("Store", "BANK not viewable at this banker (CanViewBank(Character) false): not read")
  end
  if not ready then NS.Debug("Store", "%s baseline deferred until the bank is ready", tostring(context)) end
end

function L:OpenContext(context)
  NS.State.openContext = context
  clearHold()
  L._unreadySince, closingHold = nil, nil
  -- Each visit's first pass writes its [Diff] line: the gate starts fresh for this context's stores.
  -- Behind the debug check, because each key is a string; turning logging on re-arms every gate.
  if NS.State.debug then
    for _, store in ipairs(self:StoresFor(context)) do NS.DebugLog.DebugForget(L.DiffGateKey(store)) end
  end
  -- The guild bank only holds data for tabs that have been queried, so ask for all of them up
  -- front. The replies arrive asynchronously on GUILDBANKBAGSLOTS_CHANGED and reconcile normally.
  if context == C.Context.GUILD_BANK then
    self:QueryGuildBankTabs()
    self:HookGuildBankFrame()
  end
  local snap = self:Snapshot(context)
  -- A bank still loading gives no baseline (L:CheckReady): the first ready pass takes it instead.
  local ready = self:CheckReady(snap, clock()) ~= "wait"
  NS.State.lastSnapshot = ready and snap or nil
  if NS.State.debug and NS.Debug then traceOpen(self, context, snap, ready) end
  fireSessionChanged(true, context)
end

-- Guild bank data arrived. Primarily a cue to re-diff; only marginally a cue to arm.
--
-- Data arriving is NOT proof the player is at a guild bank, which is what this handler used to
-- assume. The server pushes tab contents on login and reload sync, and again whenever ANOTHER guild
-- member moves something — neither of which involves the player being anywhere near a bank. Arming
-- on that alone opened a banking session in the middle of a field, and the session could not end:
-- with Blizzard_GuildBankUI unloaded there is no frame, `IsGuildBankVisible()` answers nil ("cannot
-- tell") rather than false, and `disarmGuildBankIfGone` rightly declines to disarm on nil. So it sat
-- armed, rescanning eight 98-slot tabs on every bag update, until an unrelated frame took the
-- context off it (issue #12).
--
-- The frame SHOWING is the open signal instead — see `L:HookGuildBankFrame`. What is left here:
--
--   * install the hooks if the frame has come into existence since the last event (idempotent, and
--     the cheapest place to notice a load-on-demand UI that `ADDON_LOADED` somehow missed);
--   * arm ONLY on an explicitly visible window, as a backstop for a build whose `OnShow` never
--     fires. Three-valued visibility does the work: nil can never satisfy `== true`;
--   * reconcile, which is the part that must not be weakened. Tab contents arriving mid-visit is
--     still the only way the guild side of a deposit is ever seen (`ScheduleReconcile` is a no-op
--     when nothing is armed).
function L:OnGuildBankData()
  self:HookGuildBankFrame()
  -- Never steal the context from a bank frame that is already open; that one has its own events.
  if not NS.State.openContext and NS.Compat.IsGuildBankVisible() == true then
    self:OpenContext(C.Context.GUILD_BANK)
  end
  self:ScheduleReconcile()
end

function L:CloseContext()
  local context = NS.State.openContext
  if not context then return end
  -- Run the pending pass NOW rather than waiting out the debounce: the frame is closing and the
  -- last action's second half may still be in flight.
  self:CancelPendingReconcile()
  closingHold = ""
  self:Reconcile()
  local heldByPass = closingHold
  closingHold = nil
  -- A final pass that found the bank not ready, or a hold, armed a deadline for a context that is
  -- ending here: drop it rather than leave a pass that would only find nothing open.
  self:CancelPendingReconcile()
  -- Read after the final pass: a hold still open here is a one-sided change the close throws away,
  -- and the hold line before it would otherwise have no end in the log.
  -- At the guild bank that pass has already disarmed, and kept what it found for this line.
  if NS.State.debug and NS.Debug then
    NS.Debug("Store", "%s closed%s", context, heldByPass ~= "" and heldByPass or droppedHold())
  end
  clearHold()
  NS.State.openContext, NS.State.lastSnapshot, L._unreadySince = nil, nil, nil
  fireSessionChanged(false, context)
end

--- The stand-down's teardown of the capture context (core/BankLedger.lua, NS.StandDown step 3b).
---
--- Clears the open context, its baseline snapshot and the settle window, cancels the pending pass,
--- and ends the banking session when one was open. It is the only path besides `CloseContext` and
--- `disarmGuildBankIfGone` that clears these fields, and the only one that needs no event: both of
--- the others are reached from events the stand-down has just unregistered, so without this the
--- context would outlive the switch and the stand-up would diff against a pre-disable baseline.
---
--- There is deliberately NO Reconcile here, unlike `CloseContext`: whatever is in flight at the
--- moment of disabling belongs to a period the player asked not to have captured.
function L:DropContext()
  local context = NS.State.openContext
  self:CancelPendingReconcile()
  if context and NS.State.debug and NS.Debug then
    NS.Debug("Store", "%s dropped (stand-down)%s", context, droppedHold())
  end
  clearHold()
  NS.State.openContext, NS.State.lastSnapshot, L._unreadySince = nil, nil, nil
  if context then fireSessionChanged(false, context) end
end

-- ── The capture dispatch table ──────────────────────────────────────────────────
--
-- Every capture signal this module acts on is ONE row here, and every one of them is delivered
-- through ONE entry point, L:Dispatch (BankLedger#24). The client's events reach it through the
-- registrations L:Enable makes; the guild bank's open and close reach it through the frame hooks.
-- A simulator delivers through the same call, so a signal handled anywhere else is a signal no
-- simulator can reproduce.
--
-- HOST-INTERNAL PSEUDO-EVENTS. `GUILDBANK_FRAME_SHOWN` and `GUILDBANK_FRAME_HIDDEN` are names this
-- addon made up for GuildBankFrame's OnShow and OnHide. The client never fires them and they are
-- NEVER registered with it (L:Enable skips L.PSEUDO_EVENTS, so they never reach `/bl debug scan`):
-- only the hooks in L:HookGuildBankFrame and the simulator dispatch them.
L.PSEUDO_EVENTS = { GUILDBANK_FRAME_SHOWN = true, GUILDBANK_FRAME_HIDDEN = true }

-- Debounced, not immediate: one user action fires several change events, and the halves of a
-- single movement do not all arrive on the same one.
local function reconcileSoon() L:ScheduleReconcile() end
local function openBankFrame() L:OpenContext(C.Context.BANK_FRAME) end
local function closeContext() L:CloseContext() end

-- Ordered rows, so the client registrations (and the `/bl debug scan` list they feed) keep a fixed
-- order; L.HANDLERS and L.CLIENT_EVENTS are both derived from this one list.
local CAPTURE = {
  -- Which FRAME an open-event belongs to. There is deliberately no event for the warband tabs,
  -- because the game fires none — they ride inside BANK_FRAME (see L.CONTEXT_STORES) — and none for
  -- the guild bank, whose open and close are GuildBankFrame's OnShow/OnHide (the pseudo-events).
  { "BANKFRAME_OPENED", openBankFrame },
  { "BANKFRAME_CLOSED", closeContext },
  -- Events that mean "something in an open container changed". Each is a cue to re-diff, never a
  -- movement in itself.
  { "BAG_UPDATE_DELAYED", reconcileSoon },
  { "PLAYERBANKSLOTS_CHANGED", reconcileSoon },
  -- The bank's containers themselves changing: a tab loading, a bag socketed into a WoW Forever bank
  -- tab, a tab bought. Neither need come with a BAG_UPDATE for the container (BagSync re-reads on
  -- both, docs/forever-quirks.md), and both are what lets a bank that was not ready be read again (R8).
  { "BAG_CONTAINER_UPDATE", reconcileSoon },
  { "BANK_TABS_CHANGED", reconcileSoon },
  { "PLAYER_MONEY", reconcileSoon },
  -- Guild bank data. Handled separately because it may still arm the guild-bank context as well as
  -- reconciling it — see L:OnGuildBankData.
  { "GUILDBANKBAGSLOTS_CHANGED", function() L:OnGuildBankData() end },
  -- The load-on-demand guild-bank UI landing, which is when GuildBankFrame can first be hooked.
  { "ADDON_LOADED", function(name) L:OnAddonLoaded(name) end },
  -- The guild bank OPENING (pseudo-event, from the OnShow hook).
  { "GUILDBANK_FRAME_SHOWN", function()
    -- Never steal the context from a frame that is already open; that one has its own events. The
    -- refusal is traced, because a guild visit made with the bank frame still armed records nothing
    -- on the guild side, and the guard is the answer to "my guild deposit is missing".
    local open = NS.State.openContext
    if not open then return L:OpenContext(C.Context.GUILD_BANK) end
    if open ~= C.Context.GUILD_BANK and NS.State.debug and NS.Debug then
      NS.Debug("Store", "GUILD_BANK shown while %s is open: context kept", tostring(open))
    end
  end },
  -- The guild bank CLOSING (pseudo-event, from the OnHide hook). Only ever ends the GUILD BANK's own
  -- session. The guild frame also hides whenever it is simply not the window on screen, and closing
  -- the character bank's context on that basis would throw away a baseline that is still in use.
  { "GUILDBANK_FRAME_HIDDEN", function()
    if NS.State.openContext == C.Context.GUILD_BANK then L:CloseContext() end
  end },
}

L.HANDLERS, L.CLIENT_EVENTS = {}, {}
for _, row in ipairs(CAPTURE) do
  L.HANDLERS[row[1]] = row[2]
  if not L.PSEUDO_EVENTS[row[1]] then L.CLIENT_EVENTS[#L.CLIENT_EVENTS + 1] = row[1] end
end

-- The storage-frame edges a REAL client raises while a simulation runs, which end it (reason `bank`).
-- Real change events (BAG_UPDATE_DELAYED, PLAYER_MONEY, GUILDBANKBAGSLOTS_CHANGED) are not here: with
-- a simulated frame open they only cue a re-diff of the simulated world.
L.SIM_STOP_EVENTS = {
  BANKFRAME_OPENED = true, BANKFRAME_CLOSED = true,
  GUILDBANK_FRAME_SHOWN = true, GUILDBANK_FRAME_HIDDEN = true,
}

-- The one deliver. Answers 0 when the module is not enabled (stood down, or not yet up) or the event
-- has no handler, and otherwise runs that event's one handler and answers 1. AceEvent gives one
-- handler per event per target, so this is a single lookup, never a fan-out.
function L:Dispatch(event, ...)
  if not self._enabled then return 0 end
  local handler = self.HANDLERS[event]
  if not handler then return 0 end
  -- A real storage frame opening or closing (one the simulator did not deliver) stops a running
  -- simulation HERE, before the handler runs, so the real open snapshots the real world
  -- (modules/Sim.lua, BankLedger#24).
  local sim = NS.Sim
  if self.SIM_STOP_EVENTS[event] and sim and sim:IsActive() and not sim:IsDelivering() then
    sim:Stop("bank")
  end
  handler(...)
  return 1
end

-- Every registration below is isolated, through NS.RegisterEventSafely (core/CoreSetup.lua).
--
-- Blizzard retires events between expansions, and on modern retail `RegisterEvent` **raises** on an
-- unknown name rather than ignoring it. A bare `RegisterEvent` loop therefore
-- turns one stale name into a silent catastrophe: the loop aborts and every remaining event goes
-- unregistered, leaving the addon deaf with no visible error unless the player has script errors
-- switched on. That is exactly how this addon shipped able to see `BANKFRAME_OPENED` and nothing
-- else. Isolating each registration means a name this build lacks is recorded (NS.EventRecord, read
-- back by `/bl debug scan`) and skipped while every other event still binds. The record is NOT
-- reset here: NS.StandUp registers the addon's own three names before this Enable runs, and
-- NS.StandDown is what empties it.

function L:Enable()
  if self._enabled then return end
  self._enabled = true
  self:RefreshUpvalues()

  local addon = NS.addon
  local register = NS.RegisterEventSafely
  -- Every CLIENT event in the capture table, each through L:Dispatch; the two pseudo-events are not
  -- in L.CLIENT_EVENTS and are never registered. ADDON_LOADED is among them: the guild bank's open
  -- signal is its frame's OnShow, and the frame arrives with a load-on-demand addon, so the hook is
  -- tried now — the UI may already be loaded, on a /reload with the vault open — and again when it
  -- lands later.
  for _, event in ipairs(L.CLIENT_EVENTS) do
    register(addon, event, function(e, ...) L:Dispatch(e, ...) end)
  end
  self:HookGuildBankFrame()

  -- Re-cache the hot-path upvalues whenever a setting changes. Registered on this module's OWN
  -- AceEvent target, never the shared bus-as-self, so it can't clobber another consumer of the same
  -- message (architecture-§4).
  L.__ev = NS.NewBusTarget()
  if L.__ev then
    L.__ev:RegisterMessage(NS.MSG.SETTINGS_CHANGED, function() L:RefreshUpvalues() end)
  end
end
