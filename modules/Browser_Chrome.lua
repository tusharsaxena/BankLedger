local addonName, NS = ...
NS.Browser = NS.Browser or {}
local B = NS.Browser

-- The ledger window's chrome: the skin edge all three of this addon's windows wear, the close control
-- the ledger and session windows wear (the export modal is the library's ExportWindow,
-- LibKa0s#159), and the ledger window's own position/size persistence. Peeled out of
-- modules/Browser.lua on
-- the seam its watch-list row named (docs/automated-tests/RESULTS.md), when that file climbed to 1323
-- of layout-§1's 1500 lines. A MOVE, not a rewrite: every B method keeps its name and behavior. The
-- `frame` these read was Browser.lua's file local and comes through the public B:GetWindow().

-- Wear the skin's window edge: the skin's Shell (NS.Skin.Shell, LibKa0s-Skin-1.0), which on Ka0s
-- Default is the Core.ApplySkin call this made before the skin engine, object for object (the
-- WHITE8x8 backdrop, the fill, the black border, the inner rule, the title's gold), and the
-- player's skin otherwise. The frame is recorded for this addon's owner, so a skin switch repaints
-- it live. `opts` is Shell's: `noTopBar` for a window whose title bar paints its own fill (each
-- window here calls NS.Skin.TitleBar on its bar, the rollout's D6). Degraded, NS.Skin.Shell is
-- core/SkinSetup.lua's, which routes to core/CoreSetup.lua's pre-library NS.ApplySkin. Shared by the
-- ledger window, the session window and the export modal.
function B:ApplySkin(f, opts)
  if NS.Skin then NS.Skin.Shell(f, opts) elseif NS.ApplySkin then NS.ApplySkin(f) end
end

-- The close control every window this addon draws wears: the collection's `close` mark where the
-- shared art is there, and the thin × glyph it has always drawn where it is not. The skin's
-- close.rest at rest (which follows icon.tint in every skin since LibKa0s v1.105.0, SR-L3) and
-- close.hot on hover, either way (BL-A1), and a one-line "Close" tooltip above it (SR-L2). Shared
-- by the ledger window (Browser.lua) and the session window (SessionWindow.lua). The export modal
-- and its COPY window are LibKa0s-Export-1.0's ExportWindow (LibKa0s#159) and wear the library's
-- close. NOT by the debug
-- console: that is the LIBRARY's window and wears Core's own 18x18 close — the edge is shared
-- across every Ka0s window, but the close control on a library-drawn window is the library's
-- (standalone-windows). The library draws that one for itself, once core/DebugLogSetup.lua hands it
-- `addonName`; this addon publishes NO wrapper onto `lib.MakeCloseButton`, and the paragraph headed
-- "IS DELIBERATELY NOT REPUBLISHED" in core/CoreSetup.lua says why it must not grow one.
--
-- TWO RUNGS, AND THE LOWER ONE STAYS. NS.Icon answers nil twice over — no LibKa0s at all, or a
-- catalog that no longer carries "close" — and both mean the same thing here: draw the ×. A
-- degraded install keeps a close button that works and looks exactly as it did before the mark
-- existed. Nothing below builds a path by concatenation to route around the nil, because a
-- plausible path to art that is not there is a title bar with no visible way out of it.
--
-- The art ships WHITE so a multiply lands wherever the caller asks.
--
-- THE SKIN (BL-A1, the owner's ruling: one close control across every Ka0s addon and skin). The
-- button is handed to the skin's CloseButton primitive the way every other Ka0s close control is:
-- no opts, and no hover scripts of the host's own to fight it. The primitive tints the art
-- from `close.rest`, hooks the hover pair (`close.hot` under the pointer, `close.rest` after it) and
-- repaints on a skin switch, in every skin including Ka0s Default (its gray, and its red on hover).
-- What stays the host's is the 24x24 size and this addon's own art lookup (standalone-windows).
-- Degraded, core/SkinSetup.lua's facade draws the same pair from its host copy of Ka0s Default.
function B:MakeCloseButton(parent, onClick)
  local close = CreateFrame("Button", nil, parent)
  close:SetSize(24, 24)

  local path = NS.Icon and NS.Icon("close")
  if path then
    local art = close:CreateTexture(nil, "OVERLAY")
    art:SetPoint("CENTER")
    art:SetSize(12, 12)
    art:SetTexture(path)
    close.icon = art
  else
    local x = close:CreateFontString(nil, "OVERLAY")
    x:SetFont(STANDARD_TEXT_FONT, 24, "")
    -- The stock face and size first, then the skin's face over them (its size scaled from the 24),
    -- so even this fallback follows a skin switch rather than keeping a typed face.
    NS.Skin.Font(x)
    x:SetPoint("CENTER", close, "CENTER", 0, 2)   -- the × sits low in its font box; nudge it up
    x:SetText("\195\151")
    close.glyph = x
  end

  close:SetScript("OnClick", onClick)
  -- The art is in place first: the primitive reaches it through close.icon / close.glyph.
  NS.Skin.CloseButton(close)
  -- The tooltip (smoke round 1's SR-L2 and SR-BL): one line, "Close" (Tooltip.CloseTip, so a
  -- SetCloseTip for this owner reaches it on the next hover), above the control by PlaceAttached,
  -- in this owner's gtip.title. Hooked, so the primitive's close.hot / close.rest pair keeps
  -- running. Degraded, with no LibKa0s-Tooltip-1.0, the control has no tooltip and still closes.
  local Tip = LibStub and LibStub("LibKa0s-Tooltip-1.0", true)
  if Tip and Tip.AttachTitleTip then
    Tip.AttachTitleTip(close, function() return Tip.CloseTip(addonName) end, addonName)
  end
  return close
end

-- ── The lock mark (AF-HDR-BL; standalone-windows, *Which marks a window owes*, v2.115.0) ─────────
--
-- A primary window carries close, settings and lock in its header. HeaderButtons has no lock of its
-- own, so the lock is one of the ledger window's `extras`: the catalog's `lock` art while
-- settings.locked is true and `unlock` while it is false (both on the CLAUDE.md `LibKa0s icons:`
-- line), its tooltip saying what a click does, and its click Sl:ToggleLock, which runs Sl:CliLocked,
-- the seam `/bl lock`, `/bl unlock` and the launcher's Locked entry reach. HeaderButtons evaluates a
-- mark's `icon` and `tip` once, at build, so NS.Util.ApplyMasterFrame repaints this one through the
-- window's `paintLockMark` whenever the master chrome is applied: at build, on the row's onChange,
-- after the verbs, on a profile switch.

--- The mark's face for a lock state: the art name, the tooltip that says what a click does, and the
--- glyph a client without the art draws. Each name reaches NS.Icon as a literal (tests/test_marks.lua).
local function lockFace(locked)
  if locked then return "lock", NS.L["Unlock the windows"], "L" end
  return "unlock", NS.L["Lock the windows"], "U"
end

--- The art path for a lock state, or nil with no Media library: what a mark without SetArt
--- (WidgetsHeader below 3, or a SetArt that cannot resolve the name) draws by hand.
local function lockArt(locked)
  if not NS.Icon then return nil end
  if locked then return NS.Icon("lock") end
  return NS.Icon("unlock")
end

--- The ledger window's lock extra, for HeaderButtons' `extras`, drawn for the lock as it stands now.
function B:LockMark()
  local icon, tip, glyph = lockFace(NS.Slash and NS.Slash.IsLocked and NS.Slash:IsLocked())
  return { key = "lock", icon = icon, glyph = glyph, tip = tip,
    onClick = function() if NS.Slash and NS.Slash.ToggleLock then NS.Slash:ToggleLock() end end }
end

--- Repaint the lock mark for `locked`: its art (or its glyph, where the art is absent) and its
--- tooltip, which the library reads on each hover. A tooltip already up on the mark is redrawn.
--- The art swaps through the mark's own SetArt (WidgetsHeader 3, RV124A-BL), which refits and crops
--- it and keeps GetArt true; the hand-written texture is only for a mark that has no SetArt or
--- whose SetArt cannot resolve the name.
function B:PaintLockMark(btn, locked)
  if not btn then return end
  local icon, tip, glyph = lockFace(locked)
  btn.__tip = tip
  local swapped = type(btn.SetArt) == "function" and btn:SetArt(icon)
  local path = not swapped and lockArt(locked)
  if btn.icon and path then btn.icon:SetTexture(path) end
  if btn.label then btn.label:SetText(glyph) end
  local gt = GameTooltip
  if gt and type(gt.IsOwned) == "function" and gt:IsOwned(btn) and btn.GetScript then
    local enter = btn:GetScript("OnEnter")
    if enter then enter(btn) end
  end
end

-- The title-bar marks every window this addon draws wears (AD-86-BL, LibKa0s#86; standalone-windows,
-- *Title-bar controls*, v2.113.0): LibKa0s-Widgets-1.0's HeaderButtons, left to right settings ·
-- close, right-aligned from the bar's corner, the library's PAD (6) in and GAP (6) apart. The close is
-- still this addon's one host factory, B:MakeCloseButton above (24x24, the ratified decline in
-- docs/ARCHITECTURE.md's register), handed to the strip as its `makeClose`, so every close control
-- this addon builds still goes through it and the grep the decline's condition 3 names still returns
-- one factory. The settings mark is the library's: the `settings` art out of this addon's copy, in
-- icon.tint at rest and text.link under the pointer, "Open settings" above it, and its click opens
-- this addon's settings through the opener the launcher registered for the folder (Core minor 18's
-- OpenSettings(addonName), core/LauncherSetup.lua's `openSettings`). `opts.hideOnSettings` hides the
-- window first, for one whose strata would cover the settings panel.
--
-- `opts.lock` adds the lock mark (B:LockMark below) inward of settings: the ledger window's, the
-- primary window (standalone-windows, *Which marks a window owes*, v2.115.0, AF-HDR-BL).
--
-- `opts.fold` adds the library's stock minimize mark (HeaderButtons' `spec.minimize`, WidgetsHeader
-- minor 5) inward of settings and outward of the lock, carrying the window's one W.Fold (B:NewFold
-- below; MIN-BL, standalone-windows, *The minimize mark*, WowAddonStandards v2.132.0). Its click pins
-- the window by its top-left where it stands (B.PinTop) and toggles the fold, so the title bar stays
-- put. Recorded as `frame.minimizeButton` and `frame.fold`.
--
-- Answers the close and what S.Header's `right` takes (the strip's own offsets, outermost first);
-- records `frame.settingsButton` (and `frame.lockButton`) beside the `frame.headerButtons`
-- HeaderButtons records. Degraded, with no HeaderButtons, the window keeps the close alone, where it
-- always stood, 6 px in; the lock is then the checkbox's, the verbs' and the launcher's.
function B:HeaderMarks(frame, bar, onClose, opts)
  local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
  opts = type(opts) == "table" and opts or {}
  if W and type(W.HeaderButtons) == "function" then
    local hb = W.HeaderButtons(bar, {
      owner = addonName, frame = frame, close = onClose,
      makeClose = function(parent, onClick) return B:MakeCloseButton(parent, onClick) end,
      hideOnSettings = opts.hideOnSettings and frame or nil,
      extras = opts.lock and { B:LockMark() } or nil,
      minimize = opts.fold and { fold = opts.fold,
        onClick = function() B.PinTop(frame); opts.fold:Toggle() end } or nil,
    })
    frame.settingsButton = hb.settings
    if opts.fold then
      frame.fold = opts.fold
      frame.minimizeButton = hb.minimize
    end
    if opts.lock then
      local lock = hb.extras.lock
      frame.lockButton = lock
      frame.paintLockMark = function(locked) B:PaintLockMark(lock, locked) end
    end
    return hb.close, hb.right
  end
  local close = B:MakeCloseButton(bar, onClose)
  close:SetPoint("RIGHT", bar, "RIGHT", -6, 0)
  return close, { close }
