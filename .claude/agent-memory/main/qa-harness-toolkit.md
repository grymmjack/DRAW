---
name: qa-harness-toolkit
description: DRAW's QA harness was extracted into a standalone cross-app toolkit at ~/git/qa-harness (core/driver/adapter seam); draw-qa.sh stays as the reference.
metadata:
  type: project
---

DRAW's `QA/draw-qa.sh` was abstracted into a **standalone, app-agnostic GUI test
toolkit** at `~/git/qa-harness` (separate local git repo, **no remote yet** — that
decision is deferred to Rick). Built 2026-08-12.

**Architecture** = core + driver + adapter (see `qa-harness/ARCHITECTURE.md`):
- `core/` (portable bash): `runner.sh` (logging/tally, ETA, live status, per-run
  results+report, run modes/consent, CLI, `qa_main`), `assert.sh` (named region
  registry + region-diff visual assertions + AE calibration + where-on-fail),
  `input.sh` (test-facing input aliases).
- `drivers/linux-x11/driver.sh`: the ONLY OS-specific layer — xdotool input
  (SDL2-safe key chords), spectacle/scrot capture (WAYLAND_DISPLAY-conditional),
  xwininfo client-area bounds, Xvfb offscreen.
- `adapters/<app>/manifest.sh`: ~30-line per-app contract — launch/quit, window
  match (title/pid, **no window id needed**), `adapter_to_screen` (logical→screen),
  blessed cfg, hooks (`adapter_focus`/`adapter_pre_input`/`adapter_is_alive`/
  `adapter_crashlog_dir`). `adapters/draw` (viewport×DISPLAY_SCALE) + `adapters/
  rust-demo` (window-relative 1:1) are the two proofs.
- `bin/qa --adapter <dir> [--offscreen] [tests…]` loads driver→adapter→core.
- `report/qa-report.py`: project-agnostic HTML + JUnit from a run TSV.

**Proven**: DRAW's suite runs green through `bin/qa` (parity with `draw-qa.sh`),
and a tiny Rust/minifb demo (`examples/rust-demo`) runs green through the SAME
driver+core — two languages, two coordinate models.

