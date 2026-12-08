# Proposed changes: Ka0s Bank Ledger review, 2026-12-08

- **Standard resolved:** Ka0s WoW Addon Standard **v2.127.0** (2026-12-07).
- **Source:** the sibling checkout `../WowAddonStandards` at `969d90b`. Its tree is clean (`git status --porcelain` is empty), and its `HEAD` equals `git ls-remote origin refs/heads/master`. No network fetch was needed.

## HLD

### Theme A: The settle hold tracks each in-flight transaction, not the whole snapshot (F-001)

**Rationale.** The hold exists so that the half of a movement that has already happened stays visible until the other half lands (`docs/data-flow.md:144-146`). Today the hold is one flag over one snapshot. The first complete movement in any store releases it for everything, including an unrelated half still in flight. The fix is to make the baseline advance per item id (and per store-money pair), so that a balanced id moves forward and an unbalanced one stays held.

**Alternatives considered:**

- **Never advance while anything is unbalanced.** Rejected. A loot that lands in the bags during the visit, which never balances, would then block every later movement's baseline for the full 6 s window. It would also re-diff complete movements, which risks duplicate rows.
- **Lengthen the debounce or the settle timeout.** Rejected. As the code's own comment says, "pick any window and a slower round-trip beats it". This does not touch the overlap at all.
- **Record one-sided halves on a heuristic.** Rejected. It breaks the corroboration rule that keeps loot and vendor purchases out of the ledger.

**Trade-offs.**

- The baseline becomes a merge of `before` and `after` rather than a reference to `after`. That costs one extra pass over the id union the diff already builds. It runs only on passes that are both settled-by-a-movement and still have a residual delta, so ordinary passes are unchanged.
- `L._settleSince` keeps one deadline for the whole residual rather than one per id. That is acceptable, because the deadline exists to give up on a change that will never balance.

### Theme B: The combat edge takes its answer from the event (F-002, F-003)

**Rationale.** events-frames-taint-§2, *The combat-start edge*, says a combat-start handler **SHOULD** take its answer from the event itself and pass it on explicitly, or read `UnitAffectingCombat("player")` for a display gate. `OnCombatChanged` already knows which edge fired (`entering`). The fix threads that answer through `ApplyVisibility` into `VisibilityAllows`. Every other caller keeps reading `InCombatLockdown()`, which is correct everywhere except inside `PLAYER_REGEN_DISABLED`.

**Alternatives considered:**

