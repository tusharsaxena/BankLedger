# Dependencies — Ka0s Bank Ledger

What you need installed to build, run, test or release this addon. Every entry below names the
thing that needs it and where that is visible in the repo; nothing here is listed on a hunch.

The development environment for the Ka0s collection is **WSL2 running Ubuntu**, so the install
commands are written for that and are meant to be pasted as they stand. This file answers *what to
install*; [`docs/testing.md`](docs/testing.md) answers *how to verify* — neither repeats the other
(documentation-§7).

---

## 1. Runtime (in-game) — what a player needs

**World of Warcraft: Retail or WoW Forever. Nothing else.**

- One unsuffixed `BankLedger.toc` carries both numbers, `## Interface: 120107, 16001` (Retail
  Midnight 12.1.7, WoW Forever 1.60.1), and no load-gating line (toc-file-§3, the roster's
  `Retail · Forever`). What one client lacks is gated per feature, in `docs/ARCHITECTURE.md`'s
  per-client feature table (clients-§4). There is no Classic build.
- There is **no** `## Dependencies` line. The `## OptionalDeps` line (`BankLedger.toc`) names
  Ace3, LibStub, CallbackHandler-1.0, LibSharedMedia-3.0, LibDataBroker-1.1 and LibDBIcon-1.0, and
  every one of them is **vendored** under `libs/` and committed (the TOC's library block in `BankLedger.toc`, and the
  "vendored in libs/" comment at the top of `.pkgmeta`). `OptionalDeps` here only asks the client to load a standalone copy *first* if the
  player happens to have one; it never means the player must install anything. The same line also
  names **EllesmereUI**, a third-party UI addon that is **not** vendored and never needed: it is
  listed only so that, when a player has it, it loads first and can serve as the Skin tab's
  alternative skin source (`docs/skins.md`, *The EllesmereUI provider*).
