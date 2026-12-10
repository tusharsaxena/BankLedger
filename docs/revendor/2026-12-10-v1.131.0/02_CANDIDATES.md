# 02 Candidates

Sources, in order: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` (7 commits), the v1.131.0 `CHANGELOG.md` block (lines 15-46 at the tag), and the `Since` markers of the three moved majors' API documents (Options, TooltipBlock, Perf), each read against the document this addon was on through its `Superseded by` row. The kit did not move, so it contributes nothing.

## Class A: delivered on the copy, not offered

- **Skin picker close settles the client default** (OptionsSkinPicker 13, OptionsSkinPickerQueue 3; CHANGELOG.md:31-36, `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md:24-26`). Reaches the addon with the bytes. For this host it changes nothing: `NS.SkinChoice` (`core/SkinSetup.lua:335-339`) always answers a skin (the stored one, else `NS.DEFAULT_SKIN = Skin:DefaultSkin()`), and the settle acts only on a `get` that answers none. The ruling's preset half (a preset picker closed with no choice applies the simplest preset) is each host's; this addon has no preset picker (`grep -rni 'preset' --include='*.lua' . --exclude-dir=libs --exclude-dir=_kit` finds only `core/Constants.lua:230`, the retention presets of a settings row). Not applicable.
- **Perf 18, `(no bucket fired)`** (CHANGELOG.md:21-23). Lands in `libs/` with the copy; this addon is not a Perf host (the settled `performance-§12` decline, `docs/declines.md`, BankLedger#9), so no report of its own renders it.

## Class B: host change required

1. **TooltipBlock `spec.perfParent`** (TooltipBlock 3; CHANGELOG.md:27-29, `docs/api/TooltipBlock/version-3-docs.md:29-46`). A new optional `NewBlock` field naming the perf bucket a guarded tooltip runs inside.
   - Touches: nothing in this addon could take it. `grep -rln 'TooltipBlock' --include='*.lua' . --exclude-dir=libs --exclude-dir=_kit` prints nothing: the addon builds no tooltip block, and it has no perf buckets for one to sit inside.
   - Recommendation: **decline**. The changelog names its adopters (Item Search, Loot History, Trade Craft: "the three blocks with `perf`"), and this addon is not one; nothing a consumer owes applies (no `MODULES.TooltipBlock` pin in `tests/`).
   - Blast radius: additive, but it would be a whole-module adoption (TooltipBlock unconsumed) for a field whose only effect is on a perf capture this addon never takes.

## Class C: whole-module adoption

None new. TooltipBlock and Perf stay unconsumed for the reasons above; Perf's is the settled structural decline and v1.131.0 does not move its premise (the capture engine still never runs in combat).
