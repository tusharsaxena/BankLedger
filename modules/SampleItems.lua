local _, NS = ...
-- modules/SampleItems.lua — the real items every placeholder in this addon names, per client
-- (TS-1 of docs/test-sim/2026-12-09/; preview-mode, the currency count of *Kept current at every
-- release*; clients-§5).
--
-- Three readers, all at call time: test mode's sample ledger (modules/LedgerTable_TestMode.lua),
-- the `/bl session` preview (modules/SessionWindow.lua) and the simulator's fallback item pool
-- (modules/SimWorld.lua). Each used to carry its own ids, and those were synthetic (190000 + i, which
-- the export's Wowhead column turned into links to other items) or Retail-only (194863, 171276),
-- which WoW Forever cannot resolve. One table per client now, picked ONCE at load by the sample key
-- core/SimSetup.lua seeded from ClientKey() (NS.SAMPLE_CLIENT), like every other per-client sample.
--
-- THE IDS ARE CHECKED, NOT REMEMBERED. Every row was read out of the client's own ItemSparse and
-- Item DB2 on wago.tools: Retail build 12.1.5.70961 (the TOC's 120105) and WoW Forever build
-- 1.60.1.71309 (product wowf). The name is the DB2's Display_lang, the quality its
-- OverallQualityID, the type and subtype its ItemClass and ItemSubClass names, so a sample row
-- reads like a captured one on that client. Retail leads with Midnight trade goods, consumables and
-- gear over a timeless tail (Linen Cloth, the Hearthstone, the two legendaries); WoW Forever's are
-- classic content. A new or replaced id is re-read the same way at the release re-look, and its
-- name is the DB2's English: like every item name this addon stores, it is data, never localized.
-- Last re-read (id, name and quality) 2026-12-30: Retail 12.1.7.71586, WoW Forever 1.60.1.71619.
--
-- SHAPE. `items[q]` is the pool for item quality q (0 Poor to 5 Legendary), rows of
-- { itemID, name, itemType, itemSubType }; the first two of a pool are its "hot" items, the ones a
-- sample ledger draws most (fewer than three rows: the first only). `items.extra` holds the
-- qualities test mode draws once each outside the pools ({ ..., quality }: Retail's heirloom and
-- artifact, so the non-skin quality colors draw). `fallback` is the simulator's four-item pool for
-- bags too empty to build one from. tests/test_testmode_client.lua holds the table's shape and test
-- mode to it; tests/test_sessionwindow.lua and tests/test_sim_world.lua hold the other two readers.
local ITEMS_BY_CLIENT = {
  retail = {
    [0] = {
      { 238481, "Glittering Garbage", "Miscellaneous", "Other" },
      { 238486, "Empty Can", "Miscellaneous", "Other" },
      { 238488, "Definitely a Rock", "Miscellaneous", "Other" },
      { 238477, "Rotten Meat", "Miscellaneous", "Other" },
    },
    [1] = {
      { 237359, "Refulgent Copper Ore", "Tradeskill", "Metal & Stone" },
      { 236761, "Tranquility Bloom", "Tradeskill", "Herb" },
      { 238511, "Void-Tempered Leather", "Tradeskill", "Leather" },
      { 241305, "Silvermoon Health Potion", "Consumable", "Potions" },
      { 241323, "Flask of the Magisters", "Consumable", "Flasks & Phials" },
      { 242305, "Silvermoon Standard", "Consumable", "Food & Drink" },
      { 243599, "Eversinging Dust", "Tradeskill", "Enchanting" },
      { 6948, "Hearthstone", "Miscellaneous", "Junk" },
      { 2589, "Linen Cloth", "Tradeskill", "Cloth" },
    },
    [2] = {
      { 236963, "Bright Linen", "Tradeskill", "Cloth" },
      { 236776, "Argentleaf", "Tradeskill", "Herb" },
      { 238197, "Refulgent Copper Ingot", "Tradeskill", "Metal & Stone" },
      { 242553, "Sanguine Garnet", "Tradeskill", "Jewelcrafting" },
      { 242298, "Argentleaf Tea", "Consumable", "Food & Drink" },
      { 237916, "Thalassian Competitor's Sword", "Weapon", "One-Handed Swords" },
      { 237904, "Thalassian Competitor's Plate Helm", "Armor", "Plate" },
    },
    [3] = {
      { 237015, "Sunfire Silk", "Tradeskill", "Cloth" },
      { 237366, "Dazzling Thorium", "Tradeskill", "Metal & Stone" },
      { 236780, "Nocturnal Lotus", "Tradeskill", "Herb" },
      { 242613, "Flawless Sanguine Garnet", "Tradeskill", "Jewelcrafting" },
      { 242275, "Royal Roast", "Consumable", "Food & Drink" },
      { 237928, "Dawnforged Long Blade", "Weapon", "One-Handed Swords" },
      { 237921, "Blood-Tempered Basinet", "Armor", "Plate" },
    },
    [4] = {
      { 242608, "Eversong Diamond", "Tradeskill", "Jewelcrafting" },
      { 243605, "Dawn Crystal", "Tradeskill", "Enchanting" },
      { 238529, "Majestic Hide", "Tradeskill", "Leather" },
      { 237843, "Magister's Mana Sword", "Weapon", "One-Handed Swords" },
      { 237832, "Spellbreaker's Cover", "Armor", "Plate" },
    },
    [5] = {
      { 19019, "Thunderfury, Blessed Blade of the Windseeker", "Weapon", "One-Handed Swords" },
      { 17182, "Sulfuras, Hand of Ragnaros", "Weapon", "Two-Handed Maces" },
    },
    extra = {
      { 42943, "Bloodied Arcanite Reaper", "Weapon", "Two-Handed Axes", 7 },
      { 120978, "Ashbringer", "Weapon", "Two-Handed Swords", 6 },
    },
  },
  forever = {
    [0] = {
      { 4865, "Ruined Pelt", "Miscellaneous", "Junk" },
      { 7073, "Broken Fang", "Miscellaneous", "Junk" },
      { 7074, "Chipped Claw", "Miscellaneous", "Junk" },
      { 3300, "Rabbit's Foot", "Miscellaneous", "Junk" },
    },
    [1] = {
      { 2589, "Linen Cloth", "Trade Goods", "Cloth" },
      { 2770, "Copper Ore", "Trade Goods", "Metal & Stone" },
      { 4306, "Silk Cloth", "Trade Goods", "Cloth" },
      { 2447, "Peacebloom", "Trade Goods", "Herb" },
      { 2318, "Light Leather", "Trade Goods", "Leather" },
      { 929, "Healing Potion", "Consumable", "Potions" },
      { 13446, "Major Healing Potion", "Consumable", "Potions" },
      { 13510, "Flask of the Titans", "Consumable", "Flasks" },
      { 8952, "Roasted Quail", "Consumable", "Food & Drink" },
      { 14047, "Runecloth", "Trade Goods", "Cloth" },
      { 7068, "Elemental Fire", "Trade Goods", "Elemental" },
      { 6948, "Hearthstone", "Miscellaneous", "Junk" },
    },
    [2] = {
      { 12360, "Arcanite Bar", "Trade Goods", "Metal & Stone" },
      { 13468, "Black Lotus", "Trade Goods", "Herb" },
      { 7078, "Essence of Fire", "Trade Goods", "Elemental" },
      { 6037, "Truesilver Bar", "Trade Goods", "Metal & Stone" },
      { 7910, "Star Ruby", "Trade Goods", "Other" },
      { 12363, "Arcane Crystal", "Trade Goods", "Other" },
      { 2555, "Recipe: Swiftness Potion", "Recipe", "Alchemy" },
      { 8212, "Wild Leather Leggings", "Armor", "Leather" },
    },
    [3] = {
      { 12620, "Enchanted Thorium Helm", "Armor", "Plate" },
      { 12777, "Blazing Rapier", "Weapon", "One-Handed Swords" },
      { 12618, "Enchanted Thorium Breastplate", "Armor", "Plate" },
      { 12632, "Storm Gauntlets", "Armor", "Mail" },
      { 12781, "Serenity", "Weapon", "One-Handed Maces" },
    },
    [4] = {
      { 12640, "Lionheart Helm", "Armor", "Plate" },
      { 12584, "Grand Marshal's Longsword", "Weapon", "One-Handed Swords" },
      { 15141, "Onyxia Scale Breastplate", "Armor", "Mail" },
      { 14152, "Robe of the Archmage", "Armor", "Cloth" },
      { 12641, "Invulnerable Mail", "Armor", "Mail" },
    },
    [5] = {
      { 19019, "Thunderfury, Blessed Blade of the Windseeker", "Weapon", "One-Handed Swords" },
      { 17182, "Sulfuras, Hand of Ragnaros", "Weapon", "Two-Handed Maces" },
    },
    extra = {
    },
  },
}

local FALLBACK_BY_CLIENT = {
  retail  = { 237359, 236963, 241305, 6948 },
  forever = { 2589, 2770, 929, 6948 },
}

local CLIENT = NS.SAMPLE_CLIENT == "forever" and "forever" or "retail"

NS.SampleItems = {
  BY_CLIENT = ITEMS_BY_CLIENT,            -- read-only, for the tests
  FALLBACK_BY_CLIENT = FALLBACK_BY_CLIENT, -- read-only, for the tests
  items = ITEMS_BY_CLIENT[CLIENT],
  fallback = FALLBACK_BY_CLIENT[CLIENT],
}

local byID
--- The running client's sample row for `itemID` as { itemID, name, itemType, itemSubType, quality },
--- a fresh table; nil for an id this client's table does not hold.
function NS.SampleItems.ByID(itemID)
  if not byID then
    byID = {}
    local items = NS.SampleItems.items
    for q = 0, 5 do
      for _, r in ipairs(items[q]) do byID[r[1]] = { r[1], r[2], r[3], r[4], q } end
    end
    for _, r in ipairs(items.extra) do byID[r[1]] = { r[1], r[2], r[3], r[4], r[5] } end
  end
  local r = byID[itemID]
  return r and { itemID = r[1], name = r[2], itemType = r[3], itemSubType = r[4], quality = r[5] } or nil
end
