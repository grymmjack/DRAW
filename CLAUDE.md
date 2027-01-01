# CLAUDE.md

For a coding agent (or a person) working on DRAW, an art editor written in **QB64-PE** (QB64 Phoenix Edition): one executable, no runtime dependencies. What sets it apart: it exports artwork as QB64 source code. The version is `APP_VERSION$` in `_COMMON.BI`.

**Read the file of your area in `.claude/instructions/` before you touch it** (table below). What a user sees is described in `docs/MANUAL/` and `SHORTCUTS.md`.

## Build and run

```bash
make                # DRAW.run (Linux/macOS) or DRAW.exe (Windows); make help lists every target
make dev            # without C++ optimization: about twice as fast, not for a release
make run            # build and run; ARGS="..." passes flags
make run-logged     # with full QB64-PE logging (DRAW.log); run-log-bas = basic logging
make clean
make QB64PE=/path/to/qb64pe     # default: ~/git/qb64pe/qb64pe

# By hand: the UX library (a C++ archive DRAW links) first; make does both
includes/QB64_GJ_LIB/UX/native/build.sh     # Windows: QB64PE=<qb64pe folder> (its MinGW)
qb64pe -w -x -o DRAW.run DRAW.BAS
```

- DRAW needs QB64-PE v4.8.0 or later (`_MOUSECURSOR`), a stock one. `make v450` (kept for regression tests) fails on that keyword.
- An interim build shows `X.Y.Z (sha branch)` in the title bar, ABOUT and `--version`: `DEV/build-info.sh` writes `native/build_info_gen.h` (gitignored). HEAD on a `v*` tag, or a plain `qb64pe` compile, gives the bare version.
- `make` fails on: an unused variable, a clash of action ids, a stale `CFG/THEME-PROPS.BM`, DRAW code inside the UX library.

### Command line

`./DRAW.run --help` lists every flag. Often needed: `--config FILE`, `--option KEY=VALUE` (any config key for this run, repeatable, never saved), `--options-list`, `--cfg` / `--dirs` / `--dir-NAME`, `--workspace NAME`, `--new PRESET`, `--export FILE` with `--export-set KEY=VALUE`, `--capture`, `--developer`.

- **A new flag goes in `CLI_flag_args%`** (`CORE/CLI.BM`: 1 = alone, 2 = takes a value). The file-argument loops in `DRAW.BAS` skip by it and `CLI_warn_unknown_flags` names anything else; without it the flag is called unknown and its value is taken for the file.
- **A new flag that writes a file and ends goes in `CLI_no_window%`** (there: `--export*`, `--thumbnail`, `--cycle`, `--action`, `--batch-in`). `$SCREENHIDE` then stays on and QB64-PE never starts its window thread: `_DISPLAY` returns at once, `_SCREENICON` / `_SCREENX` / `_SCREENMOVE` raise errors, `SUB _GL` never runs; only `SHD_run%` shows the window, when a shader needs the card. `DRAW_WINDOW=1` = with the window. Test `cli-no-window.sh`.
- Path queries (`CFG/CLI-QUERY.BI`) and `--help` exit at include time: no window, no multi-instance slot.
- Colored console text is `CORE/CLI.BM` (plain with NO_COLOR, `--no-color` or no tty); `ASSETS/DRAW.ans` is printed above `--help`.

### Without a display

- [Linux] **By hand, run DRAW through `DEV/offdraw.sh ./DRAW.run ...`** (its own Xvfb and a throwaway profile): a GUI launch opens on the desktop of whoever is at the machine, and a bare `--export` reads their settings.
- No display = logs, a console message and exit code 3. [Linux] That includes a `$DISPLAY` whose X server is gone: the guard connects for real (`native/display_probe.h`), because QB64-PE's own "Failed to initialize window" alert cannot be trapped. `DRAW_HEADLESS` set to anything forces that path on any OS.
- **Never let any error surface as a dialog**: trap it, or guard before a call BASIC can't trap. Never kill a display a QA run is still launching on.
- In a command-line run `DRAW_message_box%` and friends open nothing (`DRAW_mb_batch%`): the text goes to the console, a question gets its Escape answer, an error while the file opens ends the run with exit code 1 (test `cli-unreadable-file.sh`).

## QA