- **Read `UnitAffectingCombat("player")` inside `VisibilityAllows` for every caller.** This is acceptable under the same rule, but it changes the answer for the door-gate callers (`Browser:Show`, test mode's `startRefusal`) in the narrow window between the two flags. The explicit argument is the smaller change, and it keeps one meaning per call site.
- **Defer the visibility pass to the next frame (`C_Timer.After(0, …)`).** Rejected. It adds an uncancellable timer, and the stand-down would have to chase it (slash-commands-§7: every timer is canceled). It also leaves a frame in which the window is wrong.

**Test side (F-003).** The mock currently claims lockdown is true at the pull. It must say false, because that is what the client answers, and the cases must drive `addon:OnCombatChanged(event)`. This is not weakening a test to turn it green. The corrected cases go **red** against today's code and green against the fix (testing-§12, testing-§4 TDD).

### Theme C: Small surface fixes (F-004, F-005, F-006)

- The row menu gets `SetClampedToScreen(true)` (frame-layering-§4).
- The data-flow page stops claiming exactness it does not have.
- The row menu's *Delete* stops repainting twice.

### Theme D: Collection housekeeping (F-007, F-008)

- **F-007** is closed by this sweep's own re-vendor commit. It is not a code change in this repo, and never an edit under `libs/`.
- **F-008** adds an in-repo register of adoption declines. This follows the owner's stated direction for this sweep: declines are collated in documentation for later review, not filed as issues.

## Upstream change-set

None. No `[upstream]` finding was raised. Nothing in this document targets a path under `libs/` or `tests/_kit/`.

## LLD

### C-01: Per-id held baseline (F-001)

**Target:** `modules/Ledger.lua`, `settleBaseline` (`:567-598`), with a small helper beside it. `L:Reconcile` (`:752-774`) is unchanged.

**Sketch:**

```lua
-- The ids (per readable store, plus each money store's pair) whose bag and store deltas are not
-- explained by a movement this pass found: the halves still in flight.
local function residual(before, after, stores, moves)  -- moves: the pass's found movements
  -- for each store and each id in unionIDs(...): bagDelta, storeDelta;
  -- subtract each found move's quantity from both sides;
  -- an id with a non-zero remainder on exactly one side is residual
end

-- Settled-by-movement with residual halves: advance every OTHER id, keep the residual ids at
-- `before`, and keep the deadline running.
local function mergeBaseline(before, after, res) ... end
```

**Rules:**

1. `found > 0` with no residual: behaves exactly as today (`lastSnapshot = after`, clear `_settleSince`).
2. `found > 0` with a residual: `lastSnapshot = mergeBaseline(...)`. Arm or keep `_settleSince`, and re-arm the deadline on the remaining window, the same arithmetic as `:595-596`.
3. `found == 0`: unchanged.
4. Timeout: unchanged. Re-anchor to `after`.

`reconcileStore` must hand its found moves back to the caller so that the residual is computed against what was actually found, the gate's refusals included (the BL-11 rule).

**Risks:**

- Partial moves. `itemMove` takes `min(storeDelta, -bagDelta)`, so a 9-stack whose store shows +5 leaves a −4 bag residual. That residual must stay held rather than re-pair with something unrelated, and a case pins it.
- The simulator's gate (`holdOK`, Sim e2e) reads "no held baseline". A pass that records a move while holding a residual must still read as held, and `tests/test_sim_*.lua` must stay green.
- The complexity watch: `settleBaseline` grows. Keep the residual computation in its own named helper so that no function crosses CCN 15. The next release's regeneration should confirm the watch list does not move.

**Tests:** add to `tests/test_ledger_settling.lua`:

- (a) the F-001 repro (a lagged A half, a complete B move, then A lands: two rows)
- (b) the same with a lagged gold half and a complete item move
- (c) a partial-move remainder stays held and re-anchors at the timeout
- (d) a loot during a hold still never pairs (the existing timeout case, extended)

Each case carries a `-- red under:` line. Cases (a) and (b) are `WARBAND_ONLY` where they use the warband store. Character-bank variants run on both profiles.

**Test count:** this moves the pass count by +4 on Retail, and on Forever by however many are not `WARBAND_ONLY`. `docs/test-cases.md` (regenerate with `lua tests/run.lua --list`) and the README `[tests]` badge move **in the same commit** (testing-§5).

**Standards conformance:** this is host code inside the capture engine and introduces no new deviation. performance-§12's exemption is unaffected, because no event, timer or `OnUpdate` is added and the deadline re-arm already exists.

### C-02: The combat edge passes its answer (F-002)

**Targets:** `core/Util.lua` (`VisibilityAllows` `:328-345`, `ApplyVisibility` `:363-381`) and `core/BankLedger.lua` (`addon:OnCombatChanged` `:324-337`).

**Sketch:**

```lua
function Util.VisibilityAllows(inCombat)          -- inCombat: optional, the caller's known answer
  ...
  if inCombat == nil then inCombat = (InCombatLockdown and InCombatLockdown()) and true or false end
  if mode == "inCombat" then return inCombat end
  if mode == "outOfCombat" then return not inCombat end
  ...
end

function Util.ApplyVisibility(inCombat)
  local allowed = Util.VisibilityAllows(inCombat)
  ...
end

-- core/BankLedger.lua, addon:OnCombatChanged
local hid, shown = NS.Util.ApplyVisibility(entering)
```

`traceCombat` is unchanged. `VisibilityRefusal` keeps calling with no argument.

**Risks:**

- Any other caller of `ApplyVisibility` passing a stray argument. Today the only callers pass none: `core/Database.lua:407`, the visibility row's `onChange` at `settings/Schema.lua:444` and `OnCombatChanged`. Grep before landing.
- `PLAYER_REGEN_ENABLED` passes `false`, which equals what `InCombatLockdown()` already answers, so there is no behavior change on that edge.

**Standards conformance:** events-frames-taint-§2 (*The combat-start edge*, SHOULD take the answer from the event) and options-ui-§15 (the visibility rule must be honored on both transitions). No new deviation is introduced. The `IsStoodDown` first rung (slash-commands-§7) still answers before the combat test.

### C-03: Make the combat-edge cases model the client (F-003)

**Targets:** `tests/test_util.lua` (the case at `:423`) and `tests/test_debug_coverage.lua` (`withCombat` at `:83-85` and the case at `:145`).

**Change:**

- Drive each edge through `NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")` / `("PLAYER_REGEN_ENABLED")` with the mock answering **false** on both edges, as the client does.
- Assert the window states. *Only out of combat* hides on the pull, and *Only in combat* re-shows what it took on the pull.
- Add `-- red under: reading InCombatLockdown() inside the PLAYER_REGEN_DISABLED path (core/Util.lua)`.
- The four-mode table case at `:340` (pure `VisibilityAllows` against the mock) stays as is. It tests the function, not the edge.

**Order:** land C-03 **first**, see it red against `48eb1dc`, then land C-02 (testing-§4).

**Test count:** neutral if the cases are rewritten in place, and +1 if the pull case is added beside them. If the count moves, `docs/test-cases.md` and the badge move in the same commit (testing-§5).

### C-04: Clamp the row menu (F-004)

**Target:** `modules/LedgerTable.lua`, `EnsureRowMenu` (`:920-933`).

**Change:** add `rowMenu:SetClampedToScreen(true)` after `SetFrameStrata`.

**Test:** extend the existing row-menu case to assert `IsClampedToScreen()` (if the kit mock records it), or add one. If the count moves, the inventory and badge move in the same commit.

**Standards conformance:** frame-layering-§4 (transient popups MUST be clamped as their opener is).

### C-05: Correct the data-flow claim (F-005)

**Target:** `docs/data-flow.md:46-48`.

**Change:** replace *"which is exact for gear (it does not stack)"* with the truth. It is exact when only one copy of the id is present in the bags and the scanned stores. With two copies (an upgraded and a base one), the first link scanned wins, and the stores are scanned before the bags. Point at `docs/ARCHITECTURE.md` → Known Limitations.

**Test count:** none. `tests/test_docs.lua` must stay green.

### C-06: Drop the duplicate repaint on Delete (F-006)

**Target:** `modules/LedgerTable.lua:983-984`.

**Change:** remove the explicit `LT:Refresh()`. `Database:Delete` fires `LedgerChanged`, and `B:OnLedgerChanged` repaints History.

**Risk:** the headless harness has no AceTimer, but `OnLedgerChanged` is synchronous, so the repaint still happens. Check whether any case asserts the row is gone from `LT`'s display right after the click. It still will be.

### C-07: Re-vendor LibKa0s to the sweep's tag (F-007)

**Target:** `libs/LibKa0s/` and `tests/_kit/` as a whole-folder copy, the `CLAUDE.md` provenance line, and `docs/test-cases.md` plus the badge if the count moves. This goes through `/dev-copilot:wow-revendor-libka0s` as its own commit, never an edit in place.

**Exit:** the class-2 loop prints one line, and class 3 reports no difference against LootHistory or TradeCraft at the same tag.

### C-08: An in-repo decline register (F-008)

**Target:** a new Tier 3 page, for example `docs/declines.md`, listed under `docs/ARCHITECTURE.md` → `## Documentation map`. Its table is `| Declined | What | Why | Decided | Re-check trigger | Source |`, with one row per declined adoption or scope (today the `state:will-not-do` issues #4, #6, #7, #8, #10, #15, #20, summarized from the issues). `docs/ARCHITECTURE.md:888-889` then points at the page instead of listing bare issue numbers. Future declines are added as rows here rather than as issues, which is the owner's direction for this sweep.

**Standards conformance:**

- documentation-§3: Tier 3 is free-form, and every page under `docs/` must appear in the map. The register is **not** a deviation register (the issues "decline library adoptions or scope, not rules of the standard", `docs/ARCHITECTURE.md:888-889`), so nothing moves into `## Documented deviations`.
- `CLAUDE.md`'s rule that a deviation not in `## Documented deviations` is not ratified stays intact.
- `tests/test_docs.lua` (the map's both-directions check) must stay green.

## Standards conformance summary

| Change | Rule that shaped it | New deviation? |
|---|---|---|
| C-01 | performance-§12 (no new combat path), testing-§5 (inventory and badge in the same change) | No |
| C-02 | events-frames-taint-§2 (*The combat-start edge*), options-ui-§15, slash-commands-§7 (first rung kept) | No |
| C-03 | testing-§12 (falsifiable), testing-§4 (red first) | No |
| C-04 | frame-layering-§4 | No |
| C-05 | none (doc accuracy) | No |
| C-06 | none | No |
| C-07 | testing-§11 (vendored payload, never edited in place) | No |
| C-08 | documentation-§3 (Tier 3, documentation map) | No |
