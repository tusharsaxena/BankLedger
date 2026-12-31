# Testing — Ka0s Bank Ledger

How to verify the addon. This is the contributor-facing page; the player-facing `README.md`
deliberately carries none of it, only the `[tests]` badge.

## The green gate

Every command below must pass **before every commit**. A commit with red tests or lint errors is
forbidden, and a logic change without a covering test is not done. Bank Ledger is `Retail · Forever`
(the roster's Clients column, clients-§2), so the headless suite runs under both kit profiles, and a
suite green on one and red on the other is a failing suite (clients-§6):

```sh
lua tests/run.lua                                   # all suites green, the Retail profile (the default)
KA0S_KIT_CLIENT=forever lua tests/run.lua           # the same suite as WoW Forever (1.60.1, interface 16001)
lua tests/run.lua --jobs auto                       # sharded: every suite stands on its own (Retail)
KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto  # and on WoW Forever
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .   # 0 errors, 0 warnings
```

The two `--jobs auto` runs are what catch an order dependency between suites; see
[Suite order and `--jobs`](#suite-order-and---jobs).

### Both kit profiles

The profile is the kit's `KA0S_KIT_CLIENT` (retail by default); `tests/wow_mock.lua` shapes the
mock per profile: Forever's 27-member `Enum.BagIndex` (character-bank tabs 6..14, account tabs
15..23, the keyring at -1), `RegionalUniqueNamesEnabled`, the two-word `UnitName` (`Mock` and the
surname `Mockvault`) and `C_Bank.CanViewBank(Account)` false. A case takes its expectation from
`NS.Compat.ClientKey()`; a fixture reads a container id from the mock's enum by member name, never by
number, and a "current character" row is keyed `Util.PlayerKey()`, never a literal `Name-Realm`.

A per-client feature has a case on each profile, present where `docs/ARCHITECTURE.md`'s per-client
feature table declares it and absent where not. `tests/test_clients_shape.lua` holds the rule
itself: every name in `C.FEATURE_CLIENTS` needs an expectation there and a row in that table, and
it checks the TOC's two numbers, the README's badge and first sentence, the gate in this page,
`CLAUDE.md` and `DEPENDENCIES.md`, and the vendored block in `docs/forever-quirks.md`. Each
per-client table has its own suite, run on both profiles: `test_compat_client` (the client
readers), `test_warband_client` (the Warband Bank, R1), `test_keyring_client` (R5),
`test_bank_readiness` (R8; with `test_constants`, it also pins the container groups and the
readiness judgment the addon reads from `LibKa0s-Compat-1.0`, LibKa0s#101), `test_testmode_client` (test-mode seeds, the real per-client sample items and the sample's own times of day, TS-1), `test_names_client` (two-word
name surfaces), `test_wowhead_client` (R7) and `test_probe` (R4). A case about the Warband Bank's own
behavior passes `T.WARBAND_ONLY` as its skip reason, a declared skip on WoW Forever, and a case
that pins a Ka0s Default value runs inside `T.onKa0sDefault`, because a new Forever profile wears
the WoW Forever skin. The TOC's Forever number arms the kit's missing-globals gate
(`test_client_globals`) for the `forever` name set as well as `live`.

### What that 0/0 is worth — the suppression gate

`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` at 0/0 only means something if the configuration is not buying the number. Until
`M4c-06` this repo's `.luacheckrc` carried `ignore = { "212/self", "212/event" }` at the top level.
It *looked* narrow -- both entries already name the variable, which is the form the rule steers
towards -- and that is exactly why it survived so long. The problem is scope, not spelling: a
top-level `ignore` reaches every linted file (all 60 at the time) however precisely it is written.
`212/event` matched **nothing at all** in this tree, so the addon was carrying a live suppression
for a warning it did not have, and the first handler to drop its event argument would have landed
green.

Removing the two lines reported **119** findings, every one of them `212/self`, in 12 of the 60
files linted at the time (61 once `M4c-06` itself added `tests/test_lintconfig.lua`; 144 on
2026-12-30). Eighteen
further suppressions were sitting inline, one per file --
`local addonName, NS = ...   -- luacheck: ignore addonName`, over a folder name the file never read.
All eighteen were fixed at source rather than moved somewhere narrower: seventeen files now open
`local _, NS = ...` (which `core/CoreSetup.lua`, `core/ItemSetup.lua` and `core/PoolSetup.lua`
already did, and why they never needed a pragma), and `locales/PostLoad.lua` -- a documented empty
seam whose body is entirely comment, reading *neither* name -- lost the header outright. **There is
now no `luacheck:` directive anywhere in this addon's own Lua.**

The 119 that remain are one shape, and it is forced rather than chosen. Every module publishes
itself as `NS.X = NS.X or {}` / `local X = NS.X` and defines its surface as `function X:Method()`;
the bodies reach the module through that file-local upvalue and through `NS`, never through the
receiver. The receiver is still load-bearing, because every call site is a colon call through the
namespace (`NS.Browser:Show()`, `NS.Schema:Set(path, v)`) -- roughly 900 of them across the addon
and the suites -- so deleting it would shift every argument one place to the left at all of them.
Each of those 12 files therefore carries a `files[...]` stanza naming that one file and that one
variable, with a comment saying which convention forces it, and each later file of the same shape
takes one too (the stanzas for `tests/` and `core/CompatClient.lua` declare globals only). Re-measured
2026-12-25 with the `212/self` ignore stripped from all 16 stanzas of that day: 159 `212/self`
findings across exactly those 16 of the 143 files linted then, and nothing else.

That the narrowing is real was **measured, not assumed**: a method with an unread `self` added to
`core/Util.lua` and an unread `event` parameter added to `core/Compat.lua` -- two files with no
stanza -- both report under the current config, and the same tree re-linted under the old blanket
came back 0 warnings / 0 errors.

`tests/test_lintconfig.lua` is what keeps the blanket from re-entering, since re-adding one line is
trivial and noticing it is not. Four cases, all four watched red in the working tree before they
landed:

| # | The case | What it refuses |
|---|----------|-----------------|
| 1 | no top-level `ignore` | the blanket itself, however narrowly its entries are spelled |
| 2 | no wholesale class switch | `unused_args = false` and eight relatives -- the same blanket as a switch |
| 3 | every `files[...]` ignore is narrow | a stanza keyed on a *directory* whose entry names no variable |
| 4 | no bare inline `-- luacheck: ignore` | the blanket at line scope, with no code named |

It reads `.luacheckrc` **as Lua**, under a sandbox that auto-creates tables the way luacheck's own
config loader does, so it inspects the table luacheck obeys rather than text that a different
spelling would slip past. And it **fails rather than skips** when it cannot look -- no config, an
unreadable one, a chunk that will not compile, no `io.popen`, no git -- the same bargain
`test_docs.lua` and `_kit/test_eol.lua` strike. A gate that goes quiet when blinded reports success,
which is worse than not existing.

## The vendor gate

Neither green gate above can see a **stale vendored copy**. This addon carries two folders copied
verbatim out of the sibling [LibKa0s](https://github.com/tusharsaxena/LibKa0s) repo — `libs/LibKa0s/`
(the shipped library) and `tests/_kit/` (the shared test harness) — and a stale copy still passes
its own suite and still passes ours. The library's suite proves the library; ours proves the addon
against whatever copy happens to be sitting in `libs/`. Nothing compares the two but this:

```sh
diff -r --strip-trailing-cr ../LibKa0s/LibKa0s libs/LibKa0s    # content — empty vs the CLAIMED tag
diff -r ../LibKa0s/LibKa0s libs/LibKa0s                        # bytes  — SHOULD be empty
diff -r --strip-trailing-cr ../LibKa0s/testkit tests/_kit      # content — empty vs the CLAIMED tag
diff -r ../LibKa0s/testkit tests/_kit                          # bytes  — SHOULD be empty
```

### When these diffs are supposed to be non-empty

They compare against the sibling checkout's **working tree** — whatever `../LibKa0s` happens to have
checked out — which is a different question from *"is the vendored payload the release this addon
claims?"*. The two questions give the same answer only while the library has tagged nothing newer
than the tag this addon has taken.

Between a library release and the re-vendor that carries it they disagree, and that disagreement is
the normal state rather than a defect — re-vendoring to quiet it would be the actual mistake, since
it would pull an untested library release for the sake of a clean diff.

From the v1.75.0 re-vendor (2026-10-22) the library diffs are never empty, even at the same tag:
`libs/LibKa0s/media/icons/` ships only the icons the `LibKa0s icons:` line in
[`CLAUDE.md`](../CLAUDE.md) declares, so every undeclared icon reads as an
`Only in ../LibKa0s/LibKa0s/media/icons` line. Those lines are the declaration working, not a fork.
Anything else in the library diffs, and anything at all in the kit diffs, is still drift.

The re-vendor recipe, in this order (the `/dev-copilot:wow-revendor-libka0s` command runs it):

1. Extract the tag to scratch: `git -C ../LibKa0s archive <tag> LibKa0s testkit tools | tar -x -C <scratch>`.
2. Copy both payloads whole: `cp -r <scratch>/LibKa0s/. libs/LibKa0s/` and
   `cp -r <scratch>/testkit/. tests/_kit/`. Delete only the `Only in libs/...` files the diffs name.
3. Both content diffs against `<scratch>` must be empty **before** the prune.
4. Roll the provenance line in `CLAUDE.md`, and keep the `LibKa0s icons:` declaration as the next
   non-blank line under it. A new mark is added there first.
5. Prune with the tag's own tool: `lua <scratch>/tools/prune-icons.lua <this repo's path>`. It
   prints every path it removes and refuses an unknown name. Never hand-delete icons.
6. Regenerate `docs/test-cases.md`, then run the green gate.

**The authoritative comparison is against the tag `CLAUDE.md` names**, and that one must be empty at
every commit:

```sh
tag=$(grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+' CLAUDE.md \
        | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+')
rm -rf "/tmp/libka0s-$tag" && mkdir -p "/tmp/libka0s-$tag"
git -C ../LibKa0s archive "$tag" | tar -x -C "/tmp/libka0s-$tag"
diff -r --strip-trailing-cr "/tmp/libka0s-$tag/LibKa0s" libs/LibKa0s   # MUST be empty
diff -r --strip-trailing-cr "/tmp/libka0s-$tag/testkit" tests/_kit     # MUST be empty
```

`tests/test_vendor_sync.lua` asks exactly this question inside the suite — it greps the tag out of
`CLAUDE.md` and reads that blob out of git — so **a green suite has already answered it**, and the
block above is only the by-eye version for when you want to see the hunks. Which leaves the
working-tree diffs above answering a real but different question: *how far behind the library is
this addon?* That is release planning, not a gate.


**Run both of each pair and read the difference between them.**

- **Content differs** — a copy has genuinely forked. That is the forbidden state. The fix is to
  re-vendor whole-folder (`cp -r ../LibKa0s/LibKa0s/. libs/LibKa0s/`), never to edit `libs/`.
- **Content identical, bytes differ** — nothing has forked; the two checkouts merely disagree about
  line endings. Renormalize whichever side drifted. It is **never** an edit to `libs/`, and
  re-vendoring will not converge it either — that just moves the wrong endings downstream.
- **Both empty** — the vendored copies are current.

Never edit anything under `libs/` or `tests/_kit/`. A library or kit problem is a finding to fix in
`../LibKa0s` and re-vendor back; a local patch is a fork nobody knows about, and the next re-vendor
reverts it silently.

## Release checklist

Run through this before a version bump, on top of the green gate:

- [ ] `lua tests/run.lua` and `KA0S_KIT_CLIENT=forever lua tests/run.lua` green and
      `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` at 0/0.
- [ ] `docs/test-cases.md` regenerated (`lua tests/run.lua --list > docs/test-cases.md`) and the
      README `[tests]` badge updated in the **same** change.
- [ ] **A full automated-test bundle produced and its diff read** — see below.
- [ ] **Re-read the Ka0s WoW Addon Standard whenever its minor version moves**, straight from
      [the upstream repo](https://github.com/tusharsaxena/WowAddonStandards), and fold any changed
      rule into the code and `docs/`. The standard is never copied into this repo — a stored copy
      goes stale silently and is then followed as working context (documentation-§3,
      anti-pattern #49).

## Automated test records — the consolidated run

All four out-of-game suites go through one vendored runner, and every run is recorded
(`automated-tests`):

```sh
tests/_kit/run-automated-tests.sh                            # all four, writes a bundle
tests/_kit/run-automated-tests.sh --suite complexity          # a subset
tests/_kit/run-automated-tests.sh --suite lint --suite tests --no-bundle   # the green gate; writes nothing
```

| Suite | Command | Gates the run and the commit? | Gates the tag? |
|---|---|---|---|
| `lint` | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | **yes** (`testing-§4`) | **yes** |
| `tests` | `lua tests/run.lua` | **yes** (`testing-§4`) | **yes** |
| `perf` | `lua tests/perf.lua` | no — recorded only | **yes** |
| `complexity` | `bash tests/_kit/run-automated-tests.sh --suite complexity` (lizard `-L 1500` over the kit's sighted shadow, with function-count parity) | no — recorded only | **yes**, plus zero functions above CCN 15 |

**`tests/perf.lua` carries the `performance-§13` frame-budget scenarios only** (the ledger and
session windows, Insights, the Export dialog and its stepped CSV build, test mode, the settings
page's host-drawn tabs, the report verbs, the sim start;
[performance.md ▸ Frame budgets](performance.md#frame-budgets-performance-13)). A stepped scenario
(`Bud:stepped`) holds every frame until the work lands to its budget, so a stepped pass is measured
step by step, not as one total. The
`performance-§12` no-combat-path exemption in
[ARCHITECTURE.md ▸ Documented deviations](ARCHITECTURE.md#documented-deviations) still drops the combat
harness, but no longer the suite: the runner runs it, and `B:finish()` exits 1 on any breach. Run it on
both kit profiles (`KA0S_KIT_CLIENT=forever lua tests/perf.lua`).

**There are two checkpoints, and a suite's answer differs between them** — a verdict quoted without
its checkpoint is the half-truth this table exists to end (`automated-tests-§3`, *The release gate*;
`testing-§6`).

**`perf` and `complexity` never fail a run and never block a commit.** They are measured, recorded
and diffed — a threshold that fails a run teaches everyone to reach for `--no-verify`, after which
the gate protects nothing and the habit remains. They contribute `amber`, which is a signal rather
than a stop. **A missing tool is a skip recorded with its reason**, never a pass.

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**, evaluated by
`/dev-copilot:bump-version` from the release run's `manifest.json` — not by the runner, whose exit code
is unchanged. A `skip` there is **not evaluated** rather than passed: install the tool and re-run.

The runner is **vendored** from `LibKa0s`'s `testkit/`; never edit `tests/_kit/`. A kit fix goes
upstream and is re-vendored.

**At release, not at commit.** A full bundle is produced as part of every version bump, before the
tag, with an `ANALYSIS.md` write-up. **Commits** are gated on lint + tests only; the **tag** is
gated on all four, which is the whole reason the release run produces a bundle.

Results live in [`automated-tests/`](./automated-tests/): `RESULTS.md` is one row per run across all
four suites plus the current complexity watch list — **one file, overwritten in place**, so its git
history is the trend line — and each `<YYYYMMDD-HHMMSS>/` is a frozen bundle of that run's raw
output. Bundles are never edited and never pruned.

`docs/complexity.md` was this addon's standalone complexity report through standard v2.18.0; it is
**retired** — its raw output is each bundle's `complexity.txt` and its trend line is `RESULTS.md`.

## Local toolchain

WoW runs Lua 5.1, so the harness targets 5.1 — `tests/_kit/loader.lua` swaps each chunk's
environment with `setfenv`, which Lua 5.2 removed, so a newer interpreter cannot run this suite.

```sh
sudo apt-get update && sudo apt-get install -y lua5.1 luarocks
sudo luarocks install luacheck
```

Syntax-check a single file with `luac -p path/to/file.lua`.

The full toolchain — `lizard` (which does **not** install with `pip` on Ubuntu 24.04), `git` and the
POSIX `ls` and `find` the suites shell out to, and the Python/Pillow the logo art needs — is listed with
install and verification commands in the root [`DEPENDENCIES.md`](../DEPENDENCIES.md)
(documentation-§7).

## How the harness works

```
tests/
  _kit/                    -- VENDORED from LibKa0s (testkit/). Never edited here — see The vendor gate.
    framework.lua          --   the registry, the suite loader, the runner and the --list renderer
    asserts.lua            --   the assertions and the surface-parity gate (kit revision 26)
    inventory.lua          --   the suite inventory and its path helpers (kit revision 28), and the
                           --   --list renderer (kit revision 38)
    secrets.lua            --   the shared secret-value simulator (Kit.secret, Kit.installSecretValue);
                           --   opt-in, unused here so far (kit revision 38)
    latch.lua              --   Kit.assertLatchHoldOrder, the step-10 two-holds helper; opt-in, unused
                           --   here so far (kit revision 39)
    glyphs.lua             --   the display-glyph guard: no painted string carries a character a
                           --   shipped skin face cannot draw (kit revision 45); adopted by
                           --   test_glyphs.lua
    loader.lua             --   loadfile + setfenv over the mock env, and Loader.tocFiles
    mock_base.lua          --   the universal half of the WoW-API mock, shared across the collection
    mock_ace.lua           --   the Ace fakes, CallbackHandler through AceAddon, out of mock_base.lua
                           --   (kit revision 47)
    vendor_sync.lua        --   the shared vendored-payload gate, adopted by test_vendor_sync.lua;
                           --   since kit revision 40 it holds media/icons/ to CLAUDE.md's
                           --   `LibKa0s icons:` declaration (declared == shipped)
    run-automated-tests.sh --   the consolidated four-suite runner and bundle writer; a lizard raise is
                           --   its own `crashed` complexity bucket, never a pass (kit revision 41)
    lizard_sighted.lua     --   the sanitized shadow the complexity suite measures, and its parity
                           --   check (kit revision 35; wired as the test_lizard_sighted gate)
    skin_values.lua        --   the typed-value gate, wired as test_skin_values with
                           --   tests/skin_facts.lua's facts (kit revision 50)
    skin_switch.lua        --   the probe-skin switch test, wired as test_skin_switch with
                           --   tests/skin_facts.lua's surfaces (kit revision 50)
    toc_paths.lua          --   the TOC-comment path gate (toc-file-§5): every core/modules/settings path
                           --   a root TOC comment names resolves to a tracked file; wired as
                           --   test_toc_paths (kit revision 68)
    ...                    --   the rest of the kit (the other mock_*.lua extenders, the prose,
                           --   client-globals, bindings, ForeverDB-load and perf-budget helpers, and
                           --   their test_*.lua wirings); the kit's README.md lists every file
    README.md
  run.lua                  -- the load list, the lifecycle kick, the suite list, the per-case
                           --   skin picker takedown and T.upFirst (below) — nothing else
  perf.lua                 -- the performance-§13 frame-budget scenarios over an invented 5k-row
                           --   ledger, through _kit/perf_budget.lua; outside the commit gate, gates
                           --   the tag. Not a suite
  skin_facts.lua           -- Kit.skinValues and Kit.skinSwitch: the gate's rows and calls, and every
                           --   painted surface, one narrow object each. Not a suite
  wow_mock.lua             -- Bank Ledger's extender over _kit/mock_base.lua (a fresh env per run)
  degraded_env.lua         -- builds a SECOND environment with libs/LibKa0s left out of the load
                           --   list, so the degradation stubs are exercised as a LOAD rather than
                           --   hand-stubbed. Not a suite, so run.lua does not list it
  menu_mock.lua            -- a fake of the client's MenuUtil context-menu API, modeled on
                           --   LibKa0s's repo-local tests/mock_menu.lua; installed per case by
                           --   test_launcher.lua and test_disabled.lua. Not a suite
  ledger_support.lua       -- the ledger suites' shared capture fixture (withContainers), peeled
                           --   out when test_ledger.lua crossed the 1500-line cap. Not a suite
  panel_support.lua        -- the panel suites' shared render helpers (renderPage, GENERAL_TABS),
                           --   shared by test_panel.lua and test_panel_filters.lua. Not a suite
  sim_support.lua          -- the simulator suites' shared session fixture (withSession), which
                           --   restores what a sim case touched. Not a suite
  prose_waivers.lua        -- the kit prose gate's per-file, per-word waivers, each with its
                           --   reason; read by _kit/test_prose.lua. Not a suite
  test_<module>.lua        -- one suite per module
  test_table_settings.lua  -- the table settings of docs/settings/2026-12-30/: the default, the
                           --   bounds, the live redraw, and every route that refreshes the cache;
                           --   plus the Insights charts' days and hours in the two forms, and the
                           --   exports that never move (docs/settings/2026-12-31/)
  test_autocomplete.lua    -- the search box's suggestion list (P9): the B:MakeAutocomplete seam
                           --   (copied opts, nil without the library), the list hung under the
                           --   box at its width, B.SuggestNames (distinct names, prefix first,
                           --   Gold in its pale gold, quality colors, the other filters honored
                           --   and the typed text set aside, at most eight, the test-mode sample),
                           --   a pick applying once and at once, a row click, a tab switch, the
                           --   window close and the stand-down closing the list
  test_browser_costs.lua   -- what a transition COSTS (PL-R-BankLedger step 3), counted at the
                           --   source: Stats passes, ledger queries, storage walks and option
                           --   rebuilds per Insights switch, filter, reopen and recorded row; the
                           --   stepped Insights pass behind its loading state (cancel, restart,
                           --   footer); the suggestions' kept names; the storage walk's allocation
                           --   and running total; the [TIMING] labels, the timing section and the
                           --   long-frame watch
  test_harness.lua         -- the harness's own guard rail (suite list, TOC order)
  test_lifecycle.lua       -- core/BankLedger.lua's enable/disable cycle, which belongs to no
                           --   one module: the four _enabled latches released together, and
                           --   the private bus targets torn down with them
  test_disabled.lua        -- THE STAND-DOWN CONFORMANCE SUITE (slash-commands-7). Every
                           --   assertion reads the kit's recording registry -- registrations,
                           --   timers, shown frames, SavedVariables writes, printed lines --
                           --   and NONE reads a handler's return value, because an early
                           --   return is exactly what a draw gate does. Twenty-one cases:
                           --   baseline and empty registration set (through the one write
                           --   seam), no armed timer, the prune postponed rather than
                           --   canceled, the skin notice's combat retry canceled, the two
                           --   at-the-bank cases, no shown frame, fire
                           --   everything at it anyway (registered and unconditionally), the
                           --   CONTROL proving the write and print surveys can see a survivor,
                           --   the slash surface walked over every NS.COMMANDS entry, both
                           --   diagnostics forms reaching RunDiagnostics while down, /bl
                           --   profile listing and switching unrefused (a host live verb), the
                           --   feature-verb refusal, the launcher's clicks and grayed menu, the
                           --   Show window key's one refusal line, the launcher's tooltip, no
                           --   host gate on it, restore-from-current-state, the two-hold latch,
                           --   the `disabled` hold re-taken at load, and a simulation refused
                           --   with the disabled line
  test_sample_characters.lua -- the made-up people, all LibKa0s-Sim-1.0's (LibKa0s#87, #104):
                           --   NS.SampleCharacters is Sim.Sample(NS.SAMPLE_CLIENT), no host copy
                           --   of the rows, a crowd character is the seeded Sim.SampleCrowd row
                           --   of its class, the rows are in the client's shape (Name-Realm
                           --   Retail, First Surname Forever), test mode's characters, one per class
                           --   the client has, follow the convention with the shared five by
                           --   class and the rest from the crowd, the sample guild, no sample person without the
                           --   library, and no Sample or Mock name literal in the shipped source
  test_report_verbs.lua    -- the two report verbs on D:Report (debug-logging-15, LibKa0s#79):
                           --   `/bl debug scan` and `/bl debug panel` land with logging off and
                           --   leave it off, reveal the console, print exactly one chat pointer;
                           --   the panel refusal writes nothing; the library-absent stub streams
                           --   the scan to chat with no pointer
  test_diagnostics.lua     -- the diagnostics report's content (debug-logging-14, DX-BL): every
                           --   section in order, the always-print rows, the capped filter list,
                           --   ledger counts and the link-free tail, a secret-shaped ledger value,
                           --   the stood-down engine, the closed guild-bank label, a raising
                           --   section costing one line, the cap's end marker, and `debug` testing
                           --   `diagnostics` first. The dispatcher half is the kit's shared
                           --   _kit/test_diagnostics_contract.lua, wired through Kit.diagnostics
  test_debug_coverage.lua  -- what the debug console SAYS (debug-logging-8/9, docs/debug.md's
                           --   Coverage): the stand-up's event-record line, the postponed login
                           --   prune, the combat edge and its silence under `always`, refusals
                           --   naming their guard (window show, session window, test mode, the
                           --   guild frame over an armed bank), the [Init] dependency tail, the
                           --   settle hold's two lines and the names they carry (what is held or
                           --   dropped), one line per guild bank close, the excluded stores, filter
                           --   lists, view and skin picker by name, one [Skip] line per pass however many
                           --   movements it refused, and the reconcile pass's quiet steady
                           --   state asserted on the whole buffer
  test_debug_library.lua   -- the lines LibKa0s v1.65.0 writes into this console through the
                           --   host's sink (debug-logging-4): Slash's [Cmd] refusals, Lifecycle's
                           --   [Lifecycle] edges, the Options combat lock's [Cfg] refusal, the
                           --   Launcher's and the login's state lines through the at-enable
                           --   queue, and the [Diff] gate re-armed by a Clear; each landing here
                           --   and written once, with no host line beside it
  test_profiles_migrations.lua -- the SavedVariables ladder's steps v3 to v9 over the store an
                           --   older build left: the v3 lift into `Default` (values land, db.global
                           --   cleared, the ledger untouched, idempotent), the v4 return of the
                           --   retention window to db.global, the v5 per-tab saved views, the v6
                           --   font move, the v7 row tint, the v8 retired setting, the v9 window
  test_profiles.lua        -- settings per AceDB profile (docs/profiles.md): the
                           --   global/profile defaults split, the account-wide
                           --   window (D6), reads resolving against the profile, NS.OnProfileEvent
                           --   on a switch, a copy and a page-driven reset (and never a prune), the
                           --   global reset's named veto; plus the Profiles page itself and
                           --   the /bl profile verb (list, switch, quotes, unknown, combat)
  test_launcher.lua        -- the LibKa0s-Launcher-1.0 seam: left-click settings, the options
                           --   menu's four entries and the verb each runs (through
                           --   tests/menu_mock.lua, a fake MenuUtil), the folder-name
                           --   registration, the inverting Minimap button row, the two reserved
                           --   verbs, and both degraded arms (no broker libraries; no LibKa0s).
                           --   ITS CASE ORDER IS LOAD-BEARING — the no-broker case must run while
                           --   the one live launcher is still unregistered
  test_libka0s.lua         -- the vendored library's seams (Core, DebugLog, Options, Widgets, Media) as
                           --   this addon consumes them, live and degraded
  test_libka0s_slash.lua   -- the LibKa0s-Slash-1.0 seam, split out of test_libka0s.lua on the
                           --   library-surface seam (ATS-24): the format hook, the [BL] tag, the
                           --   bare-verb and help branches, and the degraded stub
  test_marks.lua           -- the shared LibKa0s-Media marks on this addon's own windows: the PATH
                           --   and the ARGUMENT, never the appearance, and BOTH rungs of every
                           --   fallback ladder — a texture that does not load draws nothing and
                           --   raises nothing, so no other suite would notice
  test_minimize.lua        -- the minimize mark and the fold on both windows (MIN-BL): the fold and
                           --   expand, the persisted state, the saved geometry, combat, and the
                           --   folded title bar's mode word through a simulation, test mode, the
                           --   session preview and combat (the fold's own marker since FF-3: W.Fold's
                           --   spec.marker, in the strip's color, no hand-built word), and the
                           --   geometry guard under kit secrets
                           --   (docs/test-sim/2026-12-14/)
  test_grip_lock.lua       -- a locked window hides its resize grip (R8B-GRIP): on the ledger and
                           --   session windows the grip hidden and its press refused under Lock
                           --   frame, every lock route re-syncing it through ApplyMasterFrame,
                           --   and the fold keeping a locked grip hidden on expand
  test_fade.lua            -- the window fade (FF-2, LibKa0s#98): the Window tab's rows and
                           --   their place, the defaults and the registered config, Tool window
                           --   scale, the windows its tooltip names and its reach to the open console, and on each of
                           --   the ledger window, the session window and the Export dialog the
                           --   fade-in to Master alpha, the fade-out before the real Hide, the
                           --   reversal by a second press, 0 s and the switch off as instant, a
                           --   Master alpha change, the visibility rule's logical read, and the
                           --   debug console following this owner's config; live fades stepped
                           --   with W.FadeStep under the paint recorder; and the modes' routes
                           --   (TS-1, docs/test-sim/2026-12-16/): test mode fading a closed
                           --   ledger window in, and the skin picker's preview, entered during a
                           --   fade-out, closing the window it reopened
  test_sim_panel.lua       -- the simulator's step panel, Bank Ledger's half (BL-12): the
                           --   presentation fields, the rows and their states, the dock beside the
                           --   ledger window, the controls, auto-play, every start route showing
                           --   it, the session-only position; and a simulation's routes into the
                           --   fader (TS-2, docs/test-sim/2026-12-16/): a start during the ledger
                           --   window's fade-out reversing it and docking the panel by the logical
                           --   state, and OpenBank / CloseBank fading the session window
  test_vendor_sync.lua     -- one line of adoption over _kit/vendor_sync.lua; docs/test-cases.md
                           --   counts three cases: the two payload cases, plus the runner-mode
                           --   case kit revision 16 adds with no host change
  test_schema_runtime.lua  -- the settings write seam as a caller sees it: the order of store,
                           --   [Set] line, onChange and repaint; exact answers and arity; the
                           --   refusals; the inverted Minimap path; the sweep veto; the same seam
                           --   degraded; and what adopting LibKa0s-Schema-1.0 changed on purpose
  test_bus.lua             -- the closed bus's wire contract: every receiver's subscriptions and
                           --   every sender's name and payload, pinned against the four wire
                           --   names typed there once; NS.MSG strict live and plain degraded;
                           --   and the declare-once gate (no quoted wire name outside
                           --   core/Constants.lua)
  test_surface_parity.lua  -- the seven degradation arms (Core, DebugLog, Lifecycle, Slash,
                           --   Options, the Bus catalog, the schema runtime) against the surfaces
                           --   they stand in for, collected in one
                           --   file so a seam growing a stub with no case beside it is an
                           --   obvious hole (M4-09)
```

- `run.lua` builds the addon environment once by loading every source **in TOC order** — derived
  from the shipped `BankLedger.toc` through `Loader.tocFiles`, never from a second list maintained
  by hand — then calls `NS:InitDB()`, `NS.ApplySkinChoice()`, `NS.Schema:Register()`,
  `NS.Ledger:Enable()` and `NS.SessionWindow:Enable()` to mirror the in-game `OnInitialize` /
  `OnEnable` lifecycle; the rest of `OnEnable` is `T.upFirst`'s (see
  [Suite order and `--jobs`](#suite-order-and---jobs)). It exposes `NS`, the mocks and the assertion helpers
  to the suites through `_G.BL_TEST` (built by `Kit.expose`, so no suite file changed when the kit
  was adopted), runs each case under `pcall`, and exits non-zero on any failure.
- `run.lua` also calls `Kit.setSurfaceSource` **before** `Kit.expose`, naming the live
  `LibKa0s-Options-1.0` and `LibKa0s-DebugLog-1.0` instances for `assertSurfaceParity`'s by-name
  form. `Kit.expose` would otherwise auto-wire the mock's `LibStub`, which answers the library's
  MODULE table for those names; both of this addon's by-name stubs mirror the object
  `lib:New(descriptor)` returned, so the auto-wired source reports six divergences that are all
  correct omissions. `expose` registers a source only when none is registered yet, which is what
  makes the earlier line stick. The map also names `LibKa0s-Bus-1.0`, whose stub mirrors the
  LIBRARY table (`Bus.Catalog` is called on the library, never on an instance), so its live half is
  the mock `LibStub`'s own answer, written into the map because a table source is all-or-nothing.
  `LibKa0s-Schema-1.0` is in it for the same reason: its stub LIBRARY is compared by name, while its
  stub INSTANCE, which has no member manifest, is compared two-table against `NS.SchemaRuntime`.
- `run.lua` wraps `BL_TEST.test` so that every case ends with `NS.HideSkinPicker()`, the quiet
  close. A case that resets or switches the profile, or runs the login timer, shows the first-run
  skin picker on the way, and since LibKa0s OptionsSkinPicker 11 (`R6-PV`) that picker turns test
  mode on through `spec.preview` when the ledger window is closed; left up, it kept the sample
  dataset on for every later case. It also publishes `BL_TEST.withoutFirstRunPicker(fn)`, which holds
  `NS.MaybeShowSkinPicker` off for a case about a profile act's own lines, repaints or bar, not the
  picker's, and `BL_TEST.upFirst(test)`, which stands the addon up before a suite's first case. `test_skin_picker.lua` and `test_skin_picker_preview.lua` drive the picker themselves.
- `_kit/loader.lua` reproduces the addon's two-vararg header by calling each chunk as
  `chunk("BankLedger", NS)` under an environment where WoW globals resolve to the mock table first
  and fall back to real `_G`. It also provides `Loader.tocFiles`, which is what removed the
  hand-maintained load list. `libs\` lines are skipped — it cannot see inside an XML — so a vendored
  library the suites need must be spelled out in `run.lua`.
  Both varargs are passed to every file; only a file that needs the addon FOLDER name binds the first
  one as `addonName` (twenty-two of the fifty-one as counted on 2026-12-31: for `NS.name`, the message-bus
  catalog, the AceDB store and AceAddon names, and the owner or descriptor name a LibKa0s factory is
  handed, `settings/OptionsSetup.lua`'s Options descriptor (LibKa0s#42) among them). Every other file opens
  `local _, NS = ...` (`M4c-06`).
- `_kit/framework.lua` **skips** a listed suite whose file is missing rather than raising, which is
  the opposite of the old runner. `test_harness.lua` closes that hole: it asserts the suite list and
  `tests/test_*.lua` agree in both directions, so a typo is red rather than a green run with fewer
  cases.
- `wow_mock.lua` layers Bank Ledger's own container, guild-bank, item and money model over
  `_kit/mock_base.lua`, plus a short list of decisions of its own, numbered in the file's header
  with the suite that depends on each: the frame stub, frames shown by default, the defaulted-store
  AceDB, `__settingsPanels`, the plain-table `DEFAULT_CHAT_FRAME`, and the nil `StaticPopup_Show`
  and `GameTooltip`. `C_Timer.After` is the kit's recording one: the no-op override that once hid
  the retention prune from `test_disabled.lua` is retired, and must not come back. Two more are documented at
  their own sites: the AceGUI `SetTitle` wrap and `LibStub.minors`. Those are deliberate
  divergence, not drift: read the header before "simplifying" one away. **The Ace fakes are the
  kit's**: AceAddon, AceEvent, AceTimer, AceConsole and AceGUI are taken from the base as they stand
  (kit revision 17; #18, #19), and nothing is layered on the addon object. The base contributes the
  piece that matters most here, a real `LibStub` with `NewLibrary`, so the vendored LibKa0s majors
  register headlessly exactly as they do in the client. Pieces of mock **fidelity** that are
  load-bearing:
  - the kit's `NewAddon` embeds exactly the three libraries `core/BankLedger.lua` lists, so
    AceConsole's `:Print` and `:Printf` clobber `NS.Print` as the real embed does and the tests
    exercise the real printer-reclaim path;
  - the kit's event half raises for a name in `mocks.__badEvents` on the event's **first**
    registrant, where retail raises, so a case that re-registers must unregister first
    (`test_ledger_settling.lua`'s `reEnable`);
  - the kit's message bus keys callbacks by `(message, target)` and fans `SendMessage` out to every
    target, so a test can catch two receivers clobbering each other on a shared target;
  - the kit's timer queue skips a canceled entry and `mocks.__fireTimers()` answers how many ran, so
    the capture debounce is asserted as "three events, one reconcile pass";
  - the `Settings.RegisterCanvasLayout(Sub)category` fakes keep each frame they are handed in
    `mocks.__settingsPanels`, so `test_panel.lua` can assert the `OnCommit` / `OnDefault` /
    `OnRefresh` contract on what the framework actually received (options-ui-§1).

A suite reads:

```lua
local T = _G.BL_TEST
local NS = T.NS
local test, assertEqual = T.test, T.assertEqual

test("Ledger.Diff: ...", function()
  assertEqual(#NS.Ledger.Diff(before, after, "BANK"), 1)
end)
```

### Suite order and `--jobs`

`lua tests/run.lua --jobs N` (or `--jobs auto`) fans the suites out to N child runs, each with
`--shard I/N`. Every shard loads every suite file, so what a suite does at load time happens
everywhere, but runs only its own contiguous slice of `SUITES`. `auto` picks N from the machine,
so the slice boundaries move from one machine to the next, and **every suite has to stand on its
own**: it may not lean on state an earlier suite left behind, and it must not leave behind state
that breaks a later one. The kit's only hook is `afterSuite`; there is no before-suite hook, so the
suite that needs a state sets it up itself, and the suite that moves one puts it back.

The boot in `tests/run.lua` mirrors `addon:OnInitialize`'s store and skin steps (`NS:InitDB()`,
then `NS.ApplySkinChoice()`, so the panel wears a new profile's `ignorePanel = true` from the first
suite on) but never runs `addon:OnEnable`, which stands the Browser, the launcher and the rest up.
A suite that reads a running addon wraps its `test` with `T.upFirst`:

```lua
local test = T.upFirst(T.test)   -- addon:OnEnable() once, before the suite's first case
```

`OnEnable`'s steps are idempotent, so in a serial run, where an earlier suite has stood the addon
up, the wrap changes nothing. The same rule covers fixtures: `test_disabled.lua` registers inert
LibDataBroker / LibDBIcon fakes where `test_launcher.lua` has not, the console row's case in
`test_schema_runtime.lua` builds the debug console before it observes the seam, and the prune case
in `test_lifecycle.lua` marks the first-run picker's timer done before it counts timers.

To check one suite alone, run it as its own shard: `lua tests/run.lua --shard I/N`, where N is the
number of entries in `SUITES` in `tests/run.lua` and I the suite's place in it (prefix
`KA0S_KIT_CLIENT=forever` for WoW Forever). Sweeping every I is the full isolation check.

## Writing tests

Test-first: write or extend a **failing** test that pins the intended behavior, then implement
until it passes. Pure, testable logic — the snapshot diff, the capture gate, schema read/write,
filters, queries and aggregation, CSV serialization, the debug formatters and the slash output
shape — is exercised headlessly. Genuinely in-client behavior (frame rendering, taint, drag and
resize) belongs in [`smoke-tests.md`](smoke-tests.md), which complements rather than replaces the
unit suites.

## The case inventory

[`test-cases.md`](test-cases.md) is the **generated**, authoritative enumeration of every case and
the addon's authoritative pass count. Never hand-edit it. Whenever a case is added, removed or
renamed — or the count moves — regenerate it and update the README's `[tests]` badge **in the same
change**:

```sh
lua tests/run.lua --list > docs/test-cases.md
```

Its `## Totals` table counts only the cases that run (kit revision 38): a declared skip is listed by
name in its group and counted on a separate `| Skipped | N |` row, never in **Total**. The badge
tracks **Total**, so it reads `<Total>/<Total>` while the skips stand apart: today the diagnostics
contract's declared opt-out, plus three WoW Forever-only cases on the Retail profile (the two
`SimWorld` cases and the WoW Forever test-mode pin), four in all (under `KA0S_KIT_CLIENT=forever` it
is the opt-out plus 25 Retail-only cases, the Warband Bank's and the Retail test-mode pin among them,
26 in all; `docs/test-cases.md` is generated on the Retail profile).

There is no CI. This is deliberately local and hand-run.
