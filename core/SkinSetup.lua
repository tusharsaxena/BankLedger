local addonName, NS = ...

-- core/SkinSetup.lua — the LibKa0s-Skin-1.0 seam: which skin this addon wears (skinning-§3).
--
-- Ka0s Loot History's seam of the same name is the pattern (LibKa0s docs/api/CONSUMERS.md cites
-- that file): the same members, the same degraded arm, the same one-half-at-a-time writes. What is
-- this addon's own is where the choice lives (settings.appearance, beside every other setting the
-- profile holds), the brand the Skin tab prints, and the owner tokens below.
--
-- ── WHAT IT PUBLISHES ────────────────────────────────────────────────────────────────────────
--
--   NS.Skin                 the owner's facade, `Skin:For("BankLedger")`: the painting vocabulary
--                           (Shell, TitleBar, Button, ...) and Token / Color / Resolve /
--                           OnLooksChanged. Every surface that draws reads its colors here.
--   NS.SKIN_TOKENS          this addon's owner tokens (LibKa0s-Skin-1.0 minor 7, skinning-§1):
--                           the colors it draws under Ka0s Default that no library token holds
--                           exactly. Registered with the owner; the degraded facade answers each
--                           one's `default`.
--   NS.DEFAULT_SKIN         the skin a new profile wears, `Skin:DefaultSkin()` (skinning-§2, Skin
--                           minor 18): Ka0s Default on Retail, WoW Forever on the Forever client;
--                           "ka0s" without the library. Read once here, at file load.
--   NS.SkinChoice()         the stored (source, skin) pair, read through NS.Schema:Get; "ka0s",
--                           NS.DEFAULT_SKIN before NS:InitDB has built the profile store.
--   NS.WriteSkinChoice(s,k,i,m) the write seam: both halves through NS.Schema:Set, the one seam
--                           `/bl set` and the panel already write through (architecture-§5); `i`,
--                           the Scope's `{ panel, fonts }`, writes the two exceptions, and `m`, the
--                           Font and texture section's `{ font, texture }`, writes the two
--                           overrides, "" for false (the skin's own); its `outline`, when not
--                           nil, writes the Font outline (LibKa0s v1.82.0, Skin minor 9, D-06).
--   NS.SKIN_OUTLINE_OPTIONS the outline row's values: "all", "hud", "off", the library's order.
--   NS.SkinOutline()        the stored Font outline mode; "hud" before NS:InitDB.
--   NS.ApplySkinOutline(m)  moves the applied Font outline: `Skin:SetOutline`, live; no argument
--                           applies the stored mode.
--   NS.ApplySkinIgnore(p,f) moves the applied exceptions: `Skin:SetIgnore`, live; no argument
--                           applies the stored pair, a nil half keeps that half.
--   NS.SkinOverride()       the stored overrides: font, texture, each an LSM key or false for the
--                           skin's own; false, false before NS:InitDB.
--   NS.ApplySkinOverride(f,t) moves the applied overrides: `Skin:SetOverride`, live; no argument
--                           applies the stored pair, a nil half keeps that half, false or "" clears.
--   NS.ApplySkinChoice(s,k) moves the applied skin: `Skin:SetChoice`, which resolves, repaints
--                           every frame recorded for this owner and THEN fires OnLooksChanged. No
--                           argument applies the stored pair (addon:OnInitialize, the profile
--                           events), and with it the stored exceptions, overrides and outline; a nil half
--                           keeps that half (each Skin tab row's onChange).
--   NS.SKIN_SOURCE_OPTIONS  the source row's values, and NS.SKIN_OPTIONS the skin row's (every
--   NS.SKIN_OPTIONS         registered skin, in the library's order). settings/Schema.lua reads both.
--   NS.SKIN_FALLBACK        the host copy of the Ka0s Default library tokens the degraded facade
--                           answers.
--   NS.SkinColor(name)      a color token as a call site writes it (three components when opaque),
--                           so a literal that became a token keeps its arity on Ka0s Default.
--   NS.SkinRGB(name)        a color token as a fresh { r, g, b } triple (the shape the Insights
--                           widgets hand their painters).
--   NS.SkinEscape(name)     a color token as a "|cffrrggbb" escape, rounded to the byte, so markup
--                           written as a literal keeps its bytes on Ka0s Default (|cff808080).
--   NS.SkinPanelEscape(name) the same escape for markup on this addon's SETTINGS PAGE: the skin's
--                           while the page wears it, the host copy's (the page's own, |cff808080
--                           for text.disabled) while the owner ignores its settings panel
--                           (`Skin:GetIgnore`, decision D-03 of the skin library follow-ups).
--   NS.SkinBar(t, r,g,b,a)  a bar of data (an Insights fill, a stacked segment, a strip bar): the
--                           owner's bar texture tinted r, g, b, a through `S.BarTexture`, recorded,
--                           so a skin switch or a Texture override re-applies it; SetColorTexture,
--                           the flat look, without it.
--   NS.QualityColor(q)      an item quality's r, g, b: the skin's q.* token where it sets one (a
--                           legibility override), else the client's ITEM_QUALITY_COLORS; nil for none.
--   NS.SkinPaintAce(w)      an AceGUI widget this addon acquired itself, painted for this owner:
--   NS.SkinPaintAceTree(c)  `Skin:PaintAce` / `Skin:PaintAceTree` with the owner bound (the facade
--                           carries neither). Nothing while the owner ignores its settings panel;
--                           release restores stock.
--   NS.SkinOnRelease(w, fn) host release work chained onto the widget's own OnRelease
--                           (`Skin:OnRelease`), so it and the skin's restore both run.
--   NS.MaybeShowSkinPicker() the first-run skin picker (LibKa0s OptionsSkinPicker 1, LibKa0s#64):
--                           `O.SkinPicker` while the profile's `pickerSeen` is false and the addon
--                           stands up; held to PLAYER_REGEN_ENABLED in combat. Answers the frame,
--                           or nil, "queued" behind another Ka0s addon's picker.
--   NS.HideSkinPicker()     takes a shown picker down (its pending preview put back) or out of the
--                           queue WITHOUT marking it seen: the stand-down, a profile that has seen
--                           it, and first on every profile event; drops a held combat deferral.
--   NS.SkinPickerSpec()     the spec MaybeShowSkinPicker hands O.SkinPicker.
--   NS.RunSkinVerb()        the reserved `/bl skin` verb's act (LibKa0s v1.82.0, OptionsSkinPicker
--                           minor 3, ruling D-16): `O.SkinVerb` with that spec, so it shows the
--                           picker a new profile shows whatever `pickerSeen` says; the library-
--                           absent line on nil, "absent". Answers the frame, or nil and the reason.
--
-- ── WHERE IT LOADS ───────────────────────────────────────────────────────────────────────────
--
-- After core/CoreSetup.lua, whose NS.ApplySkin the degraded facade's Shell routes to, and after
-- core/LauncherSetup.lua, whose NS.BRAND_NAME labels the owner (the Skin tab's copy confirmation), and before
-- every module that builds a frame, so NS.Skin exists for all of them. settings/Schema.lua reads
-- NS.SKIN_OPTIONS at file load and is far below. Nothing here reads the profile at load:
-- RegisterOwner calls `get` once, before AceDB exists, and it answers Ka0s Default; the profile's
-- pair is applied by NS.ApplySkinChoice right after NS:InitDB (core/BankLedger.lua). It registers
-- at FILE LOAD, never at PLAYER_LOGIN, so the EllesmereUI provider can offer the owner to
-- EllesmereUI before EllesmereUI dispatches its skins (skinning-§1, §5).
--
-- ── WHY A ROW'S onChange PASSES ONE HALF ─────────────────────────────────────────────────────
--
-- The Skin tab and another addon's "Copy to every Ka0s addon" both call Skin:SetChoice
-- FIRST and write the store after, one half at a time. A row reaction that re-applied the whole
-- stored pair would apply the half-written one in between: a second repaint, to a skin the player
-- never picked. Applying only the row's own half against the applied choice makes each write a
-- no-op (SetChoice is idempotent), so a pick is ONE effective SetChoice and one repaint, while a
-- bare `/bl set settings.appearance.skin obsidian` still repaints.
--
-- Nothing skin-related keys off SETTINGS_CHANGED. A surface that has to rebuild on a skin change
-- (markup built once, a pooled row) subscribes to NS.Skin.OnLooksChanged, which fires after the
-- new skin is resolved and the recorded frames are repainted.

local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)

local SOURCE_PATH, SKIN_PATH = "settings.appearance.source", "settings.appearance.skin"
local PANEL_PATH, FONTS_PATH = "settings.appearance.ignorePanel", "settings.appearance.ignoreFonts"
local FONT_PATH, TEXTURE_PATH = "settings.appearance.font", "settings.appearance.texture"
local OUTLINE_PATH = "settings.appearance.outline"
-- The source is the Ka0s skins on both clients; the skin is the client's (Skin:DefaultSkin, which
-- answers only a registered skin and else Ka0s Default). DropWatcher's seam is the precedent.
local SOURCE_DEFAULT = "ka0s"
NS.DEFAULT_SKIN = Skin and type(Skin.DefaultSkin) == "function" and Skin:DefaultSkin() or "ka0s"
local DEFAULT = NS.DEFAULT_SKIN
local OUTLINE_DEFAULT = "hud"

-- The owner tokens (skinning-§1; the rollout's decisions X1, X2 and X12). Each is a color this
-- addon draws under Ka0s Default whose exact value no library token holds, so it is declared here
-- rather than snapped to the nearest token, which would move a Ka0s Default pixel. `default` is
-- the literal the call site drew before it adopted, exactly; `follow` is the nearest library ROLE
-- token, whose value it takes in every other skin and under EllesmereUI. The namespace is `bl.`,
-- never a library family (the library refuses those). Read like any token: S.Color("bl.gold").
NS.SKIN_TOKENS = {
  -- The pale gold of a gold movement (BL-G1, DECISIONS BankLedger D4): a gold row's Item and
  -- Quality cells and its tooltip title, the session window's copy, the search suggestion. A
  -- meaning color: the row is money, not an item, so it has no quality. sem.gold is
  -- {1, 0.86, 0.55}, 0.05 off in green.
  ["bl.gold"]           = { default = { 1, 0.91, 0.55, 1 }, follow = "sem.gold" },
  -- (No token for the Insights legend swatch's tooltip line, BL-G2: the rollout's inventory ruled it
  -- rung 1. It is text.value, the legend label's own token, which is 0.80/0.80/0.82 under Ka0s
  -- Default and which no skin darkens.)
  --
  -- The Insights widgets' unknown-quality fallback (D9, ruled by X1 to stay exact): a quality id
  -- the client has no color for. sem.unknown is {0.6, 0.6, 0.6}, 0.02 off in blue.
  ["bl.qualityUnknown"] = { default = { 0.60, 0.60, 0.62, 1 }, follow = "sem.unknown" },
  -- (No token for the close control, BL-A1: it is the library's standard one, close.rest at rest and
  -- close.hot on hover in every skin, Ka0s Default included.)
}

-- The Ka0s Default LIBRARY tokens the DEGRADED facade answers, copied from the library and limited
-- to the ones this addon reads. Today they are the window edge core/CoreSetup.lua's pre-library
-- NS.ApplySkin draws. Both arms publish the table, so tests/test_surface_parity.lua can hold each
-- entry to the live library's Ka0s Default value: a copy that drifts goes red there. A surface
-- converted to a token adds the token here in the same change.
NS.SKIN_FALLBACK = {
  ["win.bg"]     = { 0.06, 0.06, 0.08, 0.92 },
  ["win.border"] = { 0, 0, 0, 1 },
  ["win.inner"]  = { 0.24, 0.24, 0.27, 0.85 },
  ["title.text"] = { 1, 0.82, 0, 1 },
  ["divider"]    = { 0.24, 0.24, 0.27, 0.85 },
  -- The windows' chrome (BL-02): the tab labels and underline, the flat buttons and their marks, the
  -- footers, the degraded test badge and every tooltip line the windows write.
  ["text.accent"]   = { 1, 0.82, 0, 1 },
  ["text.muted"]    = { 0.7, 0.7, 0.72, 1 },
  ["tab.onLine"]    = { 1, 0.82, 0, 1 },
  ["btn.bg"]        = { 0.1, 0.1, 0.12, 0.9 },
  ["btn.border"]    = { 0.24, 0.24, 0.27, 0.9 },
  ["btn.text"]      = { 1, 1, 1, 1 },
  ["btn.hover"]     = { 1, 0.82, 0, 1 },
  ["btn.icon"]      = { 0.85, 0.85, 0.85, 1 },
  ["text.disabled"] = { 0.5, 0.5, 0.5, 1 },
  ["sem.modeTest"]  = { 1, 0.15, 0.15, 1 },
  ["gtip.title"]    = { 1, 0.82, 0, 1 },
  ["gtip.body"]     = { 0.9, 0.9, 0.9, 1 },
  ["gtip.muted"]    = { 0.5, 0.5, 0.5, 1 },
  ["gtip.value"]    = { 1, 1, 1, 1 },
  ["gtip.subtle"]   = { 0.7, 0.7, 0.7, 1 },
  -- The History table and the session window's (BL-02): the header labels, arrows and chevrons, the
  -- pooled rows' stripe and hover, the cells' body text and the direction pair, the row menu (its
  -- edge is the muted-gold borderAlt) and its destructive entry, the client's white for an item of
  -- no known quality.
  ["list.header.text"] = { 1, 0.82, 0, 1 },
  ["icon.arrow"]    = { 1, 0.82, 0, 1 },
  ["list.header.arrow"] = { 1, 0.82, 0, 1 },
  ["list.stripe"]   = { 1, 1, 1, 0.08 },
  ["list.hover"]    = { 1, 0.82, 0, 0.16 },
  ["text.body"]     = { 0.9, 0.9, 0.9, 1 },
  ["menu.bg"]       = { 0.06, 0.06, 0.08, 0.98 },
  ["menu.border"]   = { 0, 0, 0, 1 },
  ["menu.borderAlt"] = { 0.62, 0.5, 0.18, 1 },
  ["menu.hover"]    = { 1, 0.82, 0, 0.15 },
  ["menu.text"]     = { 0.9, 0.9, 0.9, 1 },
  ["q.common"]      = { 1, 1, 1, 1 },
  ["sem.good"]      = { 0.35, 0.80, 0.45, 1 },
  ["sem.bad"]       = { 1, 0.33, 0.33, 1 },
  ["sem.danger"]    = { 1, 1 / 3, 1 / 3, 1 },
  -- Insights (BL-02): the KPI cards (their figure is text.highlight) and list panels, the section
  -- headings and rules, the chart chrome and series, the value gray, and the signed money and count
  -- escapes.
  ["text.heading"]  = { 1, 0.82, 0, 1 },
  ["text.highlight"] = { 1, 1, 1, 1 },
  ["text.value"]    = { 0.8, 0.8, 0.82, 1 },
  ["card.bg"]       = { 0.1, 0.1, 0.12, 0.85 },
  ["card.border"]   = { 0.24, 0.24, 0.27, 0.9 },
  ["panel.bg"]      = { 0.08, 0.08, 0.10, 0.6 },
  ["panel.border"]  = { 0.24, 0.24, 0.27, 0.7 },
  ["section.rule"]  = { 1, 0.82, 0, 0.35 },
  ["chart.axis"]    = { 0.45, 0.45, 0.5, 0.8 },
  ["chart.axisAlt"] = { 0.55, 0.55, 0.60, 0.9 },
  ["chart.bar"]     = { 0.40, 0.60, 0.95, 0.9 },
  ["chart.track"]   = { 1, 1, 1, 0.06 },
  ["chart.other"]   = { 0.55, 0.62, 0.72, 1 },
  -- Insights' categorical palette: three seven-hue ramps (a list of colors, held entry by entry).
  ["chart.series"]  = {
    { 0.90, 0.25, 0.25, 1 }, { 0.95, 0.55, 0.15, 1 }, { 0.88, 0.82, 0.22, 1 }, { 0.35, 0.75, 0.38, 1 },
    { 0.28, 0.55, 0.90, 1 }, { 0.42, 0.38, 0.82, 1 }, { 0.72, 0.42, 0.86, 1 },
    { 0.97, 0.58, 0.58, 1 }, { 0.98, 0.76, 0.50, 1 }, { 0.94, 0.90, 0.55, 1 }, { 0.60, 0.87, 0.63, 1 },
    { 0.58, 0.76, 0.97, 1 }, { 0.68, 0.64, 0.92, 1 }, { 0.86, 0.68, 0.94, 1 },
    { 0.62, 0.18, 0.18, 1 }, { 0.70, 0.40, 0.10, 1 }, { 0.60, 0.56, 0.12, 1 }, { 0.18, 0.52, 0.28, 1 },
    { 0.15, 0.38, 0.66, 1 }, { 0.28, 0.24, 0.58, 1 }, { 0.50, 0.28, 0.62, 1 },
  },
  ["sem.goodAlt"]   = { 0.25, 1, 0.25, 1 },
  ["sem.badAlt"]    = { 1, 0.25, 0.25, 1 },
  -- The close control (modules/Browser_Chrome.lua B:MakeCloseButton, BL-A1): the art at rest and on hover.
  ["close.rest"]    = { 0.7, 0.7, 0.72, 1 },
  ["close.hot"]     = { 1, 0.3, 0.3, 1 },
}

--- A color token's components AS A CALL SITE WRITES THEM: r, g, b for an opaque color and r, g, b,
--- a otherwise (the library's own text and vertex rule), so a site that passed three components
--- before it read a token still passes three on Ka0s Default. nil for a token the skin leaves alone.
--- Read through NS.Skin at call time, so it answers the live skin, or the host copy degraded.
function NS.SkinColor(name)
  local r, g, b, a = NS.Skin.Color(name)
  if r == nil then return nil end
  if a == nil or a == 1 then return r, g, b end
  return r, g, b, a
end

--- A color token as a fresh { r, g, b } triple (nil for a token the skin leaves alone).
function NS.SkinRGB(name)
  local r, g, b = NS.Skin.Color(name)
  if r == nil then return nil end
  return { r, g, b }
end

--- A color token as a "|cffrrggbb" escape, each channel rounded to the nearest byte (1/3 is 55,
--- .5 is 80), so markup a call site wrote as a literal keeps its bytes on Ka0s Default. nil for a
--- token the skin leaves alone.
local function escape(r, g, b)
  local function byte(v) return math.floor(v * 255 + 0.5) end
  return ("|cff%02x%02x%02x"):format(byte(r), byte(g), byte(b))
end

function NS.SkinEscape(name)
  local r, g, b = NS.Skin.Color(name)
  if r == nil then return nil end
  return escape(r, g, b)
end

--- A color token as an escape for markup on this addon's settings page, where the Scope's "Ignore
--- settings panel" decides the look (decision D-03 of the skin library follow-ups: a host paint on
--- a settings page gates on the public Skin:GetIgnore, so one page never mixes stock and skinned).
--- While the page wears the skin it is NS.SkinEscape. While the owner ignores its settings panel it
--- is the host copy's value, which is what the page drew before skins (text.disabled is |cff808080,
--- the library's own stock id gray), or nil for a token the host copy does not hold. Degraded there
--- is no Scope, and the facade answers the host copy anyway.
function NS.SkinPanelEscape(name)
  if Skin and type(Skin.GetIgnore) == "function" and Skin:GetIgnore(addonName) then
    local c = NS.SKIN_FALLBACK[name]
    if not c then return nil end
    return escape(c[1], c[2], c[3])
  end
  return NS.SkinEscape(name)
end

--- An item quality as "rrggbb" for markup on this addon's settings page (the Minimum quality labels,
--- core/Constants.lua C.QualityOptions; SD-SK-BL.2), gated on the Scope as NS.SkinPanelEscape is: the
--- skin's q.* through NS.QualityColor while the page wears the skin, nil while the owner ignores its
--- settings panel or the quality has no color, so the caller draws the client's own.
function NS.SkinPanelQualityHex(q)
  if Skin and type(Skin.GetIgnore) == "function" and Skin:GetIgnore(addonName) then return nil end
  local r, g, b = NS.QualityColor(q)
  if r == nil then return nil end
  return escape(r, g, b):sub(-6)
end

--- A bar of data in the owner's bar texture, tinted r, g, b, a. Never a track, a rule, an axis, a
--- swatch chip, a stripe or a highlight: those stay flat colors. Read through NS.Skin at call time.
--- A facade without BarTexture, or a target that is neither a Texture nor a StatusBar (which the
--- primitive leaves alone), paints today's flat color, so no bar ever goes unpainted.
function NS.SkinBar(tex, r, g, b, a)
  if type(tex) ~= "table" then return end
  local paint = NS.Skin and NS.Skin.BarTexture
  local kind = type(tex.GetObjectType) == "function" and tex:GetObjectType() or nil
  if type(paint) == "function" and (kind == "Texture" or kind == "StatusBar") then
    return paint(tex, r, g, b, a)
  end
  if type(tex.SetColorTexture) == "function" then tex:SetColorTexture(r, g, b, a) end
end

-- The six qualities the skin schema names (q.poor .. q.legendary); every other quality (artifact,
-- heirloom, token) is the client's color under every skin.
local QUALITY_TOKEN = { [0] = "q.poor", "q.common", "q.uncommon", "q.rare", "q.epic", "q.legendary" }

--- An item quality's r, g, b. The q.* tokens: Ka0s Default writes the client's own colors out, a
--- skin may override them for legibility (never re-hue them: skinning-§4). nil for a quality the
--- client has no color for, so a caller keeps its own fallback.
function NS.QualityColor(q)
  local name = QUALITY_TOKEN[q]
  if name then
    local r, g, b = NS.Skin.Color(name)
    if r ~= nil then return r, g, b end
  end
  local c = ITEM_QUALITY_COLORS and q ~= nil and ITEM_QUALITY_COLORS[q]
  if c then return c.r, c.g, c.b end
  return nil
end

-- The Font outline modes (LibKa0s-Skin-1.0 minor 9's OUTLINE_MODES), with the Skin tab's words.
NS.SKIN_OUTLINE_OPTIONS = {
  { value = "all", text = "All text" },
  { value = "hud", text = "HUD text only" },
  { value = "off", text = "Off" },
}

NS.SKIN_SOURCE_OPTIONS = {
  { value = "ka0s", text = "Ka0s skins" },
  { value = "eui",  text = "EllesmereUI" },
}

-- The skin row's values: every registered skin, Ka0s Default first. Without the library the one
-- skin the degraded facade can draw.
NS.SKIN_OPTIONS = {}
if Skin and type(Skin.Skins) == "function" then
  for _, def in ipairs(Skin:Skins()) do
    NS.SKIN_OPTIONS[#NS.SKIN_OPTIONS + 1] = { value = def.key, text = def.label or def.key }
  end
end
if #NS.SKIN_OPTIONS == 0 then NS.SKIN_OPTIONS[1] = { value = DEFAULT, text = "Ka0s Default" } end

--- The stored pair, lazily and nil-safely: the client's default until the profile store exists.
function NS.SkinChoice()
  local S = NS.Schema
  if not (NS.db and S and S.Get) then return SOURCE_DEFAULT, DEFAULT end
  return S:Get(SOURCE_PATH) or SOURCE_DEFAULT, S:Get(SKIN_PATH) or DEFAULT
end

--- A stored override as the profile keeps it: the LSM key, or "" for the skin's own (false, nil, "").
local function storedKey(v)
  if type(v) == "string" and v ~= "" then return v end
  return ""
end

--- The write seam: every half through NS.Schema:Set (validate, store, the [Set] line, onChange).
--- `media` is `{ font = key|false, texture = key|false, outline = mode|nil }`: the Skin tab's Font
--- and texture pick, its Font outline and another addon's copy all hand it here, after
--- Skin:SetOverride / Skin:SetOutline moved the applied look, so each row's onChange re-applies its
--- own half as a no-op. A nil outline leaves the stored mode alone.
function NS.WriteSkinChoice(source, skin, ignore, media)
  local S = NS.Schema
  if not (NS.db and S and S.Set) then return end
  if source ~= nil then S:Set(SOURCE_PATH, source) end
  if skin ~= nil then S:Set(SKIN_PATH, skin) end
  if type(ignore) == "table" then
    S:Set(PANEL_PATH, ignore.panel == true)
    S:Set(FONTS_PATH, ignore.fonts == true)
  end
  if type(media) == "table" then
    S:Set(FONT_PATH, storedKey(media.font))
    S:Set(TEXTURE_PATH, storedKey(media.texture))
    if media.outline ~= nil then S:Set(OUTLINE_PATH, media.outline) end
  end
end

--- The stored Font outline mode, nil-safely: "hud" until the profile store exists.
function NS.SkinOutline()
  local S = NS.Schema
  if not (NS.db and S and S.Get) then return OUTLINE_DEFAULT end
  return S:Get(OUTLINE_PATH) or OUTLINE_DEFAULT
end

--- The stored overrides, nil-safely: each an LSM key, or false for the skin's own; false, false
--- until the profile store exists.
function NS.SkinOverride()
  local S = NS.Schema
  if not (NS.db and S and S.Get) then return false, false end
  local font, texture = storedKey(S:Get(FONT_PATH)), storedKey(S:Get(TEXTURE_PATH))
  return font ~= "" and font or false, texture ~= "" and texture or false
end

--- The stored exceptions, nil-safely: false, false until the profile store exists.
local function storedIgnore()
  local S = NS.Schema
  if not (NS.db and S and S.Get) then return false, false end
  return S:Get(PANEL_PATH) == true, S:Get(FONTS_PATH) == true
end

-- ── the first-run skin picker (LibKa0s OptionsSkinPicker 1, LibKa0s#64) ───────────────────────
--
-- Ka0s Loot History's picker seam is the pattern, member for member (the rollout's X6 and O3).
--
-- WHEN. Once after login (addon:OnEnterWorld, two seconds in, on an AceTimer handle the stand-down
-- cancels), after OnInitialize applied the stored skin; and again after every profile event
-- (NS.OnProfileEvent), because a new, copied or reset profile carries its own `pickerSeen`. Never
-- while the addon stands down, and never in combat: a start in combat is held for the
-- PLAYER_REGEN_ENABLED edge on a one-shot private bus target, one target at most.
--
-- SEEN. The library calls `onClose` once per showing, by any route the player takes (Apply, its
-- close control, the gear, Escape), and once for a picker still queued behind another Ka0s addon's
-- when that addon's "Apply to all Ka0s addons" dismisses it unshown; that is the one write of
-- `pickerSeen`, through NS.Schema:Set. A close this addon makes itself (NS.HideSkinPicker: the
-- stand-down, a profile event) is not the player's and writes nothing.
--
-- PREVIEW. A pick only previews: the Skin major moves and the addon repaints, but `set`
-- (NS.WriteSkinChoice) runs only on Apply, the gear or Apply to all. The close control and Escape
-- put back the stored choice as it reads at the close (the library's revert reads `get`). A profile
-- event takes the picker down FIRST (NS.OnProfileEvent), before the new profile's skin is applied,
-- so the new profile's whole pair is what is left worn.
--
-- THE PREVIEW (spec.preview, LibKa0s OptionsSkinPicker 11; Ka0sAddonsCommonTasks
-- docs/2026-11-03-SMOKE_ROUND6/, item R6-PV, the lead's call 2: test mode, `/bl test`; it replaces
-- DECISIONS BankLedger D8's enter-only eye). The ledger window in test mode, so the player sees the
-- skin on this addon's own frames. When the picker shows with test mode off and the ledger window
-- hidden, the library enters test mode; the eye turns it off and on; every close (Apply, the close
-- control, the gear, Escape, NS.HideSkinPicker) puts back the state the picker opened on. `enter`
-- and `exit` are LT:SetTestMode, the one path the Master controls checkbox, `/bl test` and the
-- combat ending take, so the checkbox and the launcher follow and the start's refusals still apply
-- (combat, a running simulation, General visibility), printed as `/bl test` prints them. A STOP
-- never hides anything on its own, so `exit` closes the ledger window only when this preview's
-- `enter` was what opened it; a window the player opened stays open on real data. The close does
-- the same for a window the preview opened that is still up (a pull ended test mode under the
-- picker, or the restore's start reopened a window the player had closed).
--
-- QUEUED. One picker is up at a time across every Ka0s addon: while another addon's is up,
-- O.SkinPicker queues this one and answers nil, "queued", which NS.MaybeShowSkinPicker passes
-- through; it shows when the other closes.

local PICKER_PATH = "settings.appearance.pickerSeen"
local pickerTarget       -- the one-shot PLAYER_REGEN_ENABLED target, while a start is held
local quietClose = false -- true while NS.HideSkinPicker takes the picker down
local pickerUp = false   -- true from the trace of a showing to the trace of its close

--- The picker's three trace lines (debug-logging-§8): held for combat, shown, closed. It turns test
--- mode on by itself, so without them the log shows sample rows nobody asked for. `/bl skin` refused
--- in combat is the library's `[Cfg]` line.
local function tracePicker(what)
  if NS.State.debug and NS.Debug then NS.Debug("UI", "skin picker %s", what) end
end

--- A showing began. Every route ends in the library's own show (the login start, the notice's retry,
--- `/bl skin`, the queue behind another addon's picker), and the first thing that asks of the host is
--- the preview's `isActive`, before it enters test mode; that is where NS.SkinPickerSpec calls this.
local function pickerShown()
  if pickerUp then return end
  pickerUp = true
  tracePicker("shown")
end

local previewOpened = false -- true while the ledger window is up because the preview's enter opened it

--- Test mode on? The Test mode row's own `get` and the launcher's `isTestMode` read the same.
local function previewActive()
  local LT = NS.LedgerTable
  return LT ~= nil and LT.IsTestMode ~= nil and LT:IsTestMode() and true or false
end

--- The ledger window shown? The launcher's `isWindowShown` reads the same.
local function previewShown()
  local f = NS.Browser and NS.Browser.GetWindow and NS.Browser:GetWindow()
  return NS.Util.FadeShown(f)   -- logical: false while it fades out (FF-2)
end

--- Test mode on through LT:SetTestMode, which opens the ledger window itself; a refused start prints
--- its own line. Notes whether this call is what put the window up.
local function previewEnter()
  local LT = NS.LedgerTable
  if not (LT and LT.SetTestMode) then return false end
  local hidden = not previewShown()
  local on, refusal = LT:SetTestMode(true)
  if refusal and NS.Print then NS.Print(refusal) end
  if on and hidden and previewShown() then previewOpened = true end
  return on and true or false
end

--- Test mode off through LT:SetTestMode, and the ledger window closed (B:Hide, `/bl hide`'s call)
--- when the preview's enter opened it.
local function previewExit()
  local LT = NS.LedgerTable
  if not (LT and LT.SetTestMode) then return false end
  LT:SetTestMode(false)
  if previewOpened then
    previewOpened = false
    if NS.Browser and NS.Browser.Hide then NS.Browser:Hide() end
  end
  return true
end

--- The close, by any route (the library has already put the preview's mode back): a ledger window
--- the preview opened and nothing has closed yet is closed (B:Hide), so the window is back as the
--- picker found it, hidden. That covers a pull that ended test mode under the picker (the mode owes
--- no restore, and a stop never hides) and a restore whose start reopened a window the player had
--- closed. Then, on the player's close, the picker seen and nothing else (the library's put-back
--- wears the stored choice already).
local function pickerClosed()
  if pickerUp then
    pickerUp = false
    tracePicker("closed")
  end
  if previewOpened then
    previewOpened = false
    if NS.Browser and NS.Browser.Hide then NS.Browser:Hide() end
  end
  if quietClose then return end
  local S = NS.Schema
  if not (NS.db and S and S.Set) then return end
  S:Set(PICKER_PATH, true)
end

function NS.SkinPickerSpec()
  -- One spec, one showing at most: after its close the library may still ask isActive (a preview
  -- restore parked through combat), and that is not a new showing.
  local over = false
  return {
    owner = addonName, get = NS.SkinChoice, set = NS.WriteSkinChoice,
    -- The gear's default: O.OpenOptionsPanel("general") opens that page's own subcategory, then
    -- O.SelectTab("general", "Appearance"), the Skin tab's key on the General page. "general" is
    -- the key settings/Panel.lua gives O.RegisterOptionsPage and the panel's pageKey (the library
    -- matches it exactly; the page's display name "General" opens the landing page instead), and
    -- "Appearance" is the group of the skipRender appearance rows.
    page = "general", tab = "Appearance",
    preview = {
      mode = "test", enter = previewEnter, exit = previewExit,
      isActive = function()
        if not over then pickerShown() end
        return previewActive()
      end,
      isShown = previewShown,
    },
    onClose = function()
      over = true
      pickerClosed()
    end,
  }
end

local function dropPickerDeferral()
  if pickerTarget then pickerTarget:UnregisterAllEvents(); pickerTarget = nil end
end

--- True while this profile has not closed the picker and the addon stands up.
local function pickerDue()
  local S = NS.Schema
  if not (NS.db and S and S.Get) then return false end
  if NS.IsStoodDown and NS.IsStoodDown() then return false end
  return S:Get(PICKER_PATH) == false
end

--- Take a shown picker down (its pending preview put back) or out of the queue WITHOUT marking it
--- seen, and drop a held combat start: the stand-down, a profile that has seen it, and first on
--- every profile event.
function NS.HideSkinPicker()
  dropPickerDeferral()
  local O = NS.Helpers
  if not (O and type(O.HideSkinPicker) == "function") then return end
  quietClose = true
  local ok, err = pcall(O.HideSkinPicker)
  quietClose = false
  if not ok then error(err, 0) end
end

--- Show the picker when this profile has not seen it: answers O.SkinPicker's frame, or nil, "queued"
--- while another Ka0s addon's picker is up (it shows when that one closes), or nil.
function NS.MaybeShowSkinPicker()
  local O = NS.Helpers
  if not (O and type(O.SkinPicker) == "function") then return nil end
  if not pickerDue() then
    NS.HideSkinPicker()
    return nil
  end
  if InCombatLockdown and InCombatLockdown() then
    if pickerTarget then return nil end
    pickerTarget = NS.NewBusTarget and NS.NewBusTarget()
    if not pickerTarget then return nil end
    if not NS.SkinNoticePending() then tracePicker("held: in combat") end
    NS.RegisterEventSafely(pickerTarget, "PLAYER_REGEN_ENABLED", function()
      dropPickerDeferral()
      NS.MaybeShowSkinPicker()
    end)
    return nil
  end
  return O.SkinPicker(NS.SkinPickerSpec())
end

-- ── the one-time skin notice (LibKa0s OptionsSkinPicker minor 9, SG-L3) ────────────────────────
-- A release that wants every account to learn skins exist raises lib.SKIN_NOTICE_VERSION. The first
-- addon to ask in a session claims the notice and shows the picker; every other addon records the
-- version and stays quiet. The record is `db.global.skinNotice`, a number: account-wide, so a profile
-- switch never shows it twice. In combat nothing is claimed; it asks again every five seconds until combat ends.
--
-- The retry is the library's (O.SkinNoticeArm, LibKa0s OptionsSkinPickerQueue minor 2, LIB-PCS-25):
-- one cancelable retry, armed on "combat" and asked again while combat lasts, recording only while
-- the addon is stood down. It is scheduled as an AceTimer on NS.addon (BLS-4), so NS.StandDown's
-- CancelAllTimers reaches it too, and NS.CancelSkinNotice puts it out through the handle, so the
-- next stand-up can wait again. A retry that fires stood down does nothing, records nothing included.
local notice = nil   -- the O.SkinNoticeArm handle, built on the first ask

function NS.CancelSkinNotice()
    if notice then notice.Cancel() end
end

--- Is the notice waiting out combat? Its own held line is then in the log already.
function NS.SkinNoticePending()
    return notice ~= nil and notice.Pending()
end

local function noticeGlobal()
    local d = NS.db or (NS.addon and NS.addon.db)
    return d and d.global or nil
end

local noticeStore = {
    get = function() local g = noticeGlobal(); return g and g.skinNotice or nil end,
    set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v end end,
}

local function scheduleRetry(delay, fn)
    local ad = NS.addon
    if ad and ad.ScheduleTimer then return ad:ScheduleTimer(fn, delay) end
    return nil
end

local function cancelRetry(handle)
    local ad = NS.addon
    if ad and ad.CancelTimer then ad:CancelTimer(handle) end
end

local function isStoodDown()
    return NS.IsStoodDown ~= nil and NS.IsStoodDown() and true or false
end

function NS.MaybeShowSkinNotice()
    local O = NS.Helpers
    if not (O and type(O.SkinNoticeArm) == "function" and noticeGlobal()) then return nil, "unavailable" end
    notice = notice or O.SkinNoticeArm(function() return NS.SkinPickerSpec() end, noticeStore, {
        isStoodDown = isStoodDown, schedule = scheduleRetry, cancel = cancelRetry,
    })
    local waiting = notice.Pending() or pickerTarget ~= nil
    local frame, why = notice.Ask()
    if why == "combat" and not waiting then tracePicker("held: in combat") end
    return frame, why
end

local pickerFirstRun = NS.MaybeShowSkinPicker
function NS.MaybeShowSkinPicker()
    local frame, why = NS.MaybeShowSkinNotice()
    if frame or why == "queued" then return frame, why end
    return pickerFirstRun()
end

--- `/bl skin` (settings/Schema.lua's `skin` row). The library prints its own lines: combat on every
--- call, queued behind another addon's picker, unavailable. The dispatcher refuses the verb while the
--- addon is disabled, so this never checks. Without LibKa0s the Options stub answers nil, "absent".
function NS.RunSkinVerb()
  local O = NS.Helpers
  local win, why
  if O and type(O.SkinVerb) == "function" then win, why = O.SkinVerb(NS.SkinPickerSpec()) else why = "absent" end
  if win == nil and why == "absent" and NS.Print then
    NS.Print(NS.L["%s is unavailable: the LibKa0s library did not load."]:format("/bl skin"))
  end
  return win, why
end

-- AceGUI keeps ONE callback per event name (options-ui-§19). Without the library's chain there is
-- no skin restore to share the release with, so the host's work takes the callback, as it did
-- before the skin engine.
local function releaseByCallback(widget, fn)
  if type(widget) ~= "table" or type(fn) ~= "function" or type(widget.SetCallback) ~= "function" then
    return nil
  end
  widget:SetCallback("OnRelease", function(w) fn(w) end)
  return fn
end

-- ── the degraded arm ─────────────────────────────────────────────────────────────────────────

if not Skin then
  local function color(name)
    local c = NS.SKIN_FALLBACK[name]
    local t = NS.SKIN_TOKENS[name]
    if not c and t then c = t.default end
    if c then return c[1], c[2], c[3], c[4] or 1 end
  end
  local function noop() end
  local S = { owner = addonName, apiVersion = 3, FROM_SKIN = "@skin" }
  -- Every vocabulary name answers, and a primitive with no host meaning is a no-op that never
  -- raises (Shell, TitleBar, Divider, Text and BarTexture draw today's look from the host copy).
  -- The list is LibKa0s-Skin-1.0's VOCAB; tests/test_surface_parity.lua holds this table to the
  -- live facade key for key.
  for _, name in ipairs({
    "Shell", "Panel", "Inset", "FadeRegions", "FadeNineSlice", "Button", "WhiteButtonLabel",
    "StateButtonLabel", "EditBox", "Checkbox", "Dropdown", "ScrollBar", "Tab", "SetTabSelection",
    "CloseButton", "PageButton", "SquareIcon", "SortHeaderBar", "Font", "White", "ApplyBarFill",
    "GetAccentColor", "GetPanelColor", "GetFont",
    "TitleBar", "Divider", "Footer", "Card", "Slider", "NavItem", "Drawer", "ListRow", "MenuFrame",
    "Tooltip", "Strip", "Cover", "Text", "ChartStyle", "BarStyle", "IconBorder", "GlowColor",
    "BarTexture", "FontFlags", "HudFontSize", "Mark",
    -- LibKa0s v1.85.0: nil is each getter's degraded answer, and BarGloss and HoverArt draw nothing.
    -- This addon has no HUD, so none of the six has a caller; they answer so a future one degrades
    -- quietly.
    "HudTextColor", "HudLabelColor", "BarFillColor", "HudShadow", "BarGloss", "HoverArt",
    -- LibKa0s v1.85.0 round 5: S.Header places a header's children on the band and is a no-op
    -- here; S.Band (below) answers nil, because without the library no Shell draws a band.
    "Header",
  }) do S[name] = noop end
  S.Band = function() return nil end

  S.Token = function(name)
    local t = NS.SKIN_TOKENS[name]
    return NS.SKIN_FALLBACK[name] or (t and t.default)
  end
  S.Color = color
  -- LibKa0s v1.129.0 (Skin minor 19): a token's inline escape around `text` from the host copy, the
  -- bytes the live S.Escape writes (each channel clamped and rounded, alpha dropped), and
  -- tostring(text) alone for a token with no color.
  S.Escape = function(token, text)
    local r, g, b = color(token)
    if type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then return tostring(text) end
    local function ch(x)
      if x > 1 then x = 1 elseif x < 0 then x = 0 end
      return math.floor(x * 255 + 0.5)
    end
    return ("|cff%02x%02x%02x%s|r"):format(ch(r), ch(g), ch(b), tostring(text))
  end
  S.Resolve = function(kind, value, fromSkin)
    if fromSkin or value == S.FROM_SKIN then return S.Token(kind) end
    return value
  end
  S.OnLooksChanged = function(fn) return fn end   -- the skin never changes without the library
  S.IsEnabled = function() return false end
  S.GetStyle = function() return "ka0s:" .. DEFAULT end

  -- The window edge is CoreSetup's pre-library skin, byte for byte what a working install draws.
  S.Shell = function(frame) if NS.ApplySkin then NS.ApplySkin(frame) end end
  -- A title bar's text in the title color, the one NS.ApplySkin gives a shelled frame's `title`.
  S.TitleBar = function(bar, opts)
    local fs = (type(opts) == "table" and opts.text) or (bar and (bar.title or bar.text))
    if fs and fs.SetTextColor then fs:SetTextColor(color("title.text")) end
  end
  -- A role ("heading", "disabled") or, as the live S.Text takes since SkinPaintExtras minor 5, a
  -- token's own name.
  S.Text = function(fs, role)
    local name = role == "title" and "title.text" or tostring(role)
    if not (NS.SKIN_FALLBACK[name] or NS.SKIN_TOKENS[name]) then name = "text." .. tostring(role) end
    local r, g, b, a = color(name)
    if r and fs and fs.SetTextColor then fs:SetTextColor(r, g, b, a) end
  end
  -- A rule: a texture colored in place, or a frame given one texture filling it (made once).
  local rules = setmetatable({}, { __mode = "k" })
  S.Divider = function(target, opts)
    if type(target) ~= "table" then return end
    local r, g, b, a = color(type(opts) == "table" and opts.token or "divider")
    if not r then return end
    local tex = target
    if type(target.GetObjectType) == "function" and target:GetObjectType() ~= "Texture" then
      tex = rules[target]
      if not tex and type(target.CreateTexture) == "function" then
        tex = target:CreateTexture(nil, "ARTWORK")
        if type(tex) == "table" and tex.SetAllPoints then tex:SetAllPoints(target) end
        rules[target] = tex
      end
    end
    if type(tex) == "table" and type(tex.SetColorTexture) == "function" then tex:SetColorTexture(r, g, b, a) end
  end
  -- The flat-control box the windows drew before the skin engine: WHITE8X8 under a 1px edge, inset
  -- by one (Loot History's degraded arm, the same shapes).
  local WHITE = "Interface\\Buttons\\WHITE8X8"
  local function box(frame, fill, edge)
    if type(frame) ~= "table" or type(frame.SetBackdrop) ~= "function" then return false end
    frame:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1,
                        insets = { left = 1, right = 1, top = 1, bottom = 1 } })
    frame:SetBackdropColor(color(fill))
    frame:SetBackdropBorderColor(color(edge))
    return true
  end
  -- Insights' KPI card and list panel (modules/InsightsWidgets.lua): the box alone, its texts are the
  -- card's own S.Text calls.
  S.Card = function(frame) box(frame, "card.bg", "card.border") end
  S.Panel = function(frame) box(frame, "panel.bg", "panel.border") end
  -- The flat bar button (modules/Browser.lua) and the export modal's (modules/Export.lua): the box,
  -- a white label (`btn.text`) that turns gold under the pointer, the mark at .85.
  S.Button = function(btn)
    if not box(btn, "btn.bg", "btn.border") then return end
    local fs = rawget(btn, "text")
    if type(fs) == "table" and fs.SetTextColor then fs:SetTextColor(NS.SkinColor("btn.text")) end
    local icon = rawget(btn, "icon")
    if type(icon) == "table" and icon.SetVertexColor then icon:SetVertexColor(NS.SkinColor("btn.icon")) end
    if type(btn.HookScript) == "function" and type(fs) == "table" and fs.SetTextColor then
      btn:HookScript("OnEnter", function() fs:SetTextColor(NS.SkinColor("btn.hover")) end)
      btn:HookScript("OnLeave", function() fs:SetTextColor(NS.SkinColor("btn.text")) end)
    end
  end
  -- The close control (modules/Browser_Chrome.lua B:MakeCloseButton, BL-A1): the library's look from the
  -- host copy, its art (`icon`, else `glyph`) in close.rest, close.hot under the pointer.
  S.CloseButton = function(btn)
    if type(btn) ~= "table" then return end
    local icon = rawget(btn, "icon")
    local art = icon or rawget(btn, "glyph")
    local method = icon and "SetVertexColor" or "SetTextColor"
    if type(art) ~= "table" or type(art[method]) ~= "function" then return end
    local function tint(name)
      local r, g, b = color(name)
      if r then art[method](art, r, g, b) end
    end
    tint("close.rest")
    if type(btn.HookScript) == "function" then
      btn:HookScript("OnEnter", function() tint("close.hot") end)
      btn:HookScript("OnLeave", function() tint("close.rest") end)
    end
  end
  -- The History row menu (modules/LedgerTable.lua EnsureRowMenu): the WHITE8X8 box with no insets,
  -- its fill, and the muted-gold edge (`alt`).
  S.MenuFrame = function(frame, opts)
    if type(frame) ~= "table" or type(frame.SetBackdrop) ~= "function" then return end
    frame:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    frame:SetBackdropColor(color("menu.bg"))
    frame:SetBackdropBorderColor(color(type(opts) == "table" and opts.alt and "menu.borderAlt" or "menu.border"))
  end
  -- A bar of data as it was drawn before the skin engine: the flat color, no texture.
  S.BarTexture = function(tex, r, g, b, a)
    if type(tex) == "table" and type(tex.SetColorTexture) == "function" then tex:SetColorTexture(r, g, b, a) end
  end
  -- The font flags and the HUD size (LibKa0s v1.82.0, SkinPaintExtras minor 7), never nil, since
  -- SetFont reads nil flags as none and refuses a nil size. FontFlags answers a picked flag as is,
  -- and for From skin ("@skin") or nothing "OUTLINE" on HUD text but "" on window text
  -- (`where == "window"`), the live library's answer while fonts are ignored, the closest live match
  -- for a stock-look load; HudFontSize a positive size as is, else Ka0s Default's 12, the size the
  -- HUD draws at without a skin to scale it. Nothing in this addon calls either today; they answer
  -- so a future caller (window text only here) degrades to a value rather than to nil.
  S.FontFlags = function(v, where)
    if type(v) == "string" and v ~= S.FROM_SKIN then return v end
    return where == "window" and "" or "OUTLINE"
  end
  S.HudFontSize = function(size)
    local n = tonumber(size)
    return (n and n > 0) and n or 12
  end
  -- LibKa0s v1.85.0 (SkinPaintExtras minor 9): a string a caller concatenates, so never nil. The
  -- History table's marks read icon.arrow, so the tint is the host copy's; a token it does not hold
  -- draws the art's own color.
  S.MarkText = function(path, size, token)
    size = size or 14
    local r, g, b = color(token or "icon.tint")
    if not r then return ("|T%s:%d:%d|t"):format(path, size, size) end
    local function byte(v) return math.floor(v * 255 + 0.5) end
    return ("|T%s:%d:%d:0:0:64:64:0:64:0:64:%d:%d:%d|t"):format(path, size, size, byte(r), byte(g), byte(b))
  end
  -- The re-cut v1.85.0 (SkinPaintExtras minor 14; since LibKa0s v1.91.0 the live member is in
  -- SkinPaintHud.lua, minor 1, unchanged): the one member that must draw, or a caller's
  -- string has no face. The stub of the library's Options document, *Moving to this version*, step
  -- 7: no skin to read, so the face falls straight to the client's and flags go through FontFlags,
  -- which never hands SetFont the "@skin" sentinel. Both shadow arms are written, so a cleared
  -- shadow clears.
  S.HudFont = function(fs, opts)
    opts = type(opts) == "table" and opts or {}
    local face = opts.face
    if type(face) ~= "string" or face == "" then face = STANDARD_TEXT_FONT end
    if type(face) ~= "string" then return nil end
    fs:SetFont(face, S.HudFontSize(opts.size), S.FontFlags(opts.flags))
    local on = opts.shadow and true or false
    fs:SetShadowColor(0, 0, 0, on and 1 or 0)
    fs:SetShadowOffset(on and 1 or 0, on and -1 or 0)
  end
  -- The re-cut v1.85.0 (SkinPaintExtras minor 15): with no skin the stored border stands, so the
  -- stub answers its first three arguments. No caller here; it must not lose a future one's border.
  S.BarBorder = function(style, show, size) return style, show, size end
  -- The ledger window's tabs (modules/Browser.lua): the look they drew before the skin engine, a
  -- label in gold or gray and, selected, a 2px gold underline. No backing, and no rule.
  local function paintTab(tab, selected)
    S.Text(tab.__label, selected and "accent" or "muted")
    tab.__line:SetShown(selected == true)
  end
  S.Tab = function(tab, opts)
    if type(tab) ~= "table" or type(tab.CreateTexture) ~= "function" then return end
    if type(opts) ~= "table" then return end
    tab.__label = opts.text
    local line = tab:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(color("tab.onLine"))
    line:SetHeight(2)
    line:SetPoint("BOTTOMLEFT", 8, 0)
    line:SetPoint("BOTTOMRIGHT", -8, 0)
    tab.__line = line
    paintTab(tab, opts.selected)
  end
  S.SetTabSelection = function(tab, selected)
    if type(tab) == "table" and tab.__line then paintTab(tab, selected) end
  end
  S.GetPanelColor = function() return color("win.bg") end
  S.GetFont = function() return STANDARD_TEXT_FONT end
  S.ChartStyle = function() return {} end
  S.BarStyle = function() return {} end

  NS.Skin = S
  function NS.ApplySkinChoice() return false, false end
  function NS.ApplySkinIgnore() return false, false end
  function NS.ApplySkinOverride() return false end
  function NS.ApplySkinOutline() return false end
  -- Nothing to paint an AceGUI row with: stock AceGUI, as the client draws it.
  function NS.SkinPaintAce() return false end
  function NS.SkinPaintAceTree() return 0 end
  NS.SkinOnRelease = releaseByCallback
  return
end

-- ── the live seam ────────────────────────────────────────────────────────────────────────────

NS.Skin = Skin:For(addonName)
Skin:RegisterOwner(addonName, {
  label = NS.BRAND_NAME,
  get = NS.SkinChoice,
  set = NS.WriteSkinChoice,
  tokens = NS.SKIN_TOKENS,
})

-- The one line a reload request earns on the path that has no popup of its own (a profile event
-- leaving an EllesmereUI that painted this session). The Skin tab raises the library's popup
-- for its own picks.
local RELOAD_LINE = NS.L["Reload your interface (/reload) to finish changing the skin."]

-- The AceGUI rows (SkinAce.lua). The Options instance's AceGUI is the owner proxy, which paints on
-- Create already; PaintAce for the same owner repaints in place, so a host call after it is
-- harmless, and it is what paints a widget acquired any other way (AceConfigDialog's, on the
-- Profiles page). Each guards on the member, so a copy whose SkinAce secondary did not attach
-- paints nothing.
function NS.SkinPaintAce(widget)
  if type(Skin.PaintAce) ~= "function" then return false end
  return Skin:PaintAce(addonName, widget)
end

function NS.SkinPaintAceTree(container)
  if type(Skin.PaintAceTree) ~= "function" then return 0 end
  return Skin:PaintAceTree(addonName, container)
end

function NS.SkinOnRelease(widget, fn)
  if type(Skin.OnRelease) ~= "function" then return releaseByCallback(widget, fn) end
  return Skin:OnRelease(widget, fn)
end

function NS.ApplySkinIgnore(panel, fonts)
  if type(Skin.SetIgnore) ~= "function" then return false, false end
  if panel == nil and fonts == nil then panel, fonts = storedIgnore() end
  local changed, reload = Skin:SetIgnore(addonName, panel, fonts)
  if reload and NS.Print then NS.Print(RELOAD_LINE) end
  return changed, reload
end

--- No argument applies the stored overrides; a nil half keeps that half, false or "" clears it
--- (the skin's own). A copy without SetOverride moves nothing.
function NS.ApplySkinOverride(font, texture)
  if type(Skin.SetOverride) ~= "function" then return false end
  if font == nil and texture == nil then font, texture = NS.SkinOverride() end
  return Skin:SetOverride(addonName, font, texture)
end

--- No argument applies the stored mode; the library reads an unknown mode as "hud". A copy without
--- SetOutline moves nothing.
function NS.ApplySkinOutline(mode)
  if type(Skin.SetOutline) ~= "function" then return false end
  if mode == nil then mode = NS.SkinOutline() end
  return Skin:SetOutline(addonName, mode)
end

--- No argument applies the stored pair AND the stored exceptions, overrides and outline
--- (addon:OnInitialize, the profile events); a nil half keeps that half and leaves the rest alone
--- (each Skin tab row).
function NS.ApplySkinChoice(source, skin)
  local whole = source == nil and skin == nil
  if whole then source, skin = NS.SkinChoice() end
  local changed, reload = Skin:SetChoice(addonName, source, skin)
  if reload and NS.Print then NS.Print(RELOAD_LINE) end
  if whole then
    NS.ApplySkinIgnore()
    NS.ApplySkinOverride()
    NS.ApplySkinOutline()
  end
  return changed, reload
end