- The Ace3 set vendored is AceAddon, AceEvent, AceTimer, AceConsole, AceDB, AceGUI, **AceConfig-3.0**
  (with its AceConfigRegistry, AceConfigCmd and AceConfigDialog parts) and **AceDBOptions-3.0**
  (the `AceConfig-3.0` and `AceDBOptions-3.0` lines of `BankLedger.toc`). The last two draw the Profiles page (`settings/Profiles.lua`) and nothing
  else; they are the same Ace3 release the rest of the collection vendors, byte for byte.
  Ace3: WoWUIDev/Ace3@ac3d1225 (untagged master; LibKa0s#76).
- LibKa0s ships inside the addon the same way — `libs/LibKa0s/LibKa0s.xml`, the last line of the TOC's library block.
  **Which release, is not written here.** The one answer is the provenance line in the root
  [`CLAUDE.md`](CLAUDE.md), and `tests/test_vendor_sync.lua` machine-reads *that* line and compares
  both vendored payloads against the tag it names. A version restated in prose does not move with
  the copy — this bullet carried a stale one, a re-vendor behind the payload beside it, and a second
  place to bump is a second place to forget. That payload includes **LibKa0s-Widgets-1.0**, the flat
  dropdown and shared menu the filter bar and the export modal draw through, and
  **LibKa0s-Export-1.0**, whose `ExportWindow` is the export modal and whose `Export.Job` steps a
  large export (LibKa0s#159), and **LibKa0s-Charts-1.0**, which draws the Insights heatmap (LibKa0s#169,
  through `core/ChartsSetup.lua`; without it the tab leaves that section out).
- **The monospace face and the skins' faces arrive inside that payload**, not beside it. This addon used to ship its own
  `media/fonts/JetBrainsMono-Regular.ttf`; the bytes are `libs/LibKa0s/media/fonts/` now, resolved
  through `core/MediaSetup.lua` and registered with LibSharedMedia by the library. Nothing under
  `media/fonts/` remains.
- **Large data: none** (performance-§14). Bank Ledger has no LoadOnDemand dependency and reads neither
  ForeverDB nor QuestieDB, so it schedules no large load and its diagnostics report has no load line.
  Its one large store is its own ledger (SavedVariables, read by the client at load); the walks over
  it that could run long are stepped or kept (`docs/performance.md`). `tests/run.lua` declares the
  kit's `test_foreverdb_loads` suite, which holds the tree to that.
- The logo art under `media/logos/` is an **asset, not a dependency**: it ships in the package and
  needs no tooling to use.

## 2. Development — the contributor toolchain

Install all five. Everything in this section is needed to run the green gate.

### Lua 5.1 — a hard requirement, not a preference

The headless harness loads each source file and swaps its environment with **`setfenv`**
(`tests/_kit/loader.lua`, `Loader.load` and `Loader.loadSource`). `setfenv` was **removed in Lua 5.2**, so 5.2, 5.3 and 5.4
cannot run this suite at all — this is not a "5.1 is what WoW uses, so we match it" preference, it
is the interpreter the runner requires. (WoW does also run 5.1, which is why the addon code is
written to that dialect in the first place.)

```sh
sudo apt update && sudo apt install -y lua5.1
```

**Verify:** `lua5.1 -v` → `Lua 5.1.5`.

> On Ubuntu the `lua` command may be unversioned or may not exist. `docs/testing.md` and
> `tests/run.lua`'s header comment both spell the command as `lua tests/run.lua`, so make sure plain `lua` resolves
> to 5.1 (`lua -v` should also say `Lua 5.1.5`); if it does not, run `lua5.1 tests/run.lua` instead.

### luacheck — the lint half of the green gate

`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` is one of the two commands that must pass before every commit
(`docs/testing.md`, *The green gate*), and the repo carries a real configuration for it (`.luacheckrc`) that
declares the WoW globals and the `BankLedgerDB` SavedVariables global. It installs through
LuaRocks:

```sh
sudo apt install -y lua5.1 luarocks && sudo luarocks install luacheck
```

**Verify:** `luacheck --version` → `Luacheck: 1.2.0` (or any recent release — the version is not
pinned and nothing here depends on one).

### ka0s-bounded — the bound on the lint

`~/.claude/dev-copilot/bin/ka0s-bounded` caps a command's memory, time and concurrency (`testing-§15`).
The kit bounds `lua tests/run.lua` on load, but `luacheck` loads no kit, so it runs through this
script. It has no version of its own; the `dev-copilot` Claude Code plugin ships it and puts it there.

**Verify:** `ls ~/.claude/dev-copilot/bin/ka0s-bounded`

### lizard — the complexity report

Drives the `complexity` suite of `tests/_kit/run-automated-tests.sh`, recorded in every run bundle.
It never fails a **run** and never gates a **commit**; the **tag** is gated on all four suites plus
zero functions above CCN 15, evaluated by `/dev-copilot:bump-version` from the release run's
`manifest.json` (`automated-tests-§3`, *The release gate*). A missing `lizard` records the suite as
a **skip** with its reason, not that the addon is broken, and at the tag a skip is **NOT EVALUATED**
rather than a pass.

Ubuntu 24.04 marks its system Python **externally managed** (PEP 668), so **`pip install lizard`
fails** with an `externally-managed-environment` error. Use `pipx`:

```sh
sudo apt install -y pipx && pipx ensurepath && pipx install lizard
```

Open a new shell (or `source ~/.profile`) afterwards so `~/.local/bin` is on `PATH`.

**Verify:** `lizard --version` → `1.24.0`. Pinned: lizard reads Lua through a non-Lua reader, and
the kit's sighted shadow (kit revision 35) neutralizes the blind spots measured against 1.24.0; an
upgrade may move them, which the suite's function-count parity then reports as `blindFiles`.

The headless harness reaches it too: `tests/run.lua` wires the kit's `test_lizard_sighted` gate,
whose end-to-end case runs `lizard` on a fixture when it is on `PATH` and records a **skip** with its
reason when it is not (the `Kit.skip("lizard is not on PATH …")` in `tests/_kit/test_lizard_sighted.lua`). So a missing `lizard` never reddens
`lua tests/run.lua`, but it does leave that one case unexercised.

<details>
<summary>Documented alternative, if you would rather not use pipx</summary>

`pip3 install --user --break-system-packages lizard` also works. The flag exists precisely to
override PEP 668, and it installs into the same `~/.local/bin`. It is the alternative rather than
the instruction because it writes into the system Python's user site, which is what PEP 668 is
trying to stop.

</details>

### git, `ls` and `find` — the suite shells out

Several suites run external commands, so they are dependencies of `lua tests/run.lua` even though
no Lua code `require`s them:

- **`git`** — `tests/_kit/vendor_sync.lua`'s `gitOut` runs `git -C <path> …` against the **sibling LibKa0s
  checkout** to compare the vendored payload against the tag `CLAUDE.md` names. `tests/test_vendor_sync.lua`
  is one line of adoption over that shared gate; the implementation is vendored, not local.
- **`git`, again and harder** — `tests/_kit/test_eol.lua` runs `git ls-files` and
  `git check-attr --stdin` over the whole tracked set to hold the working tree to the terminator
  `.gitattributes` declares (`line-endings-§2`). Unlike the vendor gate this one **fails rather
  than skips** when it cannot look, so `git` is a hard requirement of `lua tests/run.lua`, not a
  capability.
- **`git`, over the tracked set** — the kit's `tests/_kit/test_prose.lua` (`localization-§5`) and
  `tests/_kit/test_layout_cap.lua` (`layout-§1`, from kit revision 25) each run `git ls-files -z`,
  as do the kit's display-glyph guard (`tests/_kit/glyphs.lua`'s `tracked`, adopted by `tests/test_glyphs.lua`)
  and this repo's own `tests/test_lintconfig.lua` (`trackedLua`), and so does the kit's TOC-comment path gate
  (`tests/_kit/toc_paths.lua`, wired as `test_toc_paths`, kit revision 68). All five fail rather than skip when
  git is absent.