**DRAW side**: `DRAW/QA/draw-qa.sh` is now a **thin wrapper** (since 2026-08-12) that
`exec`s `$QA_HARNESS/bin/qa --adapter adapters/draw "$@"` (sets `DRAW_ROOT` to the
checkout; `QA_HARNESS` defaults to `~/git/qa-harness`). Same CLI, DRAW's
`QA/tests/*.sh` run verbatim, default offscreen. The pre-extraction single-file
harness (with all the Phase 1–3 upgrades — ETA, live `--status`, `qa-report.py`,
JUnit/CI, `--mode` self-wrap, full `--help`) is in git history before that date and
was the port source. First real dogfood: `./draw-qa.sh tests/smoke.sh` → 5/0 green. Two bugs fixed during the port: driver `wid` unbound under `set -u`
without a pid; WM-less-Xvfb needs `windowfocus --sync` (SDL2 apps self-focus; plain
X11/minifb windows don't). See [[draw-command-palette-registration]] for a related
QA-testability gotcha.

**[Linux] Never edit a test file or the harness while a suite is running** (2026-10-09). The runner
sources `adapters/draw/manifest.sh` ONCE at start and runs under `set -u`, and bash reads a test
script as it executes it. A test edited mid-run to use a variable added to the manifest after the
runner started (`MENU_DX`) died with "unbound variable" and **killed the whole runner** at test
163/309 - no Results line, just stops. Batch test/harness fixes until the run ends, or run the
suite from a separate worktree. DRAW tests should use harness variables that already exist
(`LP_W`, `VIEWPORT_W`, ...) rather than ones only in an unpushed harness commit.

**Menu-bar coordinates move with the layer panel** (QA layout: layers docked LEFT, full height -
the menu bar starts where they end). The harness pin `LAYER_PANEL_WIDTH` is 120 since 2026-10-09
(was 100; DRAW's minimum became 108). Fixed menu clicks are written as `$(( x + LP_W - 100 ))`
(the x they were measured at with 100); `open_effect` uses `MENU_DX` in the manifest. Better
still, read `MROOT` / `MENU` lines from `DOCK_DUMP` (see `cheatsheet-menu-open.sh`).

**Per-test watchdog (qa-harness a4eb1b3, 2026-10-09, [Linux] verified):** tests run in a subshell; past
`# QA-TIMEOUT: <s>` (header) or `QA_TEST_TIMEOUT` (default 600s) the test's process tree is killed and it
FAILs "TIMED OUT after Ns", the run continues. Before this a hung test (one run sat 30 min in `formats2`)
left the whole run in limbo. State a test may change comes back via a state file: core counters +
the adapter's `ADAPTER_STATE_VARS` (DRAW: `DRAW_PID DRAW_WID`). A test that legitimately runs > 10 min
must declare `# QA-TIMEOUT:`. `./DEV/qa-dash.sh` shows the current test's own timer vs its usual time
and flags STALLED? past ~3x.

**Cross-platform drivers (2026-10-09; harness 4c59d19..51e8aa7, DRAW branch `qa-cross-platform`).** `bin/qa` picks
`drivers/{linux-x11,macos,windows}` by uname; tests never call OS tools (guard test `qa-no-os-tools-in-tests`).
Both mac and Windows use a compiled `qa-io` helper (a Python call per input was ~0.3s). README "Platforms" has setup.
- [macOS] Jobs run inside `~/Applications/QA Runner.app` via `drivers/macos/qa-run [--wait] CMD` (TCC grants live on the app;
  rebuilding it invalidates them). A child of QA Runner shows in `lsappinfo` AS "QA Runner" - that is the app itself, not a bug.
  Two input faults, found by logging raw QB64 mouse events (a tiny `.bas` writing each `_MOUSEINPUT` to a file is the decisive probe):
  (1) a GLFW app launched by another process gets NO mouseMoved until switched away and back -> `driver_window_ready` does Cmd+Tab x2;
  (2) a drag whose down / moves / up come from separate processes is dropped and input stops -> one `qa-io serve` per launch posts all input.
  Held buttons/modifiers persist in `~/.qa-runner/io-state`.
- [Windows] `drivers/windows/qa-run` runs the job via a Scheduled Task (`/IT` as desktop user `grymm`) from `C:\qa-runner`
  (bin, portable ImageMagick 7, harness copy, DRAW clone) - the desktop user can't read the SSH user's profile. Over SSH the shell is
  cmd: run scripts with `ssh thinkpad '"C:\Program Files\Git\bin\bash.exe" -s' <<EOF`. Portable IM7 rejects `magick convert` - shim
  is `exec magick "$@"`. QA config: DISPLAY_SCALE = 2 x content scale, HIDPI_AWARE=0, SCREEN_HEIGHT=516 (see [[qb64pe-glfw-windows-window-shrink]]).
  DRAW runs `*_COMMAND` options through cmd.exe: the adapter swaps `fixture.sh` for its `.cmd` twin, backslashed.
- Farm: `DEV/farm-check.sh qa [mac|thinkpad|titan] [REF] [REGEX]`; `DEV/qa-dash.sh` probes every host (Git Bash for thinkpad).

**Dashboard lives in the harness (2026-10-10, harness 2e3c3bf):** `bin/qa-dash` (any adapter; DRAW's `DEV/qa-dash.sh`
is a wrapper passing title / tests / known failures / target). It reads only results dirs: the runner writes
`status.json` with app, app_root, tests_dir, known_failures, target_file, pid, host + `run-plan.txt`, and records
the dir in `~/.cache/qa-harness/results-dirs`. Adapter vars `ADAPTER_APP_ROOT`, `ADAPTER_KNOWN_FAILURES`,
`ADAPTER_TARGET_FILE`. Farm panels read `~/.cache/qa-dash/farm/<host>.json` incl. `os` + `known_failures`.

**2026-12-16 speed + steering (harness cc011fb..7808933, DRAW a96d7c6b + later):**
- [Linux] **The harness runs `DRAW.run`** (`make`'s output) unless `DRAW_BIN` is set - a `make BASENAME=DRAW-qa` build is
  never used. A whole afternoon of "fix verified" runs went to a day-old DRAW.run; the numpad fix only showed
  working on the right binary. qa-doctor now checks DRAW.run's age.
- Frame sync: DRAW writes frames / inputs / settled streak to `--option QA_SYNC=<file>`; `wait_for` / `snap_region` /
  launch end on "settled" (clock-word messages still sleep). An animation never settles: `QA_SNAP_NOW=1 snap_region`.
  The done line / results show "frame sync saved Ns" (one test: 24 s of 56 s).
- `-j N` parallel lanes (flock `~/.cache/qa-harness/par/lanes/N.lock`, sandboxes `par/draw/lL-wI`), CPU cap
  workers = (ncpu - load) / 2. Under load 30 on 16 cores DRAW's TIMER windows (0.3 s key repeat / twin / double-click)
  fail - that is load, not sync (A/B proved it).
- Coverage map: `DEV/qa/cov-refresh.sh` (~1h40, 8 workers) -> `draw-qa.sh --changed [BASE]` (hot change = 2-test hot
  set + tests that go into the routine; a NEW .BI name does not pull its users). It writes the dash target.
- [Linux] Flight recorder: every test filmed (ffmpeg x11grab), kept on a failure as `videos/<test>.mkv` + timeline +
  `<test>-sheet.png` (frames cropped to the window, each labelled with the log line). Homebrew ImageMagick has no default
  font - pass `-font` by path or labels silently vanish.
- **What frame sync broke, and the fixes (harness 62fe464):** short waits expose timing the old sleeps hid.
  (1) a click, then a press on the same spot inside DRAW's 0.3 s double-click window = a double-click
  (swatches-drag) -> the harness holds same-spot presses 0.4 s apart (`QA_DBLCLICK_GAP`); (2) a clock-driven state
  DRAW did not report (the QA `.drop` file, polled every 0.2 s) -> add it to `QASYNC_note`; (3) a wait meant as real
  time ("a pause" in a TAKE recording) -> `pause` is a clock word / use `wait_real`. Diagnose with the flight
  recorder's timeline: a wait that "settled" in ~75 ms right before the miss is the tell.
- `# QA-LAUNCH: self` (212 tests) skips the runner's launch, but DRAW writes its cfg on quit (preview geometry, dock
  tree) and dock tests depended on that written cfg -> `adapter_self_launch` primes it once per binary + options.
  A/B any start change with `QA_SELF_LAUNCH=0`. Tests must not relaunch DRAW at their end (76 did, ~4 s each).
  [Linux, 2026-12-20] The primed cfg is NOT reliably the factory one: it starts from whatever `QA/DRAW.qa.cfg`
  holds then, and a DRAW before it may have written that (browser-settings-markup saw view LIST in one run,
  THUMBS in the next). A self-launch test reads its start values from `$QA_CFG` (CRLF), never hard-codes them.
- `-j` runs retry their 1-15 failures alone; "flaky under load (passed alone)" is a pass, listed with `~`.
- [Linux] DRAW startup ~3.2 s a launch: ~1.7 s before the first BASIC line (runtime + window), then theme / fonts /
  workspaces (a second WS_scan removed, ~0.25 s).

## Speed experiments (2026-12-16, [Linux] Xvfb, titan)
- Input holds by DRAW frames (harness 104b672 keys, 187fcf4 clicks; `DRIVER_FRAME_HOLDS=1`, Linux only - mac / Windows events arrive later than the send, so they keep fixed sleeps): 40 random tests 40/40 on -j 8 in 5:26. The faster clicks exposed a real DRAW bug (layer row double-click across two rows, 0c6c19c3).
- **QA at FPS_LIMIT=60 / FPS_DIALOG=60 does NOT pay**: alone textmode-art was 11% faster, but the same 40 tests on -j 8 took 6:09 (vs 5:26) with a flaky check - each frame costs llvmpipe CPU twice as often. Keep DRAW's 30 fps in QA.
- What is left in a slow test is `qa_settle` (~170 ms a call = DRAW's 30 fps x 4 frames); cut the CALLS (split long tests, see textmode-art -> 4 files + `# QA-COV-AS:`), not the frame rate.
- [macOS] qa-io `scroll` (CGEvent line units, 1 per notch) reaches a QB64-PE GLFW program as exactly ±1.0 per notch (probe 2026-12-17, macOS 26.6.2) - so mac wheel test failures are NOT fractional-delta loss; look at where the pointer is / which panel owns the wheel. A real trackpad (precise deltas, ×0.1 in GLFW) is a separate, unverified question.
- [macOS] Starting a farm run by hand: build the test list into a plain space-separated string file first - zsh does not word-split `$VAR` (one giant "tests/a b c.sh" arg aborts the run), and zsh-only `${(f)...}` trips Claude Code's removal safety check.
- **"frame sync saved ~0 s" on a long test = DRAW never idles there** (2026-12-17, [Linux] Xvfb): popups-over-docked-windows took 276 s because every qa_settle ran to its cap - the Pen panel docked out of sight (no room under the Mixer) asked for a GUI redraw every frame (PENP_needs_redraw% vs last-drawn meter values it never draws). Fixed 11586d80 -> 57 s; test dock-tabs-idle.sh reads the QA_SYNC record (settled streak must grow with no input). The runner now warns `⚠ ... settled in only X of N waits` + results/never-settled.tsv (harness 68a71f8). How it was found: bisect QA-OPTIONS with tiny probe tests reading `_qa_sync_read` (frames, inputs, settled), then a temp `_LOGINFO` of SCENE_DIRTY / GUI_NEEDS_REDRAW / STATUS in QASYNC_note + per-step checkpoints in the main loop (QB64PE_LOG_HANDLERS=file QB64PE_LOG_FILE_PATH=... QB64PE_LOG_LEVEL=2 QB64PE_LOG_SCOPES=runtime,qb64 reach DRAW through draw-qa.sh). Dock grammar: `|` stacks slots, `+` makes tabs.
- dk_seams cost ~2.2 s a dk_check (ImageMagick txt of the whole picture); now 7 px strips (798c415c, DK_SEAMS_COMPARE=1 proves equality) - dock-native-pen 169 -> 95 s. Splits with QA-COV-AS: new-image-setup (3), editbar-apron-ops (3), textmode-art (4). A shorter window-appear poll in draw_launch gained nothing (DRAW maps its window when it is ready; ~0.87 s of each launch is QB64-PE's own start before DRAW's first log line).
- **[Linux, KDE Wayland] An offscreen run opened a dialog ON RICK'S DESKTOP (2026-12-21):** a click at DISPLAY_SCALE 1 hit the GJ file dialog's New Folder button -> QB64-PE `_INPUTBOX$` -> kdialog. The driver unset only WAYLAND_DISPLAY; with `XDG_SESSION_TYPE=wayland` still set Qt chose Wayland and libwayland fell back to the default `wayland-0` socket = the real compositor. Fixed in qa-harness bd06576: `driver_run_offscreen` also unsets XDG_SESSION_TYPE + DBUS_SESSION_BUS_ADDRESS and forces `QT_QPA_PLATFORM=xcb GDK_BACKEND=x11` (checked: kdialog then maps inside Xvfb). Any hand-rolled Xvfb launch needs the same - unsetting WAYLAND_DISPLAY is not enough.
- **QA-DISPLAY-SCALE: 2 audit (2026-12-21, [Linux] `QA_PIN_DISPLAY_SCALE=1 QA_DS_RUN_ALL=1` - also needs `QA_BROAD_OK=1` past 5 files):** 59 of 87 passed at scale 1 and were untagged (branch qa-ds-tags). The 28 left compare window-px geometry made at scale 2 (panel-scale-*, a scale step's PSURF, slider ends, 1 px picks, AA edge counts) - the tag is right for them. Possibly DRAW at scale 1, not chased: dock-float-snap-hold (snap off lands 1 px off), swatches-row-frames (FG frame top clipped), workspace-builtins-load (floating panels off screen / over the bars - the "floating panels twice as big at 1x" issue).