end

-- ── Window position/size persistence ──────────────────────────────────────────
-- settings.window = { point, x, y, w, h } relative to UIParent. Window geometry is runtime view
-- state, deliberately NOT a Schema row — an architecture-§5 carve-out written directly here
-- (standalone-windows requires it be persisted; it has no place in the settings panel).

-- WHEN the save runs matters as much as what it writes, and the obvious answer is wrong. Saving only
-- at the end of a drag or a resize means the geometry can live purely in the frame — which outlives
-- every Hide/Show, so it looks perfectly persistent for a whole game session and is gone on the
-- first /reload. The resize case is the easy one to miss: releasing the grip a pixel outside a 16×16
-- button never delivers its OnMouseUp. So the save is also anchored to moments that are GUARANTEED —
-- every OnHide, and PLAYER_LOGOUT for a /reload with the window still on screen, where OnHide never
-- runs. The interaction handlers stay; they cost nothing and keep the stored value current.
-- modules/SessionWindow.lua does exactly the same, through the same two method names.

function B:SaveGeometry()
  local frame = B:GetWindow()
  if not frame then return false end
  local settings = NS.db and NS.db.profile and NS.db.profile.settings
  if not settings then return false end
  local point, _, _, x, y = frame:GetPoint(1)
  -- A frame with no anchor has nothing worth saving, and a point-less table would make
  -- ApplyGeometry fall through to the default and silently discard the real position.
  if not point then return false end
  settings.window = {
    point = point, x = x or 0, y = y or 0,
    w = frame:GetWidth(), h = B.SavedHeight(frame),
  }
  return true