- **`git`, in more gates** — the kit's client-globals gate (`tests/_kit/client_globals.lua`, wired as
  `test_client_globals`) and typed-value gate (`tests/_kit/skin_values.lua`) list the tracked files
  with `git -C <root> ls-files` and raise when they cannot; this repo's `tests/test_tooltip_place.lua`
  runs `git ls-files -co --exclude-standard` and asserts it got an answer; and `tests/test_docs.lua`
  runs `git ls-files docs/<store>/` to check the Documentation map names every frozen store.
- **`ls`** — `tests/test_harness.lua`'s `suiteFilesOnDisk` runs `ls tests/test_*.lua` to prove the suite list and the
  files on disk agree in both directions, `tests/test_register.lua`'s `glob` lists with `ls -1`, and
  `tests/test_layers.lua` lists `core/`, `modules/` and `settings/` with `ls` for its no-literals scan.
- **`find`** — `tests/_kit/vendor_sync.lua`'s `localNames` runs `find . -type f` to list a vendored directory
  (Lua 5.1 has no directory API and this repo deliberately does not depend on LuaFileSystem —
  the comment above `localNames` in `tests/_kit/vendor_sync.lua`). A `dir /b /s` fallback in the same function covers cmd.exe only; under
  WSL2 it is `find` that runs. `tests/test_sample_characters.lua`'s `shippedSources` runs `find` (piped
  through `sort`) to list the shipped `.lua` and `.xml` files outside `libs/` and `tests/`.

All three are present on any Ubuntu install; `git` is the only one that might not be.

```sh
sudo apt install -y git
```

**Verify:** `git --version`, and `ls --version | head -1` (GNU coreutils).

### The sibling LibKa0s checkout — optional, but the vendor gate is blind without it

`tests/_kit/vendor_sync.lua` (`DEFAULT_SIBLING`) resolves the library repo as `<repo root>/../LibKa0s`. Clone it
beside this repo if you want the vendor gate to actually compare anything:

```sh
git clone https://github.com/tusharsaxena/LibKa0s.git ../LibKa0s
```

