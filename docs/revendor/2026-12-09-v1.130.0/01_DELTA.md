Delta: LibKa0s v1.129.0 -> v1.130.0

Reads taken before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit tools` (tag object aef8b29e, commit b59690cd, pushed: `git -C ../LibKa0s ls-remote --tags origin v1.130.0` prints it). Run under Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/` (its P4 follow-up). No owner is present: the run lead's rulings decide the adoptions (03_DECISIONS.md), and every decline or follow-up is a bundle line plus, where worth tracking, a row in that run's `plan-data/side-findings/BankLedger.md`, never a GitHub issue.

## Step 0 pre-flight
Scoped to this addon (each roster addon runs its own re-vendor in this run). Newest single-tag bundle `2026-12-08-v1.129.0`, line 1 `Delta: LibKa0s v1.124.1 -> v1.129.0`. The provenance line before that re-vendor (`git show 46cd74c^:CLAUDE.md`) named v1.124.1. Result: `BankLedger  2026-12-08-v1.129.0  base v1.124.1  vendored-before v1.124.1@46cd74c  ok`. No correction owed.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` names v1.129.0 (CLAUDE.md:49).
- Last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is `46cd74c`; its CLAUDE.md names v1.129.0. `git log 46cd74c..HEAD -- CLAUDE.md` lists no roll since. They agree.
- Payload before the copy equals the library at v1.129.0: `diff -rq --strip-trailing-cr <v1.129.0 extract>/LibKa0s libs/LibKa0s` prints only 209 `Only in <extract>/LibKa0s/media/...` lines (the undeclared icons and the sounds); `tests/_kit` against `testkit` prints nothing.
- `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0`: 26 commits (the v1.129.0 merge tail, LG-01 to LG-13 and LG-REL). `git -C ../LibKa0s diff --stat v1.129.0 v1.130.0 -- LibKa0s testkit`: 18 files changed, 506 insertions(+), 82 deletions(-).

## 3b/3c Per-file minors that moved (old = this addon before the copy, new = v1.130.0)
Loop over the tag's `LibKa0s/LibKa0s.xml` (113 files), each file's `local (MAJOR, )?[A-Z_]*MINOR` line, changed rows only:
```
Callout.lua               7 -> 8         WaypointArrow.lua         3 -> 4
Options.lua              40 -> 41        OptionsWidgets.lua       47 -> 48
OptionsFlow.lua           3 -> 4         OptionsHeader.lua         1 -> 2
OptionsCompose.lua       21 -> 22        OptionsComposeMaster.lua  1 -> 2
Sim.lua                   7 -> 8         SimPanel.lua             12 -> 13
SimPanelRender.lua        5 -> 6
```
The 3b claim and fact agree: before the copy every file carried its v1.129.0 minor. No file added or removed, no major new, and `git -C ../LibKa0s diff v1.129.0 v1.130.0 -- LibKa0s | grep -E '^[+-].*NEEDS_'` prints nothing, so no floor rises. Content-only moves with no minor: `Schema.lua` (a doc comment) and `SimTimeline.lua` (two comments). No cross-major skew: the copy is whole-folder.

## 3d Diffs
Before the copy, against the v1.130.0 extract (`diff -rq --strip-trailing-cr`, `media/` lines aside): the thirteen library files above differ (content), and the same thirteen by bytes. `tests/_kit` against `testkit`: `README.md`, `framework.lua`, `prose_lists.lua`, `prose_selftests.lua` and `secrets.lua` differ. No `Only in libs/LibKa0s` and no `Only in tests/_kit` line: nothing removed upstream survives here.

## 3e Consumption map
`grep -rhoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings locales defaults`: unchanged since the v1.129.0 bundle, 17 majors (Bus, Compat, Core, DebugLog, Env, Item, Launcher, Lifecycle, Media, Options, Pool, Schema, Sim, Skin, Slash, Tooltip, Widgets). Of the majors that moved, this addon looks up Options and Sim. Unconsumed and moved: Callout and WaypointArrow.

## 3f Kit revision
```
old: tests/_kit/framework.lua:20:Kit.VERSION = 72
new: testkit/framework.lua:20:Kit.VERSION = 73
```
Revision 73 carries LG-12 (`Kit.installSecretValue(env)` also on the mock table, `Kit.installSecretType(env)`, `Kit.expose` publishing the secret simulator where the runner left each key nil) and LG-13 (the prose gate's `SKIPPED_DIRS` adds `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/`). Both payloads are copied whole in one commit (the pairing rule: from v1.9.0 a consumer takes the kit revision its library tag carries in the same commit, because `vendor_sync.lua` compares both payloads against that one tag). CLAUDE.md's kit sentence moves 72 -> 73.

## 3g Contract delta and Blockers
Majors read: Options and Sim (3c moved, 3e consumed). Sources: the tag's `CHANGELOG.md` block v1.130.0 (lines 13-108), `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` (its *What changed* sections, lines 20-95) diffed against the v1.129.0 page `version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md`, and `docs/api/Sim/version-8.3.13.6-docs.md` against `version-7.3.12.5-docs.md`. The release's own note (`docs/releasing.md`, the v1.130.0 paragraph): "No Skin facade or lib-level member moves on any other major."

Checked against what this addon hands over (`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: no host call site, so no host-supplied member is called back on a moved schedule) and against the pins its suites hold:

