Delta: LibKa0s v1.139.0 -> v1.139.1

Item FU-RV2-BankLedger of Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`: the re-vendor that carries
FU-LK-SBLOOP (the search box's re-fire loop, from the owner's Forever debug log of 2026-12-22) into Bank Ledger.
A non-interactive run: no interview, no issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-22-v1.139.0/01_DELTA.md` line 1 states `v1.138.0 -> v1.139.0`; the provenance line
at the parent of the v1.139.0 re-vendor (`d42a813`) named v1.138.0. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.139.0 (MIT).

The last payload commit is `d42a813` (FU-RV-BankLedger: re-vendor LibKa0s v1.139.0), and its CLAUDE.md names
v1.139.0. Before the copy `diff -rq --strip-trailing-cr` against `git archive v1.139.0 LibKa0s testkit` showed
only what the declarations prune (undeclared icons, the voice-pack files and the seven Forever data files). Base: **v1.139.0**.

    git -C ../LibKa0s log --oneline v1.139.0..v1.139.1
    -> b3686ebf FU-LK-REL2: v1.139.1's release record (...)
       a8a57746 FU-LK-REL2: v1.139.1
       e6dda225 FU-LK-SBLOOP: the search box never re-fires itself (WidgetsSearchBox 2)
    diff -rq <v1.139.0 extract> <v1.139.1 extract>   # LibKa0s and testkit
    -> LibKa0s/WidgetsSearchBox.lua differ          (nothing else)

The tag is local only (`v1.139.1`, tag object `eeb299d4`, commit `b3686ebf`; not pushed).

## 3b. Actual version

The vendored minors before the copy were v1.139.0's (WidgetsSearchBox 1). Line and bytes agreed.

## 3c. Per-file minor delta

| File | old | new |
|---|---|---|
| `WidgetsSearchBox.lua` | `SEARCH_MINOR = 1` | `SEARCH_MINOR = 2` |

Every other file in `LibKa0s.xml` and `LibKa0sForever.xml` is byte-identical. No cross-major skew. The
Widgets key moves to 35.4.9.19.3.8.9.9.8.2.3.1.1.2.1.1.2.2.

## 3d. Diffs

After the copy, `diff -rq --strip-trailing-cr` of both payloads against the extract: empty. The prune then
removed exactly what the copy brought back (the voice-pack files and the seven Forever data files, undeclared icons); after it `git status` shows only
`libs/LibKa0s/WidgetsSearchBox.lua` and `CLAUDE.md` moved.

## 3e. Consumption

Bank Ledger builds one `W.SearchBox`, the ledger browser's item-name filter (`modules/Browser.lua` `B:MakeSearchBox`, built in the filter bar; `onChange` applies the filter at once, the box owning the typing debounce). This is the box the release fixes.

## 3f. Kit revision

81 at both tags; the payloads move together.

## 3g. Contract delta

`docs/api/Widgets/version-35.4.9.19.3.8.9.9.8.2.3.1.1.2.1.1.2.2-docs.md`, *What changed at this version*: a
change that is not typed and carries the text the box already held is inert (a host's `SetText` of the same
text it last handed `onChange` no longer re-runs it). Bank Ledger's two host `SetText` paths (`B:SetSearchText` for a picked name and the view swap in `B:ApplyView`) both go through `setSearchQuiet`, which mutes `onChange` for the call, and then apply the filter themselves (`ApplyFilter`), so neither ever relied on the box re-firing; the suites that drive `B._search:SetText` (`tests/test_autocomplete.lua`, `tests/test_browser_views.lua`) fire `OnTextChanged` with userInput or call the host directly, and stay green. `docs/module-map.md` describes the clear mark as `WidgetsSearchBox` 1, the minor it arrived at, which stays true and is not a pin. **Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j. Declarations and whole-folder tests

`LibKa0s icons:` (21 names), no `LibKa0s sounds:` line, and `LibKa0s forever: no.` kept. No suite pins `WidgetsSearchBox` or the Widgets key, and none assumes the whole icon folder
(`grep -rn 'WidgetsSearchBox\|SEARCH_MINOR\|35\.4\.9' tests` outside `_kit`: nothing).
