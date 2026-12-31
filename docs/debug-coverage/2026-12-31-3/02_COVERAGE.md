# Bank Ledger: debug coverage, results, 2026-12-31, third pass

## Can the log explain the five likeliest reports?

Both bugs on file (#12, #16) are closed; #16 is about documents. The CurseForge journal holds no comment on this addon. So
the list is #12 and four reports the flows suggest.

| Report | What the trace and the report say now | Gap |
|---|---|---|
| "My deposit was not recorded" | A refusal gives its reason. A one-sided change names the item or the gold when it is held, when it times out and when a close drops it, and gold says whether the store's balance was unreadable or did not move. | None |
| "The session window opens away from a bank" (#12) | `[Store]` says which bank opened and `[Session]` that a session started. | None |
| "Rows are missing from my ledger" | The report's view line names the tab and each filter, the character first among them. | None |
| "The session window did not open" | The `[Session] started` line names the switch that kept it shut. | None |
| "There are rows in my ledger I never made" | Test mode and the simulation are traced, and `skin picker shown` sits above the test mode it starts. | None |

## Counts

Made headless with the script below, from fakes. They count lines, not time.

| | Retail | Forever |
|---|---|---|
| One normal session (steps 1 to 3) | 90 | 78 |
| Steady state (step 4) | 2 | 1 |
| Diagnostics report, running | 131 | 136 |
| Diagnostics report, stood down | 127 | 132 |
| Console lines with logging off | 0 | 0 |
| Text the addon builds for a debug line with logging off, calls | 0 | 0 |

Every figure is the one of `docs/debug-coverage/2026-12-31-2/`, step by step. The report may hold 1200 lines. The
steady-state lines are the first comparison after a bank opens, one per store; the passes after it write nothing.

| Step | Retail | Forever |
|---|---|---|
| 1 login, enable, debug on | 4 | 4 |
| 1b login retention pass and backfill | 2 | 2 |
| 2a bank opened | 3 | 3 |
| 2b deposit recorded | 3 | 2 |
| 2c a setting changed (trackItems) | 1 | 1 |
| 2d withdrawal refused by the gate | 4 | 3 |
| 2e the setting put back | 1 | 1 |
| 2f item looted at the bank (one-sided, held) | 3 | 2 |
| 2g the hold times out | 1 | 1 |
| 2h gold to the Warband Bank, the balance late | 4 | - |
| 2i gold moved, the balance unreadable (not recorded) | 3 | - |
| 2j a stack of 5 landing as 3, then 2 | 6 | 5 |
| 2k bank closed | 2 | 2 |
| 2l bank opened again | 3 | 3 |
| 2m bank not ready, then ready | 4 | 3 |
| 2n guild bank shown while the bank is open (refused) | 1 | 1 |
| 2o bank closed | 2 | 2 |
| 2p guild bank opened | 5 | 5 |
| 2q guild bank closed | 2 | 2 |
| 2r an id added to the blacklist | 1 | 1 |
| 2s and removed | 1 | 1 |
| 2t stores to ignore changed | 1 | 1 |
| 2u and put back | 1 | 1 |
| 3a ledger window opened | 5 | 5 |
| 3b search with no match | 1 | 1 |
| 3c filters cleared | 1 | 1 |
| 3d Insights tab | 3 | 3 |
| 3e History tab | 3 | 3 |
| 3f one row deleted | 2 | 2 |
| 3g export window opened | 1 | 1 |
| 3h export clicked | 2 | 2 |
| 3i ledger window closed | 1 | 1 |
| 3j visibility set to never | 1 | 1 |
| 3k window refused | 1 | 1 |
| 3l visibility put back | 1 | 1 |
| 3m session window sample on and off | 3 | 3 |
| 3n combat entered, test mode refused | 1 | 1 |
| 3o combat left | 0 | 0 |
| 3p stand-down | 2 | 2 |
| 3q /bl show while disabled | 1 | 1 |
| 3r stand-up | 3 | 3 |
| 4a open bank, 100 bag updates, nothing changed | 2 | 1 |
| 4b open bank, 100 other cues | 0 | 0 |
| 4c 100 guild bank syncs away from a bank | 0 | 0 |
| 4d 100 pulls | 0 | 0 |
| 4e 100 scroll repaints of the ledger window | 0 | 0 |
| 4f 100 loading screens | 0 | 0 |
| 5 test mode on and off (apart) | 8 | 8 |
| 6a skin picker asked for in combat | 1 | 1 |
| 6b skin picker shown (it turns test mode on) | 6 | 6 |
| 6c skin picker taken down | 4 | 4 |
| 7a date format changed on the open Insights tab | 2 | 2 |
| 7b time format changed on the open Insights tab | 2 | 2 |
| 7c both put back | 4 | 4 |
| 8a export window opened on Insights | 1 | 1 |
| 8b Insights export clicked | 3 | 3 |

Steps 5 to 8 are test mode, the skin picker, the two format settings and an Insights export, played apart. They are in no
total above. Step 8 is new in this pass, because the export view now picks its own title. The stepped export writes its
`[UI] export` line with the data set, rows and size, and two `[TIMING]` lines, one for the click and one for the steps.

**Not measured:** the simulation (its lines are pinned in `tests/test_debug_coverage.lua`), a stepped Insights pass,
the login backfill with rows to fill, long frames, real secret values and the real order of bank events.

## Read and found sound

- **Secret values.** Values go through the console's safe formatter. The lines the addon joins itself hold item ids,
  counts and its own words, read at a bank.
- **Personal data.** Character and realm names, which the rule allows. No BattleTag and no message text.
- **Two lines for a tab change.** `[UI] tab` and `[TIMING] tab` overlap, but only the second carries the time.
- **An item that joins a hold already under way** has no hold line of its own. The timeout and the close name it.
- **The first open of the ledger window** writes its `[Table]` line twice and a "window hidden" line while it is built.
  Once a session, so not a row.
- **The sink every library module is handed** (`core/DebugLogSetup.lua:212`) runs `tostring` on a message that is finished
  text already, so with logging off it builds nothing. It ran three times in the measured session.
- **A search typed as the addon is switched off** is applied at the next open, whose `[Table]` line shows it.

## The measuring script

Run from the addon's root through the bounded runner, with `on` or `off`, and `KA0S_KIT_CLIENT=forever` for that client.

```lua
-- measure.lua: one normal session of Bank Ledger with debug logging on, then off (fakes throughout).
-- From the addon's root: [KA0S_KIT_CLIENT=forever] ka0s-bounded lua <this file> on|off [verbose]
local MODE, VERBOSE = arg[1] or "on", arg[2] == "verbose"
local out = print
arg = {}
-- The addon's own runner, everything but its last call, so the load list and the mocks are the suite's.
local f = assert(io.open("tests/run.lua")); local src = f:read("*a"); f:close()
src = src:gsub("Kit%.run{ dir = [^\n]*", "")
assert(loadstring(src, "@tests/run.lua"))()
local T = _G.BL_TEST
local NS, m = T.NS, T.mocks
local LS = dofile("tests/ledger_support.lua")
local BAG, BANK, WB = LS.BAG_ID, LS.BANK_ID, LS.WARBAND_ID
local D, L, B = NS.DebugLog, NS.Ledger, NS.Browser
local FOREVER = os.getenv("KA0S_KIT_CLIENT") == "forever"
m.DEFAULT_CHAT_FRAME.AddMessage = function() end
-- Count string building made by the addon's own files, by line.
local real = { format = string.format, concat = table.concat, tostring = tostring }
local built
local function hook(tbl, name)
  tbl[name] = function(...)
    if built then
      for level = 2, 3 do
        local i = debug.getinfo(level, "Sl")
        local s = i and i.source or ""
        if s:find("core/", 1, true) or s:find("modules/", 1, true) or s:find("settings/", 1, true) then
          local k = s:gsub("^@", "") .. ":" .. i.currentline
          built[k] = (built[k] or 0) + 1
          break
        end
      end
    end
    return real[name](...)
  end
end
hook(string, "format"); hook(table, "concat"); hook(_G, "tostring"); hook(m, "tostring")
local now = 1000
m.GetTime = function() return now end; _G.GetTime = m.GetTime
local function settle() now = now + 0.4; m.__fireTimers() end
local steps, last = {}, 0
local seq = 0   -- counted at the sink, so a full buffer or a folded repeat cannot hide a line
local add = D.Add
function D.Add(self, tag, msg, ...) seq = seq + 1; steps.lines = steps.lines or {}
  steps.lines[seq] = "[" .. real.tostring(tag) .. "] " .. real.tostring(msg); return add(self, tag, msg, ...) end
local function step(name) steps[#steps + 1] = { name = name, n = seq - last, from = last + 1, to = seq }; last = seq end
local function ev(e, ...) L:Dispatch(e, ...) end
local function set(p, v) return NS.Schema:Set(p, v) end
m.__guildVisible = false
NS.HideSkinPicker()
set("settings.appearance.pickerSeen", true); NS.db.global.skinNotice = 1e9   -- not a first run
m.__containers[BAG] = { slots = 4, [1] = { itemID = 171276, count = 5 }, [2] = { itemID = 171277, count = 2 } }
m.__containers[BANK] = { slots = 4 }
if not FOREVER then m.__containers[WB] = { slots = 4 } end
L:ForgetBankShape()
NS.addon:OnEnable()
D:Clear(); seq, last = 0, 0
if MODE == "on" then NS.Slash:OnSlash("debug on") else built = {} end
step("1 login, enable, debug on")
NS.addon:OnEnterWorld(); settle(); step("1b login retention pass and backfill")
local bag, bank = m.__containers[BAG], m.__containers[BANK]
ev("BANKFRAME_OPENED"); settle(); step("2a bank opened")
bag[1] = nil; bank[1] = { itemID = 171276, count = 5 }; ev("BAG_UPDATE_DELAYED"); settle(); step("2b deposit recorded")
set("settings.trackItems", false); step("2c a setting changed (trackItems)")
bank[1] = nil; bag[1] = { itemID = 171276, count = 5 }; ev("BAG_UPDATE_DELAYED"); settle(); step("2d withdrawal refused by the gate")
set("settings.trackItems", true); step("2e the setting put back")
bag[3] = { itemID = 171278, count = 1 }; ev("BAG_UPDATE_DELAYED"); settle(); step("2f item looted at the bank (one-sided, held)")
now = now + 7; m.__fireTimers(); step("2g the hold times out")
if not FOREVER then
  m.__money = m.__money - 5000; ev("PLAYER_MONEY"); settle(); m.__warbandMoney = m.__warbandMoney + 5000; ev("BAG_UPDATE_DELAYED"); settle()
  step("2h gold to the Warband Bank, the balance late")
  local fetch = m.C_Bank.FetchDepositedMoney
  m.C_Bank.FetchDepositedMoney = nil; m.__money = m.__money - 5000; ev("PLAYER_MONEY"); settle(); now = now + 7; m.__fireTimers()
  step("2i gold moved, the balance unreadable (not recorded)"); m.C_Bank.FetchDepositedMoney = fetch
end
bag[1] = nil; bank[1] = { itemID = 171276, count = 3 }; ev("BAG_UPDATE_DELAYED"); settle()
bank[1].count = 5; ev("BAG_UPDATE_DELAYED"); settle(); now = now + 7; m.__fireTimers(); step("2j a stack of 5 landing as 3, then 2")
ev("BANKFRAME_CLOSED"); step("2k bank closed")
ev("BANKFRAME_OPENED"); step("2l bank opened again")
local slots = bank.slots; bank.slots = 0; ev("BAG_UPDATE_DELAYED"); settle(); bank.slots = slots; ev("BAG_UPDATE_DELAYED"); settle(); step("2m bank not ready, then ready")
m.__openGuildBank(); step("2n guild bank shown while the bank is open (refused)")
ev("BANKFRAME_CLOSED"); m.__guildVisible = false; step("2o bank closed")
m.__openGuildBank(); ev("GUILDBANKBAGSLOTS_CHANGED"); settle(); step("2p guild bank opened")
m.__closeGuildBank(); step("2q guild bank closed")
NS.Filters:AddBlacklist(171277); step("2r an id added to the blacklist")
NS.Filters:RemoveBlacklist(171277); step("2s and removed")
set("settings.excludedStores", { GUILD_BANK = true }); step("2t stores to ignore changed"); set("settings.excludedStores", {}); step("2u and put back")
B:Show(); settle(); step("3a ledger window opened")
B:SetSearchText("zzqq"); settle(); step("3b search with no match"); B:ClearFilters(); settle(); step("3c filters cleared")
B:SelectTab("Insights"); settle(); step("3d Insights tab"); B:SelectTab("History"); settle(); step("3e History tab")
NS.Database:Delete(function(e) return e == NS.db.global.ledger[1] end); settle(); step("3f one row deleted")
B:OpenExport(); settle(); step("3g export window opened")
local win = NS.Export:GetWindow(); local btn = win and win.button
if btn then btn:GetScript("OnClick")(btn) end; for _ = 1, 5 do settle() end; step("3h export clicked")
B:Hide(); step("3i ledger window closed")
set("settings.visibility", "never"); step("3j visibility set to never"); B:Show(); step("3k window refused"); set("settings.visibility", "always"); step("3l visibility put back")
NS.Slash:OnSlash("session"); NS.Slash:OnSlash("session"); step("3m session window sample on and off")
m.InCombatLockdown = function() return true end
NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED"); NS.Slash:OnSlash("test"); step("3n combat entered, test mode refused")
m.InCombatLockdown = function() return false end; NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED"); step("3o combat left")
NS.Slash:OnSlash("disable"); step("3p stand-down"); NS.Slash:OnSlash("show"); step("3q /bl show while disabled"); NS.Slash:OnSlash("enable"); step("3r stand-up")
local normal = seq
ev("BANKFRAME_OPENED"); settle(); last = seq
for _ = 1, 100 do ev("BAG_UPDATE_DELAYED"); settle() end; step("4a open bank, 100 bag updates, nothing changed")
for _ = 1, 100 do ev("PLAYER_MONEY"); ev("BAG_CONTAINER_UPDATE"); ev("BANK_TABS_CHANGED"); settle() end; step("4b open bank, 100 other cues")
ev("BANKFRAME_CLOSED"); last = seq
m.__guildVisible = false
for _ = 1, 100 do ev("GUILDBANKBAGSLOTS_CHANGED"); settle() end; step("4c 100 guild bank syncs away from a bank")
for _ = 1, 100 do NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED"); NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED") end; step("4d 100 pulls")
B:Show(); settle(); last = seq
for _ = 1, 100 do NS.LedgerTable:Bind() end; step("4e 100 scroll repaints of the ledger window"); B:Hide(); last = seq
for _ = 1, 100 do NS.addon:OnEnterWorld(); settle() end; step("4f 100 loading screens")
NS.LedgerTable:SetTestMode(true); NS.LedgerTable:SetTestMode(false); B:Hide(); step("5 test mode on and off (apart)")
set("settings.appearance.pickerSeen", false); last = seq
m.InCombatLockdown = function() return true end; NS.MaybeShowSkinPicker(); step("6a skin picker asked for in combat")
m.InCombatLockdown = function() return false end; NS.MaybeShowSkinPicker(); step("6b skin picker shown (it turns test mode on)")
NS.HideSkinPicker(); step("6c skin picker taken down"); B:Hide()
B:Show(); B:SelectTab("Insights"); settle(); last = seq
set("settings.dateFormat", "dd/mm/yyyy"); settle(); step("7a date format changed on the open Insights tab")
set("settings.timeFormat", "12h"); settle(); step("7b time format changed on the open Insights tab")
set("settings.dateFormat", "dd-mmm-yyyy"); set("settings.timeFormat", "24h"); settle(); step("7c both put back"); B:SelectTab("History"); B:Hide()
B:Show(); B:SelectTab("Insights"); settle(); last = seq
B:OpenExport(); settle(); step("8a export window opened on Insights")
win = NS.Export:GetWindow(); btn = win and win.button
if btn then btn:GetScript("OnClick")(btn) end; for _ = 1, 5 do settle() end; step("8b Insights export clicked"); B:SelectTab("History"); B:Hide()
local eager = built; built = nil
out("== client " .. (FOREVER and "forever" or "retail") .. ", logging " .. MODE)
local steady = 0
for _, s in ipairs(steps) do
  if s.name:sub(1, 1) == "4" then steady = steady + s.n end
  if MODE == "on" then
    out(real.format("%5d  %s", s.n, s.name))
    if VERBOSE then for i = s.from, math.min(s.to, s.from + 14) do out("         " .. steps.lines[i]) end end
  end
end
out("normal session " .. normal .. ", steady state " .. steady .. ", all " .. seq .. ", buffer " .. #D.buffer)
if MODE == "on" then
  for i = 1, 50 do NS.Database:Add({ ts = 1700000000 + i, char = "Tester-Realm", kind = "ITEM", direction = "DEPOSIT", store = "BANK", itemID = 171276, itemName = "Sample", quantity = i }) end
  for _, down in ipairs({ false, true }) do
    if down then NS.SetDisabledHold(true) end
    local r = D:BuildDiagnostics()
    local by, order = {}, {}
    for _, l in ipairs(r.lines) do if not by[l[1]] then by[l[1]] = 0; order[#order + 1] = l[1] end; by[l[1]] = by[l[1]] + 1 end
    for i, t in ipairs(order) do order[i] = t .. " " .. by[t] end
    out("report" .. (down and " stood down" or "") .. ": " .. #r.lines .. " lines of " .. real.tostring(m.LibStub("LibKa0s-DebugLog-1.0").DIAG_MAX_LINES) .. ": " .. real.concat(order, ", "))
  end
else
  local keys = {}
  for k in pairs(eager) do keys[#keys + 1] = k end
  table.sort(keys)
  for _, k in ipairs(keys) do out(real.format("%6d  %s", eager[k], k)) end
end
```
