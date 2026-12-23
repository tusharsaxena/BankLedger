# CLAUDE.md — Ka0s Bank Ledger

**Ka0s WoW addon.** Adheres to the **Ka0s WoW Addon Standard** —
https://github.com/tusharsaxena/WowAddonStandards

## Standards compliance (read first)

This repo is built to the **Ka0s WoW Addon Standard**
(https://github.com/tusharsaxena/WowAddonStandards). All development here — features, refactors,
doc changes — MUST conform to it. The standard is the source of truth for layout, TOC shape, the
Ace substrate, schema-driven settings, slash/prefix conventions, locales, Compat, tests/lint, and
doc structure.

**If a change would deviate from the standard, STOP and flag the deviation explicitly.** Do not
silently deviate and do not silently "fix" to match. Surface it and let the user decide which of
two things it is:

1. **An accepted deviation** — this addon intentionally differs; record it as a row in
   `docs/ARCHITECTURE.md` → `## Documented deviations`, shaped
   `| Rule | What differs | Why | Decided | Re-check trigger |`, where Rule is the `filename-§N`
   reference. That register is the single home: the reasoning may live in the issue-audit GitHub
   issue or an audit bundle and the row cites it, but a deviation not in the register is not ratified.
2. **A change to the standard itself** — the standard's definition should evolve; the update
   belongs upstream in the WowAddonStandards repo, after which this addon conforms to the new rule.

When in doubt, treat standard conformance as a hard requirement and ask.

Start here, then read the docs:

- **`docs/ARCHITECTURE.md`** — what this addon is: the at-a-glance facts, module map, load order,
  data model, settings schema, message bus, slash surface, event wiring, windows, taint notes,
  documented deviations, known limitations.
- **`docs/testing.md`** — how to verify: the headless harness, lint, the green commit gate, and the
  release-time complexity checkpoint.
- **`DEPENDENCIES.md`** (root) — what to install to build, run, test or release this addon, with
  WSL2/Ubuntu commands and a verification line per tool (documentation-§7).
- **`docs/performance.md`** — what this addon costs, and why it wires no combat performance harness:
  the committed sweep behind its ratified `performance-§12` no-combat-path exemption, plus the
  `performance-§13` frame budgets `tests/perf.lua` measures (`lua tests/perf.lua`, both kit profiles).
- Topic detail in `docs/` — **Tier 1 is always present**: `scope.md`, `module-map.md`, `schema.md`, `settings-panel.md`, `data-flow.md`, `common-tasks.md`. Conditional and addon-specific docs vary; `docs/ARCHITECTURE.md` → `## Documentation map` lists every page under `docs/` and says which conditional ones do not apply here (`documentation-§3`).

Green gate before every commit: `lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua`
(Retail and WoW Forever, both 0 failed; clients-§6), the same two with `--jobs auto` (every suite
stands on its own, `docs/testing.md` → *Suite order and `--jobs`*) and
`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0; the kit bounds the suite on load, and
`luacheck` loads no kit, so it runs through the bounded runner, testing-§15). Never
auto-stage/commit/push and never bump the version without an explicit instruction.

## Vendored LibKa0s — the provenance line

Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.0 (MIT).
LibKa0s icons: chevron-down, chevron-right, chevron-up, clear, close, confirm, copy, expand, export, eye, info, lock, minimise, move, reset, search, settings, sort-down, sort-up, unlock, volume-high.
LibKa0s forever: no.

That tag carries test-kit revision 81 (`Kit.VERSION` in `tests/_kit/framework.lua`).

That line is the single answer to "which LibKa0s does this build carry?", and it is machine-read:
`tests/test_vendor_sync.lua` greps it out of **this file** (kit revision 9 moved it here from
`README.md`, which is player-facing and no longer carries a library inventory) and compares both
vendored payloads — `libs/LibKa0s/` and `tests/_kit/` — against that tag in the sibling LibKa0s
checkout. There is no fallback to `README.md`.

The icon declaration sits directly under the provenance line and moves with it: the
kit's gate reads it from there, `libs/LibKa0s/media/icons/` ships exactly the names it lists, and a
re-vendor prunes that folder to it with the tag's own `tools/prune-icons.lua`.
The `LibKa0s forever: no.` line under it says this addon reads neither LibKa0s-ForeverDB-1.0 nor
LibKa0s-Recipes-1.0, so the same prune removes `LibKa0sForever.xml` and the files it lists, and the TOC
never names that aggregate (the kit's `vendor_sync` gate enforces both).

So the tag named above **moves in the same commit as the vendored bytes**, never before and never
after. Re-vendor, edit this line, regenerate `docs/test-cases.md`, then run the green gate.

## The `docs/` set — there is no `agent-context.md`

The canonical `docs/` trio is **`ARCHITECTURE.md`** (what this addon is), **`testing.md`** (how to
verify) and **`smoke-tests.md`** (in-game checks). Beside it sit the five verification-and-record
docs — the generated `test-cases.md`, `performance.md`, `perf-analysis/README.md`,
`automated-tests/README.md` and `automated-tests/RESULTS.md` (`perf-analysis/README.md` is
conditional; `## Documentation map` records it as not applicable here) — and the topic-detail docs,
whose Tier 1 six are listed above (`documentation-§3`).

**`docs/agent-context.md` does not exist in this repo and MUST NOT be created.** The standard
deleted it in **v2.17.0**; shipping it is **anti-pattern #49**. It held `NEW_ADDON_CONTEXT.md` —
the scaffolding pack — which is fetched at runtime and never stored: a copy in the repo describes
the addon on the day it was born, forever, and because it loads as *working context* a stale copy
does not go quiet, it gets **followed** (documentation-§3). This root `CLAUDE.md` is the repo's
only agent brief.

Older audit bundles, review bundles and plans under `docs/` predate v2.17.0 and still
name the file, and some describe a four-file or a pre-v2.3.0 `agent-context.md`-based set. Those
are **frozen history** — never treat them as a live requirement, and never "restore" the file.
