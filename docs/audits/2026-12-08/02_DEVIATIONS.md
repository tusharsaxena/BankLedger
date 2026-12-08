# 02 · Deviations — Ka0s Bank Ledger — 2026-12-08

Audited against **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)**, read from the sibling checkout at
`969d90b`. Repo kind: **addon** (Clients `Retail · Forever`).

IDs are stable per addon (`BL-NN`). **`BL-45` recurs** (at new sites). **`BL-54` to `BL-61` are new.**
No dependents were filed, so the `derived from` column is empty.

---

## Tally, with its basis stated

**Headline (roots only): 9.** **Total including `derived from` dependents: 9** (none were filed this run).
Info rows are listed separately and excluded from both numbers.

| Grade | Roots | Total incl. dependents |
|---|---|---|
| High | 0 | 0 |
| Medium | 2 | 2 |
| Low | 7 | 7 |
| Info | — | excluded (table below) |

**MUST failures: 8 of the 9 roots, and 8 including dependents.** They are `BL-54`, `BL-56`, `BL-57`, `BL-58`,
`BL-59`, `BL-60`, `BL-61` and `BL-45`. The six Low ones among them are Low because each is doc-only,
test-only or latent, and each entry still names the MUST it fails. **`BL-55` is a MUST owed at the next
tag rather than breached today.** `frame-layering-§7` commences with each addon's first release after
v2.88.0, and this addon's last release (1.3.0, 2026-10-09) predates it. It is counted as a root because
the next release cannot ship with it.

The stand-down, the slash surface, the launcher and key binding, the reset, event isolation, both
vendored payloads, line endings, packaging and the register all measure compliant. The two Medium
findings are a timer the stand-down cannot cancel, and a popup that can open partly off screen.

---

## Summary — open this run

