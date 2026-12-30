# Candidates: LibKa0s v1.149.0 -> v1.150.0

None. Read from the library's `CHANGELOG.md` block v1.150.0 (`git -C ../LibKa0s diff v1.149.0 v1.150.0 -- CHANGELOG.md`).

| Surface | What it is | Class here |
|---|---|---|
| `ForeverDB.RecipeTaught(spellID)`, ForeverDBCreatures minor 6 (TradeCraft#8) | Who and what teaches a recipe | Not a candidate: this addon records gold and bank movements, reads no recipes, and `LibKa0s forever: no.` prunes the file |
| Test kit 84 | `assertDegradation` holds a ForeverDB stub's `RecipeTaught` to nil | Delivered by the copy; this addon has no ForeverDB stub, so no case changes |

The majors this addon does not look up are the same as at v1.149.0, and none of those shipped here moved.
