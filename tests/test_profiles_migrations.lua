-- tests/test_profiles_migrations.lua — the SavedVariables ladder's steps v3 to v9 (docs/schema.md).
--
-- Each case builds the store an older build left, runs NS:RunMigrations (or one step) over it, and
-- reads what the player's values became: the v3 lift into the Default profile, the v4 return of the
-- retention window to db.global (owner decision D6), the v5 per-tab saved views, the v6 font move, the
-- v7 row tint, the v8 retired setting and the v9 window. Peeled out of tests/test_profiles.lua on the
-- seam its watch-list row named (BL-62), so the four small helpers below are that suite's own copies.

local T = _G.BL_TEST
local NS = T.NS
local mocks = T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local AceDB = mocks.__libs["AceDB-3.0"]

local function muted(fn)
  local saved = mocks.DEFAULT_CHAT_FRAME.AddMessage
  mocks.DEFAULT_CHAT_FRAME.AddMessage = function() end
  local ok, err = pcall(fn)
  mocks.DEFAULT_CHAT_FRAME.AddMessage = saved
  if not ok then error(err, 0) end
end

--- Every debug line `fn` writes, with logging on for it alone and chat muted.
local function debugLines(fn)
  local savedDebug = NS.State.debug
  NS.State.debug = true
  NS.DebugLog:Clear()
  local ok, err = pcall(muted, fn)
  local out = {}
  for _, line in ipairs(NS.DebugLog.buffer) do out[#out + 1] = line end
  NS.DebugLog:Clear()
  NS.State.debug = savedDebug
  if not ok then error(err, 0) end
  return out
end

local function withTag(lines, tag)
  local out = {}
  for _, line in ipairs(lines) do
    if line:find(tag, 1, true) then out[#out + 1] = line end
  end
  return out
end

--- A pre-v3 SavedVariables root: the shape every install had through schema v2, with the settings,
--- both filter lists and the saved view under `global` beside the ledger.
local function legacyStore()
  return {
    global = {
      schemaVersion = 2,
      ledger = {
        { ts = 1, char = "A-R", kind = "ITEM", direction = "DEPOSIT", store = "BANK",
          itemID = 2589, itemName = "Linen Cloth", quantity = 10 },
      },
      minimap = { hide = true, minimapPos = 200 },
      settings = { qualityThreshold = 3, trackMoney = false, window = { point = "TOP", x = 1, y = 2 } },
      blacklist = { [2589] = true },
      whitelist = { [4306] = true },
      savedView = { groupBy = "store" },
    },
  }
end

--- One recorded movement at `ts`, for the fixtures below.
local function recentEntryAt(ts)
  return { ts = ts, char = "A-R", kind = "ITEM", direction = "DEPOSIT", store = "BANK",
    itemID = 2589, itemName = "Linen Cloth", quantity = 1 }
end

--- Run `fn` with NS.db swapped for a fresh db built over `sv`, the way NS:InitDB builds it, and put
--- the suite's own db back afterwards whatever happens.
local function withDb(sv, fn)
  local saved = NS.db
  NS.db = AceDB:New(sv, NS.defaults, true)
  local ok, err = pcall(fn, NS.db)
  NS.db = saved
  if not ok then error(err, 0) end
end

-- ── the v3 lift (savedvariables-§1) ─────────────────────────────────────────────────────────

test("Migrate v3: every stored setting, both lists and the saved view land in the Default profile, and leave db.global", function()
  -- red under: a missing step (settings stay in global and the profile reads defaults), a step that
  -- copies without clearing, or one that lifts into the wrong profile.
  local sv = legacyStore()
  withDb(sv, function(db)
    NS:RunMigrations()
    assertEqual(db.global.schemaVersion, NS.SCHEMA_VERSION, "stamped current")
    local p = sv.profiles.Default
    assertTrue(type(p) == "table", "the Default profile was not created")
    assertEqual(p.settings.qualityThreshold, 3, "a stored setting did not move")
    assertEqual(p.settings.trackMoney, false, "a stored false did not move")
    assertEqual(p.settings.window.point, "TOP", "a stored geometry table did not move")
    assertEqual(p.blacklist[2589], true, "the blacklist did not move")
    assertEqual(p.whitelist[4306], true, "the whitelist did not move")
    -- The lifted view then takes v5 into both tabs' slots (the v5 cases below).
    assertEqual(p.savedViews.History.groupBy, "store", "the saved view did not move")
    assertEqual(p.savedViews.Insights.groupBy, "store", "the saved view did not reach Insights")
    for _, key in ipairs({ "blacklist", "whitelist", "savedView" }) do
      assertEqual(rawget(db.global, key), nil, key .. " was left in db.global")
    end
    for _, key in ipairs({ "qualityThreshold", "trackMoney", "window" }) do
      assertEqual(rawget(db.global.settings, key), nil, "settings." .. key .. " was left in db.global")
    end
  end)
end)

test("Migrate v3: the retention window stays in db.global and is not lifted (D6)", function()
  -- A v2 store keeps its retention choice under global.settings; the lift leaves it there.
  -- red under: the step lifting every settings key, retentionDays included, into the profile.
  local sv = legacyStore()
  sv.global.settings.retentionDays = 7
  withDb(sv, function(db)
    NS:RunMigrations()
    assertEqual(rawget(db.global.settings, "retentionDays"), 7, "the player's window left db.global")
    assertEqual(rawget(sv.profiles.Default.settings, "retentionDays"), nil,
      "the window was lifted into the Default profile")
    assertEqual(NS.Schema:Get("settings.retentionDays"), 7, "the row does not read the kept value")
    assertEqual(sv.profiles.Default.settings.qualityThreshold, 3, "the other settings did not move")
  end)
end)

test("Migrate v3: the recorded ledger and LibDBIcon's table are not touched", function()
  -- red under: a step that lifts more than the four profile keys.
  local sv = legacyStore()
  withDb(sv, function(db)
    NS:RunMigrations()
    assertEqual(#db.global.ledger, 1, "the ledger moved or was emptied")
    assertEqual(db.global.ledger[1].itemName, "Linen Cloth", "a ledger entry was rewritten")
    assertEqual(db.global.minimap.hide, true, "the minimap table was touched")
    assertEqual(db.global.minimap.minimapPos, 200, "the minimap angle was touched")
    assertEqual(sv.profiles.Default.ledger, nil, "the ledger was copied into the profile")
  end)
end)

test("Migrate v3: reads resolve against the lifted profile, and unset rows read their defaults", function()
  -- The runner runs before anything reads db.profile (savedvariables-§1), so the lazily built
  -- profile is built OVER the lifted values: the player's choices win, the rest are defaults.
  -- red under: a lift that runs after the first db.profile read and is overwritten, or a profile
  -- that reads nil for a row the legacy store never stored.
  withDb(legacyStore(), function()
    NS:RunMigrations()
    assertEqual(NS.Schema:Get("settings.qualityThreshold"), 3, "the lifted value is not what reads")
    assertEqual(NS.Schema:Get("settings.trackMoney"), false, "a lifted false reads as the default")
    assertEqual(NS.Schema:Get("settings.trackItems"), true, "an unstored row does not read its default")
    assertEqual(NS.Filters:Count(NS.Filters:Blacklist()), 1, "the lifted blacklist is not what reads")
  end)
end)

test("Migrate v3: idempotent — a second run moves nothing and changes nothing", function()
  -- red under: a step that re-lifts, or one that clears the profile when global is empty.
  local sv = legacyStore()
  withDb(sv, function(db)
    NS:RunMigrations()
    local again = NS.MIGRATIONS[3](db.global, db)
    NS:RunMigrations()
    assertEqual(again, 0, "the second pass moved something")
    assertEqual(sv.profiles.Default.settings.qualityThreshold, 3, "the second pass changed a value")
    assertEqual(sv.profiles.Default.blacklist[2589], true, "the second pass dropped the list")
    assertEqual(db.global.schemaVersion, NS.SCHEMA_VERSION)
  end)
end)

test("Migrate v3: a store with nothing to lift is stamped and gains no profile keys", function()
  -- A v2 install that never changed a setting: AceDB's logout strip left no `settings` at all.
  -- red under: a step that fabricates a profile table or raises on the absent keys.
  local sv = { global = { schemaVersion = 2, ledger = {} } }
  withDb(sv, function(db)
    local n = NS.MIGRATIONS[3](db.global, db)
    assertEqual(n, 0, "rows were counted where nothing moved")
    assertEqual(sv.profiles.Default, nil, "a Default profile was fabricated with nothing in it")
  end)
end)

test("Migrate v3: the [Migrate] line counts each value it moved", function()
  -- Three settings, two lists and a view: six rows. v4 finds nothing to move on this store; v5
  -- splits the lifted view into the two tabs' slots, one more row.
  -- red under: a step that returns 0, or counts the keys rather than the values.
  local lines
  withDb(legacyStore(), function()
    lines = withTag(debugLines(function() NS:RunMigrations() end), "[Migrate]")
  end)
  assertEqual(#lines, 1, "one migration line")
  assertTrue(lines[1]:find("v2 -> v9, 7 rows touched", 1, true) ~= nil, tostring(lines[1]))
end)

-- ── the v4 step: the retention window back to db.global (owner decision D6) ─────────────────────

--- A store a pre-D6 build of v3 wrote: stamped 3, the settings in profiles, and the retention window
--- lifted with them, into Default and into a second profile the player made afterwards.
local function preD6Store()
  return {
    global = { schemaVersion = 3, ledger = { recentEntryAt(1) } },
    profiles = {
      Default = { settings = { qualityThreshold = 3, retentionDays = 7 } },
      Alt = { settings = { retentionDays = 0 } },
    },
  }
end

test("Migrate v4: a profile's retention window goes back to db.global, the Default profile's value winning", function()
  -- red under: a missing v4 (the window stays per profile and the row reads 90), a step that picks
  -- Alt's value over Default's, or one that copies without clearing the profiles, or one that
  -- counts a key's PRESENCE in db.global as the player's choice (savedvariables-§1): real AceDB
  -- copyDefaults rawsets the declared 90 into db.global.settings on first access, before v4 runs,
  -- and the mock keeps scalar defaults behind __index, so the fixture writes that backfill itself.
  -- A presence-only step would let the backfilled 90 win and silently undo a player's Always (0).
  local sv = preD6Store()
  sv.global.settings = { retentionDays = 90 }
  withDb(sv, function(db)
    local n = NS.MIGRATIONS[4](db.global, db)
    db.global.schemaVersion = 4
    assertEqual(n, 2, "one row per profile value removed")
    assertEqual(rawget(db.global.settings, "retentionDays"), 7, "the Default profile's window did not win")
    assertEqual(rawget(sv.profiles.Default.settings, "retentionDays"), nil, "Default still holds a window")
    assertEqual(rawget(sv.profiles.Alt.settings, "retentionDays"), nil, "Alt still holds a window")
    assertEqual(sv.profiles.Default.settings.qualityThreshold, 3, "another setting was touched")
    assertEqual(#db.global.ledger, 1, "the ledger was touched")
    assertEqual(NS.Schema:Get("settings.retentionDays"), 7, "the row does not read the moved value")
  end)
end)

test("Migrate v4: idempotent — a second run moves nothing, and the runner stamps past v4", function()
  -- red under: a step that re-reads a cleared key, or one that resets global on an empty pass.
  local sv = preD6Store()
  withDb(sv, function(db)
    NS:RunMigrations()
    assertEqual(db.global.schemaVersion, NS.SCHEMA_VERSION, "stamped current")
    local again = NS.MIGRATIONS[4](db.global, db)
    assertEqual(again, 0, "the second pass moved something")
    assertEqual(rawget(db.global.settings, "retentionDays"), 7, "the second pass changed the window")
  end)
end)

test("Migrate v4: a 30 in db.global is that build's default, not a player's choice", function()
  -- The declared default is 90 now (BL-01), but the build v4 repairs declared 30.
  -- red under: v4 comparing against the live default alone, which would keep the 30 over the 7.
  local sv = preD6Store()
  sv.global.settings = { retentionDays = 30 }
  withDb(sv, function(db)
    NS.MIGRATIONS[4](db.global, db)
    assertEqual(rawget(db.global.settings, "retentionDays"), 7, "the old default beat the Default profile's window")
  end)
end)

test("Migrate v4: a player choice already in db.global is kept over a profile's copy", function()
  -- Global holds a value off the declared default, so the player chose it there; a profile's copy
  -- is cleared, not promoted.
  -- red under: a step that lets the first profile's value overwrite global unconditionally.
  local sv = preD6Store()
  sv.global.settings = { retentionDays = 60 }
  withDb(sv, function(db)
    NS.MIGRATIONS[4](db.global, db)
    assertEqual(rawget(db.global.settings, "retentionDays"), 60, "global's own choice was overwritten")
    assertEqual(rawget(sv.profiles.Default.settings, "retentionDays"), nil, "Default still holds a window")
  end)
end)

test("Migrate v4: a Default profile with no stored window keeps its implicit 30 over another profile's shorter one", function()
  -- The pre-D6 build declared 30 in the profile defaults and AceDB's logout strip removed a stored
  -- 30, so a Default profile WITHOUT the key held 30. The shorter Alt window must not become the
  -- account-wide one, or the next login prune deletes shared history Default's characters kept.
  -- red under: a step that reads the absent key as "Default holds nothing" and falls through to
  -- the next profile (savedvariables-§1's forbidden presence test): global would read 7, and the
  -- prune below would drop the ten-day-old movement.
  local now = mocks.__now
  local sv = {
    global = { schemaVersion = 3, settings = { retentionDays = 90 },
      ledger = { recentEntryAt(now - 10 * 86400) } },
    profiles = {
      Default = { settings = { qualityThreshold = 3 } },
      Alt = { settings = { retentionDays = 7 } },
    },
  }
  withDb(sv, function(db)
    local n
    muted(function()
      n = NS.MIGRATIONS[4](db.global, db)
      db.global.schemaVersion = 4
    end)
    assertEqual(n, 1, "one row per profile value removed")
    assertEqual(rawget(db.global.settings, "retentionDays"), 30, "another profile's window was promoted")
    assertEqual(rawget(sv.profiles.Alt.settings, "retentionDays"), nil, "Alt still holds a window")
    assertEqual(sv.profiles.Default.settings.qualityThreshold, 3, "another setting was touched")
    assertEqual(NS.Schema:Get("settings.retentionDays"), 30, "the row does not read Default's window")
    local pruned
    muted(function() pruned = NS.Database:PruneOld() end)
    assertEqual(pruned, 0, "the login prune deleted shared history Default kept")
    assertEqual(#db.global.ledger, 1, "the ten-day-old movement is gone")
  end)
end)

test("Migrate v4: a store with no Default profile resolves to the pre-D6 default, not the first other profile", function()
  -- red under: a step that promotes the first other profile's window in name order.
  local sv = {
    global = { schemaVersion = 3, settings = { retentionDays = 90 }, ledger = {} },
    profiles = { Alt = { settings = { retentionDays = 7 } }, Main = { settings = { retentionDays = 14 } } },
  }
  withDb(sv, function(db)
    assertEqual(NS.MIGRATIONS[4](db.global, db), 2, "one row per profile value removed")
    assertEqual(rawget(db.global.settings, "retentionDays"), 30, "another profile's window was promoted")
    assertEqual(rawget(sv.profiles.Alt.settings, "retentionDays"), nil, "Alt still holds a window")
    assertEqual(rawget(sv.profiles.Main.settings, "retentionDays"), nil, "Main still holds a window")
  end)
end)

test("Migrate v4: a store with no profile window is left alone", function()
  -- A v2 upgrade takes the new v3, which never lifts the window, so v4 has nothing to do.
  -- red under: a step that raises on a profile with no settings table, or counts nothing as a row.
  local sv = { global = { schemaVersion = 3, ledger = {} },
    profiles = { Default = { settings = { trackMoney = false } }, Bare = {} } }
  withDb(sv, function(db)
    assertEqual(NS.MIGRATIONS[4](db.global, db), 0, "rows were counted where nothing moved")
    assertEqual(sv.profiles.Default.settings.trackMoney, false, "an unrelated setting was touched")
  end)
end)

-- ── the v5 step: one saved view per ledger-window tab (owner request 2026-10-07) ────────────────

--- A store a v4 build wrote: one saved view in Default, none in Bare, and a corrupt scalar in Odd.
local function v4ViewStore()
  return {
    global = { schemaVersion = 4, ledger = {} },
    profiles = {
      Default = { savedView = { groupBy = "store", store = { BANK = true } } },
      Bare = { settings = { trackMoney = false } },
      Odd = { savedView = "not a view" },
    },
  }
end

test("Migrate v5: a profile's saved view is copied into BOTH tabs' slots and the old key leaves", function()
  -- red under: a missing v5 (the old key stays and no tab reads it), a step that fills only the
  -- History slot, or one that aliases one table into both slots.
  local sv = v4ViewStore()
  withDb(sv, function(db)
    local n = NS.MIGRATIONS[5](db.global, db)
    assertEqual(n, 2, "one row per profile that held a saved view")
    local d = sv.profiles.Default
    assertEqual(rawget(d, "savedView"), nil, "the old key was left in the profile")
    assertEqual(d.savedViews.History.groupBy, "store", "History did not get the saved view")
    assertEqual(d.savedViews.Insights.groupBy, "store", "Insights did not get the saved view")
    assertEqual(d.savedViews.Insights.store.BANK, true, "a set did not survive the copy")
    assertTrue(d.savedViews.History ~= d.savedViews.Insights, "both slots alias one table")
    assertTrue(d.savedViews.History.store ~= d.savedViews.Insights.store, "both slots alias one set")
    assertEqual(rawget(sv.profiles.Odd, "savedView"), nil, "a corrupt saved view was left behind")
    assertEqual(rawget(sv.profiles.Odd, "savedViews"), nil, "a corrupt saved view was copied")
  end)
end)

test("Migrate v5: a profile with no saved view gains nothing", function()
  -- red under: a step that seeds an empty savedViews table, which would read as a deliberate save.
  local sv = v4ViewStore()
  withDb(sv, function(db)
    NS.MIGRATIONS[5](db.global, db)
    assertEqual(rawget(sv.profiles.Bare, "savedViews"), nil, "a profile with no view gained slots")
    assertEqual(sv.profiles.Bare.settings.trackMoney, false, "an unrelated setting was touched")
  end)
end)

test("Migrate v5: idempotent, and a slot a later build already wrote is never overwritten", function()
  -- red under: a second pass that counts rows, or a step that lets the old key win over a slot.
  local sv = v4ViewStore()
  sv.profiles.Default.savedViews = { Insights = { groupBy = "day" } }
  withDb(sv, function(db)
    NS:RunMigrations()
    assertEqual(db.global.schemaVersion, NS.SCHEMA_VERSION, "stamped current")
    local d = sv.profiles.Default
    assertEqual(d.savedViews.History.groupBy, "store", "the empty slot did not take the view")
    assertEqual(d.savedViews.Insights.groupBy, "day", "an existing slot was overwritten")
    assertEqual(NS.MIGRATIONS[5](db.global, db), 0, "the second pass moved something")
    assertEqual(d.savedViews.History.groupBy, "store", "the second pass changed a slot")
  end)
end)

-- R3-FRIZ: LibKa0s v1.85.0 deleted Ka0s Friz Quadrata TT (R3-L7); v6 moves a stored pick of it to Ka0s
-- Ubuntu in every stored profile. red under: no v6 step, one that reaches only the active profile, or
-- one that rewrites Blizzard's own "Friz Quadrata TT".
test("Migrate v6: a stored Ka0s Friz Quadrata TT moves to Ka0s Ubuntu in every profile, Blizzard's Friz kept", function()
  local sv = {
    global = { schemaVersion = 5 },
    profiles = {
      Default = { skin = { font = "Ka0s Friz Quadrata TT" } },
      Alt = { skin = { font = "Ka0s Friz Quadrata TT" } },
      Plain = { skin = { font = "Friz Quadrata TT" } },
    },
  }
  withDb(sv, function(db)
    NS:RunMigrations()
    assertEqual(db.global.schemaVersion, NS.SCHEMA_VERSION, "stamped current")
    assertEqual(sv.profiles.Default.skin.font, "Ka0s Ubuntu", "the Default profile's override")
    assertEqual(sv.profiles.Alt.skin.font, "Ka0s Ubuntu", "another profile's override")
    assertEqual(sv.profiles.Plain.skin.font, "Friz Quadrata TT", "Blizzard's own Friz stays")
    assertEqual(NS.MIGRATIONS[6](db.global, db), 0, "the second pass moved something")
  end)
end)

-- SD-SK-BL.1 (Ka0sAddonsCommonTasks docs/2026-11-20-SKIN_DEFAULTS_AUDIT, the owner's R-2 of 2026-11-20):
-- the row stripe and hover opacities follow the skin through two companions defaulting on, so a
-- profile that never set a slider moves with no step. v7 keeps a player's pick: a slider value
-- stored away from its old default (0.03, 0.10; AceDB stores no value equal to its default, so a
-- stored one is a pick) turns its companion off, in every stored profile; a value the addon itself
-- wrote at the old default follows the skin, through Skin.ResetToSkin. red under: no v7 step, one
-- that reaches only the active profile, one that moves a pick onto the skin, or one that writes a
-- profile that set nothing.
test("Migrate v7: a stored row tint pick keeps its slider, every other profile follows the skin", function()
  local sv = {
    global = { schemaVersion = 6 },
    profiles = {
      Default = { settings = { rowStripeAlpha = 0.2 } },
      Alt = { settings = { rowHoverAlpha = 0.3 } },
      Written = { settings = { rowStripeAlpha = 0.03, rowHoverAlpha = 0.10 } },
      Plain = { settings = { visibility = "always" } },
      Bare = {},
    },
  }
  withDb(sv, function(db)
    NS:RunMigrations()
    assertEqual(db.global.schemaVersion, NS.SCHEMA_VERSION, "stamped current")
    local P = sv.profiles
    assertEqual(P.Default.settings.rowStripeAlphaFromSkin, false, "the Default profile's stripe pick moved")
    assertEqual(P.Default.settings.rowHoverAlphaFromSkin, nil, "an unpicked hover was written")
    assertEqual(P.Alt.settings.rowHoverAlphaFromSkin, false, "another profile's hover pick moved")
    assertEqual(P.Alt.settings.rowStripeAlphaFromSkin, nil, "an unpicked stripe was written")
    assertEqual(P.Written.settings.rowStripeAlphaFromSkin, true, "a written old default did not follow")
    assertEqual(P.Written.settings.rowHoverAlphaFromSkin, true, "a written old default did not follow")
    assertEqual(P.Plain.settings.rowStripeAlphaFromSkin, nil, "a profile that set nothing was written")
    assertEqual(rawget(P.Bare, "settings"), nil, "a bare profile gained a settings table")
    assertEqual(NS.MIGRATIONS[7](db.global, db), 0, "the second pass moved something")
  end)
end)

-- IS-BL-01 (Ka0sAddonsCommonTasks docs/2026-11-25-ITEM_SEARCH 03_SPEC.md §6): WoW Forever's vendor
-- buy price is gone, and v8 takes its stored setting out of every profile. Its default was on, so
-- a stored value is a `false` a player set. red under: no v8 step, one that reaches only the active
-- profile, one that touches another setting, or one that writes a profile that set nothing.
test("Migrate v8: the retired vendor buy price setting leaves every stored profile", function()
  local sv = {
    global = { schemaVersion = 7 },
    profiles = {
      Default = { settings = { showVendorBuyPrice = false, visibility = "always" } },
      Alt = { settings = { showVendorBuyPrice = false } },
      Plain = { settings = { visibility = "always" } },
      Bare = {},
    },
  }
  withDb(sv, function(db)
    NS:RunMigrations()
    assertEqual(db.global.schemaVersion, NS.SCHEMA_VERSION, "stamped current")
    local P = sv.profiles
    assertEqual(rawget(P.Default.settings, "showVendorBuyPrice"), nil, "the Default profile kept the key")
    assertEqual(P.Default.settings.visibility, "always", "another setting was touched")
    assertEqual(rawget(P.Alt.settings, "showVendorBuyPrice"), nil, "another profile kept the key")
    assertEqual(P.Plain.settings.visibility, "always", "a profile without the key was touched")
    assertEqual(rawget(P.Bare, "settings"), nil, "a bare profile gained a settings table")
    assertEqual(NS.MIGRATIONS[8](db.global, db), 0, "the second pass moved something")
  end)
end)

-- ── the v9 step: a stored 30-day window moves to the 90-day default (BL-01) ───────────────────

--- What a v8 store holding `days` (nil: nothing stored) reads after the ladder, and its raw value.
local function windowAfterV9(days)
  local sv = { global = { schemaVersion = 8, ledger = {}, settings = { retentionDays = days } } }
  local reads, raw
  withDb(sv, function(db)
    NS:RunMigrations()
    assertEqual(db.global.schemaVersion, NS.SCHEMA_VERSION, "stamped current")
    reads, raw = NS.Database:RetentionDays(), rawget(db.global.settings, "retentionDays")
  end)
  return reads, raw
end

test("Migrate v9: a store with no window reads 90 days", function()
  -- red under: a declared default of 30, or a schema row that still hardcodes it.
  assertEqual(windowAfterV9(nil), 90)
  assertEqual(NS.Schema:Default("settings.retentionDays"), 90, "the row's own default")
end)

test("Migrate v9: a stored 30 becomes a written 90, never an empty key", function()
  -- red under: no v9 step, or one that clears the key: AceDB has already copied the defaults in, so
  -- a cleared key reads as no window until the next load.
  local reads, raw = windowAfterV9(30)
  assertEqual(reads, 90)
  assertEqual(raw, 90, "the step did not write the value")
end)

test("Migrate v9: every other stored window stays, Always included", function()
  -- red under: a step that moves any value under 90.
  for _, days in ipairs({ 7, 14, 60, 90, 180, 365, 0 }) do
    assertEqual(windowAfterV9(days), days, days .. " was moved")
  end
end)

test("Migrate v9: a 30 chosen after the step stays, and a second step over a 90 moves nothing", function()
  -- red under: a runner that ignores the stamp, or a step that counts a row where nothing moved.
  local sv = { global = { schemaVersion = 8, ledger = {}, settings = { retentionDays = 30 } } }
  withDb(sv, function(db)
    NS:RunMigrations()
    assertEqual(NS.MIGRATIONS[9](db.global, db), 0, "the second pass moved something")
    db.global.settings.retentionDays = 30
    NS:RunMigrations()
    assertEqual(NS.Database:RetentionDays(), 30, "the player's own 30 was moved")
  end)
end)
