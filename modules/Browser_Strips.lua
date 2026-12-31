local addonName, NS = ...
NS.Browser = NS.Browser or {}
local B = NS.Browser
local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)

-- The ledger window's mode strips: the test strip, the simulation strip, their tooltip, and the
-- anchors that move everything under the title bar down while one shows. Peeled out of
-- modules/Browser.lua on the seam its watch-list row named (docs/automated-tests/RESULTS.md, BL-62),
-- when that file passed its 1300-line trigger. A MOVE, not a rewrite: every B method keeps its name
-- and behavior. The `frame` these read was Browser.lua's file local and comes through the public
-- B:GetWindow(). EnsureFrame there reaches the two new names, B.AnchorPanes and B.BuildModeStrips.

-- ── The mode strips' body offset (BankLedger#23, #24; LibKa0s#88) ─────────────────────────────
-- One strip per kind: the test strip (frame.testStrip) and the simulation strip (frame.simStrip),
-- both docked in the same place, directly under the title bar (dock = "title", Widgets minor 27;
-- preview-mode, *Where the strip sits*), and at most one shown. The library places the strip; the
-- host never anchors it. While one shows, everything below the title bar moves down by that strip's
-- strip:BodyOffset() (its height, TEST_STRIP.HEIGHT), and by 0 when both are hidden or were never
-- built (no Widgets library).
local function stripOffset(frame)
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
  local frame = B:GetWindow()
  if not (frame and frame.panes and frame._paneTop) then return end
  local off = stripOffset(frame)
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
B.AnchorPanes = anchorPanes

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
  local frame = B:GetWindow()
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

-- One mode strip of the given kind ("test" or "sim"), docked by the library directly under the
-- title bar, with the mouse on and the dataset's tooltip (B.StripTipLines). nil without the Widgets
-- library.
local function buildModeStrip(frame, kind, text)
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

--- Build both strips onto the window (frame.testStrip, frame.simStrip), each hidden; both stay nil
--- without the Widgets library. EnsureFrame's one call.
function B.BuildModeStrips()
  local frame = B:GetWindow()
  frame.testStrip = buildModeStrip(frame, "test", TEST_LINE)
  frame.simStrip = buildModeStrip(frame, "sim", "")
end