About 1100 GUI tests in `QA/tests/`, each run against a fresh DRAW with the pinned `QA/DRAW.qa.cfg`. `QA/draw-qa.sh` is a thin wrapper around the [qa-harness](https://github.com/grymmjack/qa-harness) toolkit (`~/git/qa-harness`, override with `QA_HARNESS`; runner, asserts, drivers and the DRAW adapter live there). How to write tests: `QA/README.md`; notes: `.claude/agent-memory/main/qa-harness-toolkit.md`.

```bash
cd QA
./draw-qa.sh --changed [BASE]    # the tests that ran the changed code (default BASE = HEAD: uncommitted work)
./draw-qa.sh --changed-plan      # which and why, and the changed blocks no test runs (write a test for those)
./draw-qa.sh tests/smoke.sh      # one file; without arguments the whole suite
./draw-qa.sh -j 8 ...            # 8 at once; its 1-15 failures are run again alone (a pass there = flaky under load)
./draw-qa.sh --rerun-passed ...  # ignore the passed-test cache
./draw-qa.sh --onscreen ...      # watch it; the default is offscreen (Xvfb)
./draw-qa.sh --developer ...     # DRAW writes every dispatched action to ./inputs.log
```

- **Run only what a change touches.** `--changed` reads a coverage map (`DEV/qa/qa-map.py`); `DEV/qa/cov-refresh.sh` makes it again (about 1 h 40 min with 8 workers) when `DEV/qa/qa-doctor.sh` says it is due. The doctor also shows a stale binary, leftover processes, known failures that pass now, flaky and slow tests.
- **The harness runs `DRAW.run`** unless `DRAW_BIN` names another: a `make BASENAME=DRAW-qa` build is not what QA tests.
- **Many unrelated tests fail with "regions are identical (action had no effect?)": suspect the harness first.** A click missed its target or a capture framed the wrong pixels. Run `tests/harness-calibration.sh`, which pins the viewport -> screen mapping. Whether DRAW got an input at all: `--developer`, then grep `inputs.log` for `[FIRE] ... action=`.
- Tests look at pixels (`snap_region x y w h label`, `assert_regions_differ` / `_same`) and at dump files. Coordinates are **viewport pixels**. Take them from the dumps or the render constants, not by probing. `PALETTE_H` / `PAL_Y` in the harness are a reservation, not where the chips are.
- **Frame sync:** DRAW runs with `--option QA_SYNC=<file>` (`CORE/QA-SYNC`) and tells the harness when it has settled. **A state that changes on the clock without input must count as not settled: add it to the `QASYNC_note` call in `DRAW.BAS`.** Waits whose message names a clock word (tooltip, hover, play, timer, compile ...) sleep in full, `wait_real` always does; `# QA-SYNC: off` turns it off for a test, `QA_SYNC=0` for a run. The steps of a gesture use `qa_frames N CAP`. The harness holds two presses on one spot 0.4 s apart, or they would be a double-click.
- Test headers: `# QA-OS: linux macos` / `!windows`; `# QA-LAUNCH: self` for a test that starts DRAW itself. **Never relaunch DRAW at a test's end "for the next test"**: every test gets a fresh one.
- [macOS] [Windows] The drivers use the **real desktop**: a run takes over that machine's screen. Start them with `DEV/farm-check.sh qa mac|thinkpad`. Windows pins DISPLAY_SCALE = 2 x content scale (memory `qb64pe-glfw-windows-window-shrink`).
- **Watch:** `./DEV/qa-dash.sh` (`--once` = a snapshot; `--target TITLE PATTERN...`, `--plan PATTERN` = how long it would take). Keep `QA/known-failures.txt` and the target current when running suites.
- **History:** `./DEV/qa-stats.sh` (`new`, `run ID`, `test NAME`, `flaky`, `trend`); `DEV/farm-check.sh stats [HOST]` copies the farm's results in. NEW there is judged against the same OS; the dashboard's NEW for a farm run means "passes on Linux". Answer "how many did we break?" from it, by **tests**: the dashboard's marks count checks, about 16 a test.
- Manual test plans are in `PLANS/TESTS/`. `draw-watch.sh` runs DRAW with an alert when the CPU load is high.

## Architecture

### BI/BM split (mandatory)

- `.BI`: `TYPE`, `CONST`, `DIM SHARED`, `DECLARE`, init calls. Declarations only.
- `.BM`: `SUB` / `FUNCTION` bodies. No declarations.
- Every one starts with `$INCLUDEONCE`.
- `_ALL.BI` and `_ALL.BM` are the include chains (`DRAW.BAS` includes the first at its top, the second at its end); **order matters**. A new module goes in both, in its group.

File-scope directives: `'$DYNAMIC`, `$CONSOLE`, `OPTION _EXPLICIT`, `OPTION _EXPLICITARRAY`.

A subsystem has one `TYPE` and one `DIM SHARED` instance of it (`DIM SHARED TOOL AS TOOL_OBJ`). Globals you will meet everywhere: `SCRN`, `MOUSE`, `CFG`, `THEME`, `CURRENT_TOOL%`, `CURRENT_LAYER%`, `PAINT_COLOR~&`, `PAINT_BG_COLOR~&`, `CANVAS_DIRTY%`, `SCENE_DIRTY%`, `GUI_NEEDS_REDRAW%`, `FRAME_IDLE%`, `HISTORY_saved_this_frame%`.

| Path | Role |
|------|------|
| `CFG/` | Config, themes, bindings, workspaces, command-line queries |
| `CORE/` | Paths, errors + crash report, CLI, sound, images, instances, `PERF` counters, QA sync |
| `GUI/` | Panels, bars, menus, windows, dock, layers, fonts |
| `INPUT/` | Mouse, pen, keyboard, the binding table, file drops, importers (Aseprite, PSD, Lospec, ANSI) |
| `OUTPUT/` | `SCREEN.BM` (`SCREEN_render`), exporters, thumbnails, view modes |
| `TOOLS/` | Drawing tools, `HISTORY` (undo), `DRW` (`.draw` files), animation, TEXTMODE, vector, code layers |
| `AI/`, `EFFECTS/`, `PIXEL-COACH/` | AI generation, the CRT effect, the pixel art analyzer's engine |
| `native/` | C++ headers called through `DECLARE LIBRARY`; the slow or OS-specific work |
| `ASSETS/` | Fonts, icons, palettes, themes (`THEMES/<name>/THEME.CFG`), forms (`UI/`), presets, sounds |
| `includes/QB64_GJ_LIB/` | Shared library (submodule): UX forms, layout, dialogs, colors, readers. Its files are included one by one, not through its leader file |
| `DEV/`, `QA/` | Scripts and generators; tests |
| `PLANS/` | Design notes, not shipped; `PLANS/_/` = finished ones |

### Main loop (`DRAW.BAS`)

```
DO
  first-frame file, dropped files, window resize, _EXIT -> action 212 (asks about unsaved work)
  _KEYHIT, MODIFIERS, LOOP_start (resets HISTORY_saved_this_frame%)
  *_tick of the background work (music, AI, code layers, instances, theme edit, DROP_tick)
  pen poll, MOUSE_input_handler, panel frames, KEYBOARD_input_handler
  INPUT_update_context, INPUT_detect_events, INPUT_dispatch_frame, STICK_input_handler
  idle detection -> FRAME_IDLE%, SCENE_DIRTY%
  IF NOT FRAME_IDLE% THEN MOUSE_late_drain: SCREEN_render
  _LIMIT (FPS_IDLE 60, FPS_CURSOR 60 while hovering, FPS_LIMIT 30 while drawing)
  *_input_handler_loop, LOOP_end
LOOP
```

An idle frame skips `SCREEN_render`. **`_LIMIT` stays after the render**: before it, the pointer lags a frame. **An animation drawn every frame goes after `SkipToPointer:`** in `SCREEN_render`, or it defeats the scene cache (`draw-rendering.md`).

### Coordinates

- `MOUSE.RAW_X/Y`: viewport px, for GUI hit tests. `MOUSE.X/Y`: canvas px after zoom, pan and snapping. `MOUSE.UNSNAPPED_X/Y`: canvas px without snapping (fill, picker).
- Canvas <-> screen is `SCRN.zoom! * PXV_X!` across and `SCRN.zoom! * PXV_Y!` down, never the zoom alone (`draw-rendering.md`, true pixel shape).

### Commands and input

- Every command is an action id through `CMD_execute_action <id>` (`GUI/COMMAND.BM`): registered in `CMD_init`, handled by a `CASE`. Gotcha 17 before you take an id.
- Keys are bindings in one table, `INPUTS_register_all` (`INPUT/INPUT.BM`); the mouse is still `INPUT/MOUSE.BM`'s own. Panels register a region while they render (`REGION_set_bounds`). `--developer` (or `DEVELOPER_MODE=TRUE`) checks the table for conflicts at startup and logs to `inputs.log`. See `input-system.md`.

## Naming conventions

- Types: `UPPER_CASE` or `NAME_OBJ` (`MOUSE_OBJ`, `DRAW_GRID`)
- Constants: `CONST TOOL_BRUSH = 1`, `CONST KEY_ESCAPE& = 27`
- SUBs / FUNCTIONs: `MODULE_action` (`MOUSE_input_handler`, `FILL_flood`, `HISTORY_record_brush`)
- Type suffixes: `%` INTEGER, `&` LONG, `~&` _UNSIGNED LONG (colors), `$` STRING, `!` SINGLE, `#` DOUBLE
- **UI text is UPPERCASE** (Rick, 2026-11-17): every string DRAW draws in its own chrome - panel / dock / window titles, tabs, popup + dropdown menus, Settings, buttons, labels, hints, tooltips, status hints - is caps, never Proper Case. User data keeps its case (file / folder names, paths, layer / font / preset names, typed text, hex values). Uppercase at the **draw site and its width measurement** (`UCASE$`), not in stored strings - QA dumps, `CMD_register` names and tests match the stored text. Shared helpers already do it (`POPUP_MENU_render`, `DIALOG_draw_*` - `DIALOG_draw_label_raw` for user data -, `FPANEL_chip/checkbox/disclosure`, `FPANEL_title_bar`, Settings widgets, tooltips); QB64_GJ_LIB dialogs follow `GJ_UI_UPPER` (set TRUE in `_ALL.BI`; `GJ_UI_MSG$` keeps paths / file names in message bodies).

## Critical gotchas

Real bugs that have shipped. The numbers are quoted elsewhere: never renumber. `draw-project.md` has more of them, with examples.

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
15. **A new document and an opened one reset tool and panel state in two places:** `DRW_load_binary` (open) and `DRW_create_canvas_at_size` (everything new: NEW IMAGE, from the clipboard, from AI). State left over is not only cosmetic: `TRANSFORM` holds a handle to the old layer, and `BEZIER` / `POLY_LINE` / `SPRAY` / `ERASER` each hold a canvas snapshot for undo, so a carried-over shape commits an undo state of a document that is already closed. When you add tool or panel state, add its reset to **both** and compare the two lists: they have drifted apart before.
16. **Custom brush rendering must handle eraser mode.** `CUSTOM_BRUSH_render` uses `_PUTIMAGE` + `_BLEND`, which silently drops transparent pixels. Check `PAL_FG_IS_TRANSPARENT%` and use `_DONTBLEND` + per-pixel `PSET _RGBA32(0,0,0,0)` to match `PAINT_pset_with_symmetry`.
17. **Check before allocating an action ID: `python3 DEV/check-action-ids.py --free 20` lists free runs, and `make` fails on a clash** (constants and ranges resolved; two `CMD_register` names with one id count too). The handler is one long `SELECT CASE action_id%`, BASIC takes the **first** matching `CASE` and QB64-PE does not warn, so a duplicate is silent dead code. It shipped three times: AI actions killed five Image commands, text styles took Palette actions, and a range (`CASE SEAS_ACT_TOGGLE TO ...`) swallowed LAYER PROPERTIES' 2946.
18. **`AND` / `OR` do NOT short-circuit — use `_ANDALSO` / `_ORELSE`.** Both sides are always evaluated, so a guard does not protect what follows it: `IF idx >= 1 AND arr(idx).field THEN` still subscripts `arr` when `idx` is 0. On a 1-based array that raises **ERR 9 "Subscript out of range"**, and because `FatalError` does `RESUME NEXT` the branch may then run *anyway* with the bad index — the `IF` result is unreliable, not merely noisy. Audit with:<br>`grep -rnP '\b(\w+%?)\s*(>=|>|<=|<)\s*[-\w]+\s+AND\b.*\(\s*\1\s*[,)]' --include='*.BM' .`<br>Note the **BAS exporter emits `AND` guards into generated code**, so exported programs inherit the pattern.
19. **`NOT` is bitwise, not logical — use `_NEGATE`.** It only behaves logically on exactly `0`/`-1`: `NOT 0` = `-1`, `NOT -1` = `0`, but **`NOT 1` = `-2`, still truthy**. Any `IF NOT someFunction%` is wrong when that function returns an id, count or handle. This shipped: `TI_process_key%` returns the focused widget's ID, so `IF NOT tiAte%` always passed and ENTER submitted the AI dialog even after the text area consumed it. Related built-ins: `_IIF(cond,a,b)`, `_TRUE`/`_FALSE`, `_LESS`/`_EQUAL`/`_GREATER` (the `SGN`/`_STRCMP` domain). DRAW's own unprefixed `TRUE`/`FALSE` in `_COMMON.BI` are equivalent and fine — do not mass-rename them.
20. **Reserved words rejected as identifiers.** `pos`, `palette`, `screen`, `color`, `scale`, `step`, `timer`, `width`, `height`, `key`, `line`, `point` and friends fail as a variable/parameter/field name with `Name already in use (pos)`. Prefix instead (`atPos`, `srcPalette`). Probe with a 6-line standalone file, not a full build.
21. **`_MEM` errors (300-315) are critical — `ON ERROR` never sees them.** QB64-PE ends the program with a dialog on "Memory region out of range" / "Memory has been freed", so `FatalError`'s `RESUME NEXT` can't save you: check `_MEMEXISTS(m)` before every `_MEMGET`/`_MEMPUT`/`_MEMFREE` on memory whose owner can go away. Related QB64-PE race: a sound read by `_MEMSOUND` keeps a lock that `_SNDCLOSE` has QB64-PE free later on its display thread, and the lock pool has no mutex — racing DRAW's `_MEMIMAGE`/`_FREEIMAGE` it can hand one lock out twice. Close such sounds through `ANIM_SND_close` + `ANIM_SND_let_go` (TOOLS/ANIM-SOUND.BM), which waits for the free. Shipped once: a mod + a WAV on the X-sheet died at ANIM-SOUND.BM:174 (2026-11-09).

22. **No unused variables, ever** (Rick 2026-05-28, again 2026-11-21: "never be satisfied with unused variables"). `make` and the release CI run `DEV/check-unused-vars.sh` on the compile output and fail on any `warning: Unused variable` (make also deletes the binary). A private `qb64pe ... -o DRAW-x.run` build bypasses make - run `DEV/check-unused-vars.sh <its output>` on it too. Fix, never silence: delete the `DIM`; for a parameter, drop it from the signature and every call site; if the name is used only in another OS's `$IF` block, move the `DIM` into that block (the Linux compile cannot see it). Release CI checks the Windows and macOS builds as well.

23. **Read a file with `OPEN f FOR BINARY ACCESS READ`, never bare `FOR BINARY`.** QB64-PE's `FOR BINARY` opens read + write: on a file the user cannot write (root-owned, a read-only drive, a locked file) it fails with ERR 64, the `LOF` after it ERR 52, and fifteen trapped errors end DRAW. `ACCESS READ` does not create a missing file the way bare `FOR BINARY` did, so check `_FILEEXISTS` first where the path is fresh. Shipped: the file dialog's text-art preview hit `/opt/Petmate/snapshot_blob.bin` (test `file-open-readonly.sh`). Audit: `grep -rnE "OPEN .* FOR BINARY AS" --include=*.BM . | grep -v ACCESS` - every hit must write.
24. **[Linux / macOS] `SHELL _DONTWAIT` leaves a `<defunct>` child** - QB64-PE forks, runs `system()` and never waits (libqb `shell.cpp`). `LOOP_end` collects ended children once a second (`gj_reap_children`, `native/proc_alive.h`); keep that call if the loop is restructured, and never `waitpid` a specific child elsewhere without knowing the reaper may have taken it. Test `shell-children-reaped.sh`.

25. **List a folder with `DIRLIST_write` (CORE/DIRLIST), never by SHELLing `dir /b` / `find` / `ls`.** [Windows] each SHELL starts a cmd.exe (a console flashes unless `_HIDE`), and after hours of QA launches cmd.exe could no longer start (0xc0000142 - an Application Error box on thinkpad that failed ~40 tests behind it). `DIRLIST_write dir, "TTF OTF", DIRLIST_NAMES | DIRLIST_DEEP | DIRLIST_DIRS, outFile` writes the same file the SHELL did (sorted, case ignored, LF lines). `_FILES$` follows symlinked folders (`find -type f` did not), so DEEP stops at `DIRLIST_MAX_DEPTH`. Still shells: AI/AI-JOB (sorted by date).

26. **A key press sits in two queues: `INKEY$` and `_KEYHIT`.** Reading one leaves it in the other, so code that reads `INKEY$` (the command palette) and opens something that reads `_KEYHIT` (every dialog) must take the press out first - `CMD_drop_enter`. Shipped: the palette's Enter could close the dialog it opened in its first frame.

27. **A symbol key's code depends on the modifiers.** With Shift it is the character typed (`=` is 43, `-` is 95, `'` is 34), with Ctrl held the plain key (Ctrl+Shift+/ is 47): bind that code in `INPUT_register_key%`. Shipped dead for months: M+Shift+=, M+Shift+-, Ctrl+Shift+/.

28. **Anything that differs from upstream goes in `DEV/UPSTREAM.md`, in the same commit** (Rick, 2026-12-20): a workaround for QB64-PE / GLFW, code that leans on their insides, an edit to a vendored library (RmlUi, libmypaint - through its patch script, never by hand). Say what is wrong, where ours is, the upstream issue and when it can be removed. Before taking a new QB64-PE or library release run `DEV/upstream-check.py --online` (`--qb64pe DIR` for the new source, `--vendor` pulls the libraries again and compares) and follow that file's steps. DRAW must build with a stock QB64-PE tag.

29. **Never use `_MOUSEX` / `_MOUSEY` raw: `MOUSE_px%(_MOUSEX)`.** They are DOUBLE with a fraction ([macOS] half pixels on a Retina screen), and `\` rounds its operands (`511.5 \ 1` = 512), as does storing one in an INTEGER: every other column drew one pixel to the right. Test `mouse-half-pixel.sh` (2026-12-24).

30. **Paste through `UX_clip_text$`, never `_CLIPBOARD$`** [Linux]: QB64-PE's clipboard code can miss the other program's answer, wait 1.0 s and return the text it had before (`clipboard-stale` in `DEV/UPSTREAM.md`). Test `paste-new-text.sh` forces it (2026-12-27).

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
10. Reset its state in `DRW_load_binary` AND `DRW_create_canvas_at_size` (gotcha 15)

## Recording notes — always OS-stamp (automatic)

When recording any durable note, memory, or gotcha about tool / build / runtime /
environment / shell behavior, **automatically tag it with the OS it was observed on**,
detected from the session environment (`Platform` / `OS Version`: `macOS / Darwin …`,
`Linux`, `Windows`). Never ask the user to specify the platform. Lead OS-specific
facts with an OS tag (e.g. `[macOS]`); if confirmed on one OS but untested elsewhere,
say so; group multi-OS facts per OS; leave truly OS-agnostic facts untagged. DRAW is
cross-platform (macOS/Linux/Windows), so this keeps a single note safe to read on any
machine. Same convention is documented in the `grymmjack/qb64pe-mcp-server-bash` repo.

## Instruction files

In `.claude/instructions/`. Each holds the rules, dumps and tests of its area.

**The program as a whole**

| File | Open it for |
|------|-------|
| `draw-project.md` | More gotchas with examples, recipes that fit nowhere else |
| `draw-rendering.md` | `SCREEN_render` step by step, scene cache, layer compositing, cost; sharp zoom, true pixel shape, the selection's outline, painting inside a selection |
| `draw-zorder.md` | What is on top wins the click: tiers, floating windows (`WZ_`), the popup registry. **A new menu or popup goes there** |
| `draw-undo.md` | HISTORY: record kinds, the double-save guard |
| `input-system.md` | The binding table: adding a key, regions, contexts |
| `draw-mouse.md` | The path of a click through `INPUT/MOUSE.BM`, `UI_CHROME_CLICKED%`; a trackpad's two fingers and pinch (`INPUT/TRACKPAD`) |
| `draw-fileformat.md` | `.draw` files (PNG + chunks) and versions, config files |
| `draw-multi-instance.md` | Several DRAWs at once, COPY / PASTE / SEND LAYER. **A fixed file name in the cache is a bug** |
| `draw-sound.md` | Sound slots, music, SF2 MIDI |
| `draw-drag-drop.md` | Files dropped on the window (`INPUT/DROP`) |

**Interface**

| File | Open it for |
|------|-------|
| `draw-ui.md` | Bars, toolbox, menus, tooltips, the drawer, Layers panel rows and their marks (`LMK_`), UX controls inside panels (`PUX_`) |
| `draw-windows.md` | **Every modal window**: text fields, message / question boxes, OPEN / SAVE, colors, pictures with options, effect windows, lists, crash notices. A question's buttons have its own words, never YES / NO |
| `draw-gui-sdk.md` | Forms in HTML + CSS (`UX_`), LAYER PROPERTIES, the Settings pages, the UX inspector |
| `draw-docking.md` | The dock tree, adding a panel, panel scale (`PSURF_`) |
| `draw-layout.md` | The layout solver, where a panel's sizes live |
| `draw-chrome-geometry.md` | Sizes of DRAW's chrome in px |
| `draw-theme-edit.md` | Adding a theme key, one key set per kind of control, `--theme-edit`, the inspector, the user's own colors (`THC_`) |
| `draw-toolbar-editor.md` | Button lists, CUSTOMIZE TOOLBARS |
| `draw-workspaces.md` | Workspaces, screen capture, ANNOTATE, workflow buttons |
| `draw-new-image.md` | File > NEW and its presets |
| `draw-code-mode.md` | The INSPECTOR: what a layer is made of, history as code. **A new layer kind goes in `GUI/INSPECT-VIEWS`** |

**Drawing**

| File | Open it for |
|------|-------|
| `draw-text-tool.md` | The text tool (points to the `fix-text-tool-bug` skill) |
| `draw-tdf-fonts.md` | TheDraw fonts |
| `draw-pen-pressure.md` | Pen Control: tablet pressure, smoothing, speed, mouse pressure |
| `draw-mypaint.md` | MyPaint brushes (libmypaint, vendored: never hand-edit) |
| `draw-retouch.md` | The eight retouch tools |
| `draw-antialiasing.md` | The anti-aliasing switch and PALETTE ONLY. **A new AA setting goes in `AA_set`** |
| `draw-snapping.md` | Snapping to grid, guides and objects: ask `SNP_*`, never the raw switch |
| `draw-color-spaces.md` | OKLab, the 3D color space, gradients, pigment mixing |
| `draw-adv-color-picker.md` | The Advanced Color Picker |
| `draw-swatches.md` | The Swatches panel and its file formats |
| `draw-color-cycling.md` | Palette color cycling |

**Layer kinds and animation**

| File | Open it for |
|------|-------|
| `draw-animation.md` | Frames on the canvas, X-sheet, lightbox, AnimBrush, clip layers, sound track |
| `draw-textmode.md` | TEXTMODE layers (ANSI, ASCII, PETSCII), CONVERT TO, ansimations, takes, gradients, their palette (`TPL_`) |
| `draw-retro-layers.md` | RIP, teletext, sixel, UNICODE text layers, big letters, MODEM PREVIEW |
| `draw-code-layers.md` | Layers drawn by a QB64-PE program, code effects, DRAW STRING layers |
| `draw-vector-layers.md` | Vector layers; Slice, Warp and Transparency tools |
| `draw-layer-3d.md` | 3D layers |
| `draw-shader-layers.md` | Shader layers, live effects on a layer |

**Files in and out**

| File | Open it for |
|------|-------|
| `draw-formats.md` | The EXPORT window, machine formats, Netpbm, thumbnails, pixel shape. For a file the user picked: `SXL_load&` / `NPM_save`, not `_LOADIMAGE` / `_SAVEIMAGE` |
| `draw-export-layers.md` | File > EXPORT LAYERS |
| `draw-quickbasic.md` | BSAVE, GET / PUT, QuickBASIC libraries |
| `draw-walkthrough.md` | Walkthrough recording, player, SAVE VIDEO. **A finished window is shown with `WALK_flip`, never `_DISPLAY`** |

`.claude/skills/` holds step-by-step jobs (release, announcement posts, GitHub issues, QA tests, bug fixing with state diagrams, the PDF manual, porting), run as slash commands.

## Config

- Linux: `~/.config/DRAW/`, `~/.local/share/DRAW/`, `~/.cache/DRAW/`; macOS and Windows: their own places (`./DRAW.run --dirs`).
- `DRAW.cfg.default` is the shipped default and documents every key. Which file is used: `--config`, else `DRAW.linux.cfg` / `DRAW.macOS.cfg` / `DRAW.windows.cfg` if there is one, else `DRAW.cfg`. Without any, DRAW works out display scale, toolbar scale and window size.