end

-- ── The fold (MIN-BL; standalone-windows, *The minimize mark*, WowAddonStandards v2.132.0) ────────
--
-- Both of this addon's windows fold to their title bar through LibKa0s-Widgets-1.0's W.Fold, laid by
-- the stock minimize mark (B:HeaderMarks' `opts.fold`). The folded state is the profile's, like Lock:
-- `settings.windowMinimized` for the ledger window and `settings.sessionWindowMinimized` for the
-- session window, both false by default, so every existing profile opens expanded (docs/schema.md,
-- storage carve-outs). The Export modal and the copy window are companions and carry no mark (D7).
--
-- A FOLD NEVER CHANGES THE SAVED SIZE OR POSITION. The fold sets no height itself (`resize = false`):
-- the host's `onFold` (B.FoldHeight) remembers the expanded height on the frame and takes the title
-- bar's, and an expand gives it back. SaveGeometry writes the remembered height while folded
-- (B.SavedHeight), so a /reload, a hide or a profile switch while folded keeps the size the player
-- chose. ApplyGeometry, which a profile event also runs, sets the saved size first and then re-lays
-- the fold from the profile (B.ReapplyFold), so the remembered height is always the saved one.
-- Neither window hosts a secure child, so both fold in combat.

local CompatLib = LibStub and LibStub("LibKa0s-Compat-1.0", true)

--- `v` as a usable number: finite, not a secret (LibKa0s-Compat-1.0's guard), else nil.
local function coord(v)
  if CompatLib and CompatLib.IsSecret and CompatLib.IsSecret(v) then return nil end
  if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return nil end
  return v
end

--- The height a folded window takes: its title bar with the same edge above and below it, measured
--- off the bar where the frame can say (the bar sits on the skin's band), else the 30 px bar inside
--- the 1 px edges.
function B.FoldedHeight(frame)
  local bar = frame and frame.titleBar
  local ft = coord(frame and frame.GetTop and frame:GetTop())
  local bt = bar and coord(bar.GetTop and bar:GetTop())
  local bb = bar and coord(bar.GetBottom and bar:GetBottom())
  if ft and bt and bb and bt > bb and ft >= bt then return (bt - bb) + 2 * (ft - bt) end
  return ((B.SKIN and B.SKIN.titleBarH) or 30) + 2
end

local TOP_POINTS = { TOPLEFT = true, TOP = true, TOPRIGHT = true }

--- PinTop's guard: true when `frame` already hangs from a top point.
local function hungFromTop(frame)
  local point = frame and frame.GetPoint and frame:GetPoint(1)
  return point ~= nil and TOP_POINTS[point] == true
end

--- Pin `frame` by its top-left where it already stands, against UIParent's top-left (the same point on
--- both, the shape ApplyGeometry reads back), so a fold or an expand changes the height under the title
--- bar and never moves it. A frame already hung from a top point, or one that cannot say where it is,
--- is left alone.
function B.PinTop(frame)
  if hungFromTop(frame) then return end
  local l, t = coord(frame:GetLeft()), coord(frame:GetTop())
  local ui = UIParent
  local ul, ut = ui and coord(ui:GetLeft()), ui and coord(ui:GetTop())
  if not (l and t and ul and ut) then return end
  local fs, us = coord(frame:GetEffectiveScale()), coord(ui:GetEffectiveScale())
  local ratio = (fs and us and fs > 0) and us / fs or 1
  frame:ClearAllPoints()
  frame:SetPoint("TOPLEFT", ui, "TOPLEFT", l - ul * ratio, t - ut * ratio)
end

--- The `onFold` height half: folding remembers the expanded height on the frame and takes the title
--- bar's; expanding gives the remembered height back.
function B.FoldHeight(frame, down)
  local header = B.FoldedHeight(frame)
  if down then
    local cur = coord(frame:GetHeight())
    if cur and math.abs(cur - header) > 0.5 then frame.__expandedH = cur end
    frame:SetHeight(header)
  elseif frame.__expandedH then
    frame:SetHeight(frame.__expandedH)
    frame.__expandedH = nil
  end
end

--- The height SaveGeometry writes: the expanded one while folded, else the frame's own.
function B.SavedHeight(frame)
  local fold = frame.fold
  if fold and fold:IsFolded() and frame.__expandedH then return frame.__expandedH end
  return frame:GetHeight()
end

--- After ApplyGeometry set the saved size (`sized`), lay the fold out from the profile: the size just
--- set is the expanded one, so a stale remembered height from another profile never comes back.
function B.ReapplyFold(frame, sized)
  local fold = frame and frame.fold
  if not fold then return end
  if sized then frame.__expandedH = nil end
  fold:Apply()
end

--- The fold's mode marker (WidgetsHeader minor 6, LibKa0s v1.134.0; FF-3, call C6): while a window
--- is folded and `mode()` answers "test" or "sim", the fold itself says the mode in the title bar,
--- after the title, in the skin's strip color for that mode (amber test, cyan sim), and keeps the
--- docked strips hidden; expanded the word goes and the strip is the marker (preview-mode, *A
--- minimized window keeps a marker*). `word(kind)` is the window's own word, through NS.L. The
--- 10 px gap is where the hand-built title badge stood. No `font`: the fold copies the title's font
--- and size, so the word is never larger than the title (R8-BL1 of Ka0sAddonsCommonTasks
--- docs/2026-12-15-OWNER_FEEDBACK_ROUND8; GameFontNormalLarge drew it bigger).
function B.FoldMarker(mode, word)
  return {
    mode = function() return mode() end,
    word = function(_, kind) return word(kind) end,
    gap = 10,
    owner = NS.Skin and NS.Skin.owner,
  }
end

--- One window's W.Fold, its state the profile's `settings[key]`; nil without the Widgets library's
--- Fold (WidgetsHeader minor 5), which leaves the window as it was. `spec` takes `onFold` and
--- `marker` (B.FoldMarker), and the host fills `body`, `grip` and the marker's `strips` once they
--- are built.
function B:NewFold(frame, key, spec)
  local Wd = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
  if not (Wd and type(Wd.Fold) == "function") then return nil end
  spec = type(spec) == "table" and spec or {}
  spec.resize = false
  spec.body = spec.body or {}
  spec.get = function()
    local s = NS.db and NS.db.profile and NS.db.profile.settings
    return (s and s[key]) and true or false
  end
  spec.set = function(_, down)
    local s = NS.db and NS.db.profile and NS.db.profile.settings
    if s then s[key] = down and true or false end
  end
  return Wd.Fold(frame, spec)
end

--- Is the ledger window folded to its title bar?
function B:IsMinimized()
  local frame = B:GetWindow()
  return (frame and frame.fold and frame.fold:IsFolded()) and true or false
end

--- Re-read the window's smallest width: the Time column is wider for the 12-hour clock
--- (settings.timeFormat). The bounds and a window narrower than the new floor both follow; a window that
--- is already wide enough keeps its size.
function B:SyncMinWidth()
  local frame = B:GetWindow()
  if not frame then return end
  local minW = B:MinWidth()
  if minW == B._minW then return end
  B._minW = minW
  NS.Util.SetResizeFloor(frame, minW, B._minH)
  if frame:GetWidth() < minW then frame:SetWidth(minW) end
end

function B:ApplyGeometry()
  local frame = B:GetWindow()
  if not frame then return end
  local w = NS.db and NS.db.profile.settings.window
  local sized = false
  frame:ClearAllPoints()
  if w and w.point then
    frame:SetPoint(w.point, UIParent, w.point, w.x or 0, w.y or 0)
    -- Clamped on the way in as well as on the way out, so a size saved against an older column set
    -- (or a hand-edited SavedVariables) cannot reopen the window too small to read.
    if type(w.w) == "number" and type(w.h) == "number" then
      frame:SetSize(math.max(self._minW or 0, w.w), math.max(self._minH or 0, w.h))
      sized = true
    end
  else
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
  end
  -- The folded state is the profile's too (B.ReapplyFold above): laid after the size, so a profile
  -- switch folds or expands the window to the new profile's answer.
  B.ReapplyFold(frame, sized)
end

-- Persist at logout, the one teardown path that does not run OnHide.
function B:OnLogout()
  self:SaveGeometry()
end

-- Reset the persisted geometry and recenter the live frame. Three routes reach it: "Reset position"
-- and the General page's Defaults (both via NS.Util.ResetWindowPositions), and Sl:ResetEverything.
function B:ResetWindow()
  local frame = B:GetWindow()
  if NS.db and NS.db.profile and NS.db.profile.settings then
    NS.db.profile.settings.window = {}
  end
  if frame then
    frame:ClearAllPoints()
    self:ApplyGeometry()
  end
end
