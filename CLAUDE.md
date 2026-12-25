# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

DRAW is an art editor written in **QB64-PE** (QB64 Phoenix Edition). Single executable, no runtime dependencies. Its distinguishing feature is the ability to export artwork as QB64 source code. Version constant lives in `_COMMON.BI` as `APP_VERSION$`.

## Build & Run

> **Toolchain (as of 2026-08-22):** a740g's GLFW work (PR #701) — including the OS
> hardware cursor (`_MOUSECURSOR`), DRAW's sole cursor path — has **merged upstream**,
> so the Makefile default is back to the **stock main-repo compiler**
> (`~/git/qb64pe/qb64pe`, QB64-PE v4.6.0+, which now has `_MOUSECURSOR`). The standalone
> a740g checkout is no longer required — keep it only for parity testing
> (`make a740g` → `~/git/qb64pe-a740g-test/qb64pe-regen`). The old pre-GLFW v4.5.0 build
> (`make v450` → `~/git/qb64pe-450`) still **fails** on `_MOUSECURSOR` and is kept for
> regression testing only.

```bash
# Default build (uses Makefile, auto-detects OS)
make                # → DRAW.run (Linux/macOS) or DRAW.exe (Windows)
make run            # build and run
make run-logged     # build and run with full QB64-PE logging (writes DRAW.log)
make run-log-bas    # build and run with basic logging
make clean          # remove binary + log
# Interim builds show "X.Y.Z (sha branch)" in the title bar, About box and --version / -v:
# DEV/build-info.sh writes native/build_info_gen.h (gitignored) - make and CI run it; a
# HEAD on a v* tag gives the bare version, and so does a plain qb64pe compile without it.

# Override compiler path (defaults to $HOME/git/qb64pe/qb64pe)
make QB64PE=/path/to/qb64pe

# Manual invocation - the UX library (GUI SDK, a C++ archive DRAW links) first; make does both
includes/QB64_GJ_LIB/UX/native/build.sh     # incremental; Windows: QB64PE=<qb64pe folder> (its MinGW)
qb64pe -w -x -o DRAW.run DRAW.BAS

# Run with a project/image
./DRAW.run myproject.draw
./DRAW.run --config DRAW.linux.cfg
./DRAW.run --config-upgrade        # reconcile cfg with new defaults
./DRAW.run --reset-defaults        # restore factory cfg
./DRAW.run --options-list          # print every config option + default + description, then exit
./DRAW.run --option KEY=VALUE      # override any config key for this run (repeatable; beats the .cfg, never saved)
./DRAW.run --option TOOLTIPS_DISABLED=TRUE --option GROUP_DRAW_AUTO_LAYER=TRUE
./DRAW.run --cfg                   # path of the config in use (vim $(./DRAW.run --cfg))
./DRAW.run --dirs                  # every DRAW directory; --dir-NAME prints one bare path
./DRAW.run --workspace annotate    # start in a workspace (this run only); --workspaces lists them
./DRAW.run --textmode petscii      # a new text-art page (ansi|ascii|petscii|pet|unicode|teletext) in the TEXTMODE workspace
./DRAW.run --new vga --new-set WIDTH=160   # a new document from a NEW IMAGE preset, no dialog
./DRAW.run art.png --export art.bsv --export-set LOADER=1   # QuickBASIC BSAVE (.bsv .put .put.bas .pal .pal.bas .tile.bas)
./DRAW.run --capture               # grab the screen -> region -> Annotate (hands off to a running DRAW)
```

Path queries (`--cfg/--dirs/--dir-*`, CFG/CLI-QUERY.BI) and `--help` exit at include
time — no window, work headless — and query runs never claim a multi-instance slot.
Every flag DRAW reads is listed in `CLI_flag_args%` (CORE/CLI.BM: 1 = alone, 2 = takes a value): the file-argument loops in DRAW.BAS skip by it and `CLI_warn_unknown_flags` names anything else on the console - **a new flag goes there**, or startup calls it unknown and its value is taken for the file.
Colored console output lives in `CORE/CLI.BM` (NO_COLOR / --no-color / non-tty → plain;
`isatty` via `native/cli_tty.h`); `ASSETS/DRAW.ans` (if present) is printed above `--help`.

### QA

`QA/draw-qa.sh` is an xdotool-driven GUI harness — ~97 test files in `QA/tests/`, each launched against a fresh DRAW using the pinned `QA/DRAW.qa.cfg` so runs never touch the user's own config.

> **As of 2026-08-12, `QA/draw-qa.sh` is a thin wrapper** that forwards to the standalone [qa-harness](https://github.com/grymmjack/qa-harness) toolkit (`~/git/qa-harness`, override with `QA_HARNESS`) using its DRAW adapter. The CLI below is unchanged and DRAW's `QA/tests/*.sh` run verbatim, but the harness *implementation* (runner, region-diff asserts, driver, geometry) now lives in the toolkit — `core/`, `drivers/linux-x11/`, `adapters/draw/`. Runs default to **offscreen (Xvfb)**; add `--onscreen` to watch. The pre-extraction single-file harness is in git history (before this date). Details: `.claude/agent-memory/main/qa-harness-toolkit.md`.

> **macOS and Windows (2026-10-09):** the harness also has `drivers/macos` and `drivers/windows` (picked by `uname`). Both drive the **real desktop** (no offscreen mode) — a run takes over that machine's screen. Start them with `DEV/farm-check.sh qa mac|thinkpad` (or the drivers' `qa-run`), watch on `./DEV/qa-dash.sh`. Windows QA pins DISPLAY_SCALE = 2 × content scale because QB64-PE v4.7.0-GLFW shrinks Windows windows by the content scale (memory `qb64pe-glfw-windows-window-shrink`). Setup and the platform input faults: qa-harness README "Platforms".

> **Headless / automation safety:** DRAW is a GUI app and needs an X11/Wayland display. A GUI launch with **no display now exits cleanly** (logs + a console message, exit code 3) instead of crashing into a desktop crash dialog that would hang automation behind an OK button. [Linux] "no display" includes a `$DISPLAY` whose X server is gone (a killed Xvfb): the guard connects for real (`native/display_probe.h`), because QB64-PE's own "Failed to initialize window" alert is untrappable. **Never let any error surface as a dialog** - trap it, or guard before a call BASIC can't trap; and never kill a display a QA run is still launching on. Set **`DRAW_HEADLESS=1`** to force that path on any OS; it also switches DRAW's crash notice from a blocking modal to a non-blocking auto-dismiss banner (same as `--developer`). Run the GUI under **Xvfb** (as `draw-qa.sh` does) for automated testing. Console-only flags (`--version`, `--help`, `--options-list`) always work headless.
> In a command-line run (`--export`, `--action`, ...) `DRAW_message_box%` and friends open nothing (`DRAW_mb_batch%`): the text goes to the console, a question gets its Escape answer, and an error while the file opens ends the run with exit code 1 (test `cli-unreadable-file.sh`).
> [Linux] **By hand, run DRAW through `DEV/offdraw.sh ./DRAW.run ...`** (its own Xvfb and throwaway profile): a bare `./DRAW.run --export` opens a window on the desktop of whoever is at the machine.

```bash
cd QA
./draw-qa.sh                     # whole suite
./draw-qa.sh tests/smoke.sh      # one file
./draw-qa.sh --rerun-passed ...  # ignore the passed-test cache
./draw-qa.sh --developer ...     # DRAW logs every dispatched action to ./inputs.log
```

**Run only what a change touches (2026-12-16):** `./draw-qa.sh --changed [BASE]` runs the tests that executed the changed code (default BASE = HEAD, i.e. uncommitted work), from a coverage map (`DEV/qa/qa-map.py`: a probe per SUB / CASE / IF block; `DEV/qa/cov-refresh.sh` rebuilds it - probed build + a full run + the map, ~1h40 on 8 workers - when the doctor says it is due); `--changed-plan` lists them with reasons and the changed blocks no test runs (write a test for those). A change to a block nearly every test runs (the main loop, a per-key filter) selects a small hot set plus the tests that go into that routine's inner branches, not the suite. **The harness runs `DRAW.run`** (`make`'s output) unless `DRAW_BIN` names another - a `make BASENAME=DRAW-qa` build is not what QA tests. `-j N` runs N tests at once, offscreen (each worker its own Xvfb + checkout copy). `# QA-OS: linux macos` / `!windows` in a test's header limits it to those systems. A test that starts DRAW itself (its own arguments) has `# QA-LAUNCH: self` - the runner then skips its own launch (and primes the config DRAW would have written on quitting it); **never relaunch DRAW at a test's end "for the next test"** - every test gets a fresh one. A `-j` run retries its 1-15 failures alone: a pass there is reported as flaky under load, not as a failure. `DEV/qa/qa-doctor.sh` = harness health (stale QA binary, map age, leftover processes, known failures that pass now, flaky list, slowest tests).

**Frame sync:** the adapter launches DRAW with `--option QA_SYNC=<file>` (`CORE/QA-SYNC`): each frame DRAW writes frames / input frames / settled streak, and the harness's `wait_for`, `dk_settle`, `snap_region` and launch end when DRAW has settled instead of sleeping. A state that changes on the clock without input must count as not settled - add it to the `QASYNC_note` call in DRAW.BAS (tooltip / help-card delays, a pending resize and a QA drop file not read yet are there). Waits whose message names a clock word (tooltip, hover, play, timer, compile ... - `QA_SYNC_CLOCK_RE`) sleep in full; `wait_real` always does; `# QA-SYNC: off` turns it off for a test, `QA_SYNC=0` for a run. Synced waits are short (~75 ms), so a click then a press on the same spot would read as a double-click - the harness holds such presses 0.4 s apart; a gesture's steps use `qa_frames N CAP` (frames, not settling).

Tests assert visually: `snap_region x y w h label` then `assert_regions_differ` / `assert_regions_same`. Coordinates are **viewport pixels**, mapped to the screen by `_abs()`.

