local addonName, NS = ...
-- core/ChartsSetup.lua: NS.Charts from LibKa0s-Charts-1.0, and NS.ChartsHost(), the host table the
-- Insights tab's chart context is made with (BL-169, LibKa0s#169).
--
-- A seam, nothing else (library-stack-§7): one file leases the major. Insights draws ONE section
-- through it, the heatmap "When The Bank Is Used"; every other chart is this addon's own
-- (modules/InsightsWidgets.lua). The skin owner is this addon's folder, the owner core/SkinSetup.lua
-- registers, so the map's colors come from the skin in force and the context repaints its cells
-- itself on a skin switch. NS.Pool is the pool. A mark's tooltip opens beside the ledger window
-- (`host.group`), as every other Insights tip does.
--
-- DEGRADED (the library absent): NS.Charts is nil and there is no drawing stub (anti-pattern #73).
-- modules/Insights.lua then leaves the section out and draws the rest of the tab as it always did.

--- The major, or nil without the library.
NS.Charts = LibStub and LibStub("LibKa0s-Charts-1.0", true)

--- The host table for the Insights tab's chart context (Charts:New's `host`).
--- @return table
function NS.ChartsHost()
  return {
    owner = addonName,
    pool  = NS.Pool,
    group = function() return NS.Browser and NS.Browser:GetWindow() end,
  }
end
