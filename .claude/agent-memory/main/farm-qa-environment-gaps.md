---
name: farm-qa-environment-gaps
description: Why full QA suites failed by the hundred on the farm (2026-11-15) - stale-window relaunch bug, missing ImageMagick 7 / Python, Linux-only keymap seeding, bare-version farm builds, a hanging farm-check - and what fixed each
metadata:
  type: project
---

First full 530-file suite on all four machines at once (DRAW 96a6248a, QB64-PE
dd66c0c58 everywhere, 2026-11-15). Most failures were the test environment, not DRAW:

- **[Linux] Mid-test relaunch bound the dying window** (~30 tests: every `clip-*`
  restore step, file-save-as-draw, drawer-slots, animbrush-load, file-export-qb64-fill,
  dock-browser-band...). `xdotool search --pid P --name T` ORs its conditions, so the
  pid never filtered; the new launch bound the old instance's still-closing window,
  it vanished, the geometry check read 0x0 and "the test script DIED". Not
  `_NET_WM_PID` (GLFW QB64-PE sets it). Fixed in qa-harness 14e6da7: `--all`, title
  fallback only for windows without a pid. known-failures.txt entries blaming
  "relaunch 0x0 geometry" are this.
- **[Linux/titan] ImageMagick 6 only** (`convert`, no `magick`): 112 fixture-building
  tests got no fixture ("lightbox: 0 frames"). Fixed by a `magick` shim in qa-harness
  core/assert.sh. First as an exported bash function (0dfe71f) - not enough: tests also
  run `magick` from python (`os.system` -> /bin/sh, which never sees bash functions),
  so file-anim-sheet-import / file-anim-ase-import still had no fixtures ("compare-im6.q16:"
  = IM6 couldn't open the missing file). Now a real `magick` script in
  `$TMPDIR/qa-harness-im6-$UID` first on PATH (8679b09). Titan has python3.
- **[Windows/thinkpad] no ImageMagick and no Python** in Git Bash: every fixture test
  failed. Installed machine-wide 2026-11-15 (Rick: "go ahead on thinkpad get parity"):
  ImageMagick 7.1.2-34 Q16-HDRI x64 + Python 3.13.17, both on the system PATH, plus a
  copied `C:\Program Files\Python313\python3.exe` (tests call `python3`; otherwise the
  Store stub in WindowsApps answers). **[Windows] winget fails over ssh** (0x8a15000f
  "Data required by the source is missing" even after `source reset`: its index is an
  MSIX package a network logon can't open) - take the installer URL + SHA256 from the
  winget-pkgs manifest on GitHub, `curl.exe` it, `certutil -hashfile` it, run it silently
  (Inno: `/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /MERGETASKS="modifypath"`;
  python.org: `/quiet InstallAllUsers=1 PrependPath=1`). Installers kept in
  `C:\qa-runner\installers`.
- **[macOS + Windows] keymap tests can't seed DRAW.bindings**: the adapter's per-test
  config folder is Linux-only (XDG_CONFIG_HOME), so `QA_CONFIG_DIR` is empty and the
  tests pressed every key against the machine's own keymap (59 failures in
  deluxepaint-keymap on the Mac). `km_seeded` in QA/keymap-lib.sh now SKIPS there.
- **[macOS] floating windows 2x under DISPLAY_SCALE 1** (QB64-PE #789) - most of the
  Mac's dock-native-* failures; already in known-failures.txt. Mechanism (traced
  2026-12-16): the QA pin TOOLBAR_SCALE=2 is TOOLBAR_SCALE_OVR, which also fixes
  USCALE.mixer (and preview / browser) at 2; those panels draw in window px, so their
  renderScale = 2 / DISPLAY_SCALE = 1 on Linux / Windows but 2 on the Retina Mac
  (colour mixer 400x826 vs 200x413), and a panel's "1x" Scale equals its Auto there
  (no PSURF, panel-scale-* fail). No TOOLBAR_SCALE pin can fix it - the toolbox needs
  the same OVR. **Fixed 2026-12-20** (Rick, watching a Mac run: "the preview window itself
  and the prompt box are also too big"): at DISPLAY_SCALE 1 the DRAW adapter now pins
  TOOLBAR_SCALE=0 + SCALE_RATIO_TOOLBAR / ORGANIZER / DRAWER / FLYOUT / TOOLTIP=2, so only the
  toolbox family is 2 and the Preview, message / input boxes, pickers, mixer and Browser
  are 1 - the same picture as Linux at 2 (compared side by side with QA_PIN_DISPLAY_SCALE=1).
  It was never DRAW: at a user's own Mac settings those windows are the menus' size. The
  77 `QA-DISPLAY-SCALE: 2` tests are still skipped; many may pass now - not tried. The mac also has an external 4K at 1x, but DRAW opens on the built-in
  Retina main display; don't rearrange Rick's displays. Harness answer: a test says
  `# QA-DISPLAY-SCALE: 2` and the DRAW adapter skips it (reason names #789) where the
  run pins another; `QA_PIN_DISPLAY_SCALE=1` on Linux reproduces the Mac's scales
  (checked: mixer 400x826) - use it to tell a scale failure from a real Mac one.
- **Batch runs through draw_launch** (`--export`, `--new ... --export`): draw_launch
  waits for a GUI window; on Windows / the Mac it caught the batch run's brief window at
  0,0 and the geometry check killed the test (system-rules). Run batch DRAW directly
  (scratch HOME, `timeout`), as custom-brush-fill-alpha does.
- **[Linux, any load] frame-sync race**: a key delivered late by the X server left DRAW
  "settled" before it saw the key (system-rules' Ctrl+N poll gave up) - qa_settle now
  waits until DRAW's input-frame count moves after a key / click / wheel (harness 344ecfa).
- **Farm builds showed the bare version**: farm-check compiled with plain qb64pe and
  never ran DEV/build-info.sh (anim-new-animation failed). Now it does on all three
  recipes ([Windows] via `"C:\Program Files\Git\bin\bash.exe"` - the first `bash` on
  cmd's PATH is WSL's). And QB64-PE's object reuse missed a `build_info_gen.h` that
  appeared after the last compile (its dependency list only names headers that
  existed then): build-info.sh now touches native/build_info.h on a new value.
  Verified on titan: `DRAW 2.7.0 (bc7bcb08 animation)`.
- **[Linux/titan] slow host (~4x local)**: fixed sleeps after an action can read the
  dump before DRAW redraws. clip-lanes-mod died on empty lane geometry (now retries);
  swatches-color-edit typed before the color dialog opened (titan only).
- **`farm-check.sh qa titan` never returned**: `a && b && nohup ... & echo` backgrounds
  the whole `&&`-list, which kept ssh's output open until the suite ended. Now only
  the nohup is backgrounded (`{ nohup ... & } && echo started`).
- **[Windows] compiler self-host over SSH via PowerShell 5.1 stopped after `make`**:
  native-command output + `*>` redirection; run the self-host step through `cmd /c`
  from a .ps1 instead (see [[farm-build-recipes-per-host]]).
- **[Windows] paths a test hands DRAW (2026-12-16, thinkpad)**: (1) `XDG_DATA_HOME` moves
  DRAW's data folder on Linux / macOS only - the adapter now passes it as `DRAW_DATA_DIR`
  per launch (harness 4a12a7a); (2) a `/tmp/...` value in `# QA-OPTIONS:` reached DRAW
  as `C:\tmp\...` - the adapter converts it (0fc0adf); (3) a path TYPED or passed as an
  argument to qa-io / DRAW is rewritten by MSYS to `C:/Users/.../Temp/...` - compare what
  DRAW names against `native_path` (export-layers), and read a path DRAW wrote back with
  `cygpath -u` (canvas-recording-open-export); (4) the QA drop file written with
  `native_path f > file` sits empty for ~0.1 s (cygpath is slow there) - DRAW deleted
  it unread and the drop was lost ("the Windows QA drop hook loses drops"); DRAW
  eb6b83be waits for the path.
- **[Linux] QA lists Rick's own installed fonts** (`~/.local/share/fonts`, real HOME):
  his `Tiny5_Regular.ttf` lists as "Tiny5 Regular" and hid a DRAW bug - the bundled
  `Tiny5-Regular.ttf` lists as "Tiny5", so the default-font lookup failed on every other
  machine (fixed 569240a1, `FONT_LIST_default_idx%`). A font check that passes on Linux
  only: try it with `FONTS_INCLUDE_OS_INSTALLED=FALSE`.

The farm gets qa-harness by rsync without `.git`, so `git log` on a host is stale
but its files are current - don't read the host's harness version from git.