**When many unrelated tests fail with "regions are identical (action had no effect?)", suspect the harness first.** That message means a click missed its target or a capture framed the wrong pixels — not necessarily that DRAW is broken. Run `tests/harness-calibration.sh`, which pins the viewport→screen mapping against the menu bar (12px), a layer row (20px) and the status bar (11px); all three are smaller than the kind of drift that causes this. To settle whether DRAW received an input at all, run with `--developer` and grep `inputs.log` for `[FIRE] ... action=`.

Derive UI coordinates from the render constants rather than probing them — the geometry arithmetic is correct (status bar `SCRN.h - THEME.STATUS_height%`, layer panel `panelY% = 0` with a 16px header and 20px rows, toolbar `TB_TOP = 0`). Note `PALETTE_H` in the harness is a conservative reservation, not the real 12px strip, so `PAL_Y` must not be used to click palette chips.

**Watching runs:** `./DEV/qa-dash.sh` (live; `--once` for a snapshot; a wrapper over qa-harness's `bin/qa-dash`, which works for any adapter) shows every running suite - progress, current test, finish time from all past timings, which checkout / branch - plus failures with a verdict (NEW / flaky / failed before / known from `QA/known-failures.txt`) and the current target set (`--target TITLE PATTERN...`, `--plan PATTERN` for an estimate before a run). Keep `QA/known-failures.txt` and the target current when running suites.

**Run history (2026-12-15):** every run lands in a local SQLite ledger (`~/.local/share/qa-harness/qa-stats.db`, qa-harness `bin/qa-stats`, added by the runner when a run ends). `./DEV/qa-stats.sh` lists runs (tests, failing, NEW, checks, time); `new` / `run ID` / `test NAME` / `flaky` / `trend`. NEW there is judged against the **same OS's** earlier runs - the dashboard's NEW for a mac / Windows farm run means "passes on Linux". `DEV/farm-check.sh stats [HOST]` copies the farm's results in (a farm `qa` start wipes its folder, so it copies the run before first). Answer "how many did we break?" from it, by **tests** - the dashboard's ✓ / ✗ count checks (assertions), ~16 per test.

Manual QA plans live in `PLANS/TESTS/`. `draw-watch.sh` launches DRAW with a CPU-usage alert threshold (useful for catching idle-loop regressions).

## Architecture

### BI/BM split (mandatory)

QB64-PE separates declarations from implementations:

- `.BI` files — `TYPE`, `CONST`, `DIM SHARED`, `DECLARE`, init calls. Declarations only.
- `.BM` files — `SUB` / `FUNCTION` bodies. No declarations.
- Every BI/BM file starts with `$INCLUDEONCE`.
- `_ALL.BI` and `_ALL.BM` are the master include chains; **order matters** and is enforced by dependencies. New modules are added to both chains in the correct group (CORE → CFG → GUI → INPUT → OUTPUT → TOOLS → PIXEL-COACH → THEME).
- `DRAW.BAS` includes `_ALL.BI` at the top and `_ALL.BM` is included implicitly. The main loop lives in `DRAW.BAS`.

### Required file-scope directives

```qb64
'$DYNAMIC
$CONSOLE
OPTION _EXPLICIT
OPTION _EXPLICITARRAY
```

### Singleton-state pattern

Most subsystems expose one `TYPE` and one `DIM SHARED` instance:

```qb64
TYPE TOOL_OBJ
    ACTIVE AS INTEGER
    ' ... state fields
END TYPE
DIM SHARED TOOL AS TOOL_OBJ
```

Heavily-used globals: `SCRN`, `MOUSE`, `CFG`, `THEME`, `CURRENT_TOOL%`, `PAINT_COLOR~&`, `PAINT_BG_COLOR~&`, `DRAW_COLOR~&`, `CANVAS_DIRTY%`, `HISTORY_saved_this_frame%`, `SCENE_DIRTY%`, `FRAME_IDLE%`, `COMP_DIRTY_X1/Y1/X2/Y2`.

### Directory layout

| Path | Role |
|------|------|
| `CFG/` | `CONFIG.BI/BM` (DRAW.cfg loader), `CONFIG-THEME.BI/BM`, `BINDINGS.BI/BM` (keyboard/mouse rebind storage) |
| `CORE/` | `PERF` (frame counters), `ERROR`, `PATHS` (OS-native dirs migrated 2026-05-02), `SOUND`, `IMAGE` |
| `GUI/` | All UI widgets: toolbar, menubar, palette strip, layer panel, drawer, preview window, organizer, edit/advanced bars, dialogs, command palette, color mixer, image browser, character map, smart guides, transparency checkerboard, popup menus, tooltips, controls dialog. Also the font backends: `FONT-LIST` (TTF/bitmap/CBF) and `TDF-FONT`/`TDF-BROWSER` (TheDraw) |
| `INPUT/` | `MOUSE.BM` (~2600 lines — the central input pipeline), `PEN.BM` (tablet pressure), `KEYBOARD.BM`, `MODIFIERS.BM`, `STICK.BM`, Aseprite/PSD/Lospec loaders |
| `OUTPUT/` | `SCREEN.BM` (the render pipeline — `SCREEN_render`), file exporters (BAS, PNG/BMP/GIF/JPG/TGA/HDR/ICO/QOI, QB64 source) |
| `TOOLS/` | Per-tool BI/BM pairs (brush, dot, line, rect, ellipse, polygon, fill, marquee, picker, move, transform, crop, spray, zoom, text, smart shapes, bezier, eraser, extract, etc.), plus `HISTORY.BI/BM` (unified undo/redo) and `DRW.BI/BM` (.draw file format) |
| `PIXEL-COACH/` | Pixel-art analyzer engine |
| `ASSETS/` | Fonts, icons, palettes (`.GPL`), themes (`THEMES/<name>/THEME.CFG` overrides compiled defaults at runtime), sounds, music |
| `includes/QB64_GJ_LIB/` | Shared QB64 utility submodule: file dialog, color picker, message box, text input, Aseprite/PSD readers. Sub-files are included directly (not via leader files) due to `$INCLUDEONCE` path-normalization issues |
| `PLANS/` | Design notes, state-machine diagrams, manual test plans (not packaged) |
| `SHORTCUTS.md` | Authoritative keyboard + mouse reference (supersedes `CHEATSHEET.md`, now a redirect stub). Audit: `PLANS/SHORTCUTS-INVENTORY.md`; plan: `PLANS/CUSTOMIZABLE-SHORTCUTS.md` |

### Main loop (DRAW.BAS)

```
DO
  0  _EXIT → CMD_execute_action 212 (graceful exit w/ unsaved dialog)
  1  Deferred command-line file load (first frame only)
  2  Windows drag-and-drop (_ACCEPTFILEDROP)
  3  _KEYHIT + MODIFIERS_update
  4  LOOP_start — resets HISTORY_saved_this_frame%, TITLE_check
  5  MUSIC_tick
  6  MOUSE_input_handler
  7  KEYBOARD_input_handler
  8  STICK_input_handler
  9  Idle detection → FRAME_IDLE%, SCENE_DIRTY%
  10 IF NOT FRAME_IDLE% THEN SCREEN_render
  11 _LIMIT (CFG.FPS_IDLE% 60 idle / FPS_CURSOR% 60 hover / FPS_LIMIT% 30 active) — MUST be AFTER render
  12 *_input_handler_loop (post-render)
  13 PERF_frame_end, LOOP_end
LOOP
```

Idle frames skip `SCREEN_render` entirely. `_LIMIT` placed before `SCREEN_render` introduces visible cursor lag.

### Render pipeline (`OUTPUT/SCREEN.BM` → `SCREEN_render`)

Layers composite back-to-front into `SCRN.CANVAS&`, then GPU-scale to window. The scene is cached in `SCENE_CACHE&`; cursor-only frames skip to the `SkipToPointer:` label and re-blit the cache. **Per-frame animations (marching ants, blinking cursors) must render AFTER `SkipToPointer:`** — otherwise they force `SCENE_DIRTY% = TRUE` every frame and defeat the cache. See `.claude/instructions/draw-rendering.md` for the full step list and cache invariants.

### Coordinate systems

- `MOUSE.RAW_X/Y` — screen pixels (GUI hit-testing)
- `MOUSE.X/Y` — canvas pixels, post-zoom/pan + grid snap
- `MOUSE.UNSNAPPED_X/Y` — canvas pixels without grid snap (fill, picker)
- `canvasX% = INT((rawX% - offsetX%) / zoom!)`

### Action dispatcher

All commands route through `CMD_execute_action <id>` in `GUI/COMMAND.BM` (200+ actions). New keybindings register an action ID in `CMD_init` and a handler in `CMD_execute_action`.

### Input system (NEW — branch `input-rearchitecture`)

DRAW is migrating from scattered IF/STATIC keyboard/mouse handlers to a unified event-dispatch table in `INPUT/INPUT.BI/BM`:

- **Bindings declared in a table** via `INPUT_register_key%`, `INPUT_register_mouse%`, `INPUT_register_wheel%`, `INPUT_register_hover%` (all centralized in `INPUTS_register_all` in `INPUT/INPUT.BM`).
- **Regions** (GUI panels) call `REGION_set_bounds REGION_<NAME>, x, y, w, h, ZORDER_*` in their render SUBs. Hidden panels stay inactive via `REGION_clear_all` at the top of `SCREEN_render`.
- **Events** flow: keyboard edges + mouse click/dblclick/drag state machines + hover enter/leave + wheel ticks → `DETECTED_EVENTS` queue → `INPUT_dispatch_frame` matches against bindings → `CMD_execute_action`.
- **Conflict detection** runs at startup in developer mode (`--developer` CLI flag, `CFG.DEVELOPER_MODE=TRUE`, or `DRAW_DEVELOPER=1` env). Writes to `./inputs.log`.
- **Migration is phased**: bindings marked `dispatched = FALSE` are metadata-only (legacy code still owns dispatch); bindings marked `dispatched = TRUE` fire through the central dispatcher. Current state: 88 keyboard bindings + 14 panel regions registered as metadata, 0 audit conflicts.

See `PLANS/REARCHITECTURE.md` for the full spec, `.claude/agent-memory/main/reference_input_system.md` for the quick reference, and `.claude/instructions/input-system.md` for the implementation guide.

## Naming conventions

- Types: `UPPER_CASE` or `NAME_OBJ` (`MOUSE_OBJ`, `DRAW_GRID`)
- Constants: `CONST TOOL_BRUSH = 1`, `CONST KEY_ESCAPE& = 27`
- SUBs / FUNCTIONs: `MODULE_action` (`MOUSE_input_handler`, `FILL_flood`, `HISTORY_record_brush`)
- Type suffixes: `%` INTEGER, `&` LONG, `~&` _UNSIGNED LONG (colors), `$` STRING, `!` SINGLE, `#` DOUBLE
- **UI text is UPPERCASE** (Rick, 2026-11-17): every string DRAW draws in its own chrome - panel / dock / window titles, tabs, popup + dropdown menus, Settings, buttons, labels, hints, tooltips, status hints - is caps, never Proper Case. User data keeps its case (file / folder names, paths, layer / font / preset names, typed text, hex values). Uppercase at the **draw site and its width measurement** (`UCASE$`), not in stored strings - QA dumps, `CMD_register` names and tests match the stored text. Shared helpers already do it (`POPUP_MENU_render`, `DIALOG_draw_*` - `DIALOG_draw_label_raw` for user data -, `FPANEL_chip/checkbox/disclosure`, `FPANEL_title_bar`, Settings widgets, tooltips); QB64_GJ_LIB dialogs follow `GJ_UI_UPPER` (set TRUE in `_ALL.BI`; `GJ_UI_MSG$` keeps paths / file names in message bodies).

## Critical gotchas

These reflect real bugs that have shipped. Read `.claude/instructions/draw-project.md` for the full list with examples — what follows is the short version.

1. **Never use `_DEST _CONSOLE` + `PRINT` for debug.** Corrupts the active drawing destination mid-frame. Use `_LOGINFO` / `_LOGWARN` / `_LOGERROR`.
2. **Image handle validity:** `IF handle& < -1 THEN _FREEIMAGE handle&`. Zero and -1 are invalid.
3. **Preserve `_DEST`:** save `oldDest& = _DEST`, do work, restore. The same applies to `_SOURCE`, `_FONT`.
4. **History is the #1 bug source.** All Ctrl+Z/Y goes through the unified `HISTORY` system in `TOOLS/HISTORY.BI/BM`. Old `UNDO` / `WORKSPACE_UNDO` systems were removed — do not reintroduce. Always guard saves with `IF NOT HISTORY_saved_this_frame% THEN ... HISTORY_saved_this_frame% = TRUE`. Reset in `LOOP_start`. See `.claude/instructions/draw-undo.md`.
5. **`MOUSE.UI_CHROME_CLICKED%` must be reset INSIDE `MOUSE_should_skip_tool_actions%`**, never before — otherwise the release-frame fires a spurious history save (ghost undo states from clicking GUI chrome).
6. **`_KEYHIT` is unreliable for Ctrl+/Alt+ combos on Linux/SDL2.** Use `_KEYDOWN(physicalCode&)` with a `STATIC pressed%` guard. Put Ctrl+Alt hotkeys in `KEYBOARD.BM`, never in `DRAW.BAS`. Key physical codes: `KEY_PGUP& = 18688`, `KEY_PGDN& = 20736`, `.` = 46, `,` = 44, `/` = 47.
7. **Mouse button transitions:** `IF MOUSE.B1% AND NOT MOUSE.OLD_B1% THEN` (pressed) / `IF NOT MOUSE.B1% AND MOUSE.OLD_B1% THEN` (released).
8. **Colors are `_UNSIGNED LONG` (`~&`).** Theme color fields **must** be `~&`, never `%` — `INTEGER` truncates RGB32 and silently corrupts colors when the palette changes.
9. **Tool-switch reset:** call every `*_reset` (`MARQUEE_reset`, `LINE_reset`, `RECT_reset`, `ELLIPSE_reset`, `POLY_LINE_reset`, `MOVE_reset`, `TEXT_reset`) when changing `CURRENT_TOOL%`.
10. **`contentDirty%` discipline:** `BLEND_invalidate_cache` does NOT mark layers `contentDirty%`. Only set `layer.contentDirty% = TRUE` when actual pixel content changes on that specific layer. Blanket-marking is O(n) per-pixel `_MEM` opacity recalc per invalidation.
11. **THEME.BI include-order timing:** `SCREEN_init` runs at include-time (from `SCREEN.BI`) before `THEME.BI` resets compiled-in defaults. Any `*_init` reading `THEME.*` fields at include-time sees empty values. **Fix:** lazy-load — resolve `THEME.*` on first render, not in `_init`. `DRAW.BAS` re-runs `THEME_load` after all BI includes for this reason.
12. **Default-hidden panels must set `ManuallyHidden% = TRUE`** alongside `show% = FALSE`. Auto-hide restore logic checks `NOT show% AND NOT ManuallyHidden%` and will unhide a panel that was initialized hidden but not manually hidden. Follow `PREVIEW_init`.
13. **QB64 passes SUB/FUNCTION params BY REFERENCE.** `BYVAL` only works on `DECLARE LIBRARY`. If a SUB takes a `SHARED` global as a param and the body calls anything that mutates that global, the param is silently corrupted. Copy to a local at function entry.
14. **Apron coordinate offset:** when a layer is promoted (`apronW% > 0`), its `imgHandle&` is larger than the canvas. Canvas coord `(cx, cy)` maps to buffer coord `(cx + apronW, cy + apronH)`. Never write raw canvas coords into a promoted buffer.
15. **All THREE document-creation paths must reset tool/panel state** — `DRW_load_binary` (open), `DRW_new_canvas` (File > New; since 2026-12-04 it goes through `DRW_new_document` → `DRW_create_canvas_at_size`, so it shares that reset list), and `DRW_create_canvas_at_size` (New from Clipboard / New from AI). They drifted apart once already: New reset the smart shapes but not the basic shape tools or the transform overlay; Open reset neither set. Stale state is not merely cosmetic — `TRANSFORM` holds a handle to the old layer, and `BEZIER`/`POLY_LINE`/`SPRAY`/`ERASER` each hold a canvas snapshot for undo, so a carried-over shape commits an undo state belonging to a document that is already closed. When you add tool or panel state, add its reset to **all three**, and diff them against each other afterwards.
16. **Custom brush rendering must handle eraser mode.** `CUSTOM_BRUSH_render` uses `_PUTIMAGE` + `_BLEND`, which silently drops transparent pixels. Check `PAL_FG_IS_TRANSPARENT%` and use `_DONTBLEND` + per-pixel `PSET _RGBA32(0,0,0,0)` to match `PAINT_pset_with_symmetry`.
17. **Check before allocating an action ID: `python3 DEV/check-action-ids.py --free 20` lists free runs, and `make` fails on a clash** (constants and ranges resolved; 2026-12-21, after QUICKBASIC took the code effects' 3200-3219). `CMD_execute_action` is one `SELECT CASE action_id%` spanning ~4,400 lines of `GUI/COMMAND.BM`. BASIC takes the **first** matching `CASE`, so a duplicate label is silent, unreachable dead code — QB64-PE emits no warning. This has shipped twice: AI actions took 1801–1809 and killed five Image-menu commands (fixed in 1.7.0 by moving AI to 1820–1828), and text styles took 1510–1512 from the Palette actions (fixed by moving to 1520–1522). Audit with:<br>`grep -n '^        CASE [0-9]' GUI/COMMAND.BM | sed 's/.*CASE //' | awk '{print $1}' | sort | uniq -d`<br>That audit misses **ranges** written with constants: `CASE SEAS_ACT_TOGGLE TO SEAS_ACT_ITEM0 + SEAS_MAX - 1` (2920-2999) swallowed LAYER PROPERTIES' 2946 and CODE EFFECT's 2947 (moved the seasonal rows to 3100-3169, 2026-12-15). Before taking an id, check the `CASE x TO y` lines above where yours will go, constants resolved.
18. **`AND` / `OR` do NOT short-circuit — use `_ANDALSO` / `_ORELSE`.** Both sides are always evaluated, so a guard does not protect what follows it: `IF idx >= 1 AND arr(idx).field THEN` still subscripts `arr` when `idx` is 0. On a 1-based array that raises **ERR 9 "Subscript out of range"**, and because `FatalError` does `RESUME NEXT` the branch may then run *anyway* with the bad index — the `IF` result is unreliable, not merely noisy. 21 such sites were fixed in 1.7.0; the worst fired on every `Ctrl+A` outside a text layer. Audit with:<br>`grep -rnP '\b(\w+%?)\s*(>=|>|<=|<)\s*[-\w]+\s+AND\b.*\(\s*\1\s*[,)]' --include='*.BM' .`<br>Note the **BAS exporter emits `AND` guards into generated code**, so exported programs inherit the pattern.
19. **`NOT` is bitwise, not logical — use `_NEGATE`.** It only behaves logically on exactly `0`/`-1`: `NOT 0` = `-1`, `NOT -1` = `0`, but **`NOT 1` = `-2`, still truthy**. Any `IF NOT someFunction%` is wrong when that function returns an id, count or handle. This shipped: `TI_process_key%` returns the focused widget's ID, so `IF NOT tiAte%` always passed and ENTER submitted the AI dialog even after the text area consumed it. Related built-ins: `_IIF(cond,a,b)`, `_TRUE`/`_FALSE`, `_LESS`/`_EQUAL`/`_GREATER` (the `SGN`/`_STRCMP` domain). DRAW's own unprefixed `TRUE`/`FALSE` in `_COMMON.BI` are equivalent and fine — do not mass-rename ~7,300 uses.
20. **Reserved words rejected as identifiers.** `pos`, `palette`, `screen`, `color`, `scale`, `step`, `timer`, `width`, `height`, `key`, `line`, `point` and friends fail as a variable/parameter/field name with `Name already in use (pos)`. Prefix instead (`atPos`, `srcPalette`). Probe with a 6-line standalone file rather than a ~5-minute full build.
21. **`_MEM` errors (300-315) are critical — `ON ERROR` never sees them.** QB64-PE ends the program with a dialog on "Memory region out of range" / "Memory has been freed", so `FatalError`'s `RESUME NEXT` can't save you: check `_MEMEXISTS(m)` before every `_MEMGET`/`_MEMPUT`/`_MEMFREE` on memory whose owner can go away. Related QB64-PE race: a sound read by `_MEMSOUND` keeps a lock that `_SNDCLOSE` has QB64-PE free later on its display thread, and the lock pool has no mutex — racing DRAW's `_MEMIMAGE`/`_FREEIMAGE` it can hand one lock out twice. Close such sounds through `ANIM_SND_close` + `ANIM_SND_let_go` (TOOLS/ANIM-SOUND.BM), which waits for the free. Shipped once: a mod + a WAV on the X-sheet died at ANIM-SOUND.BM:174 (2026-11-09).

22. **No unused variables, ever** (Rick 2026-05-28, again 2026-11-21: "never be satisfied with unused variables"). `make` and the release CI run `DEV/check-unused-vars.sh` on the compile output and fail on any `warning: Unused variable` (make also deletes the binary). A private `qb64pe ... -o DRAW-x.run` build bypasses make - run `DEV/check-unused-vars.sh <its output>` on it too. Fix, never silence: delete the `DIM`; for a parameter, drop it from the signature and every call site; if the name is used only in another OS's `$IF` block, move the `DIM` into that block (the Linux compile cannot see it). Release CI checks the Windows and macOS builds as well.

23. **Read a file with `OPEN f FOR BINARY ACCESS READ`, never bare `FOR BINARY`.** QB64-PE's `FOR BINARY` opens read + write: on a file the user cannot write (root-owned, a read-only drive, a locked file) it fails with ERR 64, the `LOF` after it ERR 52, and fifteen trapped errors end DRAW. `ACCESS READ` does not create a missing file the way bare `FOR BINARY` did, so check `_FILEEXISTS` first where the path is fresh. Shipped: the file dialog's text-art preview hit `/opt/Petmate/snapshot_blob.bin` (2026-12-10; 53 readers fixed, test `file-open-readonly.sh`). Audit: `grep -rnE "OPEN .* FOR BINARY AS" --include=*.BM . | grep -v ACCESS` - every hit must write.
24. **[Linux / macOS] `SHELL _DONTWAIT` leaves a `<defunct>` child** - QB64-PE forks, runs `system()` and never waits (libqb `shell.cpp`). `LOOP_end` collects ended children once a second (`gj_reap_children`, `native/proc_alive.h`); keep that call if the loop is restructured, and never `waitpid` a specific child elsewhere without knowing the reaper may have taken it. Test `shell-children-reaped.sh`.

25. **List a folder with `DIRLIST_write` (CORE/DIRLIST), never by SHELLing `dir /b` / `find` / `ls`.** [Windows] each SHELL starts a cmd.exe (a console flashes unless `_HIDE`), and after hours of QA launches cmd.exe could no longer start (0xc0000142 - an Application Error box on thinkpad that failed ~40 tests behind it). `DIRLIST_write dir, "TTF OTF", DIRLIST_NAMES | DIRLIST_DEEP | DIRLIST_DIRS, outFile` writes the same file the SHELL did (sorted, case ignored, LF lines). `_FILES$` follows symlinked folders (`find -type f` did not), so DEEP stops at `DIRLIST_MAX_DEPTH`. Still shells: AI/AI-JOB (sorted by date).

26. **A key press sits in two queues: `INKEY$` and `_KEYHIT`.** Reading one leaves it in the other, so code that reads `INKEY$` (the command palette) and opens something that reads `_KEYHIT` (every dialog) must take the press out first - `CMD_drop_enter`. Shipped: the palette's Enter could close the dialog it opened in its first frame (2026-12-18).

27. **A symbol key's code depends on the modifiers.** With Shift it is the character typed (`=` is 43, `-` is 95, `'` is 34), with Ctrl held the plain key (Ctrl+Shift+/ is 47): bind that code in `INPUT_register_key%`. Shipped dead for months: M+Shift+=, M+Shift+-, Ctrl+Shift+/ (2026-12-18).

28. **Anything that differs from upstream goes in `DEV/UPSTREAM.md`, in the same commit** (Rick, 2026-12-20): a workaround for QB64-PE / GLFW, code that leans on their insides, an edit to a vendored library (RmlUi, libmypaint - through its patch script, never by hand). Say what is wrong, where ours is, the upstream issue and when it can be removed. Before taking a new QB64-PE or library release run `DEV/upstream-check.py --online` (`--qb64pe DIR` for the new source, `--vendor` pulls the libraries again and compares) and follow that file's steps. DRAW must build with a stock QB64-PE tag.

29. **Never use `_MOUSEX` / `_MOUSEY` raw: `MOUSE_px%(_MOUSEX)`.** They are DOUBLE with a fraction ([macOS] half pixels on a Retina screen), and `\` rounds its operands (`511.5 \ 1` = 512), as does storing one in an INTEGER: every other column drew one pixel to the right. Test `mouse-half-pixel.sh` (2026-12-24).

## Adding a new tool

1. `TOOLS/MYTOOL.BI` — `TYPE`, `DIM SHARED`, init call
2. `TOOLS/MYTOOL.BM` — implementation
3. `CONST TOOL_MYTOOL` in `_COMMON.BI` (or `GUI/GUI.BI` for higher IDs)
4. Add includes to `_ALL.BI` and `_ALL.BM` (correct ordering group)
5. Keyboard binding in `KEYBOARD_tools()`
6. Action ID in `CMD_init`, handler in `CMD_execute_action`
7. Mouse handling in `MOUSE_dispatch_tool_hold` / `MOUSE_dispatch_tool_release` (with `HISTORY_record_*` on commit)
8. Preview rendering in `SCREEN_render()` **before** the scene cache save
9. Menu entry in `MENUBAR_init` with the action ID
10. Reset state in `DRW_load_binary`

## Recording notes — always OS-stamp (automatic)

When recording any durable note, memory, or gotcha about tool / build / runtime /
environment / shell behavior, **automatically tag it with the OS it was observed on**,
detected from the session environment (`Platform` / `OS Version`: `macOS / Darwin …`,
`Linux`, `Windows`). Never ask the user to specify the platform. Lead OS-specific
facts with an OS tag (e.g. `[macOS]`); if confirmed on one OS but untested elsewhere,
say so; group multi-OS facts per OS; leave truly OS-agnostic facts untagged. DRAW is
cross-platform (macOS/Linux/Windows), so this keeps a single note safe to read on any
machine. Same convention is documented in the `grymmjack/qb64pe-mcp-server-bash` repo.

## Specialized instruction files

`.claude/instructions/` contains focused deep-dives. Read the relevant one before touching that area:

| File | Scope |
|------|-------|
| `.claude/instructions/draw-project.md` | Master overview, all gotchas, every key file |
| `.claude/instructions/draw-undo.md` | History system internals, record kinds, double-save guard |
| `.claude/instructions/draw-rendering.md` | Render pipeline, scene cache, blend compositing |
| `.claude/instructions/draw-mouse.md` | MOUSE dispatch pipeline, UI_CHROME_CLICKED lifecycle, floating-window precedence |
| `.claude/instructions/draw-zorder.md` | The one z-stack for render AND input: cursor overlay, `ZORDER_FLOATING`, `BROWSER_owns_mouse%`, `REGION_CANVAS` floor |
| `.claude/instructions/draw-ui.md` | Panel docking, auto-hide, tooltips, edit/advanced bars |
| `.claude/instructions/draw-fileformat.md` | `.draw` PNG+drAw-chunk binary format versions |
| `.claude/instructions/draw-chrome-geometry.md` | Toolbar/panel layout math |
| `.claude/instructions/draw-sound.md` | Sound slots, music, SF2 MIDI |
| `.claude/instructions/draw-text-tool.md` | Text tool state machine (points to `fix-text-tool-bug` skill) |
| `.claude/instructions/draw-tdf-fonts.md` | TheDraw `.TDF` fonts: binary format, CP437 cell rasteriser, `.TDX` index, dedup repacker |
| `.claude/instructions/draw-textmode.md` | TEXTMODE ART (branch `textmode-art`): a text layer that is a grid of character cells (`TOOLS/TEXTMODE` pure `TM_` model, 4 bytes / cell, palette indices: EGA in VGA order, PETSCII the C=64's own order / PET 2), the Text bar's TEXTMODE controls `GUI/TEXTMODE-BAR` (actions 2800-2829 → `TM_action`), the TEXTMODE dock panel `GUI/TEXTMODE-PANEL` (`TXP_`, `DP_TEXTMODE`, every TEXTMODE control in collapsible sections; while it shows the Text bar keeps only TEXTMODE + KIND; QA pins it off, `textmode-panel.sh` turns it on; its BLOCKS section = block bins `TOOLS/TEXTMODE-BLOCKS` (`TMBK_`: per-kind sets `<data>/TEXTMODE-BLOCKS/<KIND>/*.tmbk`, starter sets from `DEV/textmode/blocks-starter.py`); its tooltips name each control's live key `TXP_k$` / `TXP_act_key$`), editing glue `TOOLS/TEXTMODE-EDIT` (grid image + partial redraw, free cursor, `_KEYDOWN` combos, blocks / float / stamp / rotate / flip, colour keys, F-key sets, TDF typing, PETSCII screen codes, two-level undo), files `TOOLS/TEXTMODE-IO` (.ans / .asc / .bin + SAUCE, PETSCII .seq in / out, a QB64 .bas that redraws the grid), EDIT SAUCE dialog `GUI/TEXTMODE-SAUCE`, FKEYS dialog `GUI/TEXTMODE-FKEYS`, picture → text art CONVERT TO > ANSI / ASCII / PETSCII `GUI/TEXTCONV` + `native/textconv.h` (kaleidotron's PETSCII matcher, an OKLab shape matcher for ANSI / ASCII, kaleidotron's adjustments, actions 2830-2832; the dialog: `TC_SL` slider table + `TC_get!` / `TC_put` by key, zoom / pan preview, per-kind presets `<data>/CONVERT-PRESETS/<KIND>/*.tcp` seeded from `ASSETS/PRESETS/CONVERT` - made from Rick's kaleidotron presets by `DEV/textconv/kaleidotron-presets.py`), on a TEXTMODE layer File > EXPORT SELECTION writes the selected cells (`TM_export_cells%`) and File > IMPORT IMAGE comes in as a stamp (`TM_stamp_file%` / `TC_stamp_picture%` → `TM_stamp_block`), `.draw` v31 section, QA dump lines `TMB` / `TMG` / `TMR` / `TMC` / `TMPAL` / `TMSA` ..., `textmode-art.sh` + `QA/unit/textmode-unit.bas`; ANSIMATION (`PLANS/ANSIMATION.md`): EXPORT writes the visible TEXTMODE layers stacked (`TM_composite_into`), ANIM > EXPORT > ANSIMATION (2599) = encoder `TOOLS/ANSIMATE` (`ANSM_`, pure, `QA/unit/ansimate-unit.bas`) + glue `TOOLS/ANSIMATE-IO` (`ANSMX_`, CLI `--export-ansim`) + dialog `GUI/ANSIMATION`, the ANSI interpreter shared in `INPUT/ANS-PARSE`; ANIM > IMPORT ANSIMATION (2910, `ANSM_decode&` + the sheet builder `ANSMI_sheet%`); Text UI kit + transitions (stage 4 of `PLANS/QB-HERITAGE.md`: `TM_F_SHADE` shadow cells, SHADOW / DIM / FRAME on a block (Alt+W / Alt+D), `UI KIT` block sets, `TOOLS/TEXTMODE-FX` (`TMFX_`) used by EXPORT ANSIMATION's BETWEEN and ANIM > TRANSITION TO FRAMES (2950, `TRFD_`)); GRADIENTS + PATTERNS (`PLANS/TEXTMODE-GRADIENTS.md`: core `TOOLS/TM-GRAD` (`TGR_`, pure, `QA/unit/tm-grad-unit.bas`), glue `TM-GRAD-RUN` (`TGRX_`, Alt+G, actions 3420-3489), bins `TM-GRAD-BINS` (`TGRB_`), patterns `TM-GRAD-PAT` (`TGRP_`), the Fill tool's GRADIENT / PATTERN, and its BANDS on picture layers `TOOLS/BAND-FILL` (`BNDF_`), QA `textmode-gradient*.sh` / `textmode-pattern.sh` / `fill-bands.sh`); USED section (what a layer uses, `TOOLS/TM-USED` `TXU_` pure + `TM-USED-RUN`, 3852 / 3853, `textmode-used.sh`); RECORD TAKE (`TOOLS/TAKE`, ANIM > TAKE (TEXTMODE), actions 2911-2914: a per-pass diff of the layer's cells into timed events - no hook in the edit paths, never cleared in `TM_on` / `TM_off` (an undo goes through them) -, a `TK01` block after the layer's grid in the .draw, EXPORT TAKE (`ANSM_take_frames&`, `--export-take`) and TAKE TO FRAMES (`ANSM_take_keys&`), QA `anim-take-*.sh`) |
| `.claude/instructions/draw-multi-instance.md` | Multiple isolated instances: heartbeat registry, seeded per-instance config, Copy/Paste/Send Layer (`CORE/INSTANCE`, `TOOLS/LAYERXFER`), QB64-PE IPC constraints |
| `.claude/instructions/draw-new-image.md` | File > New's NEW IMAGE dialog (`GUI/NEW-IMAGE`, `NEWIMG_`): tabs COMMON (size tiles) / SYSTEMS / QB (SCREEN modes) (shipped `ASSETS/PRESETS/NEW-IMAGE/SYSTEMS|QB/*.nip`, NAME= / NOTE= / ICON= - the SYSTEMS pictures `IMAGES/NEW-IMAGE/SYSTEMS/`) / USER (saved presets), zoom to fit after New, size / BG / palette (keyed by file) / pixel 1x1 or 2x1 (a 2x1 brush on a 2x1 snapped grid) / frames (a sheet) / layers / grid + SHOW, own icons `IMAGES/NEW-IMAGE/`, Theme Edit parts, TEXT_INPUT fields (drain every key), presets `<data>/NEW-IMAGE-PRESETS/*.nip` (DEFAULT opens first), `DRW_new_document` on `DRW_create_canvas_at_size` (grid before the canvas), QA `.newimg` dump (viewport px = `ctx.x + x`), `new-image-dialog.sh` with a scratch `XDG_DATA_HOME`. Round 5, the setup (`GUI/NEW-IMAGE-OPTS`: `NIO_` options in `s.opts` - unset = live, `NIO_apply` after the canvas, workspace first - and the `NIC_` control table / 3 scrolling columns): FG / BG, overlays + checks (cfg `TRANSPARENCY_SHOW/OPACITY`), snapping, characters, start tool / brush / paint / fill, Text tool, workspace, reference image, CRT (+ the real CRT dialog), a preset's options = exactly its keys, EXPORT / IMPORT (files beside the `.nip`), `new-image-setup.sh` / `new-image-share.sh` |
| `.claude/instructions/draw-export-layers.md` | File > EXPORT LAYERS... (action 2780): engine `OUTPUT/EXPORT-LAYERS` (`EXPLX_`: `EXPL_SPEC` in, files out - z-order plan, apron-aware trim, names / vars / dedupe / mag suffix, group folders, layers as seen (RENDER BLEND MODES: opacity + blend via `LAYERS_FLAT_TOP_Z` / `LAYERS_FLAT_FORCE` flattens), sheets H / V / PACKED + power of 2, JSON / CSV / BAS data, EMBED / DATA / SIDECAR source, one-layer `.draw` via `DRW_ONLY_LAYER`) vs dialog `GUI/EXPORT-LAYERS` (`EXPL_`: control table, greyed rules, presets `.elp` + `.last.elp` + `.recent` in `<data>/EXPORT-LAYERS-PRESETS/`), CLI `--export-layers DIR` / `-preset` / `-set KEY=VALUE`, QA dump `.expl` (written before the export runs), `export-layers.sh` |
| `.claude/instructions/draw-drag-drop.md` | Target-aware OS file-drop (`INPUT/DROP.BM`): no-drop-coords workaround, region routing to canvas/layer-panel/brush-bin/menu-bar, the per-target RESULT settings (Settings > General > Drag + Drop, `[DRAG_DROP]` `DROP_*`: float / new layer / open here / new window, bins append / dropped bin), size gate + Shift placement, QA `drag-drop-settings.sh` |
| `.claude/instructions/draw-color-spaces.md` | Color spaces: `QB64_GJ_LIB/COLOR` (CLR_ OKLab/CIELAB/XYZ math, C3D_ 3D picker widget), the `CS3D` 3D Color Space panel, OKLab/pigment gradient blending (`CFG.GRADIENT_BLEND_SPACE`, memo cache), OKLCh ramps (action 2025), golden ratio colors (`CLR_golden_colors`, action 2037), `PGM_` Kubelka–Munk pigment mixing: mix brush `TOOLS/BRUSH-MIX` (action 2026) + FG→BG mix palette (2027) |
| `.claude/instructions/draw-pen-pressure.md` | Pen Control (was Pen Pressure): stroke smoothing `INPUT/STABILIZER` (`STAB_` Pulled String / MA / EMA / Inertia + Catch Up, `PPROC_` pressure processing, `PSPD_` speed scaling; `PENC_*` glue, `MOUSE_brush_paint_to`, guides; actions 2030-2036; panel tabs PRESSURE / SMOOTHING / SPEED / MOUSE). Mouse expression (made-up mouse pressure: FIXED / SPEED / WHEEL + taper in / out, `QB64_GJ_LIB/MOUSE_PRESSURE` `MEXP_`, `PEN_mx_*` glue, taper-out replayed on release; QA `mouse-pressure.sh`). Pen tablet pressure: `QB64_GJ_LIB/PRESSURE_DEVICE` backends (Windows Ink / macOS sendEvent / XInput2), `INPUT/PEN` (`TABLET` state — `PEN` is a QB64 keyword), per-dab pressure sizing in `PAINT_on_pressure`, live non-compounding pressure opacity (`PEN_op_write`), lift/land filter, mix-brush pressure, Pen Pressure panel `GUI/PEN-PANEL` (action 2028), Settings → Pen Control tab (10), presets `GUI/PEN-PRESETS` (right-click the panel; `<data>/PEN-PRESETS/*.pen` written from `CONFIG_pen_lines$`; eleven examples seeded once from `ASSETS/PRESETS/PEN`), tooltips `PENP_tip$` (panel + Settings, `TOOLTIP_SRC_PEN_PANEL`). [Linux] never select XI_Motion on DRAW's window — it steals hover motion |
| `.claude/instructions/draw-adv-color-picker.md` | Advanced Color Picker: `ACP` library widget vs `ADVCP` wrapper split, panel states, mouse dispatch order, shade selector, color history + context menu, FG/BG model, config-in-Settings rule |
| `.claude/instructions/draw-color-cycling.md` | Palette color cycling: RGBA "chip IS its pixels" model, `PCYC_` ranges (CRNG units, FWD/REV/PING), render hook + idle rule, undo tail / Color Ops bookkeeping, .draw v30, GIF (GrafX2 CRNG) / animated GIF / ILBM-PBM / single-file .bas exporters + importers, batch CLI `--cycle/--export`, tests |
| `.claude/instructions/draw-docking.md` | The dock tree (`GUI/DOCK`, `DOCK-TREE`): panels / columns / slots / tabs, `DOCK_layout` rules (full height spreads outward, small-window collapse/hide), the panel contract, native-window adapter (`docked` = in the tree, `DOCK_native_off%`), handles / menu / dividers / move-drop / float host, legacy side keys (`DOCK_side_now%` / `DOCK_side_request`, never mirror), `[DOCK]`/`[FLOAT]` grammar + DRAW.cfg `DOCK_*`, `dock-baseline.sh` + `dock-unit` |
| `.claude/instructions/draw-workspaces.md` | Workspaces + screen capture + annotate tools: `CFG/WORKSPACE` (WS_ file layer, BASED_ON), `GUI/WORKSPACE-APPLY` overlay (snapshot/apply/restore, `CONFIG_save` guard, F11 reveal, toolbox/bars/menus/keys appliers, `MENU_ROOT_REMAP`), `GUI/WORKSPACE-CONFIG` configurator, `GUI/CAPTURE` backends + region picker + `--capture` mailbox handoff, `GUI/ANNOTATE` arrow/highlighter/redact/callout/Done; action ids 2400-2457; `GUI/WORKFLOW` workflow buttons, a dock panel of their own (`DP_WORKFLOW`, above the toolbox by default; 2660-2668, `WORKFLOW_BUTTONS`) |
| `.claude/instructions/draw-toolbar-editor.md` | Button lists + Customize Toolbars: `GUI/BUTTON-LIST` (`BL_` ordered entries per panel — tool / command / divider / gap, icon catalog, text tiles, names `cmd:<id>`, `ws:<workspace id>`, `\|`, `-`), toolbox codes (`TB_DIV_CODE`, `TB_CMD_BASE`, `TB_SLOT_X/Y` for every slot), `GUI/TOOLBAR-EDITOR` window (action 2460), edit mode on the real panels, saving into a workspace (Default asks a name), `WORKSPACES_DIR` + `BTN`/`TBED`/`TBC` dump lines for QA |
| `.claude/instructions/draw-layout.md` | Layout solver: `QB64_GJ_LIB/LAYOUT` (`LAY_` flexbox-style lines - min / basis / max, grow / shrink with freezing, leads, drop order; `LAY_clamp`, `LAY_place`), how the dock wraps it (`DOCK_panel_box` = the one place a panel's sizes live, `DOCK_col_width%`, `DOCK_row_solve`, `DOCK_stack_column` flex line, `FPANEL_place`), testing a layout change (baseline, A/B parity build, targeted set) |
| `.claude/instructions/draw-animation.md` | Animation (branch `animation`, phase 1): the canvas is the sprite sheet (frame = W×H cell, reading order, gutter / margin, `ANIM.wanted`), `TOOLS/ANIM` pure math + unit test, `ANIM-VIEW` frame grid / numpad + Alt keys (`_KEYDOWN` edges - `_KEYHIT` is drained) / playback / Preview frame view, `ANIM-OPS` frame ops as cell moves + re-slice / resize + `HISTORY_KIND_ANIM_FRAMES` whole-sheet undo, `GUI/ANIM-PANEL`, the `drAn` PNG chunk, action ids 2500-2518, QA dump lines `ANIM` / `ANIMC` / `ANIMP` / `ANIMPL`. AnimBrush (`TOOLS/ANIM-BRUSH`: cels, step modes / orders, `AB_each%` transforms, Drawer bins `DSA1` / `drAb`, Load from GIF / APNG / sheet; actions 2563-2575, dumps `ABR*` / `ABBIN` / `ABQL`) and Move Brush (`TOOLS/ANIM-MVBRUSH`: path, ease, one undo; actions 2576-2586, dumps `MVB*`) |
| `.claude/instructions/draw-swatches.md` | Swatches panel (View > Panels > Swatches, actions 2600-2602): `QB64_GJ_LIB/SWATCH` (`SWS_` set: .aco / .gpl / .act / .pal / .hex / .txt load + save, spaces / breaks / locks, lock-aware edits, column guess before black->spaces) vs `GUI/SWATCHES` (`SWP_` FPANEL member, DP_H_FLEX docked, own-image menus, set list, import to My Swatches - listing never writes), `SWATCHES_*` cfg, QA dump lines `SWAT` / `SWATG` / `SWATC` / `SWATM*`. Editing (selection, per-set undo + autosave to My Swatches, edit menu, drag, color / name, ramps + sort), formats (.ase, PNG, Save As), bridges to the strip / image / Lospec (actions 2603-2608), list view, recent colors, Find FG |
| `.claude/instructions/draw-mypaint.md` | MyPaint brushes: libmypaint v1.6.1 (ISC) vendored in `native/mypaint` (`DEV/mypaint/vendor.sh` + `patch.py`, never hand-edit), `native/mypaint_draw.h` lazy-tile surface + `.myb` JSON + `mp_*`, `DEV/mypaint/unit.cpp`, the CC0 sets in `ASSETS/BRUSHES/MYPAINT`, `TOOLS/MYPAINT` (TOOL_MYPAINT 45, one undo per stroke, abort on document load, apron / selection / opacity lock), the palette `GUI/MYPAINT-PANEL` (dock panel `DP_MYPAINT` 11), actions 2680-2686, `[MYPAINT]` cfg, dumps `MYPP` / `MYPPB` / `MYP` |
| `.claude/instructions/draw-theme-edit.md` | Theme Edit mode (`--theme-edit*` CLI, `PLANS/THEME-EDIT.md`): UIKIT layer `GUI/UIKIT` (`UIP_` property / component registry + node tree + theme-file save / backups, `UIPI_` devtools inspector: ELEMENTS tree + properties, Scale / dock menu, window-px units - host-independent, reads no DRAW global, future `QB64_GJ_LIB/UIKIT`), generated `CFG/THEME-PROPS.BM` (`DEV/theme-props-gen.py` from `THEME_apply_kv%`, the loader's key table - re-run after adding a theme key, `make` fails when stale), generated `CFG/THEME-USES.BM` (`DEV/theme-uses-gen.py`: theme keys each routine reads - the inspector's COMPUTED rows via `@ROUTINE` tokens in `THEMEED_seen` fls; `make` rewrites it), DRAW adapter `CFG/THEME-EDIT` (`THEMEED_`: host get/set, components, tree from the region table snapshotted after each GUI redraw, hover pick + reveal, live apply / reload, image file watch `native/file_stamp.h`), Ctrl+Alt+` hotkey, QA `theme-edit-inspect.sh` / `theme-edit-live.sh` |
| `.claude/instructions/draw-quickbasic.md` | QuickBASIC formats (`PLANS/QB-HERITAGE.md`): pure codec `TOOLS/QB-GFX` (`QBG_`: BSAVE headers, SCREEN 13 / planar / CGA memory, GET arrays and the walker that finds their mode and records, PAINT tiles, 6-bit palettes; `QA/unit/qb-gfx-unit.bas` against QB64-PE's own GET / PAINT) vs `TOOLS/QB-GFX-IO` (`QBGX_`: any BSAVE file or a `.bas` with GET arrays in DATA opens - by its bytes -, File > QUICKBASIC exports, actions 3400-3404, generated programs; EXPORT SCREEN + WINDOWS `TOOLS/QB-UI` (`QBUI_`, 3405, `.ui.bas`: TEXTMODE layers as a program whose windows open / close with `TOOLS/TEXTMODE-FX`'s sums); options `QBGX_OPTS` = `--export-set KEY=VALUE`), QA `qb-bsave.sh` / `qb-get-put.sh` / `qb-palette-tile.sh` / `qb-ui-program.sh`. Stage 5, library files (`PLANS/QB-ARCHIVE.md`: PIXELplus 256 designs / gradients, DirectQB fonts / cursors / datafiles, QuickScreen .SCR / .PSL as TEXTMODE layers, Graphics QuickScreen .GSL, Future.Library / headerless .FNT, VBDOS text forms via `TOOLS/QB-FORM` (`QBF_`)): `QBGX_lib_kind%` / `QBGX_lib_read%`, QA `qb-pixelplus.sh` / `qb-directqb.sh` / `qb-quickscreen.sh` / `qb-bitmap-fonts.sh` / `qb-vbdos-form.sh` |
| `.claude/instructions/draw-code-layers.md` | Code layers (`PLANS/CODE-LAYER.md`, the start of the Effects SDK): a layer drawn by a `.DRAW.BAS` QB64-PE program DRAW compiles + runs (`LAYER_TYPE_CODE` 7). Pure `TOOLS/CODE-LAYER` (`CODEL_`: `'$DRAW:` directives, validity + ADD TO SOURCE, hash, first error; `QA/unit/code-layer-unit.bas`) vs glue `TOOLS/CODE-LAYER-RUN` (`CLAY_`: per-layer data by historyId, one async job polled by `CLAY_tick`, `DRAW_<VAR>` env + `@VAR@` args, the row button + tooltip, actions 2940-2945, read-only guards `CLAY_cmd_filter%` / `CLAY_refuse%` (new pixel commands go there), `HISTORY_KIND_CODE`, the `drCd` chunk (paths + embedded source), trust `<data>/CODE-LAYERS/TRUSTED.txt` asked once per document, AUTO / EVERY / MANUAL scheduling), Settings > CODE (tab 12, `[CODE]` cfg; TEXT EDITOR = `CODE_EDITOR` / `_ENV` / `_ARGS`), SHOW COMPILE LOG in the viewer `GUI/TEXT-VIEW` (`TXV_show`: move / resize / scroll both ways), template + `DRAW-LAYER.BI` in `ASSETS/CODE`, samples + the user guide `SAMPLES/CODE-LAYERS/README.md` (= manual Ch. 23). Effects (M5): `'$DRAW:EFFECT` programs get INPUT, write OUTPUT - EFFECTS > CODE EFFECT... (2947) dialog `GUI/CODE-EFFECT` (`CFX_`: effects list + the effect's form + live preview + presets `<data>/EFFECTS/PRESETS`), shipped `ASSETS/EFFECTS`, Ctrl+F repeats, QA `code-effect.sh`. DRAW STRING layers (`PLANS/DRAW-STRING.md`): a code layer of kind `CLAY_KIND_DRAW` holding one QB64 DRAW string, drawn in-process by QB64-PE's `DRAW` - pure checker `TOOLS/DRAW-STR` (`DSTR_`: a copy of `sub_draw` / `draw_num`'s reading, `VARPTR$` slots, palette translation; `QA/unit/draw-str-unit.bas` fuzzes it against QB64) vs `TOOLS/DRAW-STR-RUN` (`DSTRX_`: Layer > NEW DRAW STRING LAYER 2951, render, the generated LAYER PROPERTIES form, `--draw-string` / `--draw-string-set`; every `VARPTR$` in ONE statement `DSTRX_vp$` - each statement that first needs one costs QB64-PE a whole translate pass), QA `draw-string-layer.sh`. The DRAW STRING panel (phase 2, `DP_DRAWSTR` 20, a bottom row, View 2952): host `GUI/DRAW-STR-PANEL` (`DSP_`: live render, one undo step per burst of typing) on two DRAW-free pieces meant for a PLAY editor too - `TOOLS/STR-LANG` (`SLX_` token / group table) and `GUI/STR-EDIT` (`SED_` code editor, colours = `STRED_*` theme keys) - plus `DSTR_lex` / `DSTR_explain$` / `DSTR_ref$`; QA `draw-string-panel.sh`. Phase 3: `VARPTR$(name)` typed bare into a string, and the panel's step-through (`DSTR_FLAT` + `DSTR_STEP_*` from `DSTR_compile%`, `DSTRX_STEP_ID` / `_H` -> `DSTRX_step_paint` ghosts the rest, `DSTRX_turtle` on the canvas, transport row |< < > IN OUT >| PLAY STOP + F10 / F11 / F5); QA `draw-string-step.sh`. Phases 3 (rest) - 7 + extras (actions 2953-2961): stroke <-> command, drag end points, REC, COPY AS QB64 / EXPORT .draw.bas / IMPORT from a program, CONVERT TO DRAW STRING (trace) / NEW FROM SVG, REVEAL over frames, LABELS, INTO TEXTMODE (`TM_hb_commit%`), LINK TO A FILE (`LINK` / `LINK_DRAW`, `DSTRX_link_tick`); stepping pauses around every command (`DSTRX_step_pause`) and steps a frame-by-frame layer on its current frame (cell offset `DSTRX_STEP_OX/OY`); a new layer value needs a form row (`LPP_sync` writes the form's values back); QA `draw-string-*.sh` (18 files) + `draw-string-roundtrip.sh` |
| `.claude/instructions/draw-code-mode.md` | The INSPECTOR (`PLANS/INSPECTOR.md`; View > INSPECTOR): what the current layer is made of. `GUI/INSPECTOR` (`INSP_`: kinds, tabs, rows, lit parts, facts = a UX form, buttons) + a view a kind in `GUI/INSPECT-VIEWS` (`INSP_view_*`; **a new layer kind goes there**), on the panel `GUI/CODE-VIEW`, `native/rip_words.h`, dump `INSP` / `INSPT` / `INSPF` / `INSPB`, helpers `QA/inspector-lib.sh`, QA `inspector*.sh`. Its HISTORY tab = CODE MODE (`PLANS/CODE-MODE.md`), the old QB64 SOURCE CODE panel (`CODEV_`, `DP_CODEVIEW` 21, actions 2962-2969): the undo history written as QB64-PE statements (`LINE` / `B` / `BF`, `CIRCLE`, `PAINT` + border, `PSET`, brush pixel runs, else `' label`), rebuilt by `CODEV_watch` + cached per record, newest lit / redo dimmed / other layers dimmed / `' LAYER:` rows, COPY / CLEAR mark / ALL, theme keys `CODEV_*`, dump `CODEV` / `CODEVB` / `CODEVR`, QA `code-view.sh`; the dock ids that moved up one for it |
| `.claude/instructions/draw-vector-layers.md` | Vector layers (`PLANS/VECTOR-LAYERS.md`, manual Ch. 25; actions 3500-3699): a code layer of kind `CLAY_KIND_VECTOR` whose source is one line of SVG; one model in memory (`VEC_O()`, pure `TOOLS/VECTOR` + `VECTOR-NODES`), glue `TOOLS/VECTOR-RUN` (`VECX_use%` / `VECX_begin` / `VECX_commit`), a `TOOLS/VECTOR-*` module per job (arrows, style, gradients, pattern paints `VECTOR-PAT`, the Drawer's bins with the Fill tool `VECTOR-FILL`, cuts, booleans, trace, SVG / PDF / RIP, animation) on `native/vector_*.h`; plus the Slice (`TOOLS/SLICE`, 3700-3719; its panel `GUI/SLICE-PROPS`, QA `slice-*.sh`), Warp (`TOOLS/WARP`, 3720-3739) and Transparency (`TOOLS/FADE`) tools and file thumbnails (`OUTPUT/THUMBS`). QA `vector-*.sh`, `QA/unit/vector-unit.bas`, `DEV/vector/unit.cpp` |
| `TOOLS/MODEM` | Modem preview (branch `modem-playback`, manual Ch. 11): `Num .` / View > MODEM PREVIEW (2539, 4010) - text art, teletext, RIP or an opened .six coming in (`MODEM_can%`: the menu row is grey for the rest) at a baud rate, its own full-screen loop `MODEM_show`. `native/modem.h` (`mdm_`: a stream -> steps, each with its code, its words and its end byte; the RIP replay on an interpreter state of its own; changed parts for GIF frames), `MODEM_load%` picks what is sent, `MODEM_edit_here`, `MODEM_export`, cfg `MODEM_*`, dump `MODEM` / `MODEMB` / `MODEMS`, helpers `QA/modem-lib.sh`, QA `modem-*.sh` |
| `PLANS/RETRO-LAYERS.md` | Retro layers (branch `rip-teletext`): File > Open of a .rip = a RIP layer on black (`RIPL_open%`; its shapes as objects: `--vector-svg`, NEW VECTOR LAYER FROM SVG - a flood fill goes under the lines round it, `rips::flooded`); RIP layers = a code layer of kind `CLAY_KIND_RIP` holding a RIPscrip recording (`TOOLS/RIP-LAYER` `RIPL_`, 3760-3799, panel `GUI/RIP-PROPS`, player `native/rip_script.h`, writer `TOOLS/VECTOR-RIP` with `VRP_RAW`), one-step undo, `--rip`, Level 1 buttons / regions (`RIPL_box_*`, tools 27 / 28, the RIP workspace), dump `RIPL` / `RIPT` / `RIPH`, QA `rip-layer.sh` / `rip-buttons.sh`; RIP SELECT `TOOLS/RIP-SELECT` (`RIPS_`, tool 24, 3766) on `native/rip_edit.h` (`rip_ed_*`: the recording as things, edited in place), dump `RIPE` / `RIPEB`, `rip-select.sh`; the compiler `native/rip_compile.h` (`RIPL_compile%`: any picture / several layers -> one .rip, replayed to check; COMPILED..., `--export-set COMPILE=1`; `rip-compile.sh`); TELETEXT layers (kind `CLAY_KIND_TELETEXT` 4, 480 x 500): `native/teletext.h` (`ttx_`: decoder, glyphs, the solver that places the serial codes, clashes, level 2.5 X/26 + X/28, .tti / .t42 / .bin / edit.tf) with `TOOLS/TELETEXT-LAYER` (`TTXL_`, 3800-3839; painting comes in through `TOOLS/TEXTMODE-HB`'s hooks, `TM_KEY_SLOT = -1`), panel `GUI/TTX-PROPS`, tools 25 / 26, `--teletext`, dump `TTX` / `TTXC` / `TTXA`, QA `teletext-layer.sh` / `teletext-files.sh`; SIXEL `TOOLS/SIXEL` + `native/sixel.h` (.six in / out, 3840); UTF-8 ANSI in / out (`INPUT/ANS-PARSE`, `OUTPUT/FILE-ANS`); UNICODE layers `TOOLS/TEXTMODE-UNI` (`TMU_`, kind `TM_KIND_UNICODE` 3, 3841-3859: 31 pages of Unifont glyphs `ASSETS/FONTS/UNIFONT` made by `DEV/textmode/unifont-pages.py`, a cell's flags byte = the page, 256 24-bit colours a layer in the TMXP block, tools draw by halves / quadrants / sextants / octants / Braille `native/uni_cell.h`), dump `TMU` / `TMUR`, CONVERT TO UNICODE (2834) `native/unicode_conv.h` in `GUI/TEXTCONV`, dump `TCY`; QA `sixel.sh` / `utf8-ansi.sh` / `textmode-unicode.sh` / `textmode-wide.sh` (symbols two cells wide: `uc_wide`, `TM_wide%`, `TM_put_wide%`) / `textmode-convert-unicode.sh` |
| `PLANS/LAYER-3D.md` | 3D layers (branch `layer-3d`, manual Ch. 25): a code layer of kind `CLAY_KIND_3D` (5) whose source is a text scene (`scene` / `node` lines); core `native/r3d.h` (`r3d_`: OBJ + MTL, glTF / GLB, shapes, boards from layers, keys, picking, the software renderer with bands / palette / dither / outline; `DEV/3d/unit.cpp`), glue `TOOLS/LAYER-3D` (`L3D_`, actions 3860-3914: canvas pointer, G R S, camera, undo, files watched, sheet, turntable, `--model` / `--3d-set`), panel `GUI/L3D-PROPS` (`L3P_`, `ASSETS/UI/layer-3d.html`), models in the `drCd` chunk by hash, dump `L3D` / `L3DC` / `L3DN`, QA `layer-3d.sh` / `layer-3d-files.sh`, samples `DEV/3d/samples.py` |
| `PLANS/SHADER-LAYERS.md` | Shader layers + live effects (branch `shader-layers`, manual Ch. 26): the runner `native/shader_pass.h` (`shp_`, run in `SUB _GL`, which is in `_DISPLAYORDER` only while a job waits: `SHD_run%`), shader layers `TOOLS/SHADER` (`SHD_`, code layer kind `CLAY_KIND_SHADER` 6, `//$INPUT` uniforms, 3920-3939), effect stacks `TOOLS/LAYER-FX` (`LFX_`, by historyId, 3940-3979; what a layer shows = `LL_src&` -> `LFX_shown&`, exports `LFX_now&`; a new merge / flatten path must bake or run the stack), page `GUI/LAYER-FX-PANEL` (`LFXP_`), `HISTORY_KIND_LAYER_FX` 28, chunk `drFX`, `ASSETS/SHADERS`, styles `.lfx`, `--shader` / `--effect`, dump `SHD` / `SHDP` / `LFX` / `LFXE`, QA `shader-layer.sh` / `layer-effects.sh`, `DEV/shaders-check.py` |
| `GUI/UX-WINDOW` | What a modal window made of one UX form shares (`UXW_`: `UXW_open` / `UXW_input` / `UXW_show` / `UXW_close`, `UXW_css$`, `UXW_foot$` = what is wrong ({ERR}, OK waits) or the hint under the mouse; Enter = OK, in a `<textarea>` a new line and Ctrl+Enter OK; `UXW.grab` = the owner reads the keys). **A new window with text fields starts here**; first user EDIT SAUCE `GUI/TEXTMODE-SAUCE`. One value or name: `DRAW_ask$(title, message, default, rule)` (`GUI/GJ-DIALOG-SCALE`) with a rule of `QB64_GJ_LIB/MSG_BOX/MB-CHECK` (`INT lo hi`, `NUM`, `SIZE`, `NAME what@DIR*.EXT`), which says what is wrong while typing; read numbers with `GJ_val#` (sums), QA `enter-value.sh`. Its windows: CUSTOMIZE CONTROLS `GUI/CONTROLS` (`CTLW_`; `BINDINGS_HOLD` = nothing counts until OK; dump `.ctl`, `controls-edit.sh`), DRAW KIT `GUI/KIT-DIALOG` (`KITW_`, over `TOOLS/KIT-IO`'s scan / apply; dump `.kit`, `kit-window.sh`), CONVERT TO `GUI/TEXTCONV` (`TC_`, helpers `QA/convert-lib.sh`, `UXW.tabq` = Tab is the window's own), AI `AI/AI-DIALOG` (`AIW_`: GENERATE / TOOLS / STYLES / PROMPTS, `UXW_reload` when a dropdown's list changed; dump `.ai`, `ai-window.sh`) |
| `GUI/CANVAS-WINDOW` | The small windows that show their result on the canvas (`CVW_`): CRT EFFECT SETTINGS, STROKE SELECTION, RESIZE IMAGE WITH CONTENT, BLEND LAST EFFECT. `CVW_run%(kind)` = the form + the canvas redrawn behind it (`CVW_apply` / `CVW_backdrop`; a slow one waits for the slider); 0 CANCEL, 1 OK, 2 ISOLATE. The owner sets `CVW.*` before, keeps undo + Actions, and puts back on 0. CRT presets `<data>/CRT-PRESETS/*.uxp`. Dump `<dump>.cvw`, helpers `QA/canvas-window-lib.sh`, QA `crt-window.sh` / `stroke-window.sh` / `resize-window.sh` / `blend-window.sh` |
| `GUI/FX-WINDOW` | The effect window (`FXW_`, UX wave 2): **every** adjustment / effect with values (72; the old `IMAGE_ADJ_*_dialog` SUBs are gone, `GUI/IMAGE-ADJ` keeps the pixel work). A new effect = one line in `FXW_def` (`CASE id: FXW_is n, "file", "undo label", FXW_K_*, "flags"`), its controls in `ASSETS/UI/effects/<file>.html` (**one `<label>` a line**, names = what Actions record) and a CASE in `FXW_render&`. Kind = how it is put on the layer (ADJUST / SPATIAL / EDGE / EDGE_IN / INOUT; `FXW_K_ALL` = every visible layer, REMAP TO PALETTE: the preview is the flattened picture, no MIX / BLEND); flags `whole` (preview the whole buffer: a pattern not anchored to the canvas), `pad=N`, `pick=NAME` (a point clicked in the preview, `FXW_T_POINT`), `mix=NAME`. Dropdowns `FXW_T_LIST`. Never call `FXW_index%` while a window is open. The window adds preview, MIX / BLEND, presets (`<data>/EFFECTS/WINDOWS/<form id>/*.uxp`), last values (`.last`, written at OK) and Ctrl+F (`FXW_repeat`). REMAP TO PALETTE's color pairs, palette list and hover light: `GUI/FX-REMAP` (`RMP_`, value types `FXW_T_PALETTE` / `FXW_T_PAIRS`, `REMAP_*` in `GUI/PALETTE-LOADER.BI`, `native/pal_near.h`; dump `RMP` / `RMPC`, QA `remap-pairs*.sh`). Dump `<dump>.fxw`, helpers `QA/fx-window-lib.sh` (press `fx_reset` first: it opens with the last values), QA `fx-window-*.sh` (`-all-*` every control of every window, `-place-*` preview = result) |
| `PLANS/EXPORT-DIALOG.md` | EXPORT dialog + machine formats (branch `export-dialog`, manual Ch. 27): core `native/retro_fmt.h` (`rfm_`: Apple ][ / IIGS / Mac / C=64 convert, write, read, clashes, `.d64` / `.dsk`; `DEV/retro/unit.cpp`), glue `TOOLS/RETRO-FMT` (`RFMT_`, open + `--export`, `RFMT_FILTER` for file dialogs), dialog `GUI/EXPORT-DIALOG` (`EXPD_`, 3980-3989, `Alt+Shift+E`: **a new format goes in `EXPD_formats`**, tiles = the NEW IMAGE `.nip` files, `SYSTEM=` picks the machine), presets `<data>/EXPORT-PRESETS/*.xep`, `--export-preset`, the CLASHES layer, dump `.export`, QA `retro-formats.sh` / `export-dialog.sh` |
| `GUI/LAYER-MARKS.BI` | The marks at the right of a Layers panel row (`LMK_`: `LMK_plan` places them from the right and says where the name ends (`LMK_LEFT`), drops the telling ones first when narrow; `LMK_draw`, `LMK_at%` for clicks + tooltips; pictures `IMAGES/LAYERS/layer-type-*.png` / `layer-icon-*.png` / `layer-blend-*.png`, letters until one exists). **A new mark goes there, not in `LAYERS.BM`.** Dump `LMARK` / `LNAME`, `lm_at ROW WHAT` in dock-lib, QA `layer-marks.sh` |
| `PLANS/SNAPPING-AND-BRUSH-PAINT.md` | Snapping (branch `snapping-bar`): pure `TOOLS/SNAP-FIND` (`SNP_add` / `SNP_near#` / `SNP_near_box#`, `QA/unit/snap-unit.bas`) vs glue `TOOLS/SNAP` (`SNP_`, actions 4000-4009): **ask `SNP_grid%` / `SNP_px%` / `SNP_smart%` / `SNP_char%`, never the raw switch** (ALL SNAPPING), `SNP_angle%` / `SNP_turn%` for the angle keys; objects = `SNP_build` lists while no button is down, a drag asks `SNP_pull_point%` / `SNP_pull_box%`, on release `SNP_mouse` holds B1 one frame longer (`SNP.take`) so the tool lands on the marked point; edit bar section `SNP_bar_add`, dump `SNAP`, QA `snap-objects.sh` / `snap-bar.sh` |
| `.claude/instructions/draw-gui-sdk.md` | DRAW GUI SDK (branch `draw-gui-sdk`, `PLANS/DRAW GUI SDK.md`): the library `includes/QB64_GJ_LIB/UX` (`UX_` / C `uxr_`: HTML + CSS forms converted to RML, drawn by vendored RmlUi 6.3 - fork `grymmjack/RmlUi` tag 6.3 -, `native/build.sh` run by make, no DRAW in it; tests `UX/TEST/run.sh`), the host contract (dry-run asks answered by `UX_host_*`, cached until `UX_host_forget`), DRAW's adapter `GUI/UX-DRAW` (`UXD_`: fonts, theme -> `--ux-*` / `--theme-*`, `DO_` / `DL_` vars, FG / BG, status, sounds, `cmd:` actions), the LAYER PROPERTIES dock panel `GUI/LAYER-PROPS` (`LPP_` / `LPPR_`, `DP_LAYERPROPS` 19, action 2946, cfg `LAYER_PROPS_PANEL`): a code layer's `'$UX:INPUT` form, values `CLAY_VALS` -> `DRAW_<NAME>`, live re-run, `drCd` v2 values, one undo step per gesture, presets `<data>/CODE-LAYERS/PRESETS/<form id>/*.uxp` (DEFAULT first); dump lines `LPP` / `LPPV` / `LPPB` / `LPPP`; the converter / RmlUi layout gotchas. UX INSPECTOR (M6): library `UX-INSPECT` (`UXI_`) + window `GUI/UX-INSPECTOR` (`UXIN_`, Inspect Form 2948 / F12 in CODE EFFECT): elements, styles, a style set live; dump `.uxi`, QA `ux-inspector.sh`. Settings tabs in markup (M7): `ASSETS/UI/settings-<page>.html`, inputs named for cfg keys, `GUI/SETTINGS-UX` (`SETUX_page%` / `SETUX_get$` / `SETUX_put`, the BASIC tab the fallback) - every tab (GENERAL ... CODE, 2026-12-20), only the keys the user changed are pushed, pseudo-keys for lists (TEXTMODE editors, PANELS scales), old tests' box names via `SETUX_qa_alias$`, helpers `QA/settings-ux-lib.sh`; resets = DRAW's factory / theme value (`SETUX_defaults` -> `UX_set_default`), run-time lists by `<!--#OPTIONS KEY-->`; QA dump `SETUXV` / `SETUXH` / `SETTMB` / `SETTAB`, tests `*-settings-markup.sh` |

The `.claude/skills/` directory contains procedural workflows for common tasks (release prep, QA test generation, bug fixing with state diagrams, PDF manual build, image upscaling, mind-map generation, QB64-PE porting/debugging). Each subdirectory has a `SKILL.md` invoked as a slash command.

## Config

User config lives at OS-native paths (migrated 2026-05-02):
- Linux: `~/.config/DRAW/`, `~/.local/share/DRAW/`, `~/.cache/DRAW/`
- macOS / Windows: platform equivalents

`DRAW.cfg.default` ships the factory defaults. Platform-specific overrides: `DRAW.macOS.cfg`, `DRAW.linux.cfg`, `DRAW.windows.cfg`. Priority: `--config` arg > OS-specific cfg > `DRAW.cfg`. On first run with no cfg, DRAW auto-detects display scale, toolbar scale, and viewport size.