Without it the suite still runs — the pair reports a **skip carrying its reason**
(`tests/_kit/vendor_sync.lua`'s `siblingTag`, `"<path> checkout absent — the vendored payload was NOT
compared"`) rather than failing, and deliberately not a pass — so this is a **capability**, not a
blocker. Watch the runner's skip count: a `0 skipped` line is what proves the comparison actually
ran. `docs/testing.md`'s "The vendor gate" section needs it too: its `diff -r ../LibKa0s/…`
commands have nothing to diff against otherwise.

## 3. Release and assets — **not** needed to build, run or test

Do not install anything in this section to fix a typo, run the tests, or ship a code change. Each
item exists for one job that is done rarely and by hand.

### Python 3 + Pillow — regenerating the logo derivatives only

`media/logos/bankledger.logo.png` is the 2000×2000 master. The 512×512 `.tga` the settings page loads and
the 256×256 `.jpg` project avatar are produced from it by a short Pillow script recorded
verbatim in **`docs/media.md`**, *Logo art* (`from PIL import Image, ImageFilter`, `LANCZOS`
downscales, an unsharp mask on the 256). The derivatives are **committed**, so this is needed only
when the artwork changes.

**`pipx` is the wrong tool here.** `pipx` installs *applications*, and Pillow is a library with no
entry points — the `pipx` route that works for `lizard` does not work for this. Use the packaged
build, which sidesteps PEP 668 entirely:

```sh
sudo apt install -y python3 python3-pil
```

Or, if you want a newer Pillow than Ubuntu ships, a throwaway virtualenv:

```sh
python3 -m venv /tmp/pillow && /tmp/pillow/bin/pip install pillow
# then run the media.md script with /tmp/pillow/bin/python
```

**Verify:** `python3 -c "import PIL; print(PIL.__version__)"`.

### Packaging — no local tooling

`.pkgmeta` is read by the **CurseForge/BigWigs packager**, which runs on the distribution side, not
here. There is no `Makefile`, no build script, and no local packaging step: `.pkgmeta`'s `ignore:` block only
lists what to exclude from the built zip (`docs`, `tests`, `_dev`, the root dev-only dotfiles,
this file and `CLAUDE.md`, `media/screenshots`, and the non-`.tga` logo sources).
Nothing to install.

### Not required, despite what a glance at `media/` might suggest

- **ImageMagick, `ffmpeg`, Node/npm** — none are used anywhere. No script, config, or doc in this
  repo invokes them. If you find a reference, it is stale and should be deleted.
- **BLP tooling** — the addon ships `.tga`, which the client reads directly (`.pkgmeta`'s `media/logos/*.png` and `*.jpg` ignores). No
  converter is needed.
- **Font tooling** — this addon ships no font of its own. JetBrains Mono and the skins' faces come
  with the LibKa0s payload (`libs/LibKa0s/media/fonts/`, each under its own terms, recorded there);
  none is generated or subsetted in this repo, and their provenance is the LibKa0s repo's to keep.

## 4. Am I set up correctly?

Run these from the repo root. The first five are the green gate and must all be clean; the sixth is
the release-time report.

```sh
lua tests/run.lua                                    # every suite green; non-zero exit on failure
KA0S_KIT_CLIENT=forever lua tests/run.lua            # the same suite as WoW Forever, must be green too
lua tests/run.lua --jobs auto                        # sharded: every suite stands on its own (Retail)
KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto   # and on WoW Forever
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .    # 0 errors, 0 warnings
bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle   # sighted complexity (automated-tests-§3)
```

What each of them means, and the rest of the verification story — the vendor gate, the case
inventory, the release checklist — is in [`docs/testing.md`](docs/testing.md).

---

**Keeping this file honest.** It is checked at release with the rest of the doc set
(documentation-§5). A new script, a new import, or a tool that stops being used changes this file in
the **same** change — a dependency list that is wrong is the thing that makes a new contributor's
first hour their last. Listing a library here never licenses fetching it at build time: libraries
are vendored and committed (library-stack, packaging).
