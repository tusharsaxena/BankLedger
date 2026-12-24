Delta: LibKa0s v1.140.1 -> v1.141.0

Item PRR-LK of the 2026-12-24 pre-release remediation run (branch `feat/2026-12-24-pre-release-remediation`): the
re-vendor that carries v1.141.0 (LK-TOY-1, `ForeverDB.IsToy` and the ForeverDBSpots peel) into Bank Ledger. The
owner pre-approved the skill's own recommendations; no interview was held and no issue was filed here.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-23-v1.140.1/01_DELTA.md` line 1 states `v1.140.0 -> v1.140.1`; the provenance line at the parent
of the v1.140.1 re-vendor (`22bef2d`, the newest commit over `libs/LibKa0s tests/_kit CLAUDE.md` whose line names
v1.140.1 while its parent's does not) named v1.140.0. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 51:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.1 (MIT).

The last payload commit (`git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `22bef2d`) leaves the line at v1.140.1.
The two agree. Base: **v1.140.1**.

    git -C ../LibKa0s log --oneline v1.140.1..v1.141.0
    93ce128f LK-TOY-REC: v1.141.0's release record
    e26471e9 LK-TOY-REL: v1.141.0
    efb3c099 LK-TOY-1: ForeverDB.IsToy (ForeverDB 11), with the world-to-map peel (ForeverDBSpots 1, key 11.4.3.1)
    df4c0da9 Merge branch 'feat/2026-12-23-load-notices'

    git -C ../LibKa0s diff --stat v1.140.1 v1.141.0 -- LibKa0s testkit
    LibKa0s/ForeverDB.lua        | 313 +-
    LibKa0s/ForeverDBSpots.lua   | 324 +   (new)
    LibKa0s/LibKa0sForever.xml   |   1 +
    (testkit: no change)

## 3b/3c. Minors

The per-file loop over the tag's `LibKa0s.xml` (3c's command) reports no file whose minor differs between the vendored
copy and v1.141.0. Every file `LibKa0s.xml` loads is at its v1.140.1 minor. The only moved files, ForeverDB 10 -> 11 and
ForeverDBSpots (new, 1), load through `LibKa0sForever.xml` alone. No cross-major skew.

## 3d. Diffs

Before the copy, `diff -rq --strip-trailing-cr <tag>/LibKa0s libs/LibKa0s` showed only the declared-prune lines
(`media/icons/` names not declared, `media/sounds/callout`) and the eight Forever-only files; the byte diff showed nothing
more. `tests/_kit` matched both ways. After the whole copy and before the prune, content diff empty for both payloads.

## 3e. Consumption

Unchanged from v1.140.1: the addon's `LibStub("LibKa0s-*-1.0", true)` sites (core/, modules/, settings/) consume no
ForeverDB, Recipes or GatherNodes major.

## 3f. Kit revision

`Kit.VERSION = 81` in both the tag's `testkit/framework.lua` and `tests/_kit/framework.lua`. Pairing rule satisfied by
construction (both payloads copied whole).

## 3g. Contract delta

None. No consumed major moved a minor; ForeverDB is not consumed (`grep -rnE 'ForeverDB|Recipes|GatherNodes'` outside
libs/_kit finds only a comment in `tests/run.lua:55`). No `__Attach*` seam is affected. **Blockers: none.**

## 3h. Span

`vendored.txt` minus `recorded.txt` (horizon 2026-08-25) is empty. No span bundle.

## 3i/3j. Icons

`LibKa0s icons:` line kept as it stands (21 names). No test assumes the whole icon folder (`tests/test_mediasetup.lua:127`
states the declared-only rule). The prune re-removed exactly what the copy brought back.

## 3k. Forever

`forever: no` (one line, `CLAUDE.md:53`). The tag's `LibKa0sForever.xml` lists ForeverDB.lua, ForeverDBCreatures.lua,
ForeverDBLoad.lua, ForeverDBSpots.lua, Recipes.lua, RecipesForever.lua, GatherNodes.lua; none is also in `LibKa0s.xml`.
No code reads a Forever-only member, so `no` stands. `BankLedger.toc` names `libs\LibKa0s\LibKa0s.xml` only; nothing to
add or remove.
