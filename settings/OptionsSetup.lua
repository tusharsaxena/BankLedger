local addonName, NS = ...

-- settings/OptionsSetup.lua — wires the addon into LibKa0s-Options-1.0 (options-ui).
--
-- The settings-canvas shell, the header and breadcrumb, the always-shown scrollbar, the lazy
-- Defaults button, the schema-row → AceGUI widget makers and the two-column flow engine all live in
-- libs/LibKa0s/{Options,OptionsWidgets,OptionsScroll}.lua and are shared across every Ka0s addon.
-- This file is only the part that is ours: where a value lives, which rows a page shows, and what a
-- global reset has to clear that no schema row owns.
--
-- `NS.Helpers` IS the library instance, not a wrapper around it (options-ui-§1). settings/Panel.lua
-- decorates it in place with the pieces that did not generalize — the store grid, the Storage
-- section, both item-id list tabs — so a host page helper can call `O.RenderRows` like any other
-- page does, and a suite that swaps a member out to spy on it is swapping the one the library's own
-- callers see. A copy-across would hand the test a member nobody calls.
--
-- Loads AFTER settings/Schema.lua and settings/Slash.lua (it reads the schema and the write seam)
-- and BEFORE settings/Panel.lua, which captures the instance at file scope.

local print = NS.Print

-- The brand. Reaches the library as descriptor.parentTitle, which builds both the main page's title
-- and every sub-page's "Ka0s Bank Ledger ▸ <page>" breadcrumb.
local PARENT_TITLE = NS.BRAND_NAME

local lib = LibStub and LibStub("LibKa0s-Options-1.0", true)

-- The landing page's body lives in settings/Panel.lua, which loads AFTER this file — so the
-- descriptor below cannot capture it. It is read through this upvalue at CALL time instead, which
-- is the main panel's first OnShow and therefore long after every file has loaded. Nil just means
-- an empty landing page rather than a raise.
local buildMainBody

-- ── the descriptor ───────────────────────────────────────────────────────────────────────────