- **OptionsFlow 4: a no-subgroup row after a subsection is reported** (CHANGELOG `:68-72`, API page `:20-28`). The one contract change in range that can reach a host with no code change of its own: a page carrying such a row now raises a Lua error report when it opens. Checked headless before the copy: a throwaway copy of HEAD with the v1.130.0 payloads, a recording `geterrorhandler` on the mock, every registered settings page and every General tab rendered, Retail and Forever: 0 reports. The check is falsifiable: with `subgroup` struck from `settings.trackMoney` (`settings/Schema.lua:55`) it reported exactly that row under *Items and gold*. Not a blocker. Kept as a permanent case (02_CANDIDATES.md, B6).
- **OptionsComposeMaster 2: the Test mode row declares `default = false`** (CHANGELOG `:31-35`). `settings/Schema.lua:386` already passes `defaults = { debugConsole = false, testMode = false }`, which still wins leaf by leaf, so nothing moves on the copy.
- **OptionsCompose 22: skin tooltip wording** (CHANGELOG `:43-47`). This addon composes no `FontGroup`, `BarGroup` or `BorderGroup` (`grep -n 'FontGroup\|BarGroup' settings/*.lua` finds only the degraded stub's no-ops), and no test or smoke row quotes the old words.
- **Sim 8: `d.panel.close` also takes `"session"`** (CHANGELOG `:25-29`). `true` and `false` are unchanged; this addon passes `false` (`modules/Sim.lua:399`).
- **Exact-minor and kit pins: none.** `grep -n 'KIT_VERSION\|MODULES\|\.MINOR\|_MINOR' tests/*.lua` finds only floors (`tests/test_libka0s.lua:64` Core >= 10; `:457` DebugLog's registered minor) and the mock's own AceGUI minor. `tests/run.lua` derives the library file list from `LibKa0s.xml`.
- **Kit 73's `Kit.expose`** publishes `secret`, `reveal` and the installers only where the runner left each key nil; no suite here defines those names (`grep -rn 'isSecret\|installSecret\|SECRET_ERROR' tests/*.lua`: nothing).
- **Doc lines stating the bundled version as current:** CLAUDE.md:49 (provenance) and CLAUDE.md:52 (kit revision 72). `core/SkinSetup.lua:675` and `docs/test-cases.md:1506` name v1.129.0 as the release that brought `Skin.Escape`: history, they stay.

**Blockers** (found before the copy by running both clients' harness over the throwaway copy: 1908 passed, 1 failed, 6 skipped on Retail; the same one red case on Forever):

1. **Options 41 adds `RefuseInCombat` to every instance** (API page `:40-48`, "One instance member, `O.RefuseInCombat(kind, subject[, subject2])`"). `tests/test_surface_parity.lua`'s Options case holds `settings/OptionsSetup.lua`'s degraded `NS.Helpers` to the live instance by name, and went red: `LibKa0s-Options-1.0: the degraded stub diverges from the live surface in 1 place(s) — RefuseInCombat is missing (live: function)`. Unlike v1.129.0's live-only `SkinNoticeArm`, this one the addon will reach (B1 below calls it from its own confirmations), so the stub carries it rather than the case ignoring it: `RefuseInCombat = function() return false end`. Without the library there is no settings page and no combat lock, so nothing is refused. Fixed in the re-vendor commit.

None needed a decision.

## 3h Span
`horizon=2026-08-25` (the store's first bundle). The audit's walk (payload commits plus provenance rolls since the horizon) against every bundle's recorded tag: `grep -vxF -f recorded.txt vendored.txt` prints nothing (81 tags vendored, all recorded). No span bundle owed.

## 3i Icon declaration
`CLAUDE.md:50`, directly under the provenance line: `LibKa0s icons: chevron-down, chevron-right, chevron-up, clear, close, confirm, copy, export, eye, info, lock, move, reset, search, settings, sort-down, sort-up, unlock, volume-high.` (19 names, every one present at the tag). Kept as is: the v1.130.0 range adds no name to the tag's *Library-drawn icons are the host's to declare* table (`git -C ../LibKa0s diff v1.129.0 v1.130.0 -- docs/releasing.md` touches only the version cell, the release paragraph and the Consumers sweep loop). Sim `close = "session"` (B2) draws the same `close` mark the panel already draws while idle under `true`, so it needs no new name. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop for a name the gate cannot see. The tag's `tools/prune-icons.lua` runs after the copy.

## 3j Whole-icon-folder tests
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_libka0s.lua:738` opens `info.tga` (declared) and `tests/test_mediasetup.lua:154` opens declared names only (`:165` builds a name set, opening nothing). No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: one comment in `settings/OptionsSetup.lua` that names it as removed (history). No mirror.
