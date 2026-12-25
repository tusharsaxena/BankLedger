# Media

Where the mono face and the shared marks come from, and the logo art set — what ships, why, and
how to regenerate it.

## Mono font outside the debug console

JetBrains Mono is a sanctioned styling exception. Its primary scope is the debug console and its copy
boxes, but the History table's Direction column, the session window's and the Direction filter dropdown
also draw a ▲/▼ (U+25B2 / U+25BC) in it, because WoW's default font carries neither glyph and renders a
box for both, as do most skin faces. The Direction column's tooltip names the directions in words for
the same reason: it draws in the skin's face.

**THIS ADDON NO LONGER SHIPS THE FILE.** It used to, under `media/fonts/`, with its own `OFL.txt` and
its own `LSM:Register("font", "JetBrains Mono", …)` call in `core/BankLedger.lua`. Both are gone. The
bytes arrive inside the LibKa0s payload (`libs/LibKa0s/media/fonts/JetBrainsMono-Regular.ttf` — for
*which* release of it, read the provenance line in the root [`CLAUDE.md`](../CLAUDE.md), which is
the single machine-read answer; a version restated here would not move with the copy, and this
sentence carried a stale one until it was cut), `core/MediaSetup.lua` publishes the `NS.MediaFont`
seam that resolves the path, and
`C.FONT_MONO` is that resolution rather than a literal — falling back to the client's own
`STANDARD_TEXT_FONT` when the library is absent, because `SetFont` given a path to a missing file
draws nothing at all. The library makes the LibSharedMedia registration, once, so two Ka0s addons
registering the name agree on one set of bytes instead of colliding.

This is **not a deviation**: `debug-logging-§2` sanctions the vendored mono font for an individual
glyph the default font lacks, naming ▲/▼ direction markers in a table cell as the example, and states
that an audit must not flag it.

**This is the one arrow pair that stayed a character, and the reason is color, not alignment.** The
History column-header sort arrows and the group-header expanders are TEXTURES now — the collection's
`sort-up` / `sort-down` and `chevron-right` / `chevron-down` marks, listed in the table below. The
direction glyph does not follow them because it sits inline in the cell and takes the direction's red
or green from the same `SetTextColor` call that paints the label beside it. Those four marks are ONE
color, written down once and spelled into the long `|T…|t` form as a vertex-color tail; a mark in
that cell would need a second tail rebuilt per row and kept in step with the label by hand. The face is already in the
payload, so this costs no new asset. Scope is two glyphs; no body text anywhere uses the mono font
outside the console. See [midnight-quirks.md](midnight-quirks.md).

## The shared marks

The collection's icon set is cataloged by name in the library's `lib.ICONS`, and its white 64×64
TGAs ship in the LibKa0s payload under `libs/LibKa0s/media/icons/`. `core/MediaSetup.lua` publishes
`NS.Icon(name)` over it and `NS.ICON_NAMES` lists the eleven this addon resolves itself.

