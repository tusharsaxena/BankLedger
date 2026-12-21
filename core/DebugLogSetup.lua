local addonName, NS = ...

-- core/DebugLogSetup.lua — wires the addon into LibKa0s-DebugLog-1.0 (debug-logging).
--
-- This replaced modules/DebugLog.lua, which was 357 lines of window, buffer, scrollbar, copy box and
-- enable seam. The two formatters there were already byte-identical to the library's, and the frame
-- globals the descriptor derives from `name` — BankLedgerDebugWindow, BankLedgerDebugCopyWindow —
-- are exactly the names that file hardcoded, so no saved layout and no /framestack habit moves.
--
-- WHAT IS OURS, and it is only ever the CONTENT: which flag says logging is on, what the [Init]
-- summary says, where the chat acknowledgment goes, what the window looks like, and what happens
-- when the library is not installed.
--
-- WHERE THIS FILE SITS: after core/Constants.lua (FONT_MONO is read at :New time, and is itself
-- resolved from the core/MediaSetup.lua seam that loads before Constants) and after
-- core/CoreSetup.lua (NS.LIBKA0S_MISSING). Everything else it touches — NS.InitSummary, NS.State,
-- NS.Panel — is reached through a CLOSURE and therefore resolved at call time, which is what lets
-- the console move out of modules/ without inverting the dependency it used to have on
-- modules/Browser.lua. The skin owner it names (`addonName`) is asked about by the library when it
-- builds the window, long after core/SkinSetup.lua registered it. tests/test_libka0s.lua pins both
-- orderings.

local lib = LibStub and LibStub("LibKa0s-DebugLog-1.0", true)

if not lib then
  -- Degrade, do not error. The console is a diagnostics harness: the addon's actual job — recording
  -- what moves between your bags and your banks — is completely unaffected by its absence, so every
  -- member the addon calls has to answer, and `/bl debug` has to say something honest rather than
  -- raise. The cause clause is the shared one from core/CoreSetup.lua; only the consequence is ours.
  local UNAVAILABLE = NS.LIBKA0S_MISSING .. ", so the debug console window is unavailable."

  local D = { buffer = {} }
  local function unavailable() NS.Print(UNAVAILABLE) end

  -- Every member reached from settings/Schema.lua's `/bl debug` verb and its state.debugConsole row.
  function D:IsShown() return false end
  function D:Show() unavailable() end
  function D:Hide() end
  function D:Toggle() unavailable() end
  function D:Add() end
  function D:Clear() end
  function D:UpdateScrollBar() end
  function D:UpdateStatus() end
  function D:RefreshHeader() end
  function D:ShowCopy() unavailable() end
  function D:IsEnabled() return not not (NS.State and NS.State.debug) end

  -- The diagnostics report (debug-logging-§14, DebugLog 14.1). With no library there is no report
  -- and no console to write one into, so `/bl diagnostics` says so in the collection's own
  -- placeholder, writes nothing and counts nothing. BuildDiagnostics answers the report's empty
  -- shape, and DebugVerb claims no word, so the `debug` verb keeps its own fallback.
  function D:RunDiagnostics()
    NS.Print(NS.L["%s is unavailable: the LibKa0s library did not load."]:format("/bl diagnostics"))
    return 0
  end
  function D:BuildDiagnostics() return { lines = {}, dropped = 0, capped = false, capsHit = false } end
  function D:DebugVerb() return false end

  -- The report seam and its serializer (DebugLog minor 23, DebugLogDiagnostics minor 11, LibKa0s
  -- v1.105.0). Owed by every DebugLog stub, adopted or not. With no console the body streams to chat
  -- line by line, with no pointer line after it, and answers the lines written. Serialize answers
  -- one line, a table as `<table>`: the library's serializer is not copied here (anti-pattern #47).
  function D:Report(_, _, fn)
    local n = 0
    fn(function(line) n = n + 1; NS.Print(NS.SafeToString(line)) end)
    return n
  end
  function D:Serialize(value)
    return { NS.SafeToString(type(value) == "table" and "<table>" or value) }
  end

  -- The change gates and the at-enable queue (DebugLogGates 1, LibKa0s v1.65.0). Plain dot
  -- functions on the live instance, like D.Debug; with no console there is nothing to write to, so
  -- each answers nothing.
  function D.DebugOnce() end
  function D.DebugChanged() end
  function D.DebugForget() end
  function D.DebugAtEnable() end

  -- The stepped report's cancel (DebugLogDiagnostics minor 18) and the open timer (DebugLogTiming
  -- minor 1, LibKa0s v1.137.0). With no console nothing fills and nothing is timed: the cancel
  -- drops 0 lines, the timer is a handle whose Mark and Done do nothing, and the section is empty.
  local NO_TIMER = { Mark = function() end, Done = function() return nil end }
  function D.CancelReport() return 0 end
  function D.OpenTimer() return NO_TIMER end
  function D.TimingNote() end
  function D.WatchLongFrames() end
  function D.Timings() return {} end
  function D.TimingSection() end

  -- The flag still flips. It gates more than the console — settings/Schema.lua's write seam checks
  -- it before tracing — so silently refusing to set it would be a second, invisible behavior change
  -- on top of a missing window.
  function D:SetEnabled(on)
    on = not not on
    if NS.State then NS.State.debug = on end
    unavailable()
  end

  NS.DebugLog = D
  NS.Debug = function() end
  NS.DebugSink = function() end
  NS.DebugAtEnable = function() end
  return
