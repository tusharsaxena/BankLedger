local _, NS = ...   -- the addon FOLDER is not needed here; see the close-control note below
NS.Util = NS.Util or {}
local Util = NS.Util

-- core/CoreSetup.lua — wires the addon into LibKa0s-Core-1.0 (library-stack).
--
-- The secret-value guard, the concat-safe stringifier and the prefixed chat printer used to live at
-- the bottom of core/Util.lua. They are identical in every Ka0s addon and subtly wrong in several of
-- them, so they now live in libs/LibKa0s/Core.lua and this file is only the part that is OURS: which
-- tag the lines carry, and what happens when the library is not there.
--
-- WHERE THIS FILE SITS, and why each neighbor pins it (architecture-§2):
--   * AFTER core/Namespace.lua — that is where NS.PREFIX is defined. The `prefix` descriptor field
--     is passed as a FUNCTION anyway, so this constraint is belt-and-braces rather than load-bearing.
--   * BEFORE core/Util.lua — Util.lua's own body no longer defines a printer, but keeping the seam
--     above it keeps "the printer exists before anything else in core/ runs" true by position.
--   * BEFORE core/BankLedger.lua — the AceConsole embed there clobbers NS.Print and reclaims it from
--     NS.Util.print, so NS.Util.print must already hold the real printer by then.
--   * BEFORE every file that takes the printer as a `local print = NS.Print` FILE-SCOPE UPVALUE —
--     core/BankLedger.lua, core/Util.lua, modules/Browser.lua, modules/LedgerTable.lua,
--     settings/Schema.lua, settings/Slash.lua, settings/Panel.lua and settings/OptionsSetup.lua
--     (this file is the ninth). A seam that landed after any of them would swap the printer for a
--     copy nobody reads, and the change would appear to work while doing nothing.
-- tests/test_libka0s.lua pins those orderings against the shipped TOC (§ vendoring and load order),
-- deriving the upvalue list from the source rather than restating it, so a new capture in a file
-- that loads too early is caught the moment it is written.

-- The one cause clause, shared by every seam that has to explain the same absence: this file,
-- core/DebugLogSetup.lua, settings/Slash.lua and settings/OptionsSetup.lua. Each appends its own
-- "so <what> is unavailable" and its own terminal punctuation, so a degraded install says the same
-- thing about WHY at every site and a different thing about WHAT at each one. Set OUTSIDE the branch
-- below because the later seams read it on both paths, and set HERE because core/CoreSetup.lua is
-- the first of the four the TOC loads.
--
-- THE ONE EARLY BRAND LITERAL. NS.BRAND_NAME is declared in core/LauncherSetup.lua, which the TOC
-- loads after this file, so the clause spells the brand itself. Every other surface reads the
-- constant; tests/test_launcher.lua fails on a third spelling in code.
NS.LIBKA0S_MISSING = "The LibKa0s library is missing from this installation of Ka0s Bank Ledger " ..
  "(expected in libs/LibKa0s)"

-- THE EVENT RECORD: which names this build accepted and which it refused, across EVERY
-- registration the addon makes (events-frames-taint-§1). Read by `/bl debug scan`
-- (modules/Ledger_Diagnose.lua, L:Diagnose) and reset by NS.StandDown, so a disabled addon reports an empty
-- record and a stand-up rebuilds it from what actually bound. Set OUTSIDE the branch below because
-- both arms of NS.RegisterEventSafely write it, and the parity case (tests/test_surface_parity.lua)
-- holds each arm to the other's namespace.
NS.EventRecord = { registered = {}, unavailable = {} }