**Which icons ship.** Since the LibKa0s v1.75.0 re-vendor this build does not carry the whole
catalog. It carries the twenty-one names on the `LibKa0s icons:` line directly under the provenance
line in the root [`CLAUDE.md`](../CLAUDE.md), all from Open Iconic, plus that set's license text.
A re-vendor copies the whole tag and then prunes `media/icons/` to that line with the tag's own
`tools/prune-icons.lua`, and `tests/test_vendor_sync.lua` fails if declared and shipped ever differ.
Eight of the names are the host marks in the table below, `close` among them, and a ninth, `info`,
is the test-mode strip's mark, which this addon resolves and hands the library's strip. `lock` and
`unlock` are the ledger window's lock mark (`B:LockMark`), resolved here and handed to
`W.HeaderButtons`. The other ten are drawn only by the library, not by this addon, and are declared
all the same, because an undeclared icon still resolves to a path and draws blank: `copy` and `clear`
on the debug console's title bar, the minimize icon and `expand` on the minimize mark of every window
that folds (WidgetsHeader), `eye` and `settings` on the first-run skin picker (LibKa0s OptionsSkinPicker 1: its
preview eye and its gear), `chevron-up` on every scroll bar's step button, and `move`, `reset` and
`volume-high` on the library's shared controls (`VendorSync.LIBRARY_MARKS`, LibKa0s v1.85.0). The library also draws `close` on the debug console, the export modal and
the export copy window (`Core.MakeCloseButton` given this addon's folder name). A new mark goes on that line in the same commit
that starts drawing it; a name the prune already removed needs `media/icons` re-copied from the tag
before the prune runs again.

| Mark | Where it draws | Replaces | The rung below it |
|---|---|---|---|
| `close` | `B:MakeCloseButton` — the ledger and session title bars (two) | the 24pt `×` (U+00D7) | the `×`, unchanged |
| `close` | `LibKa0s-Export-1.0`'s `ExportWindow` and `LibKa0s-Widgets-1.0`'s `CopyWindow` — the export-modal and export-copy title bars, the library's own factory (the mark is on four windows; the host factory draws two) | the library's own close | the library's own rung |
| `chevron-down` | `MakeDropdown`'s affordance — every dropdown on the filter bar (eight today: Group by, plus the seven filters) and the export modal's Data set and Format pickers (the library's, given the owner) | `Interface\Buttons\Arrow-Down-Up` | that texture |
| `chevron-down` / `chevron-right` | the History group header's expander, inline `\|T…\|t` | `UI-MinusButton-Up` / `UI-PlusButton-Up` | those textures |
| `sort-up` / `sort-down` | the History column-header sort arrow, inline `\|T…\|t` | `Arrow-Up-Up` / `Arrow-Down-Up` | those textures |
| `export` | the modal's **Export to …** button (the library shows the mark for CSV and TSV and hides it for the other formats) | nothing — it sits BESIDE the label | no art, label unmoved |
| `search` | the item-name search box, passed as `opts.icon` to `LibKa0s-Widgets-1.0`'s `SearchBox` through `B:MakeSearchBox`; the library draws it (11x11 at LEFT +5, 0.7 gray) and owns the 21px inset | nothing — it sits BESIDE the hint | no art, the library's inset stays 6 |
| `confirm` | the tick on a chosen row of a multi-select filter menu, inline `\|T…\|t` | `UI-CheckBox-Check` | that texture |
| `info` | the test-mode strip's mark, passed as `opts.icon` to `LibKa0s-Widgets-1.0`'s `TestStrip`; the library draws it (12x12 at LEFT +6) | nothing — it sits BESIDE the strip's text | no art, the text moves to the strip's left edge |

Four rules govern every one of them, and each cost the collection something to learn:

- **The path is extensionless.** `NS.Icon("close")` answers `…\media\icons\close`, never `.tga`. The
  client appends the extension; a path that carries one draws nothing and raises nothing.
- **`nil` is a real answer, twice** — no library, or no such name — and the rung below always stays.
  Every mark here replaced art that still works, so a player without LibKa0s sees exactly the window
  they saw before. Nothing builds a path by concatenation to route around a nil.
- **A wide button keeps its label and gains a mark BESIDE it — where a mark belongs at all.** The
  word says what the action does, the mark says where it lands. Width is a veto, not a reason: the
  filter bar's Save · Reset · Clear cluster is 51px a button, which is a centered label and no room,
  and **Export** beside them is wide enough but does not wear one either, because one marked button
  in a row of four reads as an inconsistency rather than an affordance. The modal's **Export to
  …** button does wear one: it is alone in its window with no unmarked siblings to be odd against.
- **No mark carries a tooltip.** A mark that needs one is a label that should have stayed a label.

**Every mark is toned to the surface it sits on, in the player's skin.** `close` wears the skin's
`close.rest` (Ka0s Default's 0.7 gray) and turns `close.hot` under the pointer (BL-A1), the dropdown
chevron and the search magnifier 0.7, the modal's export mark 0.85 (`btn.icon`) — the shared art ships
white by contract, so a mark on a *widget* is tinted down through `SetVertexColor`.

**The four marks in `modules/LedgerTable.lua` are tinted to the HEADER GOLD, and because they are
inline `|T…|t` they carry the LONG form of the escape.** Both sort arrows sit inside the column
header's label and both group expanders inside the group header's row, and both of those are drawn
in 1/0.82/0 — art left near-white in front of them read as a second color inside one string. Vertex
color is the last three arguments (0-255) of the full sequence, so all eleven in front of them are
spelled: `0:0:0:0` keeps the auto-size the short `:0` gave, `64:64:0:64:0:64` is the whole texture
uncropped, and `255:209:0` is the gold. The escape is `NS.Skin.MarkText(path, 0, "icon.arrow")`: the
marks take the skin's `icon.arrow` and the words `list.header.text`, both that gold under Ka0s
Default, and a skin may split them. A skin switch rebuilds all four escapes (`LT.ReskinColors`). The tint rides on the escape
rather than on the art, so it survives the fall to the Blizzard rung.

**The multi-select tick, drawn by `LibKa0s-Widgets-1.0`'s shared menu from the `confirm` path this
addon's `B:MakeDropdown` hands it, is the one inline mark still at full white, and that is the
intended look.** It sits on a menu row drawn in plain white text, not in gold, so it has nothing to
match; it is marginally brighter than the label beside it. **This is a recorded decision, not a
regression** — smoke check LEDG-37 says so too, so the next reviewer does not file it.

**The debug console's three marks are not in that table, and they are not this addon's to draw.**
The console and its **Copy** box are LibKa0s-DebugLog-1.0's windows, so the library builds its own
close / clear / copy controls. It can only do that once it knows which folder to build a texture
path from, which is why `core/DebugLogSetup.lua` passes `addonName` beside `name` — two different
questions answered with the same string. Without it the library falls back to the *words* `Copy` and
`Clear` and to a font `×`, and nothing errors: the give-away is geometry, since clear goes from 18
wide to 42 and copy's derived offset slides from `-54` to `-78`. `tests/test_libka0s.lua` pins that
offset for exactly this reason, and smoke check DIAG-8 is where a human looks at it.

The settings panel is deliberately unmarked: its rows, page headers and Defaults button are
LibKa0s-Options-1.0 widgets, and marking them is this addon reaching into another repo's surface.
`tests/test_marks.lua` asserts all of the above out of game, both rungs, because the one way a mark
fails is the one nothing else notices — a texture that does not load draws nothing and raises nothing.

## Logo art

`media/logos/` holds one master and four derivatives. Only the two `.tga` files are loaded by the
client; WoW cannot read `.png` or `.jpg` at runtime.

| File | Size | Role |
|---|---|---|
| `bankledger.logo.png` | 2000×2000 | The master. Never shipped to the client; the `.tga` and the 256 avatar are derived from it. |
| `bankledger.logo.tga` | 512×512, 24-bit RLE | **The runtime asset** — `C.LOGO_PATH`, drawn on the settings landing page at 300px. |
| `bankledger.logo.128.tga` | 128×128, uncompressed 32-bit | **The addon icon** — the TOC's `## IconTexture` and the launcher's icon (`NS.LOGO_ICON`, `core/LauncherSetup.lua`; `launcher-§4`). Not produced by the recipe below. |
| `bankledger.logo.jpg` | 2000×2000 | The README / CDN image. Supplied alongside the master at full size, not downscaled from it. |
| `bankledger.logo.256.jpg` | 256×256 | The CurseForge project avatar. |

Three rules the derivatives have to follow, each of which has already gone wrong once:

- **The `.tga` must actually exist.** `C.LOGO_PATH` points at `media/logos/bankledger.logo.tga`, and
  a missing file draws nothing rather than erroring — so the settings landing page just renders
  blank and nobody notices. That silence is why the art was absent for a while without anything
  failing. The runtime asset ships now, so this is a fallback path rather than a live problem.
- **Power-of-two dimensions.** The master is 2000×2000, which is not one; a non-power-of-two texture
  is rescaled by the client and softens. 512 is the smallest power of two comfortably above the
  300px display size, and matches the sibling addons.
- **Downscale with Lanczos, and sharpen the 256.** This is dense artwork — a ledger page of tiny
  text, coin stacks, filigree borders — so it loses more than a flat logo would at small sizes. The
  256 avatar takes a light unsharp mask (radius 0.8, 60%, threshold 2) afterwards to hold the detail
  together; without it the fine work turns to mush.

Regenerate the derivatives from the master with:

```python
from PIL import Image, ImageFilter
src = Image.open("media/logos/bankledger.logo.png").convert("RGB")
src.resize((512, 512), Image.LANCZOS).save(
    "media/logos/bankledger.logo.tga", compression="tga_rle")
src.resize((256, 256), Image.LANCZOS) \
   .filter(ImageFilter.UnsharpMask(radius=0.8, percent=60, threshold=2)) \
   .save("media/logos/bankledger.logo.256.jpg", quality=95, subsampling=0, optimize=True)
```
