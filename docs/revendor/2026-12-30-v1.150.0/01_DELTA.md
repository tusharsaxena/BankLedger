Delta: LibKa0s v1.149.0 -> v1.150.0

Taken by the `/dev-copilot:wow-pre-release` chain, step `libka0s`. The payload comes from `git archive v1.150.0` in `../LibKa0s`
(commit `a3048753`).

## Base

`grep -n '[Bb]undles' CLAUDE.md` names v1.149.0. The last commit that touched either payload
(`git log -1 -- libs/LibKa0s tests/_kit`, `87f5f7f`) left the same tag on that line, so the base is v1.149.0.

- The newest earlier bundle (`2026-12-29-v1.149.0`) states base v1.148.0, and the line named v1.148.0 at `87f5f7f^`. It agrees.
- Every tag vendored since the store's first bundle has a record (102 vendored, 102 recorded), so no span bundle is owed.

## Payload before the copy

`diff -r --strip-trailing-cr` and `diff -r` of the v1.149.0 tag against `libs/LibKa0s/` and `tests/_kit/` show only the undeclared
icons and sounds and the ten Forever files (nine Lua files and `LibKa0sForever.xml`) missing here. Nothing had forked, in
content or in bytes.

## What moved

`git -C ../LibKa0s diff --stat v1.149.0 v1.150.0 -- LibKa0s testkit`: three files.

| File | Old | New | Here |
|---|---|---|---|
| `ForeverDBCreatures.lua` | 5 | 6 | Pruned under `forever: no` |
| `testkit/framework.lua` (`Kit.VERSION`) | 83 | 84 | Taken |
| `testkit/degradation.lua` | | | Taken: a ForeverDB stub's `RecipeTaught` is held to nil |

Every other shipped file is at the same minor in both tags. The kit is past revision 11, and both payloads are copied in one
commit, so the pairing rule holds.

## Contract changes under the majors this addon looks up

None. The one major that moved is `LibKa0s-ForeverDB-1.0`, and this addon does not look it up (no hit for `ForeverDB`, `Recipes`
or `GatherNodes` in `core`, `modules`, `settings` or `defaults`).

## Blockers

None. No suite here pins kit revision 83 or a ForeverDB minor, and none assumes the whole icon folder
(`tests/test_mediasetup.lua:127` says why).

## Declarations

- **Icons:** the line is kept. No icon call changed since the v1.149.0 re-vendor (`git diff 87f5f7f HEAD` over the Lua files), and
  the library draws nothing new.
- **Forever:** `no.` is kept. No TOC line names `LibKa0sForever.xml`.