end

local descriptor = {
  name  = addonName,          -- seeds BankLedgerDebugWindow / …CopyWindow / …CopyScroll

  -- THE FOLDER NAME, which is a DIFFERENT QUESTION from the one above even though this addon
  -- answers both with the same string — and it is passed explicitly rather than left to the
  -- library to infer from `name` for exactly that reason. `name` seeds the frame globals;
  -- `addonName` is what the library builds a texture path from, so its own copy and clear
  -- controls draw this collection's marks instead of two words. A vendored library cannot work
  -- this out for itself (there is no one path to it), and a host where the two strings diverge
  -- would hand it a path into nowhere — which draws nothing and raises nothing.
  --
  -- This does NOT conflict with the deliberate `makeCloseButton` omission below: that decides
  -- WHOSE close control the console wears, this decides whose ART the library's own controls
  -- can reach.
  addonName = addonName,
  title = "Bank Ledger",      -- the library appends its own " — Debug"
  font  = NS.Constants.FONT_MONO,

  -- The logging flag is SESSION-ONLY and lives on NS.State, never in SavedVariables: it is off at
  -- every login by design (debug-logging-§5). The library never stores it; it reads and writes it
  -- through this pair, so the slash verb, the settings panel and the window's own header toggle can
  -- never disagree about what it is.
  --
  -- The nil-guard on NS.State has to live HERE. The library's D:IsEnabled is a bare
  -- `not not d.isEnabled()`, so a bare `NS.State.debug` would raise on any call reaching it before
  -- core/State.lua had run.
  isEnabled  = function() return NS.State and NS.State.debug end,
  setEnabled = function(on) if NS.State then NS.State.debug = on end end,

  -- Closures, not captured values, for everything defined in a file that loads after this one.
  -- NS.InitSummary is core/Database.lua's and would be nil at load; NS.Print is already live by now
  -- but is reached the same way so the two read alike.
  print       = function(line) NS.Print(line) end,
  initSummary = function() return NS.InitSummary and NS.InitSummary() end,
  slash       = "/bl",        -- composes the console checkbox tooltip's "/bl debug" reference

  -- Keeps the settings panel's `state.debugConsole` checkbox in step with the window.
  --
  -- The library fires this from the frame's own OnShow/OnHide rather than from D:Show/D:Hide, and
  -- that is a real fix rather than a translation: this window is registered in UISpecialFrames, so
  -- Esc hides it WITHOUT going through D:Hide — and the checkbox has been going stale on every Esc
  -- close since the console was written. P:Refresh already returns early on a panel that is not on
  -- screen, so the one extra callback the library fires during the frame's build-time Hide costs a
  -- table read.
  onVisibilityChanged = function()
    if NS.Panel and NS.Panel.Refresh then NS.Panel:Refresh() end
  end,

  -- ── no chrome hooks: the skin owner paints the console (DebugLog minor 22) ─────────────────
  --
  -- NO `applySkin` and NO `skin` (the skinning rollout's BL-04, Ka0s Loot History's LH-05). Either
  -- one would make the console the host's to draw, and the library would never paint it for its
  -- owner. The owner is `addonName` above, which core/SkinSetup.lua registered with
  -- LibKa0s-Skin-1.0: the library hands the window to Core.ApplySkin with that owner (the facade's
  -- Shell), paints the scroll bar and the status rule, colors the log lines from the skin's palette
  -- and refills it on every switch. On Ka0s Default it draws the edge NS.Browser:ApplySkin drew
  -- before (tests/test_skin_tools.lua pins both hooks absent).

  -- NO `makeCloseButton`. The console and the copy window are the LIBRARY's windows, so they wear
  -- the library's close glyph — Core's thin 18x18 x — and this addon's own 24x24 class-colored one
  -- stays on the windows it belongs to (`modules/Browser.lua`). Passing it here is what shipped two
  -- adopters' diagnostic windows looking unlike the other three's, and standalone-windows now
  -- makes the split explicit: the window EDGE is shared across every Ka0s window, the CLOSE CONTROL
  -- on a library-drawn window is the library's.

  -- No `L`. This addon translates none of the console's strings, and handing a descriptor an
  -- addon-wide locale table is the one mistake that renders every label as its own key at once.
  -- No `safeToString` either: Core's is already what NS.SafeToString is.

  -- The diagnostics report's sections (debug-logging-§14): modules/Diagnostics.lua's list, asked for
  -- each time `/bl diagnostics` runs. A closure, because that module loads long after this file.
  diagnostics = function()
    return NS.Diagnostics and NS.Diagnostics.Sections and NS.Diagnostics.Sections() or {}
  end,
}

