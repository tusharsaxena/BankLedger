# Candidates: LibKa0s v1.150.0 -> v1.151.1

None left to ask. Read from the library's `CHANGELOG.md` blocks v1.151.0 and v1.151.1.

| Surface | What it is | Class here |
|---|---|---|
| `O.DropSaveDrafts()` on a profile change | Forgets text typed in a settings box and not saved | Owed by every consumer; done in the copy's commit |
| Save boxes on `dialogControl = "EditBox"` rows (OptionsWidgets 50) | A text row shows whether its text is stored | Delivered by the copy; no row here is drawn as a text box |
| `W.SaveBox`, `O.SaveBox`, `O.SaveBoxState` | The same for a box a host makes itself | Not a candidate: this addon has no box that stores one line of text. The item-name search filters and stores nothing, the two item lists use the library's `O.IdList` add box, and the export text is read-only |
| `row.saveBox = false`, `row.draftKey` | For draft editors and rows with no path | Not a candidate: no such row here |

The majors this addon does not look up are the same as at v1.150.0, and none of them moved.
