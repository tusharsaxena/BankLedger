-- Headless test runner for Ka0s Bank Ledger.
-- Run from the repo root:  lua tests/run.lua        (add --list to emit docs/test-cases.md)
--
-- The registry, the assertions, the `--list` renderer and the source loader all live in the shared
-- kit under tests/_kit (vendored from LibKa0s, never edited here — see docs/testing.md). What stays
-- in this file is what is genuinely per-addon: the load list, the lifecycle kick, and the suite list.

local Kit    = dofile("tests/_kit/framework.lua")
local Loader = dofile("tests/_kit/loader.lua")
local mocks  = dofile("tests/wow_mock.lua")()   -- the addon's own extender over the kit's mock base

Loader.addonName = "BankLedger"
local NS = {}

-- The kit takes suite BASENAMES and appends the extension itself, and it SKIPS a name with no file
-- on disk rather than raising. A typo is therefore a silently green run with fewer cases — so
-- tests/test_harness.lua asserts this list against `tests/test_*.lua` on disk, in both directions.
--
-- A bare name is a suite in tests/. A suite the vendored kit ships is declared by the pair
-- (basename, directory) -- `{ name = ..., dir = "tests/_kit/" }`, the form testing-§9 prescribes --
-- because the kit's inventory keys on that pair and reads a bare name as a claim on tests/. One list
-- carries both shapes, so the list the harness walks is the list that runs.
local SUITES = {
  "test_util", "test_compat", "test_compat_client", "test_constants", "test_warband_client", "test_keyring_client", "test_testmode_client", "test_names_client", "test_wowhead_client", "test_clients_shape", "test_filters",
  "test_ledger", "test_backfill", "test_ledger_guildbank", "test_ledger_settling", "test_bank_readiness", "test_probe", "test_database", "test_stats", "test_ledgertable", "test_table_settings",
  "test_browser", "test_browser_views", "test_browser_costs", "test_autocomplete", "test_launcher", "test_launcher_skin_entry", "test_sessionwindow", "test_insights",
  "test_export", "test_debuglog", "test_schema", "test_schema_runtime", "test_slash", "test_bus",
  "test_panel", "test_panel_filters", "test_keybinds", "test_reset_routes", "test_confirm_combat", "test_harness", "test_mock", "test_mediasetup", "test_envsetup",
  "test_marks", "test_libka0s", "test_libka0s_slash", "test_vendor_sync", "test_poolsetup", "test_itemsetup",
  "test_lifecycle", "test_disabled", "test_surface_parity", "test_register", "test_docs",
  "test_lintconfig", "test_diagnostics", "test_report_verbs", "test_profiles", "test_profiles_migrations", "test_debug_coverage", "test_debug_library",
  "test_sim_seam", "test_sim_world", "test_sample_characters", "test_sim_drivers", "test_sim_session", "test_sim_scenario", "test_sim_e2e",
  "test_sim_panel", "test_sim_checkbox", "test_layers", "test_skinsetup", "test_skin_windows", "test_skin_chrome", "test_title_bar", "test_minimize", "test_grip_lock", "test_fade",
  "test_tooltip_place", "test_skin_picker", "test_skin_picker_preview", "test_skin_tools", "test_skin_outline", "test_skin_verb", "test_glyphs",
  -- The kit's own gates. The prose gate is the kit's, not a copy of this repo's: localization-§5
  -- wires one or the other, never both, and the hand-written tests/test_prose.lua was retired when
  -- kit revision 25 began reporting it as shadowing tests/_kit/test_prose.lua.
  { name = "test_eol",        dir = "tests/_kit/" },
  { name = "test_prose",      dir = "tests/_kit/" },
  { name = "test_layout_cap", dir = "tests/_kit/" },
  -- Kit revision 27's diagnostics contract (debug-logging-§14), run against this addon's own
  -- dispatcher through Kit.diagnostics below. tests/test_diagnostics.lua adds the domain cases.
  { name = "test_diagnostics_contract", dir = "tests/_kit/" },
  -- Kit revision 35's sighted-lizard gate (automated-tests-§3): pins the sanitizer the complexity
  -- suite measures through, and runs lizard on a hazard fixture when it is on PATH.
  { name = "test_lizard_sighted", dir = "tests/_kit/" },
  -- Kit revision 50's skin gates (skinning-§1): the typed-value gate and the probe-skin switch test,
  -- run against Kit.skinValues and Kit.skinSwitch below.
  { name = "test_skin_values", dir = "tests/_kit/" },
  { name = "test_skin_switch", dir = "tests/_kit/" },
  { name = "test_client_globals", dir = "tests/_kit/" },
  -- Kit revision 68's TOC-comment path gate (toc-file-§5): every core/modules/settings path a
  -- comment line of a root TOC names resolves to a tracked file.
  { name = "test_toc_paths", dir = "tests/_kit/" },
  -- Kit revision 78's ForeverDB load gate (performance-§14): no own LoadAddOn of ForeverDB; the
  -- library's scheduler is the one caller.
  { name = "test_foreverdb_loads", dir = "tests/_kit/" },
}

