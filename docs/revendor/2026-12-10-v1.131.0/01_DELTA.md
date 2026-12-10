Delta: LibKa0s v1.130.1 -> v1.131.0

Reads taken before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools` into a private scratch extract (tag object 503b26c7, commit 1eb4f011, pushed: `git -C ../LibKa0s ls-remote --tags origin v1.131.0` prints it). Run on `feat/2026-12-10-v1131-revendor`, item RV-BL of Ka0sAddonsCommonTasks `docs/2026-12-10-V1131_REVENDOR/` (the follow-up to the 2026-12-10 perf findings remediation). No owner is present: the run lead's adoption rule decides (adopt when the changelog names this addon as an adopter, or the change is a MUST / *what a consumer owes* obligation; otherwise decline), and any decline is a bundle line, never a GitHub issue.

## Step 0 pre-flight
Scoped to this addon. Newest single-tag bundle `2026-12-10-v1.130.1`, line 1 `Delta: LibKa0s v1.130.0 -> v1.130.1`. The re-vendor commit that rolled the line to v1.130.1 is `e86457d`; its parent's CLAUDE.md names v1.130.0. Result: `BankLedger  2026-12-10-v1.130.1  base v1.130.0  vendored-before v1.130.0@e86457d  ok`. No correction owed.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` names v1.130.1 (CLAUDE.md:49).
- Last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is `e86457d`; its CLAUDE.md names v1.130.1. They agree.
- Payload before the copy equals the library at v1.130.1: `diff -rq --strip-trailing-cr <v1.130.1 extract>/LibKa0s libs/LibKa0s` prints only `Only in <extract>/LibKa0s/media/...` lines (the undeclared icons and the unshipped sounds); `diff -rq --strip-trailing-cr <v1.130.1 extract>/testkit tests/_kit` prints nothing.
- `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0`: 7 commits (`247cee3e` PF-LK-01, `075790de` + `7b1687f1` PF-LK-02, `75db4188` + `889da520` PF-LK-04, `034cfdcb` v1.131.0, `1eb4f011` the release record). `git -C ../LibKa0s diff --stat v1.130.1 v1.131.0 -- LibKa0s testkit`: 4 files changed, 113 insertions(+), 38 deletions(-), all under `LibKa0s/` (`OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua`, `TooltipBlock.lua`); `testkit/` unchanged.

## 3b/3c Per-file minors
Loop over the tag's `LibKa0s/LibKa0s.xml` (113 files), each file's `local (MAJOR, )?[A-Z_]*MINOR` line in `libs/LibKa0s/` against the tag. Rows that differ:

| File | old | new |
|---|---|---|
| `TooltipBlock.lua` | `MINOR = "LibKa0s-TooltipBlock-1.0", 2` | `3` |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 12` | `13` |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR = 2` | `3` |
| `Perf.lua` | `MINOR = "LibKa0s-Perf-1.0", 17` | `18` |

Every other file at its v1.130.1 minor. The 3b claim (v1.130.1) and the fact agree. No file added or removed, no major new, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs
Before the copy, against the v1.131.0 extract: `libs/LibKa0s` differs in content in the four files above, plus the `Only in <extract>/LibKa0s/media/...` lines (undeclared icons and sounds, the declaration working). `tests/_kit` against `testkit`: no difference. No `Only in libs/LibKa0s` and no `Only in tests/_kit` line.

## 3e Consumption map
Unchanged since the v1.130.1 bundle. Of the moved majors: Options (the skin picker, through `core/SkinSetup.lua` `NS.SkinPickerSpec` / `O.SkinPicker` / `O.SkinVerb`) is consumed. TooltipBlock is not looked up anywhere outside `libs/` (`grep -rln 'TooltipBlock' --include='*.lua' . --exclude-dir=libs --exclude-dir=_kit` prints nothing). Perf is not consumed: the settled structural decline (`core/LifecycleSetup.lua:31`, the capture engine never runs in combat).

## 3f Kit revision
```
new: testkit/framework.lua:20:Kit.VERSION = 74
old: tests/_kit/framework.lua:20:Kit.VERSION = 74
```
The kit does not move in this range (`diff -rq <v1.130.1 extract>/testkit <v1.131.0 extract>/testkit` prints nothing). Both payloads are still copied whole in one commit (the pairing rule: from v1.9.0 a consumer takes the kit revision its library tag carries in the same commit, because `vendor_sync.lua` compares both payloads against that one tag). CLAUDE.md's kit sentence (CLAUDE.md:52) stays at 74.

## 3g Contract delta and Blockers
Moved majors intersected with consumed majors: Options only.

- **OptionsSkinPicker 13 / OptionsSkinPickerQueue 3.** The new document `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md:24-26` (old document's `Superseded by` row, `version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md:16`): every close the player makes now settles a store whose `spec.get` answers **no** skin (nil, `""`, not a string) on `Skin:DefaultSkin()`, applied and written through `spec.set`. Bound to this addon: `NS.SkinPickerSpec` (`core/SkinSetup.lua:491-506`) passes `get = NS.SkinChoice`, which always answers a source and a skin (`core/SkinSetup.lua:335-339`: `S:Get(SKIN_PATH) or DEFAULT`, and `DEFAULT` before the DB exists, where `DEFAULT = Skin:DefaultSkin()`). So the settle never fires for this host: no write, no repaint, nothing changes. Not a blocker; class A.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: no host call site.
- Exact-minor and kit pins: `grep -rnE 'MODULES|KIT_VERSION|Kit.VERSION' tests/*.lua` finds `tests/test_libka0s.lua:457` (`debuglog.MODULES.DebugLog` against the registered minor, read at run time, not a literal) and no literal pin on TooltipBlock, OptionsSkinPicker, OptionsSkinPickerQueue or Perf. No re-pin owed.
- Doc lines stating the bundled version as current: CLAUDE.md:49 (provenance) only.

**Blockers:** none. Baseline gate before the copy: Retail 1922 passed, 0 failed, 4 skipped; Forever 1900 passed, 0 failed, 26 skipped; luacheck 0/0 in 138 files.

## 3h Span
`horizon=2026-08-25`. The audit's walk (payload commits plus provenance rolls since the horizon) against every bundle's recorded tag: `grep -vxF -f recorded.txt vendored.txt` prints nothing (83 tags vendored, all recorded). No span bundle owed.

## 3i Icon declaration
`CLAUDE.md:50`, directly under the provenance line, 19 names, kept as is: `git -C ../LibKa0s diff v1.130.1 v1.131.0 -- docs/releasing.md` adds no name to the *Library-drawn icons are the host's to declare* table (only the version strings and the v1.131.0 release paragraph move), and no moved file draws a new catalog icon. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop. No `LibKa0s sounds:` line, so the prune removes every voice pack again. The tag's `tools/prune-icons.lua` runs after the copy.

## 3j Whole-icon-folder tests
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_libka0s.lua:738` opens `info.tga` (declared) and `tests/test_mediasetup.lua:154` opens declared names only. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: the one history comment in `settings/OptionsSetup.lua:190`. No mirror.