| ID | Section | Strength | Grade | Summary | Fix direction |
|---|---|---|---|---|---|
| **BL-54** | `slash-commands-§7` | MUST | **Medium** | The skin-notice combat retry is a bare `C_Timer.After(NOTICE_RETRY, …)` (`core/SkinSetup.lua:585`), so `NS.StandDown` cannot cancel it. After a stand-down its callback still runs `NS.MaybeShowSkinNotice`, which reaches `O.SkinNotice(nil, noticeStore, true)` and can write `db.global.skinNotice` (`:570`) while the addon is off. | Arm it as an AceTimer handle on `NS.addon` (or a `C_Timer.NewTimer` handle), so `cancelTimers` reaches it, and clear `noticeWaiting` at stand-down. Add a `tests/test_disabled.lua` step 4 case with the notice in its combat wait. |
| **BL-55** | `frame-layering-§4` (anti-pattern #104) | MUST at the next tag | **Medium** | The ledger row menu (`EnsureRowMenu`, `modules/LedgerTable.lua:922`) is a transient popup that is never clamped, while its opener is (`modules/Browser.lua:996`). A right-click on a row near the bottom of the screen opens a menu whose entries can fall off screen. | `rowMenu:SetClampedToScreen(true)` in `EnsureRowMenu`. Pin it with a case and a smoke line. |
| **BL-56** | `slash-commands-§2` (v2.127.0 `probe`), `documentation-§3` (`forever-probes.md`) | MUST | Low | The in-game probe ships only as `/bl debug probe` (`settings/Schema.lua:1074`), with no top-level `probe` row in `NS.COMMANDS`. Its read-out is chat lines plus a SavedVariables table read off disk, not `D:Report` (`modules/Probe.lua` `statusLine`, `VERBS`). One owner result on the sheet carries a date but no client build (`docs/forever-probes.md:78-79`). | Add a `probe` row that dispatches to `NS.Probe:RunVerb`, keeping `debug probe` as an alias. Add a `report` word (or make `status` one) writing the record through `NS.DebugLog:Report`. Re-point the sheet and help text at `/bl probe`, and ask the owner for the build on P3. |
| **BL-57** | `documentation-§3` (*Tier 2*, *`## Documentation map`*) | MUST | Low | `forever-probes.md`, Tier 2 since v2.127.0, is registered in `### Addon-specific` (`docs/ARCHITECTURE.md:869`). `### Conditional` carries **no row** for `known-limitations.md` or `taint.md`, whose triggers have not fired, so *Not applicable* is unstated. | Move the `forever-probes.md` row to Conditional with its trigger. Add two *Not applicable* rows naming the ~60-line trigger and today's section sizes. |
| **BL-58** | `documentation-§3` (*the spill rule*) | MUST (spill), SHOULD (~400) | Low | `## Event Subscriptions` is **72** lines (`docs/ARCHITECTURE.md:423-494`) and has not spilled to `data-flow.md`. The hub is **903** lines against the ~400 SHOULD, carried mostly by non-mandated sections (*Skins* 178, *Launcher* 85, *The stand-down* 75). | Spill Event Subscriptions to `data-flow.md`, leaving a summary and one link. Move *Skins* (and optionally *Launcher*) into a Tier 3 doc linked from the hub. |
| **BL-59** | `architecture-§5` (named non-setting state) | MUST (doc-only) | Low | `db.global.skinNotice` is written by `noticeStore.set` (`core/SkinSetup.lua:570`) through the library's `O.SkinNotice`. It is named nowhere: not in `docs/schema.md`, not in the hub's Settings Schema, not in the `global` row of `docs/schema.md:15`. | One naming sentence in `docs/schema.md`: the key, its owner (`core/SkinSetup.lua`), its writer (`noticeStore.set`, called by `O.SkinNotice`), and that it is account-wide. Add `skinNotice` to the `global` scope row. |
| **BL-60** | `events-frames-taint-§1` | MUST | Low | One registration bypasses the isolating helper: `m:RegisterEvent("GLOBAL_MOUSE_DOWN")` in `LT:ShowRowMenu` (`modules/LedgerTable.lua:1032`). The event is valid on both clients today, so nothing raises, but the block is not isolated and nothing lands in `NS.EventRecord`. | `NS.RegisterEventSafely(m, "GLOBAL_MOUSE_DOWN", …)`, or the Core helper directly, keeping the `OnHide` unregister. |
| **BL-61** | `testing-§12`, `slash-commands-§7` (*conformance test*, step 6) | MUST | Low | Step 6's unconditional loop discards `__fireUnconditional`'s count (`tests/test_disabled.lua:396-398`), so a harness that dispatched nothing still passes it. Reach is asserted for one event only, in the control case (`:434`). The loop carries no `-- red under:` comment of its own. | Sum the count per event across `OWNERS` and assert at least 1 per event, with a `-- red under:` comment naming the mutation (a kit `__fireUnconditional` returning 0). |
| **BL-45** | `documentation-§5` (MUST), `documentation-§6` (SHOULD) | MUST / SHOULD | Low | Stale or undated prose (recurs, new sites). (1) The `.pkgmeta` comment over the `.superpowers` line (`.pkgmeta:14-22`) says `packaging` "MUSTs every root dot-entry present … tracked or not". Since v2.124.0/v2.127.0 an untracked, git-ignored dot-directory owes no line. (2) Undated hand counts that a reader cannot re-derive: "16 exports" (`docs/compat-layer.md:6`) and "16 addon-specific shims" (`docs/ARCHITECTURE.md:846`) against the trigger grep's 15 in `core/Compat.lua` and 18 across the family; "Fourteen registrations" (`docs/ARCHITECTURE.md:425`). | Reword the `.pkgmeta` comment, or drop the line, which is now permitted either way. Restate each count as a rule or a dated figure with its command (documentation-§6). |

## Summary — Info (excluded from both tallies)

| ID | Section | Basis |
|---|---|---|
| BL-24 | `layout-§1` | **Advisory, tracked.** `modules/Browser.lua` is 1240 lines, under the cap. Its watch-list disposition names the next seam (the mode strips). |
| BL-51 | `events-frames-taint-§8` (pre-formatting) | **SHOULD NOT, observation, narrowed.** Two printer calls still concatenate: `settings/Slash.lua:284` (`print("v" .. tostring(Sl:Version()))`) and `:379` (`"'" .. verb .. "'"`). Both values are addon-owned or the player's own verb, outside the MUST's trigger set. Pass them as printer arguments on the next touch. |
| — | `automated-tests-§4/§6` | **Observation.** The newest bundle is `20261104-042200` (`43d690d`), 115 commits behind HEAD. Drift: NLOC 30,413 → 34,842; functions 4,894 → 5,540; max CCN 15 → 15; warnings 0 → 0; band files 7 → 9 (`modules/Ledger.lua` 1113 and `tests/test_schema.lua` 1065 entered). The checkpoint is release and no release has been cut since 1.3.0, so this is not a finding. The next release run owes dispositions for the two new band rows. |
| — | `clients-§3` / anti-pattern #117 / `options-ui-§1` | **Observation, a standard-side inconsistency, not filed against the addon.** `core/CompatClient.lua:42-48` reads `WOW_PROJECT_*` in the library-absent stubs for `IsForever`/`IsRetail`/`ClientKey`. Anti-pattern #117 carves out "the addon's library-absent stub in `core/Compat.lua`", which permits this. `clients-§3`'s flat MUST NOT and `options-ui-§1`'s Compat *reader arm* ("answers the absent value … It copies nothing"; the Compat API table's absent answer is `false`) forbid it. A note for the next harvest: the three texts should agree. |
| BL-04 | `localization-§1` | **Accepted.** Register row decided 2026-07-31. Issue #3 and `BL-04` (2026-09-07) resolve. Trigger (first non-English locale) not fired. |
| BL-11…BL-17 | `performance-§12` | **Accepted, as one row.** Decided 2026-08-05; issue #9 resolves. Trigger not fired (no `OnUpdate`, no repeating ticker; probe writes inside the row's debug-only bound). |
| BL-28 | `standalone-windows` | **Accepted, as a terminal compliant decline**, re-checked on all four conditions (`01_CURRENT_STATE.md`). Trigger not fired. |
| — | `audit-review-history` (issue store) | **Observation.** 24 issues, all labeled, no `[status]` prefixes; one open (#1, `state:triaged`). The nine `state:will-not-do` issues decline library adoptions or scope (#5 and #9 back rows). None declines a rule without a row. |

## Summary — closed since 2026-10-07

| ID | Was | Now |
|---|---|---|
| BL-41 | `v1.69.0` and `v1.70.0` re-vendored with no bundle | **Closed.** The payload walk resolves 80 tags and the bundles record 80. None is unrecorded. |
| BL-52 | `LT.GroupEntries` CCN 16, a release blocker | **Closed.** The sighted complexity suite reports max CCN 15 and 0 warnings. |
| BL-53 | `docs/test-cases.md` Totals counted a skip | **Closed.** Totals reads `Skipped 3` / `Total 1880`, matching the badge `1880/1880` (kit 68). |
| BL-45 (2026-10-07 sites) | Browser figure, two Logo-art pointers, the ▲/▼ "documented deviation" comment | **Closed at those sites.** The hub carries no figure, the pointers read `media.md ▸ Logo art`, and the comment is gone. BL-45 recurs at the new sites above. |

---

## BL-54 · The skin-notice retry is a timer the stand-down cannot cancel

**Section.** `slash-commands-§7` · **MUST** · **Medium**. A live timer survives the stand-down, and on one
path it writes SavedVariables while the addon is off.

**Rule.** With `enabled` false, "every timer, ticker and `OnUpdate` [is] canceled". `AUDIT.md` (v2.127.0):
*"A `C_Timer.After` whose callback can run after a stand-down is a timer the stand-down cannot cancel,
and is the finding whatever its body checks … the per-addon `core/SkinSetup.lua` skin-notice retry … is
the known instance, its fix a cancelable `C_Timer.NewTimer` or AceTimer handle canceled at stand-down."*

**State.** `NS.MaybeShowSkinNotice` (`core/SkinSetup.lua:573-590`) arms
`_G.C_Timer.After(NOTICE_RETRY, function() noticeWaiting = false; NS.MaybeShowSkinNotice() end)` while
the notice is held for combat (`:583-588`). `NS.StandDown`'s `cancelTimers` (`core/BankLedger.lua:185-192`)
cancels AceTimers and module handles only. If the player disables the addon during that combat wait,
the callback runs anyway. It takes the stood-down branch (`:576-580`) and calls
`O.SkinNotice(nil, noticeStore, true)`. In the library (`libs/LibKa0s/OptionsSkinPicker.lua:1331-1352`, the `"claimed"` branch at `:1341-1344`)
that branch runs `store.set(v)` when another addon has already claimed the notice, so it is a
`db.global.skinNotice` write made by a timer while disabled. The retry loop then ends, because the
stood-down branch does not re-arm it. That is why this is Medium and not High: the write is one value
and the notice would have recorded it anyway.

**Fix.** See `04_TECHNICAL_DESIGN.md` §BL-54.

---

## BL-55 · The ledger row menu is not clamped to the screen

**Section.** `frame-layering-§4` · anti-pattern **#104** · **MUST** from the next release (`frame-layering-§7`)
· **Medium** (reachable in the current code: entries can fall off screen).

**Rule.** *"Transient popups sit at `FULLSCREEN_DIALOG`, **MUST** be clamped as their opener is, **MUST**
close on every path their opener closes … and **MUST** be dismissed by a `GLOBAL_MOUSE_DOWN` listener."*

**State.** `EnsureRowMenu` creates `rowMenu = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")`
(`modules/LedgerTable.lua:922`) at `C.LAYERS.STRATA.POPUP` (= `FULLSCREEN_DIALOG`). It has the
`GLOBAL_MOUSE_DOWN` dismissal (`:932-935`) and closes with the window (`modules/Browser.lua:1132`, `:1176`).
It has **no `SetClampedToScreen`** (`grep -n Clamp modules/LedgerTable.lua` is empty). The opener is
clamped (`modules/Browser.lua:996`). `LT:ShowRowMenu` anchors it under the clicked row
(`m:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 4, 0)`), so a row near the screen's bottom edge opens a
menu that runs off it.

---

## BL-56 · The probe is not a top-level verb and does not report through `D:Report`

**Section.** `slash-commands-§2` (v2.127.0) · **MUST** · **Low** (the verbs work under their current
spelling; the gap is the reserved name and the report's home).

**Rule.** *"`probe` … reserved always and registered when the addon ships one, as a **top-level** verb
through its own `COMMANDS` table … Its report goes to the debug console through `D:Report`
(debug-logging-§15), and a probe that records across a session stores under `db.global.probe` …
`/<slash> debug probe` **MAY** stay as an alias."*

**State.** The store is right (`db.global.probe`, `modules/Probe.lua:258`). The verb is reachable only
through the `debug` row (`settings/Schema.lua:1074-1078`), and none of `NS.COMMANDS`' 23 rows is `probe`.
`P:RunVerb` (`modules/Probe.lua:418-421`) prints one status line per word. The record itself is read
back "from SavedVariables" (`docs/forever-probes.md:27-28`), never written through `NS.DebugLog:Report`.
`documentation-§3` also asks for each owner result "with the date and the client build". P3's result
(`docs/forever-probes.md:78-79`) names the owner and 2026-11-24 but no build.

---

## BL-57 · The documentation map misfiles one Tier 2 doc and omits two *Not applicable* rows

**Section.** `documentation-§3` · **MUST** · **Low** (doc-only).

**State.** `| forever-probes.md | … |` sits in `### Addon-specific (documentation-§3, Tier 3)`
(`docs/ARCHITECTURE.md:869`), but v2.127.0 lists `docs/forever-probes.md` in Tier 2 with a trigger
(Clients includes Forever and at least one probe is unanswered; it has fired, because ten of the eleven
`Result:` lines in the sheet are empty). Separately, Tier 2's `known-limitations.md` and `taint.md` have
no row. Their trigger (the hub section passing ~60 lines) has not fired, since *Known Limitations* is 35
lines and *Taint notes* 27, so each owes a *Not applicable* row carrying the trigger: *"A Tier 2 doc whose
trigger has not fired is recorded as a row … not silently absent."*

---

## BL-58 · `## Event Subscriptions` has not spilled, and the hub is 903 lines

**Section.** `documentation-§3` (*`ARCHITECTURE.md` is a hub, and the spill rule keeps it one*) · **MUST**
(spill) and **SHOULD** (whole file) · **Low**.

**State.** Section sizes, from the `awk` in §E-07: *Event Subscriptions* 72 lines (`:423-494`), above
~60, with the spill target `data-flow.md` named in the rule. Every other mandated section is under ~60
(*Settings Schema* 59, *Module Map* 56). The file is 903 lines. That is reported as shape, per `AUDIT.md`
(f). The three largest sections (*Skins* 178, *Launcher* 85, *The stand-down* 75) are not mandated and
carry no spill target, so they belong in a Tier 3 doc.

---

## BL-59 · `db.global.skinNotice` is unnamed recorded state

**Section.** `architecture-§5` (class (e), named non-setting state) · **MUST** (doc-only) · **Low**.

**State.** `noticeStore.set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v end end`
(`core/SkinSetup.lua:570`) is handed to `O.SkinNotice`, which calls it when the notice is claimed or
seen. `grep -rn skinNotice docs/*.md defaults/*.lua` is empty, and `docs/schema.md:15`'s `global` row
lists the ledger, retention, `minimap`, `schemaVersion`, `probe` and `bankShape`, but not this key.
*"Unnamed, it is a doc-only MUST failure, Low … the remedy is the naming sentence."*

---

## BL-60 · One raw `RegisterEvent` outside the isolating helper

**Section.** `events-frames-taint-§1` · **MUST** · **Low** (latent: `GLOBAL_MOUSE_DOWN` exists on both clients).

**Rule.** *"Registration is **isolated per event**: every `RegisterEvent` goes through a single
`pcall`ed helper."*

**State.** `m:RegisterEvent("GLOBAL_MOUSE_DOWN")` (`modules/LedgerTable.lua:1032`) is the one
registration in the TOC load list that does not go through `NS.RegisterEventSafely` (census, §E-10). It
is undone by the menu's `OnHide` (`:935`) and the stand-down hides the menu (`modules/Browser.lua:1176`),
so the stand-down half is compliant. The isolation half is not.

---

## BL-61 · Step 6 does not assert that each unconditional fire reached a handler

**Section.** `testing-§12`; `slash-commands-§7` (*The conformance test every addon ships*, step 6) · **MUST**
· **Low** (suite quality; no player impact).

**State.** `for target in pairs(OWNERS) do for event in pairs(events) do mocks.__fireUnconditional(target,
event) end end` (`tests/test_disabled.lua:396-398`) discards the count. The zero-writes, zero-prints and
zero-shows assertions that follow (`:400-405`) therefore pass against a kit whose `__fireUnconditional`
reached nothing. The control case (`:410-443`) proves the surveys can see one planted survivor on
`PLAYER_REGEN_DISABLED` (`:434`), but not that every event in `R_on` was delivered. `AUDIT.md`: *"A step 6
that discards the return is a `testing-§12` finding."* The other nine steps are covered (§E-11).

---

## BL-45 · Stale and undated prose (recurs, new sites)

**Section.** `documentation-§5` (*MUST keep the doc set in sync with code*) and `documentation-§6` (in-repo
counts, SHOULD) · **Low**. One rolled-up finding with one sweep as the fix.

| Site | Says | Tree / standard says |
|---|---|---|
| `.pkgmeta:14-22` | "packaging (its strong-form ignore rule) MUSTs every root dot-entry present in the repo be named or justified, tracked or not" | Since v2.124.0, widened in v2.127.0, a root dot-directory with no tracked or unignored file owes no line (`AUDIT.md`'s `untracked_ignored`). The line is still allowed. The justification states a rule the standard no longer has. |
| `docs/compat-layer.md:6`, `docs/ARCHITECTURE.md:846` | "16 exports", "16 addon-specific shims" | The trigger's own grep gives 15 (`core/Compat.lua`) and 18 (the family). The figure is undated and uses no named method. |
| `docs/ARCHITECTURE.md:425` | "Fourteen registrations while the addon is enabled" | Undated hand count of the tree. Write it as a rule or a dated figure with its command. |