-- Append once. A name registered on two targets (PLAYER_LOGOUT, one per window) is one name the
-- build accepted, and the library's own refusal list is de-duplicated the same way.
local function noteOnce(list, event)
  for i = 1, #list do
    if list[i] == event then return end
  end
  list[#list + 1] = event
end

local lib = LibStub and LibStub("LibKa0s-Core-1.0", true)

if not lib then
  -- A missing vendored lib must degrade, not error at load. Silence is not an option the way it is
  -- for a diagnostics harness: six files do `local print = NS.Print` at load, so a nil printer
  -- takes the settings UI and the ledger window down with it, and a no-op one makes `/bl` answer
  -- nothing at all. So the fallbacks WORK — they are the pre-library implementations, kept short —
  -- and the honest "it is not installed" line is said ONCE, on the first line the addon prints,
  -- rather than stapled to every one of them.
  local function probeConcat(v) return table.concat({ v }) end
  function NS.IsConcatSafe(v)
    return (pcall(probeConcat, v))
  end

  function NS.SafeToString(v)
    if v == nil then return "nil" end
    if type(v) == "boolean" then return tostring(v) end
    if NS.IsConcatSafe(v) then return tostring(v) end
    return "<secret>"
  end

  local announced = false
  function NS.Print(...)
    -- Composed as `tag .. " " .. body`, NOT as a single concat over { PREFIX, ... }, so that this
    -- branch renders the SAME bytes as Core's printer does. The two differ on exactly one input —
    -- a zero-argument NS.Print(), where the old single-concat form emitted a bare tag and Core
    -- emits the tag plus its separator. Nothing in this addon calls it that way, but a degraded
    -- install that rendered differently from a working one is a bug report nobody can reproduce.
    local parts = {}
    for i = 1, select("#", ...) do parts[i] = NS.SafeToString((select(i, ...))) end
    if not DEFAULT_CHAT_FRAME then return end
    if not announced then
      announced = true
      DEFAULT_CHAT_FRAME:AddMessage(NS.SafeToString(NS.PREFIX) .. " " ..
        NS.LIBKA0S_MISSING .. "; running on reduced built-in fallbacks.")
    end
    DEFAULT_CHAT_FRAME:AddMessage(NS.PREFIX .. " " .. table.concat(parts, " "))
  end
  -- The pre-library window edge, kept in THIS branch rather than in modules/Browser.lua. The live
  -- definition is Core.SKIN applied by Core.ApplySkin, and a host copy on the path where the
  -- library IS present is exactly the copy that drifts (standalone-windows). This one runs only
  -- when the library is absent, and it is byte-for-byte the skin modules/Browser.lua applied
  -- before the seam existed, so a degraded install's windows look like a working one's.
  --
  -- Its values are the skin's Ka0s Default tokens, read from core/SkinSetup.lua's host copy
  -- (NS.SKIN_FALLBACK, which tests/test_surface_parity.lua holds to the library's values) at CALL
  -- time: that file loads after this one, and every window is built long after both. Each call
  -- keeps the arity it always had: four components for the backdrop, the edge, the inner rule and
  -- the divider, three for the title.
  local WHITE = "Interface\\Buttons\\WHITE8X8"
  local function tok(name)
    local c = NS.SKIN_FALLBACK[name]
    return c[1], c[2], c[3], c[4] or 1
  end
  function NS.ApplySkin(f)
    if not (f and f.SetBackdrop) then return end
    f:SetBackdrop({
      bgFile = WHITE, edgeFile = WHITE, edgeSize = 1,
      insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    f:SetBackdropColor(tok("win.bg"))
    f:SetBackdropBorderColor(tok("win.border"))
    if type(f.innerBorder) ~= "table" and type(CreateFrame) == "function" then
      local inner = CreateFrame("Frame", nil, f, "BackdropTemplate")
      inner:SetPoint("TOPLEFT", 1, -1)
      inner:SetPoint("BOTTOMRIGHT", -1, 1)
      inner:SetBackdrop({ edgeFile = WHITE, edgeSize = 1 })
      f.innerBorder = inner
    end
    if type(f.innerBorder) == "table" then
      f.innerBorder:SetBackdropBorderColor(tok("win.inner"))
    end
    if f.title then
      local r, g, b = tok("title.text")
      f.title:SetTextColor(r, g, b)
    end
    if f.divider then f.divider:SetColorTexture(tok("divider")) end
  end

  -- The pre-library resize grip, kept in THIS branch for the reason the skin above is. The live
  -- definition is Core.MakeResizable (Core minor 10). The library's own doc offers a one-line stub
  -- answering nil; this arm WORKS instead, because this seam's policy is working fallbacks (the
  -- comment at the top of this branch): a degraded install still resizes and still saves its size.
  -- It is the grip modules/Browser.lua and modules/SessionWindow.lua each built for themselves
  -- before the seam, moved byte for byte: 16x16 at -2,2, no pressed art, any button sizes, and
  -- every mouse-up stops sizing and runs onResizeStop. Of the library's options it honors the
  -- four this addon passes (minWidth, minHeight, onResizeStop, isLocked) and no other; in
  -- particular it never runs onResize, which nothing here passes. `isLocked` (Core minor 22,
  -- R8B-GRIP): while it answers true the grip is hidden and a press is refused; the grip answers
  -- `grip:Sync()` (re-read, from NS.Util.ApplyMasterFrame on every lock route) and
  -- `grip:IsLocked()`, and the frame's OnShow re-reads it. The fold's `grip.__folded` is honored.
  -- MakeResizable's resizable switch and minimum bounds, through whichever setter the client has.
  local function setResizeBounds(f, opts)
    local minW, minH = opts.minWidth or f:GetWidth(), opts.minHeight or f:GetHeight()
    f:SetResizable(true)
    if f.SetResizeBounds then
      f:SetResizeBounds(minW, minH)
    elseif f.SetMinResize then
      f:SetMinResize(minW, minH)
    end
  end

  -- Above the window's content, at the library's GRIP_LEVEL offset (frame-layering-§3: a degraded
  -- fallback reproduces the library's offsets), so the table rows (window + 3/4) under the
  -- bottom-right corner cannot take the mouse over it.
  local function raiseGrip(f, grip)
    local base = type(f.GetFrameLevel) == "function" and f:GetFrameLevel()
    if type(base) == "number" then grip:SetFrameLevel(base + NS.Constants.LAYERS.LEVEL.GRIP) end
  end

  function NS.MakeResizable(f, opts)
    if type(f) ~= "table" or type(CreateFrame) ~= "function" then return nil end
    if type(f.SetResizable) ~= "function" or type(f.StartSizing) ~= "function" then return nil end
    opts = type(opts) == "table" and opts or {}
    setResizeBounds(f, opts)
    local grip = CreateFrame("Button", nil, f)
    raiseGrip(f, grip)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", -2, 2)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    local isLocked = type(opts.isLocked) == "function" and opts.isLocked or nil
    local sizing = false
    function grip.IsLocked() return (isLocked ~= nil and isLocked(f)) and true or false end
    function grip.Sync(g)
      if isLocked == nil then return end
      g:SetShown(not rawget(g, "__folded") and not grip.IsLocked())
    end
    grip:SetScript("OnMouseDown", function()
      if grip.IsLocked() then return end
      sizing = true
      f:StartSizing("BOTTOMRIGHT")
    end)
    grip:SetScript("OnMouseUp", function()
      if isLocked ~= nil and not sizing then return end
      sizing = false
      f:StopMovingOrSizing()
      if type(opts.onResizeStop) == "function" then opts.onResizeStop(f:GetWidth(), f:GetHeight()) end
    end)
    f.resizeGrip = grip
    if isLocked ~= nil then
      if type(f.HookScript) == "function" then f:HookScript("OnShow", function() grip:Sync() end) end
      grip:Sync()
    end
    return grip
  end

  -- The one rung left without the library: no IsEventValid front gate, but the pcall still keeps a
  -- refused name from raising into the caller. Modern retail RAISES on an unknown event name, and a
  -- raise inside NS.StandUp would abort every module Enable after it.
  function NS.RegisterEventSafely(target, event, handler)
    local ok = pcall(target.RegisterEvent, target, event, handler)
    noteOnce(ok and NS.EventRecord.registered or NS.EventRecord.unavailable, event)
    return ok
  end

  Util.print = NS.Print
  return
end

-- The shared Ka0s window edge (standalone-windows). modules/Browser_Chrome.lua's ApplySkin seam — the
-- one every window in this addon reaches the edge through — delegates here rather than
-- restating Core.SKIN's values, so a re-skin lands on all five Ka0s windows at once. Published
-- as a flat NS member for the same reason NS.SafeToString is: the fallback branch owes the
-- caller the same name.
NS.ApplySkin = lib.ApplySkin

-- The resize grip both of this addon's windows wear (standalone-windows): Core's, so the corner, the
-- pressed art, the left-button rule and the user-placed restore are the collection's rather than a
-- copy of them. Published flat for the reason NS.ApplySkin is: the fallback branch owes the caller
-- the same name. Persisting the size is the HOST's (architecture-§5), done in `onResizeStop`, which
-- runs once per release; never in `onResize`, which also runs on every OnSizeChanged and would make
-- ApplyGeometry and ResetWindow write geometry (docs/schema.md).
NS.MakeResizable = lib.MakeResizable

-- EVERY event registration in this addon goes through here (events-frames-taint-§1): the stand-up's
-- three on the addon object, the capture engine's set in modules/Ledger.lua, the two windows'
-- PLAYER_LOGOUT on their bus targets, and the transient ones (the backfill's, the skin picker's, the
-- probe's, and the row menu's GLOBAL_MOUSE_DOWN in modules/LedgerTable.lua). Modern retail RAISES
-- on an unknown event name, so a bare registration turns one retired name into an aborted loop or
-- stand-up. LibKa0s-Core-1.0's SafeRegisterEvent asks C_EventUtils.IsEventValid first (so a refused name never reaches
-- RegisterEvent at all) and pcalls what gets past it; the refusal lands in the record's
-- `unavailable` list, and what bound is appended to `registered` here.
function NS.RegisterEventSafely(target, event, handler)
  local ok = lib.SafeRegisterEvent(target, event, handler, NS.EventRecord.unavailable)
  if ok then noteOnce(NS.EventRecord.registered, event) end
  return ok
end

NS.IsConcatSafe = lib.IsConcatSafe
NS.SafeToString = lib.SafeToString

-- `lib.MakeCloseButton` IS DELIBERATELY NOT REPUBLISHED, and this paragraph is here so the next
-- reader does not add it back. This addon draws its own close control — modules/Browser_Chrome.lua's
-- `B:MakeCloseButton`, 24x24, in the skin's close.rest / close.hot — and both of its own title bars (ledger,
-- session) go through that one factory. The export modal is LibKa0s-Export-1.0's ExportWindow
-- (LibKa0s#159), a library window, and wears the library's close. It resolves the SAME shared
-- `close` mark, through `NS.Icon`, which knows the folder because core/MediaSetup.lua was handed
-- the first vararg; so the two implementations agree on the art and the skin's tints and differ
-- only in size, which is the line standalone-windows draws.
--
-- A wrapper here would have had exactly one consumer — its own spy test — and a published, tested
-- seam that no window reaches reads as coverage of those title bars while covering nothing a
-- player can see. The library's factory is still used, on the windows that are the LIBRARY's: the
-- debug console and its Copy box, whose controls it draws for itself once core/DebugLogSetup.lua
-- passes `addonName`. That is where the "tell the library which folder is asking" argument actually
-- ships, and tests/test_libka0s.lua asserts it on the descriptor rather than on a wrapper.

-- The prefix is passed as a FUNCTION rather than as the value of NS.PREFIX. It reads the same here,
-- where core/Namespace.lua has already run — but the printer is built ONCE at load, and the function
-- form is what keeps a later change to NS.PREFIX from being frozen out of every line.
--
-- No `sep`: NS.PREFIX is "|cff00ffff[BL]|r" with no trailing space of its own, so Core's default
-- single space is exactly what core/Util.lua's `table.concat(parts, " ")` produced.
--
-- No `sink`: Core's default is DEFAULT_CHAT_FRAME:AddMessage, resolved at call time, which is both
-- what the old printer did and what tests/wow_mock.lua captures.
local printer = lib:New({
  prefix = function() return NS.PREFIX end,
})

-- NS.Print and NS.Util.print MUST be the SAME function object, not two wrappers around one printer.
-- AceAddon:NewAddon(NS, …, "AceConsole-3.0") stamps AceConsole's :Print over NS.Print, and
-- core/BankLedger.lua reclaims it by repointing NS.Print at NS.Util.print — which only restores what
-- the five upvalue captures hold because it is the identical object. tests/test_util.lua asserts
-- that identity directly.
NS.Print = printer.Print
Util.print = NS.Print