-- The vendored library, every file of libs/LibKa0s/LibKa0s.xml in XML order. DERIVED FROM THE XML
-- rather than re-typed: Loader.tocFiles deliberately skips `libs\` lines, because the TOC pulls
-- these in through an XML it cannot see inside, and a hand-kept copy of that XML is a second list
-- that has to agree with the first by hand. It stopped agreeing at LibKa0s v1.48.0, which added
-- WidgetsDragHandle.lua: the list was short by one and tests/_kit's drift check is what caught it.
-- All of them load, not just the adopted majors, because that is what the client does -- a
-- load-time error in a module this addon does not yet use is still a broken install.
-- Loader.xmlFiles returns XML order, directory-prefixed, and raises on a missing XML.
local LIBKA0S_FILES = Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml")
Loader.loadAll(LIBKA0S_FILES, NS, mocks)

-- The addon's own files come from the SHIPPED TOC rather than from a list maintained here. Two load
-- lists that have to agree by hand are one list that rots: this one had already drifted from the TOC
-- once.
Loader.loadAll(Loader.tocFiles("BankLedger.toc"), NS, mocks)

-- Where Kit.assertSurfaceParity's by-name form looks the LIVE half up (kit 15, vendored by M4-01).
-- Registered explicitly, and the explicitness is the point. Kit.expose auto-wires the mock's
-- LibStub for a repo whose degradation stubs mirror LIBRARY TABLES; this addon's two by-name stubs
-- mirror an INSTANCE instead -- what `lib:New(descriptor)` returned. Left to the auto-wiring,
-- "LibKa0s-Options-1.0" resolves the module table (LAYOUT, New, STRINGS) and
-- "LibKa0s-DebugLog-1.0" resolves its own (MAX_BUFFER, New, STRINGS), so
-- tests/test_surface_parity.lua goes red naming six members no stub was ever meant to carry.
--
-- Set BEFORE Kit.expose, which is what makes it stick: expose registers a source only when none is
-- registered yet, precisely so a runner like this one keeps its own.
--
-- The Core and Slash stubs are deliberately absent from this table -- neither mirrors a major's
-- instance, so neither has a name to resolve; tests/test_surface_parity.lua's header says why.
--
-- The Bus and Schema stubs mirror a LIBRARY TABLE (core/Constants.lua calls Bus.Catalog on the
-- library itself; settings/Schema.lua resolves the Schema library or its stub library and builds its
-- instance from that), so their live half is the mock LibStub's answer for the major. The Schema
-- INSTANCE has no member manifest to resolve by name, and tests/test_surface_parity.lua compares it
-- two-table. A table map is all-or-nothing, which is why those answers are written into it here
-- rather than left to the auto-wiring.
Kit.setSurfaceSource{
  ["LibKa0s-Options-1.0"]  = NS.Helpers,
  ["LibKa0s-DebugLog-1.0"] = NS.DebugLog,
  ["LibKa0s-Bus-1.0"]      = mocks.LibStub("LibKa0s-Bus-1.0", true),
  ["LibKa0s-Schema-1.0"]   = mocks.LibStub("LibKa0s-Schema-1.0", true),
  -- core/ItemSetup.lua's stub mirrors the Item LIBRARY TABLE (its primitives are lib-level
  -- functions), so the live half is the mock LibStub's answer, as for Bus.
  ["LibKa0s-Item-1.0"]     = mocks.LibStub("LibKa0s-Item-1.0", true),
  -- core/SimSetup.lua's degraded NS.Sim mirrors an INSTANCE of LibKa0s-Sim-1.0, which Sim:New builds
  -- per host, so no manifest lists its members. The live half is a real instance, bound to a
  -- throwaway seam over an empty table: NS.SimSeam is not touched, because one seam binds one
  -- session for good and the addon's own simulator binds that one.
  ["LibKa0s-Sim-1.0"]      = (function()
    local Sim = mocks.LibStub("LibKa0s-Sim-1.0", true)
    return Sim:New{
      name = "BankLedger", seam = Sim:NewSeam({}, { name = "BankLedger surface" }), slash = "/bl sim",
      deliver = function() return 0 end, isStoodDown = function() return false end,
      scenarios = { names = {}, defs = {} },
      prepare = function() end, play = function() end,
    }
  end)(),
}

_G.BL_TEST = Kit.expose{
  NS = NS, mocks = mocks, Loader = Loader, suites = SUITES, libka0sFiles = LIBKA0S_FILES,
  makeMocks = function() return dofile("tests/wow_mock.lua")() end,
}

-- Every case ends with the skin picker down (NS.HideSkinPicker, the quiet close: nothing marked
-- seen). A case that resets or switches the profile, or runs the login timer, shows the first-run
-- picker on the way, and since LibKa0s OptionsSkinPicker 11 (R6-PV) a picker that shows with the
-- ledger window hidden turns test mode on through spec.preview. Left up, it kept the sample dataset
-- on for every later case; its close puts test mode back off. The picker's own suites close it
-- themselves and pin what each close route does.
do
  local T = _G.BL_TEST
  local caseOf = T.test
  T.test = function(name, fn, ...)
    if type(fn) ~= "function" then return caseOf(name, fn, ...) end
    return caseOf(name, function(...)
      local ok, err = pcall(fn, ...)
      if NS.HideSkinPicker then NS.HideSkinPicker() end
      if not ok then error(err, 0) end
    end, ...)
  end
  -- `fn` with the first-run picker held off (NS.MaybeShowSkinPicker a no-op, put back after), for a
  -- case about a profile act's own effects (its log lines, its repaints, the window bar it leaves),
  -- not about the picker the act's unseen profile shows and the test mode that picker enters.
  T.withoutFirstRunPicker = function(fn)
    local real = NS.MaybeShowSkinPicker
    NS.MaybeShowSkinPicker = function() return nil end
    local ok, err = pcall(fn)
    NS.MaybeShowSkinPicker = real
    if not ok then error(err, 0) end
  end
  -- `fn` with this addon wearing Ka0s Default by name, the applied choice put back after. A new
  -- profile wears the client's default skin (NS.DEFAULT_SKIN, Skin:DefaultSkin): WoW Forever under
  -- KA0S_KIT_CLIENT=forever. A case that pins a Ka0s Default VALUE (a tint, a hex) chooses it here,
  -- the same on both kit profiles (DropWatcher's `skin = "ka0s"`, DW-FP03, skinning-§2).
  T.onKa0sDefault = function(fn)
    local Skin = mocks.LibStub("LibKa0s-Skin-1.0", true)
    if not Skin then return fn() end
    local source, skin = Skin:GetChoice("BankLedger")
    Skin:SetChoice("BankLedger", "ka0s", "ka0s")
    local ok, err = pcall(fn)
    Skin:SetChoice("BankLedger", source, skin)
    if not ok then error(err, 0) end
  end
  -- The skip reason a case about the Warband Bank passes as `test`'s third argument. The store is
  -- Retail's alone (C.FEATURE.warbandBank, ruling R1): nil on Retail, so the case runs; a declared
  -- skip on WoW Forever, where tests/test_warband_client.lua checks that the store is absent.
  T.WARBAND_ONLY = (not NS.Constants.FEATURE.warbandBank)
    and "Retail-only: the Warband Bank is absent on WoW Forever (C.FEATURE.warbandBank, R1)" or nil
  -- `test` with the addon STOOD UP before the suite's first case: addon:OnEnable once, as the client
  -- runs it after OnInitialize. The boot below enables only the Ledger and the session window, so a
  -- suite that reads the rest of a running addon (the Browser's LedgerChanged repaint, say) used to
  -- get it only because an earlier suite in the serial order had stood the addon up and left it so.
  -- A `--jobs N` shard runs from a fresh boot. Every step of OnEnable is idempotent (each module's
  -- Enable returns early once up, the launcher's Register likewise), so in the serial order the call
  -- changes nothing. Usage: `local test = T.upFirst(T.test)`.
  T.upFirst = function(testFn)
    local up = false
    return function(name, fn, ...)
      if type(fn) ~= "function" then return testFn(name, fn, ...) end
      return testFn(name, function(...)
        if not up then
          up = true
          NS.addon:OnEnable()
        end
        return fn(...)
      end, ...)
    end
  end
end

NS:InitDB()
-- The skin the profile names, and its exceptions, applied as addon:OnInitialize applies them right
-- after the store exists (core/BankLedger.lua). Without it the owner kept the file-load answer
-- (Ka0s Default with the settings panel SKINNED) until some suite's profile act re-applied the
-- store, so a suite reading the panel's chrome before that act saw a profile nobody has: a new
-- profile's default is `settings.appearance.ignorePanel = true`. A serial run always had that act
-- behind it; a `--jobs N` shard that starts later did not (tests/test_panel_filters.lua's X atlas).
NS.ApplySkinChoice()
-- Mirror the in-game lifecycle: OnInitialize registers the schema, OnEnable arms the capture
-- engine. Enabling the Ledger here is what wires its SettingsChanged subscription, so the tests
-- exercise the real "settings change → re-cache the gate's upvalues" path rather than a fiction.
NS.Schema:Register()
NS.Ledger:Enable()
-- The session window subscribes to the SessionChanged / EntryAdded / LedgerChanged messages here, so
-- its suite exercises the real bus wiring rather than calling its handlers by hand.
NS.SessionWindow:Enable()

-- The facts the kit's diagnostics contract runs against (tests/_kit/test_diagnostics_contract.lua):
-- the brand both markers carry, the one door every verb comes through, the live console, and the
-- two switches the contract flips. `setDisabled` takes the latch's `disabled` hold directly, the
-- hold the Master-controls checkbox and `/bl disable` drive, so the dispatcher's gate sees exactly
-- what a player's disabled addon shows it. No `retired`: this addon never shipped another name for
-- the report.
Kit.diagnostics = {
  brand       = NS.BRAND_NAME,
  dispatch    = function(line) NS.Slash:OnSlash(line) end,
  console     = function() return NS.DebugLog end,
  setDebug    = function(on) NS.State.debug = on and true or false end,
  setDisabled = function(off) NS.SetDisabledHold(off) end,
}

-- Kit revision 50's skin gates (skinning-§1): this addon's facts are tests/skin_facts.lua.
Kit.skinValues, Kit.skinSwitch = dofile("tests/skin_facts.lua")(_G.BL_TEST)

Kit.run{ dir = "tests/", suites = SUITES }
