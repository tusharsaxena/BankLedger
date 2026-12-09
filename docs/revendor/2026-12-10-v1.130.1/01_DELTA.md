Delta: LibKa0s v1.130.0 -> v1.130.1

Reads taken before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools` (tag object 871239e8, commit 0fb3ee3e, pushed: `git -C ../LibKa0s ls-remote --tags origin v1.130.1` prints it). Run on `feat/2026-12-10-side-findings`, the follow-up to LibKa0s's side-finding release (KickCD's KC-AT-1 of Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/SIDE_FINDINGS.md`). No owner is present: the run lead decides, and any decline is a bundle line, never a GitHub issue.

## Step 0 pre-flight
Scoped to this addon. Newest single-tag bundle `2026-12-09-v1.130.0`, line 1 `Delta: LibKa0s v1.129.0 -> v1.130.0`. The provenance line before that re-vendor (`git show 5842dd7^:CLAUDE.md`) named v1.129.0. Result: `BankLedger  2026-12-09-v1.130.0  base v1.129.0  vendored-before v1.129.0@5842dd7  ok`. No correction owed.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` names v1.130.0 (CLAUDE.md:49).
- Last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is `5842dd7`; its CLAUDE.md names v1.130.0. `git log 5842dd7..HEAD -- CLAUDE.md` lists no roll since. They agree.
- Payload before the copy equals the library at v1.130.0: `diff -rq --strip-trailing-cr <v1.130.0 extract>/LibKa0s libs/LibKa0s` prints only 209 `Only in <extract>/LibKa0s/media/...` lines (the undeclared icons and the sounds); `diff -rq <v1.130.0 extract>/testkit tests/_kit` prints nothing.
- `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1`: 3 commits (`67f4cb8f` kit revision 74, `8fbfb952` v1.130.1, `0fb3ee3e` the release record). `git -C ../LibKa0s diff --stat v1.130.0 v1.130.1 -- LibKa0s testkit`: 3 files changed, 36 insertions(+), 14 deletions(-), all under `testkit/` (`README.md`, `framework.lua`, `run-automated-tests.sh`).

## 3b/3c Per-file minors
Loop over the tag's `LibKa0s/LibKa0s.xml` (113 files), each file's `local (MAJOR, )?[A-Z_]*MINOR` line in `libs/LibKa0s/` against the tag: no row differs. `git -C ../LibKa0s diff --quiet v1.130.0 v1.130.1 -- LibKa0s` exits 0: the library payload is byte-identical across the range. The 3b claim and fact agree (every file at its v1.130.0 minor). No file added or removed, no major new, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs
Before the copy, against the v1.130.1 extract: `libs/LibKa0s` differs only by the 209 `Only in <extract>/LibKa0s/media/...` lines (declared-subset icons and the unshipped sounds, the declaration working). `tests/_kit` against `testkit`: `README.md`, `framework.lua` and `run-automated-tests.sh` differ, content and bytes. No `Only in libs/LibKa0s` and no `Only in tests/_kit` line.

## 3e Consumption map
Unchanged since the v1.130.0 bundle (17 majors). No major moved, so none intersects.

## 3f Kit revision
```
old: tests/_kit/framework.lua:20:Kit.VERSION = 73
new: testkit/framework.lua:20:Kit.VERSION = 74
```
Revision 74 (the tag's `docs/api/testkit/version-74-docs.md`, *What changed*): `run-automated-tests.sh`'s perf suite counts and tables a scenario row with five fields and an integer second field, as before, or more than five with every field from the third on a number; the Perf table is as wide as its widest row. No file added or removed, no public member moves. Both payloads are copied whole in one commit (the pairing rule: from v1.9.0 a consumer takes the kit revision its library tag carries in the same commit, because `vendor_sync.lua` compares both payloads against that one tag). CLAUDE.md's kit sentence (CLAUDE.md:52) moves 73 -> 74.

## 3g Contract delta and Blockers
No major moved a minor, so no API document to diff. The kit change reaches only the automated-test runner's perf suite, and this addon has no `tests/perf.lua` (`ls tests/perf.lua`: absent; its Perf decline is the settled structural one, the capture engine never runs in combat), so the runner records perf as before. `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: no host call site. Exact-minor and kit pins: `grep -rn 'KIT_VERSION\|Kit.VERSION' tests/*.lua` finds none. Doc lines stating the bundled version as current: CLAUDE.md:49 (provenance) and CLAUDE.md:52 (kit revision). `docs/ARCHITECTURE.md:606` names kit revision 73 as the one that brought the prose gate's skip: history, it stays.

**Blockers:** none. Baseline gate before the copy: Retail 1922 passed, 0 failed, 4 skipped; Forever 1900 passed, 0 failed, 26 skipped; luacheck 0/0 in 138 files.

## 3h Span
`horizon=2026-08-25`. The audit's walk (payload commits plus provenance rolls since the horizon) against every bundle's recorded tag: `grep -vxF -f recorded.txt vendored.txt` prints nothing (82 tags vendored, all recorded). No span bundle owed.

## 3i Icon declaration
`CLAUDE.md:50`, directly under the provenance line, 19 names, kept as is: `git -C ../LibKa0s diff v1.130.0 v1.130.1 -- docs/releasing.md` adds no name to the *Library-drawn icons are the host's to declare* table, and the library payload did not move. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop. The tag's `tools/prune-icons.lua` runs after the copy.

## 3j Whole-icon-folder tests
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_libka0s.lua:738` opens `info.tga` (declared) and `tests/test_mediasetup.lua:154` opens declared names only. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: the one history comment in `settings/OptionsSetup.lua:190`. No mirror.
