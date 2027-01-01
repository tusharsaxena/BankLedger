local _, NS = ...

-- Profile defaults (savedvariables-§2): everything a player CONFIGURES. Recorded data does not live
-- here -- the ledger is account-wide, in defaults/Global.lua, so every character on every profile
-- reads and writes the one history. A profile holds how the addon behaves and looks, and the lists
-- that decide what it records; switching one never touches what was recorded (docs/profiles.md).
--
-- Every key below was account-wide until schema v3. NS.MIGRATIONS[3] (core/Database.lua) lifted
-- each stored value from db.global into the `Default` profile, which is the profile every character
-- was already on (AceDB:New's defaultProfile = true), so an upgrade changes nothing a player sees.
-- The retention window is the one setting that did not move (owner decision D6).
NS.defaults = NS.defaults or {}
NS.defaults.profile = {
  -- Item-id filter lists. Blacklisted ids are never recorded; whitelisted ids are always recorded,
  -- bypassing the quality gate. Managed via a custom UI (Settings ▸ General ▸ Filters) and the
  -- ledger table's right-click menu — NOT Schema rows. They are an architecture-§5 structural
  -- registry: NS.Filters is their one runtime writer (copy-on-write, never Schema:Set). The load
  -- pass that lifted them here is NS.MIGRATIONS[3]; a profile reset or copy replaces them wholesale.
  blacklist = {},
  whitelist = {},

  -- savedViews — the ledger window's saved filter/group/sort baseline PER TAB, { History = view,
  -- Insights = view }, each slot written by the filter bar's Save button on that tab
  -- (NS.Browser:SaveView). Deliberately ABSENT from these defaults, table and slots alike: "no key"
  -- is what "nothing saved" means, and seeding one as {} would make an empty table
  -- indistinguishable from a deliberate save of an all-cleared view. A storage carve-out like
  -- `window`, not a registry like the id-lists above — a captured view has no Schema widget to drive
  -- it, so it is written directly rather than through Schema:Set. Character scope is never part of
  -- it (Browser's STOCK_VIEW). Schema v5 (NS.MIGRATIONS[5]) split the old single `savedView` into it.

  settings = {
    enabled          = true,
    trackItems       = true,
    trackMoney       = true,
    qualityThreshold = 0,      -- Poor and above: a bank ledger cares about junk too
    excludedStores   = {},     -- set of muted Store keys
    -- NOT retentionDays: it governs the shared ledger, so it is account-wide (defaults/Global.lua,
    -- owner decision D6).

    -- The Master controls block (options-ui-§15). Each default is the composer's own, restated here
    -- because NS.Schema:Register resolves every schema path against this table — a composed row with
    -- no default here is a path that reads nil forever, and that check is what catches it.
    --
    -- `visibility` is a DROPDOWN, not a boolean, and it starts life as one: this addon never shipped
    -- a "show only in combat" checkbox, so there was no stored value to migrate for it. Honored in
    -- NS.Util.VisibilityAllows.
    visibility       = "always",  -- always | inCombat | outOfCombat | never
    -- "Master scale". Already addon-wide before it was promoted onto that tab: modules/Browser.lua
    -- and modules/SessionWindow.lua both read this one key.
    windowScale      = 1.0,
    alpha            = 1.0,    -- "Master alpha" — NS.Util.ApplyMasterChrome
    locked           = false,  -- "Lock frame"   — NS.Util.ApplyMasterChrome
    window           = {},     -- persisted position/size (standalone-windows carve-out)
    windowMinimized  = false,  -- the ledger window folded to its title bar (MIN-BL; same carve-out)

    -- The General > Window tab (LibKa0s#98 and #167; FF-2, calls C1-C2): every window this addon draws fades
    -- in on show and out on hide. The library's defaults (LibKa0s-Options-1.0's FadeDefaults: on,
    -- 0.2 s, 0.2 s), restated here because NS.Schema:Register resolves every row's path against this
    -- table. Read by LibKa0s-Widgets-1.0's fader at every show and hide (core/Util.lua registers it).
    fade             = true,
    fadeIn           = 0.2,    -- seconds, 0 to 1; 0 = no fade
    fadeOut          = 0.2,
    toolScale        = 1,      -- the scale of the library's own windows (Tool window scale)

    -- The pooled-row tint, shared by the History table and the session window. Each opacity
    -- follows the skin (list.stripe's and list.hover's own alpha) while its companion is on, the
    -- default (SD-SK-BL.1, the owner's R-2 of 2026-11-20, skinning-§9 *Every option default follows
    -- the skin*); the slider is what a player unticks the companion to get. The sliders default to
    -- Ka0s Default's own alphas (0.08 and 0.16, the library's floor, skinning-§6), no longer the
    -- 0.03 and 0.10 they were promoted from; schema v7 (core/Database.lua) keeps a stored pick on
    -- its slider. Read through NS.Util.RowTintAlpha, which clamps: these arrive from
    -- SavedVariables, where a hand-edited 5 is not an error, it is a table drawn opaque white.
    rowStripeAlpha    = 0.08,  -- every second row's zebra band
    rowHoverAlpha     = 0.16,  -- the gold wash under the cursor
    rowStripeAlphaFromSkin = true,
    rowHoverAlphaFromSkin  = true,

    -- The height in pixels of a row in both tables. 18 is what modules/LedgerTable.lua and
    -- modules/SessionWindow.lua each hardcoded before the setting, so a player who never moves the
    -- slider sees no change. Read through NS.Util.RowHeight, which clamps it to NS.Constants.ROW_HEIGHT_*.
    rowHeight = 18,

    -- How the ledger window writes a date and a time of day: a `value` of NS.Constants.DATE_FORMATS and
    -- TIME_FORMATS. These two are the forms core/Util.lua hardcoded before the settings.
    dateFormat = "dd-mmm-yyyy",
    timeFormat = "24h",

    -- The live "Current Banking Session" window: shown automatically whenever a bank frame is open.
    showSessionWindow = true,
    sessionWindow     = {},    -- its own persisted position/size (same carve-out as `window`)
    sessionWindowMinimized = false,  -- folded to its title bar (MIN-BL; same carve-out)

    -- The simulator's pace: the seconds a playing simulation waits between steps. The one hardcoded copy of the default: modules/Sim.lua's Host.STEP_DELAY and the
    -- schema row read it from here. Read at use by Host.StepDelay, which falls back to this default
    -- on a stored value the row would refuse; the range is NS.Constants.SIM_STEP_DELAY_MIN/MAX/STEP.
    sim = {
      stepDelay = 1,
    },

    -- The skin this addon wears (skinning-§2: per addon, per profile), applied through
    -- core/SkinSetup.lua. `source` is where the look comes from ("ka0s", the Ka0s skins, or "eui",
    -- EllesmereUI's) and `skin` which Ka0s skin; "ka0s"/"ka0s" is Ka0s Default. A new profile wears
    -- the client's default skin (NS.DEFAULT_SKIN, Skin:DefaultSkin, skinning-§2): Ka0s Default on
    -- Retail, WoW Forever on the Forever client; the source is the Ka0s skins on both. The Skin tab's
    -- Scope: `ignorePanel` leaves this addon's settings pages the client's (on for a new profile,
    -- the collection owner's call of 2026-10-27, as Ka0s Loot History ships it), `ignoreFonts`
    -- leaves every font the client's. Its Font and texture overrides: an LSM key each, "" for the
    -- skin's own. `outline`: the Font outline (LibKa0s v1.82.0, ruling D-06), "all" text, "hud"
    -- text only (the default since v1.83.0, D-10) or "off". `pickerSeen`: the first-run skin picker was closed on this profile, false on
    -- every profile, old and new (the rollout's ruling O3), so each shows it once. New keys with
    -- defaults, so AceDB merges them into every existing profile and no migration is owed.
    appearance = { source = "ka0s", skin = NS.DEFAULT_SKIN or "ka0s", ignorePanel = true, ignoreFonts = false,
                   font = "", texture = "", outline = "hud", pickerSeen = false },
  },
}