-- `brandName`, the full brand both report markers carry, RESOLVED AT READ TIME. The library reads it
-- off this table when a report runs, never at :New; but NS.BRAND_NAME is spelled once, in
-- core/LauncherSetup.lua, which the TOC loads after this file, and tests/test_launcher.lua holds
-- the code to exactly that one spelling (plus CoreSetup's cause clause). So the field is answered
-- lazily rather than copied now, when it would still be nil and the markers would fall back to the
-- bare title.
setmetatable(descriptor, { __index = function(_, key)
  if key == "brandName" then return NS.BRAND_NAME end
end })

NS.DebugLog = lib:New(descriptor)

-- The long-frame watch (DebugLogTiming 1, LibKa0s v1.137.0): a [TIMING] line for every frame over
-- LONG_FRAME_MS (100 ms), naming the last timed open. Wanted for the session; the library sets its
-- one OnUpdate only while logging is on, so with logging off it costs nothing per frame.
if NS.DebugLog.WatchLongFrames then NS.DebugLog:WatchLongFrames(true) end

-- The global debug sink, republished under the name all 29 call sites already use. A plain dot
-- function on the instance, so it needs no self and binds bare.
NS.Debug = NS.DebugLog.Debug

-- THE SINK EVERY LibKa0s DESCRIPTOR IS HANDED as its `debug(tag, message)` (debug-logging-§4,
-- LibKa0s v1.65.0): Slash's refusals, Lifecycle's edges, the Options combat lock's refusals and the
-- Launcher's events all reach this console through this one function, so each is written once, by
-- the library, and never again by a host line beside it. The library hands a FINISHED string, so
-- "%s" rather than the message itself: a verb or a button text carrying a stray `%` is the
-- player's text, never a format. NS.Debug is resolved at call time, so a test that swaps the sink
-- is heard here too.
function NS.DebugSink(tag, message)
  if NS.Debug then NS.Debug(tag, "%s", tostring(message)) end
end

-- The console's at-enable queue (DebugLogGates 1): a STATE line written while logging is off is
-- held and written when the player turns logging on (the flag is off at every login, so a line
-- written at OnEnable through NS.Debug would never land). Takes a format, as NS.Debug does.
NS.DebugAtEnable = NS.DebugLog.DebugAtEnable
