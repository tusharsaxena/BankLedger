Delta: LibKa0s v1.141.0 -> v1.142.0

Item PRR2-LK of the 2026-12-25 pre-release remediation round 2 (branch `feat/2026-12-25-pre-release-remediation-2`):
the re-vendor that carries v1.142.0 (LibKa0s#164, the library's first settings coverage pass) into Bank Ledger. The
owner pre-approved auto-accepting the pre-release check's remediations; the run is payload only, no interview was
held and no issue was filed here.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-24-v1.141.0/01_DELTA.md` line 1 states `v1.140.1 -> v1.141.0`; the provenance line at the parent
of the v1.141.0 re-vendor (`d870a2a`, the newest commit over `CLAUDE.md` whose line names v1.141.0 while its parent's
does not) named v1.140.1. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 51:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.141.0 (MIT).

The last payload commit (`git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `22bef2d`, v1.140.1) predates the line's
roll to v1.141.0 in `d870a2a`, a provenance-only roll (v1.141.0's moved files are all Forever-only and pruned). The
payload matched v1.141.0 (`diff -rq` of the v1.141.0 testkit against `tests/_kit` -> `payload-matches`; the library
diff before the copy showed only the files v1.142.0 moved, the declared-prune folders and the Forever-only files).
Base: **v1.141.0**.

    git -C ../LibKa0s log --oneline v1.141.0..v1.142.0
    5c3c73b7 PIL-BLD-LK: v1.142.0 release gate line (20261225-024038, owner ruling)
    ... (release-record commits) ...
    f238286e PIL-BLD-LK: review fixes (PBR-LK-1, PBR-LK-2, PBR-LK-3, PBR-LK-4, PBR-LK-5, PBR-LK-6)
    c92eb69c PIL-BLD-LK: release v1.142.0 (settings coverage)
    256e544a PIL-BLD-LK: the fixed-by-design register
    9b62f339 PIL-BLD-LK: the feed's opacity
    25bbd0c8 PIL-BLD-LK: the toast's opacity and sound channel
    db0f4b4c PIL-BLD-LK: the waypoint arrow's opacity
    592718af PIL-BLD-LK: the call-out's opacity, tag line size and fade-out duration
    cc7a0e04 PIL-BLD-LK: record the owner's rulings
    c5579668 PIL-COV-LK: fold the completeness check into the coverage report (CC-LK-1..7)
    723da3cb PIL-COV-LK: settings coverage report (phase 1, rulings owed)
    6713e5fb Merge branch 'feat/2026-12-24-is-toys': ForeverDB.IsToy, the ForeverDBSpots peel (v1.141.0)

    git -C ../LibKa0s diff --stat v1.141.0 v1.142.0 -- LibKa0s testkit
    LibKa0s/Callout.lua               | 53 ++++++++++++++++++++++++++++-------
    LibKa0s/CalloutSettings.lua       | 22 ++++++++++++++-
    LibKa0s/Feed.lua                  |  8 +++++-
    LibKa0s/FeedInput.lua             | 12 ++++++--
    LibKa0s/FeedModel.lua             |  7 ++++-
    LibKa0s/Toast.lua                 | 59 +++++++++++++++++++++++++++++++++++----
    LibKa0s/WaypointArrow.lua         | 25 +++++++++++++++--
    LibKa0s/WaypointArrowSettings.lua | 17 +++++++++--
    8 files changed, 177 insertions(+), 26 deletions(-)
    (testkit: no change)

## 3b/3c. Minors

The per-file loop over the tag's `LibKa0s.xml` (3c's command), files whose minor moved:

    Toast.lua                  Toast 5 -> 6
    Feed.lua                   Feed 5 -> 6
    FeedModel.lua              MODEL_MINOR 9 -> 10
    FeedInput.lua              INPUT_MINOR 3 -> 4
    Callout.lua                Callout 8 -> 9
    CalloutSettings.lua        SETTINGS_MINOR 7 -> 8
    WaypointArrow.lua          WaypointArrow 5 -> 6
    WaypointArrowSettings.lua  SETTINGS_MINOR 3 -> 4

Every other file was at its v1.142.0 minor before the copy. No new file, no consumer file ahead of or behind the claimed
tag: no cross-major skew.

## 3d. Diffs

Before the copy, `diff -rq --strip-trailing-cr <tag>/LibKa0s libs/LibKa0s` showed the eight files above, the
declared-prune lines (undeclared `media/icons/` names, `media/sounds/`) and the eight Forever-only files. `tests/_kit`
matched both ways. After the whole copy and before the prune, the content diff and the byte diff were empty for both
payloads.

## 3e. Consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'` outside `libs/` and `tests/` is unchanged. None of the four
moved majors (Toast, Feed, Callout, WaypointArrow) is looked up by Bank Ledger: `grep -rnE
'Toast|Callout|WaypointArrow|LibKa0s-Feed'` over the addon's own `.lua` and `.toc` files finds nothing. Their only
lookups are the library's own secondary files.

## 3f. Kit revision

`Kit.VERSION = 81` in both the tag's `testkit/framework.lua` and `tests/_kit/framework.lua`. Pairing rule satisfied by
construction (both payloads copied whole).

## 3g. Contract delta

None reaches this addon. Every moved minor is in a major Bank Ledger does not consume (3e), and each new setting
defaults to the previous literal (LibKa0s `CHANGELOG.md` v1.142.0, "What a consumer owes": nothing unless it adopts).
No `__Attach*` seam is affected. **Blockers: none.**

## 3h. Span

Only v1.141.0 was vendored since the last check, and it has its bundle. `vendored.txt` minus `recorded.txt` is empty.
No span bundle.

## 3i/3j. Icons

`LibKa0s icons:` line kept as it stands (21 names). No test assumes the whole icon folder. The prune re-removed exactly
what the copy brought back; `media/icons/` is unchanged in git.

## 3k. Forever

`forever: no` (one line, `CLAUDE.md:53`). The tag's `LibKa0sForever.xml` lists ForeverDB.lua, ForeverDBCreatures.lua,
ForeverDBLoad.lua, ForeverDBSpots.lua, Recipes.lua, RecipesForever.lua, GatherNodes.lua; none is also in `LibKa0s.xml`.
`grep -rnE 'ForeverDB|Recipes|GatherNodes'` outside libs/_kit finds only a comment in `tests/run.lua:55`, so `no` stands.
`BankLedger.toc` names `libs\LibKa0s\LibKa0s.xml` only; nothing to add or remove.