local descriptor = {
  parentTitle   = PARENT_TITLE,
  mainPanelName = "BankLedgerMainPanel",
  -- The FOLDER name (the first vararg), never NS.BRAND_NAME: OptionsIdList builds the path to the
  -- vendored `info` help-mark art from it and checks it against the loaded-addon list (LibKa0s#42).
  addonName     = addonName,

  print = function(line) print(line) end,
  -- The host's gated sink (debug-logging-§4): the combat lock's `[Cfg] <what> refused (in combat)`
  -- lines and a parked registration's flush line (Options minor 27) are the library's.
  debug = NS.DebugSink,

  -- The schema seams: the LibKa0s-Schema-1.0 instance's own members, handed over as values
  -- (settings/Schema.lua builds it; the TOC loads that file first). Its Set is this addon's SINGLE
  -- write seam (options-ui-§1), so a panel widget takes exactly the path `/bl set` takes: the same
  -- validation, the same [Set] debug line, the same row onChange, and the same panel repaint. There
  -- is no gate in front of the seam to bypass, which is what makes binding the members directly
  -- safe (the Schema document's "A gate in front of the seam").
  --
  -- applyDefault is the instance's ApplyDefault, with the bracket pair beside it, so the page
  -- Defaults act -- O.RestoreDefaults, which this addon does not call today (see below) -- would
  -- skip the Minimap button row (launcher-§3) and log one `[Set] reset general: N rows` line. Before LibKa0s v1.55.0 this field wrote `S:Set(path, S:Default(path))`
  -- and carried no pair, so that act would have swept the minimap row back to shown.
  get          = NS.SchemaRuntime.Get,
  set          = NS.SchemaRuntime.Set,
  applyDefault = NS.SchemaRuntime.ApplyDefault,
  allRows      = NS.SchemaRuntime.AllRows,
  bulkBegin    = NS.SchemaRuntime.BulkBegin,
  bulkEnd      = NS.SchemaRuntime.BulkEnd,

  -- Every schema row lives on the General page. `filter` is ctx.unit, which this addon never sets —
  -- it has no per-unit pages — so it is ignored rather than threaded through.
  --
  -- NS.Schema:PageRows(), not NS.Schema.Schema: the page also draws the one Filters tab, whose two
  -- item-id lists are host-drawn and whose `group` is declared by a renderer-only row that is
  -- deliberately NOT a setting (settings/Schema.lua, S.BespokeRows). `allRows` above still hands
  -- back the stored schema alone, so the CLI and every reset see exactly the settings.
  rowsForPage = function(pageKey)
    if pageKey ~= "general" then return {} end
    return NS.Schema:PageRows()
  end,

  -- The landing page's body. settings/Panel.lua owns what it draws; the library owns WHEN, which is
  -- the main panel's first OnShow — the same deferral every sub-page gets, and for the same reason
  -- (AceGUI lays out against a width that is zero before the panel is first shown).
  buildMain = function(ctx)
    if buildMainBody then return buildMainBody(ctx) end
  end,

  -- library-stack-§4: AceGUI is resolved once, by the library, and handed over rather than
  -- re-resolved per file. settings/Panel.lua's bespoke widgets read NS.AceGUI.
  onAceGUI = function(AceGUI) NS.AceGUI = AceGUI end,

  -- Runs once, before the page builders. NS.Schema:Register is this addon's own schema-shape check
  -- (every path must resolve against the defaults table), and running it here as well as at
  -- OnInitialize costs one walk and means a panel build can never draw a row whose path is a typo.
  validate = function() if NS.Schema.Register then NS.Schema:Register() end end,

  -- AceTimer through the addon object (library-stack-§1). The library takes it as a descriptor
  -- field rather than embedding AceTimer, which would be its second dependency-budget breach.
  -- Nothing in this addon's schema is a color row today, so this backs nothing yet — it is wired
  -- because the alternative is discovering it is missing from inside a drag.
  scheduleTimer = function(fn, delay)
    if NS.addon and NS.addon.ScheduleTimer then return NS.addon:ScheduleTimer(fn, delay) end
  end,

  -- No `colorDecode`/`colorEncode`: no schema row is `type = "color"`. Adding one means adding
  -- these, because this addon has no stored color shape for the library to default to.
  --
  -- The global reset is a PROFILE reset (options-ui-§12), and these two say so to the library. It
  -- reads them for one thing only here: the Master controls "Reset all settings" tooltip, which
  -- names the current profile and the equivalence with Profiles -> Reset Profile. `resetProfile` is
  -- what RestoreAllDefaults would call, and this addon never calls RestoreAllDefaults: the global
  -- reset is one host-owned implementation (options-ui-§12, LIBKA0S-22, closed issue #10),
  -- Sl:ResetEverything, behind the confirm popup Sl:RequestResetAll raises for Reset all settings,
  -- both Defaults controls and `/bl resetall` alike. See settings/Panel.lua's P:RestoreDefaults.
  resetProfile = function() if NS.db and NS.db.ResetProfile then NS.db:ResetProfile() end end,
  profilesPage = true,   -- settings/Profiles.lua (options-ui-§3)
  --
  -- The global reset's one named veto (options-ui-§3, options-ui-§12), S.VetoedFromResetAll in
  -- settings/Schema.lua: the Profiles page and every stored row, profile or account-wide, so a row
  -- walk keeps only the session-only rows. The library narrows its walk the same way when
  -- `resetProfile` is supplied; the veto is still passed, because the standard makes the exclusion
  -- the addon's to state (the same shape KickCD, WhatGroup, PrettyChat and LootHistory ship), and so
  -- the retention window and the Profiles page stay out whatever the library's narrowing becomes.
  skipRestoreAll = NS.Schema.VetoedFromResetAll,
  --
  -- No `afterRestoreAll`: nothing a reset must clear lives outside the profile and the two
  -- session-only rows (NS.OnProfileEvent re-anchors the windows from the reset profile).
  --
  -- For LSMValues and the font preload every panel show runs, which a font picker's rows rely on to
  -- draw their faces first time: the Skin tab's Font and Texture rows are media rows, drawn by the
  -- library's Ka0sMedia_* pickers (options-ui-§23). The vendored console font stays a Constants path.
  getLSM = function() return LibStub and LibStub("LibSharedMedia-3.0", true) end,
}

-- ── degradation ──────────────────────────────────────────────────────────────────────────────
--
-- LOAD-COMPLETING rather than member-answering, which is options-ui-§1's one documented exception
-- to the stub shape every other Ka0s setup file uses. The reason is WHEN the missing code is
-- reached: in an addon whose page files evaluate a helper inside a schema-row literal at FILE LOAD,
-- a nil member makes that file raise, its rows never register, and a third of the schema silently
-- disappears — taking `list`, `get`, `set` and `reset` with it. That is a half-load, not a
-- degradation.
--
-- The set of members a page file needs AT LOAD is determined by MEASUREMENT, not by reading, and
-- for this addon it measures out to ZERO: settings/Panel.lua captures the instance at file scope
-- but calls nothing on it until a panel is registered or rendered, and no schema row literal in
-- settings/Schema.lua calls a helper. tests/test_libka0s.lua pins both that member set and the
-- resulting schema row count, because those cases are the only thing standing between this stub and
-- a silent half-load if a future page file grows a load-time call.
--
-- So everything below is call-time, and every one of them is a no-op or one honest line. NOT a copy
-- of any widget maker, any layout constant or the flow engine (anti-pattern #47): a host copy of a
-- library constant is the copy that goes stale.
if not lib then
  local UNAVAILABLE = NS.LIBKA0S_MISSING .. ", so the settings panel is unavailable."
  local announced = false
  local function unavailable()
    if announced then return end
    announced = true
    print(UNAVAILABLE)
  end

  NS.Helpers = {
    __degraded = true,

    -- The page-registration and panel-open surface: a single honest line, once.
    RegisterOptionsPage = function() end,
    CreateOptionsPanel  = unavailable,
    OpenOptionsPanel    = unavailable,

    -- Everything a renderer would have called. None of these is reachable without a panel, but the
    -- stub answers them so a future call site fails as a no-op rather than as a nil index.
    CreatePanel = function() return nil end,
    EnsureScroll = function() return nil end,
    ClearScroll = function() end,
    EnsureDefaultsButton = function() end,
    Section = function() end,
    AddSpacer = function() end,
    AttachTooltip = function() end,
    -- Reached now: settings/Panel.lua's History tab draws its storage read-out with O.TextRow
    -- rather than hand-rolling the SetJustifyH / SetFontObject guard pair the library owns.
    TextRow = function() return nil end,
    RenderField = function() return nil end,
    RenderRows = function() end,
    RenderSchema = function() end,
    RenderGrid = function() end,
    SetRenderer = function() end,

    -- The tabbed page (options-ui-§13) and the page banner (options-ui-§14) surface, which
    -- arrived with LibKa0s v1.23.0. settings/Panel.lua calls RenderTabbedSchema on General, so
    -- these are reachable names rather than speculative ones. The __-prefixed ones stay because the
    -- live instance still publishes each of them; the parity case's by-name form skips `__` names,
    -- so it is that, not the case, which keeps them here. __releaseChrome is gone: the library
    -- dropped it at LibKa0s v1.75.0 (OptionsTabs minor 9), and a mirror of a removed member is dead
    -- code. All no-ops: without a panel there is no chrome band to reserve and nothing to place in it.
    SetChromeHeight = function() end,
    TabStrip = function() return nil end,
    PageBanner = function() return nil end,
    RenderTabbedSchema = function() return {} end,
    __layoutTabs = function() end,
    __tabPlacement = function() return {}, 0 end,
    __tabBand = function() return 0 end,
    __bannerBand = function() return 0 end,
    __scrollTopInset = function() return 0 end,
    -- The host-drawn chrome block and the secondary strip (options-ui-§13/§14), new at LibKa0s
    -- v1.24.0. This addon draws neither today; they are stubbed for the same reason the makers
    -- above are -- a page that grows one meets a no-op rather than a nil index.
    PageHeader = function() return nil end,
    SubTabStrip = function() return nil, 0 end,
    __releaseSubTabs = function() end,
    __tabArtHeight = function() return 0 end,
    __resetTabArtHeight = function() end,

    -- The schema composers (options-ui-§15/§16/§17), new at LibKa0s v1.24.0. Every one of them is
    -- unreached ON THIS ARM, MasterControls included, and the reason is worth stating because it is
    -- not the reason the other four are unreached. `S:ComposeMaster` is the only caller, and it runs
    -- from this file's LIVE arm, below the `return` that ends this table -- so on a degraded install
    -- the stub is built and then nothing ever asks it for a row.
    -- Returning an empty row list is still the honest answer here and it has a VISIBLE cost, stated so
    -- nobody reads the no-op as free: in a degraded install the General page's Master controls
    -- rows are absent from NS.Schema.Schema, so `/bl list`, `/bl set` and `/bl reset` cannot
    -- reach them (`/bl get` still can -- Schema:Get falls through to the stored value). The
    -- alternative is a host copy of the canonical block, which is exactly anti-pattern #73 and
    -- goes stale the first time the standard moves. The other four are unreached on BOTH arms --
    -- this addon has no color, font, border or bar row at all -- and are stubbed alongside it.
    MasterControls = function() return {}, function() end end,
    ColorPair = function() return {} end,
    FontGroup = function() return {} end,
    BorderGroup = function() return {} end,
    BarGroup = function() return {} end,
    InlineButtonPair = function() end,
    SessionCheckbox = function() return nil end,
    -- The Position block (LibKa0s v1.84.0, OptionsCompose minor 15). Unreached on both arms: this
    -- addon has no X and Y rows. Answers the live shape of no rows and no reset hook.
    PositionBlock = function() return {}, nil end,
    -- The choice grid and the id-list surface (LibKa0s v1.35.0, Options widgets minor 16). All
    -- render-time: settings/Panel.lua's Filters tab draws its two lists with IdList, and nothing
    -- calls any of them at load, so a no-op keeps this stub load-completing (options-ui-§1).
    -- ID_NAME_HINT is the live instance's table of default hint strings; an EMPTY table here, not
    -- the library's words (anti-pattern #47), so a host reading it meets no nil index.
    ChoiceGrid = function() return nil end,
    ResolveId = function() return nil, "notFound" end,
    IdInput = function() return nil end,
    IdList = function() return nil end,
    UnnamedCandidates = function() return {} end,
    ID_NAME_HINT = {},
    -- SelectTab, new at LibKa0s v1.36.0: reached only from a tab click on an already-rendered
    -- page. This addon does not adopt tab-scoped refresh; a no-op keeps the stub's surface
    -- matching the live one.
    SelectTab = function() end,
    -- NavRail, new at LibKa0s v1.61.0 (OptionsNav minor 1): drawn only by a page render, and no
    -- page here draws a rail, so a no-op keeps the stub matching the live surface.
    NavRail = function() end,
    -- SideTabs, new at LibKa0s v1.105.0 (OptionsNav minor 7): a side-tab group drawn only by a page
    -- render. No page here draws one, so it answers nil, the live one's answer when it draws nothing.
    SideTabs = function() return nil end,
    -- The Keybindings tab (options-ui-§20, OptionsKeybinds minor 2) and the one strata tooltip
    -- (frame-layering-§1, OptionsCompose minor 8), new at LibKa0s v1.77.0. Unreached on this arm:
    -- no panel renders, so no tab or row is drawn. KeybindingsTab answers nil (no tab entry),
    -- KeybindRows nil (the library's degraded answer), and the two strings are empty rather than the
    -- library's words (anti-pattern #47).
    KeybindingsTab = function() return nil end,
    KeybindRows = function() return nil end,
    KEYBINDS_UNCHANGED = "",
    StrataTooltip = function() return "" end,
    -- ResetAllTooltip, new when the v1.77.0 tag moved (OptionsCompose minor 11, options-ui-§12):
    -- the General header's Reset all settings tooltip. Unreached here (no panel renders), so it
    -- answers an empty string rather than the library's words (anti-pattern #47).
    ResetAllTooltip = function() return "" end,
    -- The Skin tab (LibKa0s v1.78.0, OptionsAppearance minor 1; skinning-§3) and the first-run
    -- skin picker (LibKa0s v1.79.0, OptionsSkinPicker minor 1). Every Options stub owes all four,
    -- adopted or not. Unreached on this arm, as the Keybindings pair above is: no panel renders,
    -- so AppearanceTab answers nil (no tab entry) and AppearanceRows nil (the live one's answer
    -- when it cannot draw). Without the library there is no skin to pick: SkinPicker draws nothing
    -- and answers nil (never the live one's second value, "queued": there is no queue), and
    -- HideSkinPicker is a no-op.
    AppearanceTab = function() return nil end,
    AppearanceRows = function() return nil end,
    SkinPicker = function() return nil end,
    HideSkinPicker = function() end,
    -- The reserved `/bl skin` verb's act (LibKa0s v1.82.0, OptionsSkinPicker minor 3, ruling D-16):
    -- no library, no picker, so it answers nil, "absent", and NS.RunSkinVerb prints the
    -- library-absent line.
    SkinVerb = function() return nil, "absent" end,
    SkinNotice = function() return nil, "unavailable" end,
    -- A label's font (LibKa0s v1.85.0, OptionsWidgets minor 43), owed by every Options stub. No
    -- library, no widget to set it on.
    LabelFont = function() end,
    -- The combat refusal a host asks for its own confirmations (LibKa0s v1.130.0, Options minor 41,
    -- options-ui-§2). Without the library there is no settings page and no combat lock to refuse
    -- under, so nothing is refused: false, the live one's unlocked answer.
    RefuseInCombat = function() return false end,
    -- The Window tab's rows (LibKa0s v1.134.0, LibKa0s#98; Tool window scale v1.148.0, LibKa0s#167).
    -- Reached by the live arm only (the General page's Window tab); without the library there is
    -- no fader to configure, so it answers no rows, the live one's shape with nothing in it.
    FadeRows = function() return {} end,
    -- Kept tabs (LibKa0s v1.137.0, OptionsTabbed minor 4). Without the library no tab body is
    -- kept: a view switch just runs its function, and there is nothing to forget.
    ViewSwitch = function(ctx, fn) if type(fn) == "function" then fn(ctx) end end,
    ForgetTabs = function() end,
    -- A kept body's probe (LibKa0s v1.138.0, OptionsTabbed minor 5, LibKa0s#160). Without the library
    -- nothing is kept, so there is nothing to probe: a no-op, the live one's answer off a kept draw.
    KeepProbe = function() end,
    -- A kept body's host-owned objects and a deferred fill (LibKa0s v1.139.0, OptionsTabbed minor 6).
    -- Without the library no body is kept, so both answer as the live ones do off a kept draw:
    -- KeepOwn records nothing, and KeepDefer's part runs its function at once.
    KeepOwn = function() return false end,
    KeepDefer = function()
      return function(fn) if type(fn) == "function" then fn() end return true end, function() end, false
    end,
    -- The save box (LibKa0s v1.151.0, OptionsSaveBox). Without the library no box is drawn and no
    -- unsaved text is kept, so the first two answer nil, as the live ones do for no widget, and
    -- NS.OnProfileEvent's drop, which runs on this arm too, has nothing to forget.
    SaveBox = function() return nil end,
    SaveBoxState = function() return nil end,
    DropSaveDrafts = function() end,
    RefreshAllPanels = function() end,
    RefreshScalars = function() end,
    RefreshPanel = function() end,
    RestoreDefaults = function() end,
    RestoreAllDefaults = function() end,
    __panels = function() return {} end,
    __panelFor = function() return nil end,
    __pages = function() return {} end,
    SetMainBuilder = function() end,

    -- The layout constants a host page reads off the instance. Zero rather than a copied number:
    -- anti-pattern #47 forbids carrying the library's values into a stub, and a spacer of zero on a
    -- panel that cannot be drawn costs nothing.
    -- Same rule for the chrome band's three: zero, never the library's numbers.
    ROW_VSPACER = 0, SECTION_HEADING_H = 0, BUTTON_PAIR_REL = 0.5,
    CHROME_GAP = 0, TAB_H = 0, BANNER_H = 0,
    AceGUI = nil,
  }
  return
end

NS.Helpers = lib:New(descriptor)

-- The Master controls tab (options-ui-§15), composed rather than hand-written. It happens HERE and
-- not in settings/Schema.lua because the composer lives on the INSTANCE, and the instance does not
-- exist until the line above — the TOC loads settings/Schema.lua first, deliberately, so that this
-- file's descriptor has a schema and a write seam to read. So the schema declares the spec and the
-- reactions (S.MASTER_SPEC, S.MASTER_DECOR) and this hands it the composer; the rows are spliced at
-- the HEAD of S.Schema, which is what makes Master controls the page's FIRST tab.
--
-- Nothing renders between load and here, so no page can see the un-spliced array.
NS.Schema:ComposeMaster(NS.Helpers)
-- The Window tab's rows, composed the same way (S:ComposeWindow, settings/Schema.lua).
NS.Schema:ComposeWindow(NS.Helpers)

-- settings/Panel.lua hands its landing-page body over here.
function NS.Helpers.SetMainBuilder(fn) buildMainBody = fn end
