Delta: LibKa0s v1.150.0 -> v1.151.1

Taken by the `/dev-copilot:wow-pre-release` chain, step `libka0s`. The payload comes from `git archive v1.151.1` in
`../LibKa0s` (commit `9c695040`). The tag was local when it was taken, and not pushed yet.

## Base

`grep -n '[Bb]undles' CLAUDE.md` names v1.150.0. The last commit that touched either payload
(`git log -1 -- libs/LibKa0s tests/_kit`, `28e83dd`) left the same tag on that line, so the base is v1.150.0.

- The newest earlier bundle (`2026-12-30-v1.150.0`) states base v1.149.0, and the line named v1.149.0 at `28e83dd^`. It agrees.
- Every tag vendored since the store's first bundle has a record (103 vendored, none unrecorded), so no span bundle is owed.
- v1.151.0 was never vendored here. Its changes are in this range.

## Payload before the copy

`diff -rq` of the v1.150.0 tag against `libs/LibKa0s/` shows only the undeclared icons and sounds and the ten Forever files
missing here; `tests/_kit/` is identical. Nothing had forked, in content or in bytes.

## What moved

`git -C ../LibKa0s diff --stat v1.150.0 v1.151.1 -- LibKa0s testkit`: five files, all in the library.

| File | Old | New |
|---|---|---|
| `WidgetsSaveBox.lua` | (new) | 2 |
| `OptionsSaveBox.lua` | (new) | 2 |
| `Options.lua` | 43 | 45 |
| `OptionsWidgets.lua` | 49 | 51 |
| `LibKa0s.xml` | | loads the two new files |

The test kit did not move (revision 84 in both tags).

## Contract changes under the majors this addon looks up

Read from `docs/api/Options/version-45.5.51.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2.2-docs.md` against the version
43 document, and from the matching Widgets pair.

- **The profile handler calls `O.DropSaveDrafts()`** (Options document, *Members (Since `OptionsSaveBox` 1)*). New in this
  range. Fixed in the copy's commit: `NS.OnProfileEvent` (`core/Database.lua`) calls it before anything else.
- **`applyDefault` answers `false` for a row it left alone** (Options 45). Already met: the descriptor hands over
  `NS.SchemaRuntime.ApplyDefault` itself (`settings/OptionsSetup.lua:55`).
- **A row's `set` says whether it stored** (OptionsWidgets 50). Already met: the descriptor hands over `NS.SchemaRuntime.Set`
  itself (`settings/OptionsSetup.lua:54`).
- **Every `dialogControl = "EditBox"` row is a save box** (OptionsWidgets 50). No row here has one. The two rows with
  `widget = "EditBox"` (Font and Texture, `settings/Schema.lua`) are `skipRender`: the Skin tab draws them as media pickers.

## Blockers

One, with one right fix, and it is in the copy's commit: `tests/test_surface_parity.lua` holds the library-absent Options stub to
the live surface, so the stub gains `SaveBox`, `SaveBoxState` and `DropSaveDrafts`. No suite here pins an Options or
OptionsWidgets minor, and none names the library's files one by one.

## Declarations

- **Icons:** the line is kept. The save box draws `confirm`, which is declared.
- **Forever:** `no.` is kept. No TOC line names `LibKa0sForever.xml`, and no code here reads a Forever-only member.
