''
' DRAW - DRAW.BAS
' =============================================================================
' Main program. 
'
' @depends ./_ALL.BI
' @depends ./_ALL.BM
' @author Rick Christy <grymmjack@gmail.com>
'

' === Toolchain requirement ====================================================
' DRAW REQUIRES a QB64-PE build with a740g's GLFW work (PR #701): the OS hardware
' cursor (_MOUSECURSOR) is the sole cursor path. It will NOT compile on the default
' v450 compiler (no _MOUSECURSOR). `make` uses the a740g build — see the Makefile.

' === Runtime error trap =======================================================
' An UNHANDLED QB64 runtime error opens a modal dialog and waits for a mouse
' click. That is fine for a human, and fatal for anything automated (headless
' runs, the QA harness, screenshot capture, CI) — the process just hangs with
' no useful output until something kills it.
'
' Armed here, before the include chain, because the first thing that errors is
' almost always a missing asset during startup — i.e. before any window exists.
_DISPLAYORDER _SOFTWARE, _HARDWARE, _HARDWARE1 ' (not _GLRENDER: QB64-PE stops the program for SUB _GL every frame it is in it - TOOLS/SHADER, DEV/UPSTREAM.md)
ON ERROR GOTO FatalError
CONST ERR_MAX = 20                 ' Runtime errors tolerated INTERACTIVELY
DIM SHARED err_seen     AS INTEGER ' Errors trapped so far this session
DIM SHARED screen_shown AS INTEGER ' TRUE once a window is actually on screen
' Literals, not TRUE/FALSE — those CONSTs come from _COMMON.BI, which has not
' been included yet at this point in the file.
err_seen     = 0
screen_shown = 0

'$INCLUDE:'./_ALL.BI'
$RESIZE:ON
IF THM_CLI THEN SYSTEM THM_cli_run% ' --thumbnail IN OUT.png (OUTPUT/THUMBS): the window was never shown

' [macOS] Global cursor fallback (INPUT/cursorpos.h). macOS drops mouseDragged
' events to a window until the app finishes activating after launch, so a drag
' begun in that gap freezes _MOUSEX (every QB64-PE GLFW app hits this — it is a
' platform bug, not DRAW's). CGEventGetLocation still reports the true cursor
' regardless of activation, so MOUSE_drain_update_state falls back to it when the
' _MOUSEINPUT motion stream stalls mid-drag. See PLANS / the drag-collapse notes.
$IF MAC THEN
    DECLARE LIBRARY "INPUT/cursorpos"
        SUB DRAW_global_cursor (BYVAL px AS _OFFSET, BYVAL py AS _OFFSET)
        FUNCTION DRAW_backing_scale#
    END DECLARE
    ' Keep the tool's cursor while the mouse moves (LOOP_start): macOS 26 puts the
    ' arrow back on every move inside a QB64-PE window (native/mac_cursor.h)
    DECLARE LIBRARY "native/mac_cursor"
        FUNCTION gj_mac_cursor_keep& (BYVAL win AS _OFFSET)
    END DECLARE
$END IF

' SCREEN_init (from SCREEN.BI, above) has created the window by now, so from
' this point a human can actually see and dismiss things. Deliberately keyed on
' "is a window up?" rather than a devmode/CLI-flag check — a curated list of
' mode names silently rots as new modes are added, and takes the wrong branch.
screen_shown = TRUE ' (a run that only writes files too: an error in it is reported, not its end - its boxes never open)

' The window was already revealed inside SCREEN_init (it must be shown before the
' _DESKTOPWIDTH auto-detect query; see the _SCREENSHOW there). It starts hidden
' via $SCREENHIDE in _COMMON.BI so console-only CLI ops (--help, --version,
' --options-list, --config-upgrade) never flash a window — they SYSTEM earlier.
'
' Window-visibility-dependent ops, deferred here from SCREEN_init: center the
' final-size window, then apply fullscreen if configured. (_SCREENMOVE raises
' ERR 5 on a hidden window, so it can't run during the early part of SCREEN_init.)
IF CLI_no_window% = 0 THEN _SCREENMOVE _MIDDLE
' Alt+Enter fullscreen behaves like every other QB64-PE app, locked to a single mode:
' _STRETCH with _SMOOTH (antialiased) so upscaled UI text is smooth, not blocky/jagged.
' NOTE: _SQUAREPIXELS and _SMOOTH are MUTUALLY EXCLUSIVE on some displays (confirmed on
' macOS/Retina — the combo returns 0 and fullscreen never engages), so we use _STRETCH,
' which is the mode that supports smoothing. Restricting to ONE mode also keeps Alt+Enter
' a clean 2-state toggle (windowed <-> fullscreen). _ALLOWFULLSCREEN only governs the
' Alt+Enter combo; the View > Fullscreen menu toggles _FULLSCREEN directly and is not
' bound by it. See the DRAW.BAS main loop for the per-frame CFG.FULLSCREEN% sync.
_ALLOWFULLSCREEN _STRETCH, _SMOOTH
IF CFG.FULLSCREEN% <> 0 _ANDALSO CLI_no_window% = 0 THEN _FULLSCREEN _STRETCH, _SMOOTH

' THEME.BI (included above) runs at include-time and resets all THEME.* fields to
' compiled-in defaults, clobbering the values set by THEME_load inside SCREEN_init
' (which runs from SCREEN.BI, before THEME.BI is included in _ALL.BI).
' Re-apply runtime THEME.CFG overrides now that all BI includes are complete.
THEME_load
' --theme-edit: register the theme's properties, snapshot them, set up the inspector
THEMEED_session_start

' Enforce OS-level window size limits now that the window is shown and THEME is loaded
' (min = chrome-safe so controls can't be dragged off-screen; max = configured cap or
' unlimited). HiDPI-aware via _WINDOWSIZELIMIT. Re-applied on any displayScale change.
SCREEN_apply_window_size_limits

' Hide the console window now that we're committed to the GUI editor. $CONSOLE
' (_COMMON.BI) opens a console at process start ONLY so console-only CLI ops
' (--help / --version / --options-list / --config-upgrade) can print and SYSTEM
' before the GUI ever shows; every one of those has already exited by this line, so
' the editor itself never needs the console. On [Windows] that console is a SEPARATE
' visible window that looked to end users like a stray debug window (tester report).
' Keep it only in developer mode (--developer / CFG.DEVELOPER_MODE)
' for live _LOG* output. Guard with "= 0" not "NOT" — NOT is bitwise (gotcha #19), and a
' config-stored DEVELOPER_MODE=1 would make "IF NOT" wrongly keep the console.
IF CFG.DEVELOPER_MODE% = 0 THEN _CONSOLE OFF

$EXEICON:'./ASSETS/ICONS/icon.ico'

' Runtime window / taskbar icon. SCREEN_init already calls _ICON, but that runs while
' the window is still HIDDEN ($SCREENHIDE) and on GLFW an icon set on a hidden window
' does not stick — the WM then falls back to a thumbnail of the window content (the
' splash). Set it again HERE, now that the window is shown (after _SCREENSHOW /
' _SCREENMOVE above), with a valid single-arg call (the PNG's alpha is the mask — do
' NOT pass a second handle). Keep the image alive (do not _FREEIMAGE) so a deferred GLFW
' icon upload still has valid pixels. $EXEICON above is Windows-.exe only (no-op here).
DIM appIcon AS LONG : appIcon& = _LOADIMAGE("ASSETS/ICONS/icon-512.png", 32)
IF appIcon& < -1 THEN _ICON appIcon&

' === Splash screen — show ASAP with fade-in while rest of startup loads ===
DIM splashImg     AS LONG, splashStart AS DOUBLE
DIM splashAlpha   AS INTEGER
DIM splashBg      AS _UNSIGNED LONG
' Splash is gated on CFG.SPLASH_ENABLED% (Settings > General > Startup Defaults).
' When disabled, splashImg& stays 0 so the fade-in/hold/fade-out blocks below
' (all guarded by `splashImg& < -1`) are skipped entirely — no side effects.
' The splash is laid out and drawn by SPLASH_draw (OUTPUT/SCREEN.BM) every frame: it
' follows a window the OS has already resized (opened maximized), so it stays centred.
splashImg& = 0
DIM splashArgI AS INTEGER, splashSkip AS INTEGER
FOR splashArgI = 1 TO _COMMANDCOUNT
    IF LCASE$(_TRIM$(COMMAND$(splashArgI))) = "--capture" THEN splashSkip = -1
NEXT splashArgI
' --export-qb64 <path>: batch/CI export. Capture the target path here; the export
' itself runs on the first frame (below), AFTER any command-line document has
' loaded, then the process exits. Unlike --dump-shortcuts / --load-preset we do
' NOT SYSTEM here — the doc must load first.
DIM exportQb64I AS INTEGER
FOR exportQb64I% = 1 TO _COMMANDCOUNT
    IF LCASE$(_TRIM$(COMMAND$(exportQb64I%))) = "--export-qb64" AND exportQb64I% < _COMMANDCOUNT THEN
        BATCH_EXPORT_QB64_PATH$ = _TRIM$(COMMAND$(exportQb64I% + 1))
    END IF
NEXT exportQb64I%

BATCH_parse_args                      ' --export / --export-anim / --cycle (run on the first frame).
TTXL_parse_args                       ' --teletext FILE (its pages as layers, once the document is up)
IGSL_parse_args                       ' --igs FILE (an IGS layer, once the document is up)
SHD_parse_args                        ' --shader / --effect NAME, --shader-set / --effect-set KEY=VALUE (TOOLS/SHADER, TOOLS/LAYER-FX)
L3D_parse_args                        ' --model FILE, --3d-set KEY=VALUE (a 3D layer: TOOLS/LAYER-3D)
RIPL_parse_args                       ' --rip FILE (a RIP layer, once the document is up)
VECX_parse_args                       ' --vector-svg FILE (a vector layer, once the document is up)
DSTRX_parse_args                      ' --draw-string / --draw-string-set (layers once the document is up)
' Read HERE, before the splash: read further down, the check below never saw an export
' No splash for batch work (--export, --cycle, actions ... exit when done), nor with
' DRAW_NO_SPLASH=1 / DRAW_HEADLESS set: QA sets DRAW_NO_SPLASH for every DRAW a test
' starts itself - those runs use a scratch config, splash on, and on the mac and
' Windows (real desktops) it showed over the screen (2026-12-16).
IF BATCH_pending% _ORELSE LEN(BATCH_EXPORT_QB64_PATH$) > 0 _ORELSE ENVIRON$("DRAW_NO_SPLASH") = "1" _ORELSE LEN(ENVIRON$("DRAW_HEADLESS")) > 0 THEN splashSkip = -1
' A crash in a QA / headless run ends DRAW with a backtrace on stderr instead of the OS
' crash box, which stayed over the next run's canvas on the Mac (native/crash_exit.h)
IF ENVIRON$("DRAW_CRASH_EXIT") = "1" _ORELSE LEN(ENVIRON$("DRAW_HEADLESS")) > 0 THEN gj_crash_exit_install
IF CFG.SPLASH_ENABLED% AND NOT splashSkip THEN splashImg& = _LOADIMAGE(THEME_assets$ + "/splash.png", 32)
IF splashImg& < -1 THEN
    _LOGINFO "Splash: shown"
    splashBg~& = THEME.SPLASH_BG_COLOR~&
    ' Fade in over ~0.4 seconds
    splashStart# = TIMER(.001)
    DO
        splashAlpha% = INT((TIMER(.001) - splashStart#) / 0.4 * 255)
        IF splashAlpha% > 255 THEN splashAlpha% = 255
        SPLASH_draw splashImg&, _RGBA32(_RED32(splashBg~&), _GREEN32(splashBg~&), _BLUE32(splashBg~&), 255 - splashAlpha%)
        _LIMIT 60
    LOOP UNTIL splashAlpha% >= 255
    splashStart# = TIMER(.001) ' reset: hold starts after fade-in completes
END IF

' Parse command line arguments (just store filename, load after first frame)
' --config / -c args are already consumed by CONFIG.BI inline code
DIM cmdArg$

$IF MAC THEN
    ' macOS .app bundle: Finder passes file path via DRAW_OPEN_FILE env var
    ' (set by the launcher script in the .app bundle, since macOS uses Apple
    ' Events for file association opens, not command-line arguments)
    cmdArg$ = _TRIM$(ENVIRON$("DRAW_OPEN_FILE"))
    IF cmdArg$ = "" THEN
        ' Fallback: check COMMAND$ for direct terminal launch
        ' The first argument that is no flag and no flag's value is the file
        DIM macArgIdx%, macArgN%
        macArgIdx% = 1
        DO WHILE macArgIdx% <= _COMMANDCOUNT
            DIM macArgVal$
            macArgVal$ = _TRIM$(COMMAND$(macArgIdx%))
            macArgN% = CLI_flag_args%(macArgIdx%) ' (CORE/CLI.BM: every flag DRAW reads, and its value)
            IF macArgN% > 0 THEN
                macArgIdx% = macArgIdx% + macArgN%
            ELSEIF LEFT$(macArgVal$, 1) = "-" THEN
                macArgIdx% = macArgIdx% + 1 ' BUG-53: an unknown flag - skip it, don't treat it as the file (CLI_warn_unknown_flags names it)
            ELSE
                cmdArg$ = macArgVal$
                EXIT DO
            END IF
        LOOP
    END IF
$ELSE
    ' The first argument that is no flag and no flag's value is the file
    DIM argIdx%, argN%
    argIdx% = 1
    DO WHILE argIdx% <= _COMMANDCOUNT
        DIM argVal$
        argVal$ = _TRIM$(COMMAND$(argIdx%))
        argN% = CLI_flag_args%(argIdx%) ' (CORE/CLI.BM: every flag DRAW reads, and its value)
        IF argN% > 0 THEN
            argIdx% = argIdx% + argN% ' (a flag's value - a path, a name - is never the file)
        ELSEIF LEFT$(argVal$, 1) = "-" THEN
            argIdx% = argIdx% + 1 ' BUG-53: an unknown flag - skip it, don't treat it as the file (CLI_warn_unknown_flags names it)
        ELSE
            cmdArg$ = argVal$
            EXIT DO
        END IF
    LOOP
$END IF
CLI_warn_unknown_flags ' (a typo'd flag used to do nothing without a word)

' ESC no longer exits the program - use File > Quit or OS close button

IF cmdArg$ <> "" THEN
    ' Remove surrounding quotes if present
    IF LEFT$(cmdArg$, 1) = CHR$(34) AND RIGHT$(cmdArg$, 1) = CHR$(34) THEN
        cmdArg$ = MID$(cmdArg$, 2, LEN(cmdArg$) - 2)
    END IF
    ' Store for deferred loading
    IF _FILEEXISTS(cmdArg$) THEN
        CMDLINE_PENDING_FILE$ = cmdArg$
    END IF
END IF

' --palette <file.gpl>: load an external GIMP palette into the palette strip.
' Deferred like the document (applied in the main loop AFTER it loads) so a
' .draw's embedded palette cannot override the one asked for explicitly.
DIM paletteArgI AS INTEGER
FOR paletteArgI% = 1 TO _COMMANDCOUNT - 1
    IF LCASE$(_TRIM$(COMMAND$(paletteArgI%))) = "--palette" THEN
        CMDLINE_PENDING_PALETTE$ = _TRIM$(COMMAND$(paletteArgI% + 1))
        IF LEFT$(CMDLINE_PENDING_PALETTE$, 1) = CHR$(34) AND RIGHT$(CMDLINE_PENDING_PALETTE$, 1) = CHR$(34) THEN
            CMDLINE_PENDING_PALETTE$ = MID$(CMDLINE_PENDING_PALETTE$, 2, LEN(CMDLINE_PENDING_PALETTE$) - 2)
        END IF
        EXIT FOR
    END IF
NEXT paletteArgI%

' Migrate old portable files to OS-native directories (shows dialog)
' Must be after SCREEN_init/THEME_load (needs GUI) but before CONFIG_apply
PATHS_migrate

' Apply config startup defaults (tool, brush size, directories)
' Must be called after all modules are initialized via includes
CONFIG_apply_startup_defaults
CRASH_init                            ' Sync crash capture with CFG.CRASH_LOGS_ENABLED (Help menu toggle)
' HISTORY_init sets HISTORY.maxRecords%. Without it the field is 0, so the
' capacity guard in HISTORY_begin_record% (count >= maxRecords) is true on the
' very first record and every record is silently declined — undo does nothing
' at all. It was accidentally appended to the comment above in 59529c6.
HISTORY_init
FILE_BAS_wip_reset

' Pre-load all cursor PNGs (must be after THEME.BI sets filenames and
' SCREEN_init calls CONFIG_load so CFG.THEME$ is available)
CURSOR_load_all

' Pre-load layer panel icons from theme directory
LAYER_PANEL_load_icons

' Set initial window title
TITLE_update

_ACCEPTFILEDROP

' Seed RNG once at startup so music shuffle and any other RND calls are truly random
RANDOMIZE TIMER

' Enable OS-exit trapping — prevents X button / CTRL+BREAK from bypassing cleanup.
' The first call to _EXIT starts monitoring; any non-zero return means an exit was requested.
DIM osExitTrap AS INTEGER
osExitTrap% = _EXIT                   ' Discard initial value; monitoring now active

' Initialise sound system (loads handles, applies volume; respects CFG.SOUNDS_ENABLED)
SOUND_init
SOUND_play SND_NEW_FILE               ' Startup chime (silent when sounds are disabled)
MUSIC_init                            ' Initialise background music (plays if CFG.MUSIC_ENABLED)
IMAGE_ADJ_init                        ' Initialise image adjustment library (IMGADJ)
COLORMIXER_init                       ' Initialise non-modal color mixer panel
ADVCP_init                            ' Initialise advanced color picker panel (hue ring + SV triangle)
CS3D_init                             ' Initialise 3D color space panel (OKLab / CIELAB / XYZ / RGB gamut)
PENP_init                             ' Initialise Pen Control panel (View > Pen Control)
ANIMP_init                            ' Initialise Animation panel (View / ANIM > Animation Panel)
SWP_init                              ' Initialise Swatches panel (View > Swatches)
TBED_init                             ' Customize Toolbars window (View > Customize Toolbars)
BROWSER_init                          ' Initialise floating browser panel scaffold
SMART_SHAPES_init                     ' Register Smart Shapes flyout sub-tools
INPUTS_init                           ' Initialise input dispatch system + audit (DEV_MODE -> inputs.log)

' --dump-shortcuts: emit the input registry as markdown binding tables, then exit.
' Runs here (after INPUTS_init populates the registry). Console-only; use
' DRAW_HEADLESS=1 to avoid the window. (Augment generator for SHORTCUTS.md.)
DIM dumpShortcutsI AS INTEGER
FOR dumpShortcutsI% = 1 TO _COMMANDCOUNT
    IF LCASE$(_TRIM$(COMMAND$(dumpShortcutsI%))) = "--dump-shortcuts" THEN
        SHORTCUTS_dump
        SYSTEM
    END IF
NEXT dumpShortcutsI%

' --export-controls [dir]: write CONTROLS.md + CONTROLS.html (+ CONTROLS.pdf if pandoc
' is present) from the LIVE registry — so user overrides (DRAW.bindings, applied in
' INPUTS_init) are reflected — then exit. Console-only; DRAW_HEADLESS=1 avoids the window.
DIM exportCtrlI AS INTEGER, exportCtrlDir AS STRING, exportCtrlN AS INTEGER
FOR exportCtrlI% = 1 TO _COMMANDCOUNT
    IF LCASE$(_TRIM$(COMMAND$(exportCtrlI%))) = "--export-controls" THEN
        exportCtrlDir$ = ""
        IF exportCtrlI% < _COMMANDCOUNT THEN
            IF LEFT$(_TRIM$(COMMAND$(exportCtrlI% + 1)), 2) <> "--" THEN exportCtrlDir$ = _TRIM$(COMMAND$(exportCtrlI% + 1))
        END IF
        exportCtrlN% = SHORTCUTS_export_controls%(exportCtrlDir$)
        _LOGINFO "CONTROLS export: " + _TRIM$(STR$(exportCtrlN%)) + " file(s) written (CONTROLS.md, CONTROLS.html)"
        _LOGINFO "CONTROLS export: for PDF, open CONTROLS.html in a browser and Print -> Save as PDF"
        SYSTEM
    END IF
NEXT exportCtrlI%

' --load-preset <name>: apply a shipped keymap preset (writes DRAW.bindings), then exit.
DIM loadPresetI AS INTEGER
FOR loadPresetI% = 1 TO _COMMANDCOUNT
    IF LCASE$(_TRIM$(COMMAND$(loadPresetI%))) = "--load-preset" AND loadPresetI% < _COMMANDCOUNT THEN
        BINDINGS_load_preset _TRIM$(COMMAND$(loadPresetI% + 1))
        SYSTEM
    END IF
NEXT loadPresetI%

GAMEPAD_init                          ' Initialise gamepad subsystem (stub — mouse emulation)

' Main Loop
DIM k                       AS LONG
DIM exitConfirmed           AS INTEGER
DIM prevShiftHeld           AS INTEGER, prevCtrlHeld AS INTEGER, prevAltHeld AS INTEGER
DIM prevMouseOverCanvas     AS INTEGER
DIM ebPrevCanUndo           AS INTEGER, ebPrevCanRedo AS INTEGER
DIM ebPrevHasClip           AS INTEGER, ebPrevHasSel AS INTEGER
DIM resizeWatchLastW        AS LONG, resizeWatchLastH AS LONG
DIM resizeWatchSettleFrames AS INTEGER
DIM resizeLastEventTime     AS DOUBLE ' TIMER(.001) of the most recent _RESIZE — drives the time-based settle
DIM resizePendingW          AS LONG, resizePendingH AS LONG
DIM resizePending           AS INTEGER
exitConfirmed%           = FALSE
prevShiftHeld%           = MODIFIERS.shift%
prevCtrlHeld%            = MODIFIERS.ctrl%
prevAltHeld%             = MODIFIERS.alt%
prevMouseOverCanvas%     = FALSE
ebPrevCanUndo%           = FALSE
ebPrevCanRedo%           = FALSE
ebPrevHasClip%           = FALSE
ebPrevHasSel%            = FALSE
resizeWatchLastW&        = _WIDTH(0)
resizeWatchLastH&        = _HEIGHT(0)
resizeWatchSettleFrames% = 0
resizeLastEventTime#     = 0
resizePendingW&          = 0
resizePendingH&          = 0
resizePending%           = FALSE

' === Dismiss splash screen with fade-out (after configurable hold) ===
IF splashImg& < -1 THEN
    DIM splashWinBg    AS _UNSIGNED LONG
    splashWinBg~& = THEME.WINDOW_BG_COLOR~&
    ' Wait for configured hold time since fade-in completed (redrawn: the window may still resize)
    DO WHILE TIMER(.001) - splashStart# < THEME.SPLASH_HOLD_TIME!
        SPLASH_draw splashImg&, 0
        _LIMIT 60
    LOOP
    ' Fade out over ~0.4 seconds toward WINDOW_BG_COLOR
    DIM splashFadeOut  AS DOUBLE
    splashFadeOut# = TIMER(.001)
    DO
        splashAlpha% = INT((TIMER(.001) - splashFadeOut#) / 0.4 * 255)
        IF splashAlpha% > 255 THEN splashAlpha% = 255
        SPLASH_draw splashImg&, _RGBA32(_RED32(splashWinBg~&), _GREEN32(splashWinBg~&), _BLUE32(splashWinBg~&), splashAlpha%)
        _LIMIT 60
    LOOP UNTIL splashAlpha% >= 255
    SPLASH_draw 0, 0 ' frees its version font
    _FREEIMAGE splashImg&
END IF

' Dev: --kit-screenshots <dir> renders the KIT export/install dialogs to PNGs and exits.
DIM kitShotDir AS STRING                                  : kitShotDir$ = KIT_get_screenshot_arg$
IF kitShotDir$ <> "" THEN KIT_dev_screenshots kitShotDir$ : SYSTEM

' Dev: --main-shot <file> renders one main-editor frame (current theme) to a PNG and exits.
DIM mainShotFile AS STRING : mainShotFile$ = KIT_get_flag_arg$("--main-shot")
IF mainShotFile$ <> "" THEN
    DIM msFrame AS INTEGER
    FOR msFrame% = 1 TO 8
        SCENE_DIRTY% = TRUE: FRAME_IDLE% = FALSE: GUI_NEEDS_REDRAW% = TRUE
        SCREEN_render
    NEXT
    _SAVEIMAGE mainShotFile$, 0
    SYSTEM
END IF

' Dev: --theme-switch-shot <base> <toTheme> renders the current theme to
' <base>-before.png, live-switches to <toTheme> via THEME_reload_all, renders
' <base>-after.png, and exits. Verifies the no-restart theme switch.
DIM tsBase AS STRING : tsBase$ = KIT_get_flag_arg$("--theme-switch-shot")
IF tsBase$ <> "" THEN
    DIM tsTo AS STRING, tsF AS INTEGER
    tsTo$ = KIT_get_flag_arg$("--theme-to") : IF tsTo$ = "" THEN tsTo$ = "DARK"
    FOR tsF% = 1 TO 8                       : SCENE_DIRTY% = TRUE : FRAME_IDLE% = FALSE : GUI_NEEDS_REDRAW% = TRUE : SCREEN_render : NEXT
    _SAVEIMAGE tsBase$ + "-before.png", 0
    CFG.THEME = tsTo$
    THEME_reload_all
    FOR tsF% = 1 TO 12: SCENE_DIRTY% = TRUE: FRAME_IDLE% = FALSE: GUI_NEEDS_REDRAW% = TRUE: SCREEN_render: NEXT
    _SAVEIMAGE tsBase$ + "-after.png", 0
    SYSTEM
END IF

' Dev: --kit-export <zip> writes a sample kit (1 of every asset type) and exits.
DIM kitExportZip AS STRING                               : kitExportZip$ = KIT_get_flag_arg$("--kit-export")
IF kitExportZip$ <> "" THEN KIT_dev_export kitExportZip$ : SYSTEM

' Dev: --kit-install <zip> installs a kit non-interactively (all types, skip conflicts) and exits.
DIM kitInstallZip AS STRING : kitInstallZip$ = KIT_get_flag_arg$("--kit-install")
IF kitInstallZip$ <> "" THEN
    DIM kiMf AS KIT_MANIFEST, kiN AS INTEGER
    IF KIT_load_kit_manifest%(kitInstallZip$, kiMf) THEN
        KIT_INSTALL_PATH$ = kitInstallZip$
        KIT_install_scan kitInstallZip$
        FOR kiN% = 0 TO KIT_ITEM_COUNT% - 1: KIT_ITEM_WHAT(kiN%) = KIT_DO_SKIP: NEXT kiN%
        kiN% = KIT_install_apply%
        IF kiN% >= 0 THEN _LOGINFO "kit-install: done," + STR$(kiN%) + " installed" ELSE _LOGINFO "kit-install: FAILED"
    ELSE
        _LOGINFO "kit-install: invalid kit " + kitInstallZip$
    END IF
    SYSTEM
END IF

' === Render benchmark mode (--bench-render [layerCount]) — dev tool, GLFW builds ===
' Deterministically measures the render cost of a canvas mouse-move with/without
' the hardware-cursor cached-skip, in-process (no flaky GUI automation).
DIM benchLayers AS INTEGER, bi AS INTEGER
benchLayers% = 0
FOR bi% = 1 TO _COMMANDCOUNT
    IF COMMAND$(bi%) = "--bench-render" THEN
        benchLayers% = 20
        IF bi% < _COMMANDCOUNT THEN
            IF VAL(COMMAND$(bi% + 1)) > 0 THEN benchLayers% = VAL(COMMAND$(bi% + 1))
        END IF
    END IF
NEXT bi%
IF benchLayers% > 0 THEN BENCH_render_run benchLayers%

' Pen tablet pressure (INPUT/PEN, QB64_GJ_LIB PRESSURE_DEVICE). Needs the window.
PEN_init

' The dock tree (GUI/DOCK): DRAW.cfg's arrangement, else the default tree
IF LEN(CFG_DOCK_SPEC) THEN DOCK_load_snapshot CFG_DOCK_SPEC ELSE DOCK_build_default
_LOGINFO "DOCK: tree" + CHR$(10) + DOCK_describe$
' Reopen in the remembered workspace (CFG.WORKSPACE) - an overlay, GUI/WORKSPACE-APPLY.
WS_startup
' DRAW --capture: grab the screen once the window is up (GUI/CAPTURE).
CAP_startup

DO
    ' Deferred command line file loading (after first frame when everything is initialized).
    ' Acts exactly like File -> Open: direct load, NO interactive placement.
    ' Interactive placement is reserved for File -> Import Image only.
    IF CMDLINE_FIRST_FRAME% AND CMDLINE_PENDING_FILE$ <> "" THEN
        CMDLINE_FIRST_FRAME% = FALSE
        IF WALK_took%(CMDLINE_PENDING_FILE$) THEN
            ' a walkthrough: played over the empty document (TOOLS/WALK)
        ELSEIF ANIM_SEQ_CLI _ANDALSO ANIM_SEQ_import%(CMDLINE_PENDING_FILE$) THEN
            ' --sequence: name_0001.png and its numbered siblings as frames (Animation 5.4), untitled
            SOUND_play SND_NEW_FILE
        ELSEIF FILE_ASE_is_aseprite_file%(CMDLINE_PENDING_FILE$) THEN
            FILE_ASE_load CMDLINE_PENDING_FILE$
            SOUND_play SND_NEW_FILE
            RECENT_add_file CMDLINE_PENDING_FILE$
        ELSEIF FILE_PSD_is_psd_file%(CMDLINE_PENDING_FILE$) THEN
            FILE_PSD_load CMDLINE_PENDING_FILE$
            SOUND_play SND_NEW_FILE
            RECENT_add_file CMDLINE_PENDING_FILE$
        ELSEIF CODEL_is_code_name%(CMDLINE_PENDING_FILE$) THEN
            ' a .DRAW.BAS -> a new document holding it as a code layer (TOOLS/CODE-LAYER-RUN);
            ' the document is untitled: saving must never write over the program
            IF CLAY_open_document%(CMDLINE_PENDING_FILE$) THEN SOUND_play SND_NEW_FILE
        ELSEIF TM_is_text_art%(CMDLINE_PENDING_FILE$) THEN
            ' text art (ANSI family, binary text, .txt) -> a TEXTMODE layer in a new document (R4-44)
            IF TM_open_document%(CMDLINE_PENDING_FILE$) THEN
                SOUND_play SND_NEW_FILE
                RECENT_add_file CMDLINE_PENDING_FILE$
                SAVE_set_document_file CMDLINE_PENDING_FILE$
            END IF
        ELSE
            ' .draw projects and raster images both go through DRW_load (direct load).
            DRW_load CMDLINE_PENDING_FILE$
            SOUND_play SND_NEW_FILE
            RECENT_add_file CMDLINE_PENDING_FILE$
            ' art.png saves back into art.png; art.gif per SAVE_DRAW_SIDECAR
            SAVE_set_document_file CMDLINE_PENDING_FILE$
        END IF
        CANVAS_DIRTY%         = FALSE
        CMDLINE_PENDING_FILE$ = ""                                        ' Clear after loading
        CLI_HAS_DOC = TRUE
        WS_startup_doc ' left in TEXTMODE and this file has a TEXTMODE layer: back to it
    ELSEIF CMDLINE_FIRST_FRAME% THEN
        CMDLINE_FIRST_FRAME% = FALSE
        ' No file given: File > New's NEW IMAGE dialog (its SHOW ON STARTUP box,
        ' Rick 2026-12-07) - not for a batch run, a screen capture or Theme Edit
        ' --new / --new-set / --textmode (TXC): that document, no dialog
        IF NEWIMG_cli_start% = 0 THEN
            IF NEWIMG_on_startup% THEN DRW_new_canvas
        ELSE
            CLI_HAS_DOC = TRUE
        END IF
    END IF
    ' --palette: after the document, so it wins over any embedded palette.
    ' Runs once — the pending path is cleared whether or not the load succeeds.
    IF CMDLINE_PENDING_PALETTE$ <> "" THEN
        DIM cmdPalLoaded AS INTEGER
        cmdPalLoaded% = PALETTE_LOADER_load_external%(CMDLINE_PENDING_PALETTE$)
        CMDLINE_PENDING_PALETTE$ = ""
        GUI_NEEDS_REDRAW% = TRUE : SCENE_DIRTY% = TRUE
    END IF
    ' --draw-string: its layers, on the document (and in its palette) - TOOLS/DRAW-STR-RUN
    IF LEN(DSTRX_CLI_SRC) _ORELSE LEN(DSTRX_CLI_IMP) _ORELSE DSTRX_CLI_TRACE _ORELSE DSTRX_CLI_TM _ORELSE LEN(DSTRX_CLI_SVG) THEN DSTRX_cli_apply
    IF LEN(TTXL_CLI) THEN TTXL_cli_apply ' --teletext (TOOLS/TELETEXT-LAYER)
    IF LEN(IGSL_CLI) THEN IGSL_cli_apply ' --igs (TOOLS/IGS-LAYER)
    IF LEN(SHD_CLI) THEN SHD_cli_apply ' --shader / --effect (TOOLS/SHADER)
    IF LEN(L3D_CLI) THEN L3D_cli_apply ' --model (TOOLS/LAYER-3D)
    IF LEN(RIPL_CLI) THEN RIPL_cli_apply ' --rip (TOOLS/RIP-LAYER)
    IF LEN(VECX_CLI_SVG) THEN VECX_cli_apply ' --vector-svg (TOOLS/VECTOR-RUN)
    IF LEN(SHD_CLI_LATE) THEN SWAP SHD_CLI, SHD_CLI_LATE: SHD_cli_apply ' (the shaders + effects named after one of those three)

    ' --export-qb64 <path>: the command-line document (if any) has loaded by now.
    ' Export a standalone QB64 project to <path> and exit — no dialog, no alert
    ' (suppressed in FILE_QB64_export while BATCH_EXPORT_QB64_PATH$ is set).
    IF BATCH_EXPORT_QB64_PATH$ <> "" THEN
        FILE_QB64_export BATCH_EXPORT_QB64_PATH$
        _LOGINFO "batch QB64 export written to: " + BATCH_EXPORT_QB64_PATH$
        SYSTEM
    END IF

    ' --cycle / --export / --export-anim (OUTPUT/BATCH.BM): same timing as above.
    IF BATCH_pending% THEN
        CLAY_finish_all ' (code layers render before anything is written: TOOLS/CODE-LAYER-RUN)
        LFX_report ' (live effects that could not be made: TOOLS/LAYER-FX)
        DIM batchCode AS INTEGER
        batchCode% = BATCH_run%
        SYSTEM batchCode%
    END IF

    IF _TOTALDROPPEDFILES THEN
        DIM dropFile$
        dropFile$ = _DROPPEDFILE$(1)
        _FINISHDROP
        ' Queue for deferred, target-aware dispatch (canvas / layer panel / brush bin /
        ' menu bar) in INPUT/DROP.BM — dispatched by DROP_tick a couple of frames later,
        ' once the cursor position is known (GLFW does not report it during the OS drag).
        ' Only file #1 is consumed (multi-file drops discard the rest).
        DROP_queue_dropped_file dropFile$
    END IF
    DROP_qa_poll ' QA: a stand-in OS drop (only with DOCK_DUMP set)

    ' OS-initiated window resize (maximize, free drag, etc.).
    '
    ' DEFERRED SNAP (GLFW): during a live drag the user is setting the window size
    ' every frame. Re-issuing SCREEN _NEWIMAGE on each _RESIZE (the old SDL2-era
    ' behaviour) fights the in-progress GLFW drag — the window jumps / snaps back /
    ' won't follow the cursor. So while _RESIZE keeps firing we only remember the
    ' latest target size and let QB64 stretch the current frame to the window
    ' (live but soft). Once the drag settles (no _RESIZE for a few frames) we snap
    ' ONCE to the nearest integer scale for a pixel-perfect result.
    ' While fullscreen the OS magnifies a FIXED logical viewport with square pixels;
    ' the logical canvas size never changes. Any _RESIZE that arrives refers to the
    ' physical window, so snapping the logical viewport to it (below) would wreck the
    ' layout. Drop any pending snap and consume _RESIZE so a stale flag can't fire on
    ' the frame we drop back to windowed. (fsWin% read via assignment = the function.)
    DIM fsWin AS INTEGER : fsWin% = _FULLSCREEN
    IF fsWin% <> 0 THEN
        resizePending% = FALSE
        IF _RESIZE THEN INVALIDATE_scene
    ELSEIF _RESIZE THEN
        ' Absorb the echo from our OWN SCREEN _NEWIMAGE only when its dimensions match
        ' what we set (dimension-matched, not a blind counter) — so a genuine user resize
        ' arriving mid-echo-window is never swallowed. This is what makes restore-from-
        ' maximized redraw on [Windows], where the maximize's own echo never fires and a
        ' blind counter would eat the restore event instead. See SCREEN.BI.
        IF SCREEN_DEFERRED_RESIZE% > 0 AND _ResizeWidth = SCREEN_DEFERRED_W& AND _ResizeHeight = SCREEN_DEFERRED_H& THEN
            SCREEN_DEFERRED_RESIZE% = 0        ' our echo — consumed, stop watching
        ELSE
            ' User drag/maximize/restore in progress: record target, repaint stretched, defer snap.
            resizePendingW&      = _ResizeWidth
            resizePendingH&      = _ResizeHeight
            resizePending%       = TRUE
            resizeLastEventTime# = TIMER(.001) ' reset the quiet-period clock on every _RESIZE
            INVALIDATE_scene
        END IF
    ELSEIF resizePending% THEN
        ' TIME-BASED SETTLE: snap once _RESIZE has been quiet for RESIZE_SETTLE_SECS.
        ' Frame-independent (a frame-count settle drags out at low FPS_LIMIT and gives
        ' a different feel per config). While resizePending% the loop is forced active
        ' AND sampled at 60 FPS (see idle detection + the _LIMIT block), so an 80ms
        ' quiet period is detected within ~16ms — snappy, yet 80ms is longer than the
        ' gap between _RESIZE events during any real drag (>=15Hz -> <=66ms), so it
        ' won't snap mid-drag. Negative delta = TIMER midnight wrap -> treat as settled.
        DIM resizeQuiet AS DOUBLE : resizeQuiet# = TIMER(.001) - resizeLastEventTime#
        IF resizeQuiet# < 0 OR resizeQuiet# >= RESIZE_SETTLE_SECS! THEN
            resizePending% = FALSE
            _LOGINFO "Resize (deferred snap): window " + _TRIM$(STR$(resizePendingW&)) + "x" + _TRIM$(STR$(resizePendingH&)) + " scale " + _TRIM$(STR$(SCRN.displayScale%)) + "x"
            SCREEN_snap_window_to_scale resizePendingW&, resizePendingH&
            INVALIDATE_scene
        END IF
    END IF

    ' Expire the echo watch each frame so a self-resize whose echo never arrives
    ' (e.g. [Windows] SCREEN _NEWIMAGE on a maximized window is a no-op) cannot leave a
    ' stuck counter that swallows the next genuine resize.
    IF SCREEN_DEFERRED_RESIZE% > 0 THEN SCREEN_DEFERRED_RESIZE% = SCREEN_DEFERRED_RESIZE% - 1

    ' Keep CFG.FULLSCREEN% in step with the LIVE window state. The user can toggle
    ' fullscreen two ways: the View > Fullscreen menu (routes through CMD 453) OR the
    ' native Alt+Enter combo, which QB64-PE handles internally and never surfaces as a
    ' key event. Polling _FULLSCREEN() every frame is the only way to notice the
    ' Alt+Enter path, so this is the single source of truth: it refreshes the menu
    ' checkmark and persists the choice across launches. fsLive% assigns the FUNCTION.
    DIM fsLive AS INTEGER : fsLive% = _FULLSCREEN
    IF (fsLive% <> 0) <> (CFG.FULLSCREEN% <> 0) THEN
        CFG.FULLSCREEN% = (fsLive% <> 0)
        CONFIG_save
        GUI_NEEDS_REDRAW% = TRUE
    END IF

    ' Handle OS-initiated exit (window X button = bit 0, CTRL+BREAK = bit 1)
    ' Route through the standard exit action which handles unsaved-changes dialog + full cleanup.
    osExitTrap% = _EXIT
    IF osExitTrap% THEN CMD_execute_action 212

    NUMPAD_poll ' numpad presses (INPUT/NUMPAD)
    ANIM_numpad_tick ' numpad 1 / 4 / 5 / 9 on a sheet with frames (TOOLS/ANIM-VIEW)
    k&               = _KEYHIT
    ' a numpad frame key's own code (52 for numpad 4) is not main-row 4's opacity
    IF k& > 0 THEN
        IF ANIM_numpad_code%(k&, 1) THEN k& = 0
    END IF
    IF k& <> 0 THEN
        IF LPP_key%(k&) THEN k& = 0 ' a text field of the Layer Properties form is edited: it takes the keys (GUI/LAYER-PROPS)
        IF MPS_key%(k&) THEN k& = 0 ' ...a number of the MyPaint Brush Settings (GUI/MYPAINT-SET)
        IF PENP_key%(k&) THEN k& = 0 ' ...a number of the Pen Control panel (GUI/PEN-PANEL)
        IF TXP_key%(k&) THEN k& = 0 ' ...FIND of the TEXTMODE panel (GUI/TEXTMODE-PANEL)
        IF ACTP_key%(k&) THEN k& = 0 ' ...a name typed in a row of the Actions palette (GUI/ACTIONS-PANEL)
        IF BRF_key%(k&) THEN k& = 0 ' ...the Browser's path or FIND (GUI/BROWSER-FORM)
        IF COLORMIXER_key%(k&) THEN k& = 0 ' ...a number or the hex code of the Color Mixer (GUI/COLOR-MIXER)
        IF DSP_key%(k&) THEN k& = 0 ' the DRAW STRING panel's editor has the focus: it takes the keys (GUI/DRAW-STR-PANEL)
        IF IGSL_key%(k&) THEN k& = 0 ' an IGS file plays: what is typed is its caller's (TOOLS/IGS-LAYER)
    END IF
    LAST_KEYHIT_RAW& = k&
    IF k& <> 0 THEN INPUT_keyhit_note k& ' (a tap inside one slow frame: INPUT/INPUT.BM, R4-110; one event - the drains sync the modifiers)
    
    ' Build INKEY$-compatible fallback from _KEYHIT for handlers that need it
    IF k& >= 32 AND k& <= 126 THEN
        KEYHIT_CHAR$ = CHR$(k&)
    ELSEIF k& = 8 OR k& = 13 OR k& = 27 THEN
        KEYHIT_CHAR$ = CHR$(k&)
    ELSE
        KEYHIT_CHAR$ = ""
    END IF
    
    ' Track macOS ALT key via _KEYHIT (must be before MODIFIERS_update)
    MODIFIERS_track_alt_keyhit k&
    
    ' Update modifier key state (CTRL, SHIFT, ALT) once per frame
    MODIFIERS_update

    ' A dialog may have absorbed the window-close request while it was modal
    IF DIALOG_EXIT_PENDING% THEN
        DIALOG_EXIT_PENDING% = FALSE
        CMD_execute_action 212 ' graceful exit, with unsaved-changes prompt
    END IF

    LOOP_start
    ' Write out any error trapped by FatalError since the last frame. Deferred
    ' to here on purpose: error trapping is armed again, so a failure while
    ' writing the report is itself trappable instead of an unhandled hang.
    IF CRASH.PENDING% THEN CRASH_flush_pending
    CRASH_test_error ' (a test asks for one: DRAW_TEST_ERROR)
    MUSIC_tick
    AI_JOB_tick   ' Poll any in-flight AI generation (self-throttled, no-op when idle)
    AA_tick       ' Anti-aliasing: PALETTE ONLY and its palette (TOOLS/AA)
    VECM_tick     ' ... drawn again when their anti-aliasing changed (TOOLS/VECTOR-MENU)
    SELBAR_num_tick ' a selected smart shape's numbers in the Tool Options bar
    VECD_tick     ' ... the nodes that are selected (TOOLS/VECTOR-DIRECT)
    VECS_tick     ' Vector layers: a picked colour goes to the selected objects (TOOLS/VECTOR-STYLE)
    CLAY_tick     ' Code layers: the next queued refresh, the running compile / run (TOOLS/CODE-LAYER-RUN)
    INSTANCE_tick ' Multi-instance registry heartbeat (self-throttled, keeps our slot alive)
    THEMEED_tick  ' Theme Edit mode: inspector events, autosave, watched files (CFG/THEME-EDIT)
    IF LAYERXFER_poll_mailbox% > 0 THEN ' A peer instance sent us a layer — added; refresh
        SOUND_play SND_NEW_LAYER
        CANVAS_DIRTY% = TRUE : SCENE_DIRTY% = TRUE : GUI_NEEDS_REDRAW% = TRUE : FRAME_IDLE% = FALSE
    END IF
    ' Dispatch any queued file-drop from the top of the loop (same position as the mailbox
    ' receive above, which reliably forces a full-scene render). The 2-frame defer means
    ' MOUSE.RAW_X/Y already holds the settled drop point by now (a prior MOUSE_input_handler
    ' pumped _MOUSEINPUT). DROP_tick sets the dirty flags when it dispatches.
    DROP_tick
    WALK_open_next ' a .walk that was opened: its player (TOOLS/WALK)
    IF AI_FAIL_PENDING% THEN
        AI_FAIL_PENDING% = FALSE
        AI_JOB_report_failure
    END IF
    IF AI_BATCH_NEXT% THEN
        AI_BATCH_NEXT% = FALSE
        AI_BATCH_advance
    END IF
    PERF_start PERF_MAIN_LOOP_TOTAL

    ' Poll gamepad (mouse-emulated) BEFORE mouse drain so gamepad-driven
    ' state appears as real mouse state to downstream code.
    GAMEPAD_poll

    ' Pen tablet pressure: collect pen events before the mouse is handled.
    PEN_poll

    ' Recover from a window-focus round-trip (alt-tab away & back) BEFORE mouse
    ' handling: clears any button-release edge swallowed while unfocused, so a
    ' latched MOUSE.OLD_B1% can't kill menubar/toolbar/panel clicks (BUG-78).
    MOUSE_focus_guard

    PERF_start PERF_MOUSE_INPUT
    ANIM_LB_view_push ' lightbox: the handler sees the view of the pane under the pointer (2.2)
    MOUSE_input_handler
    WALK_mouse MOUSE.B1% OR _MOUSEBUTTON(1), MOUSE.B2% OR _MOUSEBUTTON(2), MOUSE.B3% OR _MOUSEBUTTON(3) ' (a walkthrough being recorded: TOOLS/WALK)
    IF FONT_PREVIEW_MORE THEN FONT_PREVIEW_MORE = FALSE: GUI_NEEDS_REDRAW% = TRUE: FRAME_IDLE% = FALSE ' (the font lists fill in over a few frames)
    PUX_frame ' the UX buttons of the panels that draw their own list (GUI/PANEL-UX)
    THC_go THC_P_MYPSET: MPS_frame: THC_go 0 ' the MyPaint Brush Settings' form (GUI/MYPAINT-SET)
    THC_go THC_P_LAYERPROPS: LPP_frame: THC_go 0 ' the Layer Properties form: the mouse, what it draws, its changes to the code layer (GUI/LAYER-PROPS)
    THC_go THC_P_DRAWSTR: DSP_frame: THC_go 0 ' the DRAW STRING panel: the editor's mouse, live render, one undo step per pause (GUI/DRAW-STR-PANEL)
    IGSX_frame ' the IGS X-SHEET's mouse, its playhead (GUI/IGS-SHEET)
    AB_tick ' AnimBrush: the click step moves on at a release; the brush shows the next cel (TOOLS/ANIM-BRUSH)
    ANIM_LB_view_pop
    PALETTE_OPS_tick
    THC_go THC_P_SWATCHES: SWP_tick: THC_go 0 ' a selected swatch follows the color panels (live edit)
    THC_go THC_P_MIXER: COLORMIXER_tick: THC_go 0 ' its form, and the color it shows (GUI/COLOR-MIXER)
    THC_go THC_P_BROWSER: BROWSER_tick: THC_go 0 ' the Browser's thumbnails load one a frame wherever the pointer is (GUI/BROWSER)
    PALETTE_STRIP_watch_colors ' FG/BG changed elsewhere -> refresh the chip frames
    PERF_stop PERF_MOUSE_INPUT
    PERF_start PERF_KEYBOARD_INPUT
    KEYBOARD_input_handler
    PERF_stop PERF_KEYBOARD_INPUT

    ' === New unified input dispatch (Phase 0) ===
    ' For dispatched=TRUE bindings, fires actions via CMD_execute_action.
    ' Legacy KEYBOARD/MOUSE handlers above still run for dispatched=FALSE
    ' bindings (which is everything until subsequent migration phases).
    INPUT_update_context
    INPUT_detect_events
    INPUT_dispatch_frame
    
    PERF_start PERF_STICK_INPUT
    STICK_input_handler
    PERF_stop PERF_STICK_INPUT

    ' A selection in the current frame's cell follows it to the new current frame (2.9);
    ' layers the same on every frame take a change in one cell to all of them (2.8)
    ANIM_SELBOX_watch
    ANIM_LOOP_TICK = ANIM_LOOP_TICK + 1 ' main-loop passes (the X-sheet's double-click on slow frames)
    IF ANIM_SAME_tick% THEN GUI_NEEDS_REDRAW% = TRUE
    
    ' Update tooltip state (must run before idle detection so hover keeps loop alive)
    TOOLTIP_update
    HCARD_update ' gesture help card (Palette Ops strip hover)

    ' Idle detection: reduce FPS when nothing is happening to save CPU
    ' Check if anything needs updating this frame
    PERF_start PERF_IDLE_DETECT
    FRAME_IDLE% = TRUE
    DIM SCENE_CHANGED      AS INTEGER
    DIM modifiersChanged   AS INTEGER
    DIM mouseMoved         AS INTEGER
    DIM mouseOverCanvas    AS INTEGER
    DIM canvasCoordChanged AS INTEGER
    SCENE_CHANGED%      = FALSE
    modifiersChanged%   = (MODIFIERS.shift% <> prevShiftHeld% OR MODIFIERS.ctrl% <> prevCtrlHeld% OR MODIFIERS.alt% <> prevAltHeld%)
    mouseMoved%         = (MOUSE.RAW_X% <> IDLE_PREV_MOUSE_X% OR MOUSE.RAW_Y% <> IDLE_PREV_MOUSE_Y%)
    canvasCoordChanged% = (MOUSE.X% <> MOUSE.OLD_X% OR MOUSE.Y% <> MOUSE.OLD_Y%)
    mouseOverCanvas%    = FALSE

    DIM idleZW AS LONG, idleZH AS LONG, idleDX AS INTEGER, idleDY AS INTEGER
    IF SCRN.patternTileMode% THEN
        idleZW& = SCRN.canvasW& * 3 * SCRN.zoom! * PXV_X!
        idleZH& = SCRN.canvasH& * 3 * SCRN.zoom! * PXV_Y!
    ELSE
        idleZW& = SCRN.canvasW& * SCRN.zoom! * PXV_X!
        idleZH& = SCRN.canvasH& * SCRN.zoom! * PXV_Y!
    END IF
    idleDX% = (SCRN.w& - idleZW&) \ 2 + SCRN.offsetX% + SCRN.panelShiftX%
    idleDY% = (SCRN.h& - idleZH&) \ 2 + SCRN.offsetY% + SCRN.panelShiftY%
    IF MOUSE.RAW_X% >= idleDX% AND MOUSE.RAW_X% < idleDX% + idleZW& AND MOUSE.RAW_Y% >= idleDY% AND MOUSE.RAW_Y% < idleDY% + idleZH& THEN
        mouseOverCanvas% = TRUE
    END IF

    IF k& <> 0 THEN FRAME_IDLE% = FALSE: SCENE_CHANGED% = TRUE   ' Key was pressed
    IF MOUSE.B1% OR MOUSE.B2% OR MOUSE.B3% THEN
        FRAME_IDLE% = FALSE ' Mouse button held — keep render loop active
        IF NOT SCRN.panning% THEN
            SCENE_CHANGED%          = TRUE  ' Only rebuild scene for drawing, not panning (pan handles its own SCENE via mouseMoved)
            COMPOSITE_RESULT_VALID% = FALSE ' Drawing may have changed layer pixels — stale composite would skip them
        END IF
    END IF
    ' Button release transitions: tool release handlers commit final pixels to
    ' the layer (LINE, RECT, ELLIPSE, etc.). Must rebuild scene to show them
    ' instead of the stale rubber-band preview in the scene cache.
    IF (MOUSE.OLD_B1% AND NOT MOUSE.B1%) OR (MOUSE.OLD_B2% AND NOT MOUSE.B2%) THEN
        FRAME_IDLE%             = FALSE
        SCENE_CHANGED%          = TRUE
        COMPOSITE_RESULT_VALID% = FALSE ' Committed pixels invalidate cached composite
        IF CURRENT_LAYER% > 0 THEN LAYERS(CURRENT_LAYER%).contentDirty% = TRUE   ' Invalidate opacity cache for < 100% layers
        IF CURRENT_LAYER% > 0 THEN SYMBOL_mark_parent_dirty CURRENT_LAYER%
    END IF
    IF mouseMoved% THEN
        FRAME_IDLE% = FALSE             ' Mouse moved (cursor only)
        ' Only trigger status bar rebuild when canvas coords change (e.g. at zoom 2x
        ' two raw pixels map to the same canvas pixel — no coord display update needed).
        IF canvasCoordChanged% THEN
            STATUS_NEEDS_REDRAW% = TRUE ' Status bar coords need refresh
            GUI_NEEDS_REDRAW%    = TRUE ' Full render path needs GUI rebuild to update status text in SCRN.GUI&
        END IF
        ' Only trigger expensive full GUI rebuild on hover-zone change (not every canvas pixel).
        ' Canvas movement doesn't change toolbar/organizer visuals — status-only path handles it.
        IF NOT mouseOverCanvas% THEN
            GUI_NEEDS_REDRAW% = TRUE    ' Update hover highlights in toolbar/organizer/drawer/editbar/layerpanel
        END IF
        ' Canvas hover no longer forces a full scene rebuild. That override existed to
        ' hide SOFTWARE-cursor lag by recompositing every frame; with the OS hardware
        ' cursor the compositor moves the pointer render-free, so a bare canvas move
        ' takes the cheap cached / dirty-rect path (coords still update, and the
        ' brush/spray rings + custom-brush stamp still erase+redraw via the dirty rect,
        ' whose pad scales with brush size × zoom — see POINTER_get_dirty_pad%).
        ' Feedback that spans beyond the dirty rect (SHIFT crosshair, marquee, transform,
        ' rubber-band) sets SCENE_CHANGED% through its own triggers below.
    END IF
    IF GUI_NEEDS_REDRAW% THEN FRAME_IDLE% = FALSE   ' GUI-only updates should stay on the cached-scene path unless something else dirtied the scene
    ' A handler dirtied the scene this frame (e.g. a wheel scroll a floating
    ' window - the Browser, Color Mixer - consumed, so MOUSE.SW is 0 below):
    ' render it now. Idle frames skip SCREEN_render, so without this the scroll
    ' only showed on the next mouse move. (FRAME_IDLE is reset above, after the
    ' handlers ran, so their own FRAME_IDLE% = FALSE is lost.)
    IF SCENE_DIRTY% THEN FRAME_IDLE% = FALSE
    IF STATUS_NEEDS_REDRAW% THEN FRAME_IDLE% = FALSE
    IF PENP_needs_redraw% THEN FRAME_IDLE% = FALSE: GUI_NEEDS_REDRAW% = TRUE ' Pen Control panel live meter
    IF TXP_find_frame% THEN FRAME_IDLE% = FALSE: GUI_NEEDS_REDRAW% = TRUE ' the TEXTMODE panel's FIND
    IF ACTP_ren_frame% THEN FRAME_IDLE% = FALSE: GUI_NEEDS_REDRAW% = TRUE ' a name typed in the Actions palette
    IF ANIMP_needs_redraw% THEN FRAME_IDLE% = FALSE: GUI_NEEDS_REDRAW% = TRUE ' Animation panel: a held stepper repeats
    IF AB_bin_needs_redraw% THEN FRAME_IDLE% = FALSE: GUI_NEEDS_REDRAW% = TRUE ' a hovered AnimBrush bin plays (TOOLS/ANIM-BRUSH)
    IF BROWSER_pv_needs_redraw% THEN FRAME_IDLE% = FALSE ' the Browser's preview plays an animation (GUI/BROWSER)
    IF MVB_needs_redraw% THEN FRAME_IDLE% = FALSE: GUI_NEEDS_REDRAW% = TRUE ' Move Brush PLAY / an AnimPaint stroke counting (TOOLS/ANIM-MVBRUSH)
    IF DOCK_grip_busy% THEN ' a dock handle's grip waiting out its dwell (GUI/DOCK, CFG.PANEL_HANDLE_DWELL_MS)
        FRAME_IDLE% = FALSE
        ' (its last frame draws the grip: a whole present - a pointer-only frame shows
        '  just the pointer's rect, so only the bit of grip under it appeared)
        IF DOCK_UI.gripShown THEN GUI_NEEDS_REDRAW% = TRUE
    END IF
    CRASH_notice_tick ' a notice (CORE/CRASH): drawn while it is up, goes when its time is up
    IF modifiersChanged% THEN FRAME_IDLE% = FALSE: SCENE_CHANGED% = TRUE   ' Modifier overlays affect cached scene and must repaint on press/release
    IF SCRN.panning% THEN FRAME_IDLE% = FALSE                             ' Panning active — only dirty scene when mouse moves
    IF SCRN.panning% AND mouseMoved% THEN SCENE_CHANGED% = TRUE
    IF resizePending% THEN FRAME_IDLE% = FALSE                            ' Resize snap pending — run the settle countdown at active FPS (not idle 15), so the deferred snap lands ~fast instead of crawling for ~400ms
    IF MODIFIERS.shift% THEN
        FRAME_IDLE% = FALSE ' Keep render loop active for crosshair overlay
        IF mouseMoved% THEN SCENE_CHANGED% = TRUE                 ' Crosshair position changed — rebuild scene (crosshair is in scene cache)
        ' Transition frame (press/release) already handled by modifiersChanged above
    END IF
    IF MOUSE.SW% <> 0 THEN FRAME_IDLE% = FALSE: SCENE_CHANGED% = TRUE     ' Mouse wheel scrolled
    IF CURRENT_TOOL% = TOOL_MOVE AND MOVE.ACTIVE THEN
        FRAME_IDLE% = FALSE ' Keep render loop active
        IF mouseMoved% THEN SCENE_CHANGED% = TRUE                 ' Move overlay only changes on mouse movement
    END IF
    ' Rubber-band tools: keep scene dirty while vertices are placed (no button held)
    IF (CURRENT_TOOL% = TOOL_POLYGON OR CURRENT_TOOL% = TOOL_POLYGON_FILLED) AND POLY_LINE.HAS_LAST THEN
        FRAME_IDLE% = FALSE
        IF mouseMoved% THEN SCENE_CHANGED% = TRUE                 ' Rubber band preview only changes on mouse movement
    END IF
    ' Bezier: the rubber band to the pointer and the handle arms are scene
    ' overlays (SCREEN_render's shape preview) - with no rule here a mouse move
    ' was a cursor-only frame and they never followed it (BUGS.md 2026-11-15)
    IF CURRENT_TOOL% = TOOL_BEZIER _ANDALSO BEZIER.STATE <> BEZIER_STATE_IDLE THEN
        FRAME_IDLE% = FALSE
        IF mouseMoved% THEN SCENE_CHANGED% = TRUE
    END IF
    IF CURRENT_TOOL% = TOOL_MARQUEE AND (MARQUEE.POLY_DRAWING OR MARQUEE.FREE_DRAWING OR MARQUEE.ELLIP_DRAGGING) THEN
        FRAME_IDLE% = FALSE
        IF mouseMoved% THEN SCENE_CHANGED% = TRUE                 ' Marquee preview only changes on mouse movement
    END IF
    IF CURRENT_TOOL% = TOOL_MARQUEE AND (MARQUEE.DRAGGING% OR MARQUEE.RESIZING% OR MARQUEE.MOVING%) THEN
        FRAME_IDLE%          = FALSE
        STATUS_NEEDS_REDRAW% = TRUE
        IF mouseMoved% THEN SCENE_CHANGED% = TRUE                 ' Keep marquee overlays and status dimensions live while editing
    END IF
    IF TRANSFORM.ACTIVE THEN
        FRAME_IDLE% = FALSE ' keep render loop active while overlay is live
        IF TRANSFORM.GRABBED >= 0 OR TRANSFORM_PREVIEW_DIRTY THEN SCENE_CHANGED% = TRUE
    END IF
    IF CURRENT_TOOL% = TOOL_TEXT AND TEXT.ACTIVE THEN
        ' Text editing stays at full FPS while keys come (so OS repeats are
        ' consumed promptly - 15 FPS idle makes typing feel sluggish), and for
        ' 1.5 s after the last key / mouse activity. Then it idles like any
        ' tool: a TEXTMODE session sits in the Text tool for minutes, and full
        ' FPS all that time kept a core busy (R4-40, Rick 2026-12-08: "i hear
        ' my CPU fan running constantly").
        IF k& <> 0 OR mouseMoved% OR MOUSE.B1% OR MOUSE.B2% OR MOUSE.B3% OR TIMER < TEXT_BUSY_T THEN TEXT_BUSY_T = TIMER ' (TIMER < : past midnight)
        IF TIMER - TEXT_BUSY_T < 1.5 THEN FRAME_IDLE% = FALSE
        ' Cursor blink: only dirty scene when cursor state actually toggles (every 0.5s)
        IF TIMER - TEXT.BLINK_TIMER > 0.5 _ORELSE TIMER < TEXT.BLINK_TIMER THEN
            TEXT.CURSOR_BLINK = 1 - TEXT.CURSOR_BLINK
            TEXT.BLINK_TIMER  = TIMER
            SCENE_CHANGED%    = TRUE
            FRAME_IDLE%       = FALSE
        END IF
        ' Overflow flash animates every frame until countdown reaches 0
        IF TEXT.OVERFLOW_FLASH > 0 THEN SCENE_CHANGED% = TRUE: FRAME_IDLE% = FALSE
    END IF
    IF IMG_IMPORT.STATE > IMPORT_STATE_IDLE THEN
        FRAME_IDLE% = FALSE
        IF mouseMoved% THEN SCENE_CHANGED% = TRUE                 ' Import overlay only changes on mouse movement
    END IF
    IF CROP.STATE = CROP_STATE_ACTIVE THEN
        FRAME_IDLE% = FALSE
        IF mouseMoved% THEN SCENE_CHANGED% = TRUE                 ' Crop overlay changes on mouse movement
        IF CROP_box_moved% THEN SCENE_CHANGED% = TRUE             ' ... and when the arrow keys nudge the box
    END IF
    IF CMD_PALETTE.visible THEN FRAME_IDLE% = FALSE  ' Overlay only — scene cache + SkipToPointer handles rendering; no scene rebuild needed
    IF SELECTION_has_active% AND MARQUEE.SHOW_OVERLAY% THEN FRAME_IDLE% = FALSE  ' Animation only (marching ants) — no scene change. Skip when overlay hidden via Ctrl+H.
    ' Tooltip hover: only keep frames active while delay is counting or tooltip
    ' needs one more frame to render. Once displayed and static, allow idle.
    IF TOOLTIP.HOVER_BTN_IDX% >= 0 AND (NOT TOOLTIP.ACTIVE% OR TOOLTIP.NEEDS_REDRAW%) THEN FRAME_IDLE% = FALSE
    IF HCARD.WANT% <> HCARD_NONE _ANDALSO HCARD.SHOWN% = HCARD_NONE THEN FRAME_IDLE% = FALSE ' help card delay counting
    ' Preview tooltip: keep render loop active while hover timer counts or tooltip is shown
    IF PREVIEW.visible% AND NOT PREVIEW.autoHidden% AND PREVIEW.mode% = PREVIEW_MODE_FLOAT THEN
        IF PREVIEW.floatTooltipHoverStart# > 0 AND NOT PREVIEW.floatTooltipActive% THEN FRAME_IDLE% = FALSE
        IF PREVIEW.floatTooltipActive% THEN FRAME_IDLE% = FALSE
    END IF
    ' Palette cycling: stay live while it runs, but only rebuild the scene (and the
    ' strip, whose chips cycle too) when a range actually steps — same discipline
    ' as the text cursor blink above.
    ' A frame whose ONLY scene change is a cycle step may skip layer compositing
    ' (RENDER_layers -> PCYC_present_step&); see PCYC_step_only_ok%.
    DIM pcycOther AS INTEGER
    pcycOther% = SCENE_CHANGED% OR SCENE_DIRTY%
    PCYC.STEP_ONLY% = FALSE
    IF PCYC_tick% THEN
        FRAME_IDLE% = FALSE: SCENE_CHANGED% = TRUE: GUI_NEEDS_REDRAW% = TRUE
        IF NOT pcycOther% THEN PCYC.STEP_ONLY% = TRUE
    END IF
    ' Animation playback (TOOLS/ANIM-VIEW): live while it plays, the scene rebuilt
    ' only when it steps to another frame.
    IF ANIM_play_tick% THEN FRAME_IDLE% = FALSE: SCENE_CHANGED% = TRUE: GUI_NEEDS_REDRAW% = TRUE
    ANIM_SND_tick ' the soundtrack follows the frames (L.1, TOOLS/ANIM-SOUND)
    IF CLIP_tick% THEN FRAME_IDLE% = FALSE: SCENE_CHANGED% = TRUE: GUI_NEEDS_REDRAW% = TRUE ' clip layers rebuilt (TOOLS/CLIP)
    ANIM_XL_rec_tick ' a mouse-held recording ends: one undo step (TOOLS/ANIM-XLANE)
    IF LL_tick% THEN FRAME_IDLE% = FALSE: SCENE_CHANGED% = TRUE ' laned layers' displays rebuilt (TOOLS/LAYER-LANES)
    PXV_tick ' TRUE PIXEL SHAPE: the switch or the document changed (OUTPUT/PIXEL-VIEW)
    IF LFX_tick% THEN FRAME_IDLE% = FALSE: SCENE_CHANGED% = TRUE ' layers' live effects (TOOLS/LAYER-FX)
    IF ANIM_PLAY.playing THEN FRAME_IDLE% = FALSE
    STATUS_flash_tick
    IF PCYC_running% THEN FRAME_IDLE% = FALSE
    IF SCENE_CHANGED% THEN SCENE_DIRTY% = TRUE

    ' Edit bar context-sensitive button states: force GUI redraw when any change
    IF SCRN.showEditBar% THEN
        DIM ebCanUndo AS INTEGER, ebCanRedo AS INTEGER
        DIM ebHasClip AS INTEGER, ebHasSel AS INTEGER
        ebCanUndo% = HISTORY_can_undo%
        ebCanRedo% = HISTORY_can_redo%
        ebHasClip% = CLIPBOARD.VALID
        ebHasSel%  = SELECTION_has_active%
        IF ebCanUndo% <> ebPrevCanUndo% OR ebCanRedo% <> ebPrevCanRedo% OR _
           ebHasClip% <> ebPrevHasClip% OR ebHasSel% <> ebPrevHasSel% THEN
            GUI_NEEDS_REDRAW% = TRUE
            FRAME_IDLE%       = FALSE
        END IF
        ebPrevCanUndo% = ebCanUndo%
        ebPrevCanRedo% = ebCanRedo%
        ebPrevHasClip% = ebHasClip%
        ebPrevHasSel%  = ebHasSel%
    END IF
    prevShiftHeld%       = MODIFIERS.shift%
    prevCtrlHeld%        = MODIFIERS.ctrl%
    prevAltHeld%         = MODIFIERS.alt%
    prevMouseOverCanvas% = mouseOverCanvas%
    ' Mark current layer content dirty when user is actively drawing
    IF (MOUSE.B1% OR MOUSE.B2%) AND CURRENT_LAYER% > 0 THEN
        LAYERS(CURRENT_LAYER%).contentDirty% = TRUE
        SYMBOL_mark_parent_dirty CURRENT_LAYER%
        ' Track dirty region for region-based blend compositing.
        ' Base padding = brush half-size. Spray tool has much larger radius.
        DIM compHalf  AS INTEGER
        IF CURRENT_TOOL% = TOOL_SPRAY THEN
            compHalf% = BRUSH_PIXEL_SIZES(BRUSH_SIZE.CURRENT) * 2 + 4
        ELSE
            compHalf% = BRUSH_SIZE_pixels% \ 2 + 2
        END IF
        COMP_mark_dirty MOUSE.X% - compHalf%, MOUSE.Y% - compHalf%, MOUSE.X% + compHalf%, MOUSE.Y% + compHalf%
        COMP_mark_dirty MOUSE.OLD_X% - compHalf%, MOUSE.OLD_Y% - compHalf%, MOUSE.OLD_X% + compHalf%, MOUSE.OLD_Y% + compHalf%
    END IF
    ' Mark dirty for active MOVE: the cleared "hole" at ORIGINAL ∪ the new
    ' content position at CURRENT. Lets region-composite path activate when
    ' the affected area is < 25% of canvas (small selection drag on a multi-
    ' layer scene). Whole-layer moves on full-canvas images naturally fall
    ' back to the standard composite path since the region is too large.
    IF MOVE.ACTIVE AND CURRENT_TOOL% = TOOL_MOVE THEN
        COMP_mark_dirty MOVE.ORIGINAL_X, MOVE.ORIGINAL_Y, _
                        MOVE.ORIGINAL_X + MOVE.ORIGINAL_W - 1, MOVE.ORIGINAL_Y + MOVE.ORIGINAL_H - 1
        COMP_mark_dirty MOVE.CURRENT_X, MOVE.CURRENT_Y, _
                        MOVE.CURRENT_X + MOVE.CURRENT_W - 1, MOVE.CURRENT_Y + MOVE.CURRENT_H - 1
    END IF
    IDLE_PREV_MOUSE_X% = MOUSE.RAW_X%
    IDLE_PREV_MOUSE_Y% = MOUSE.RAW_Y%
    PERF_stop PERF_IDLE_DETECT
    ' QA only (QA_SYNC=): was this pass settled? (CORE/QA-SYNC) Input, or a delay
    ' still counting toward a change (a tooltip / help card / preview tooltip to
    ' show, a resize snap, a dropped file not handled yet) = not settled.
    IF LEN(QASYNC_PATH) THEN
        QASYNC_note k& <> 0 _ORELSE (IGSL.playing <> 0 _ANDALSO IGSL.asks < 0) _ORELSE TRK_busy% _ORELSE THM_waiting% _ORELSE mouseMoved% _ORELSE modifiersChanged% _ORELSE MOUSE.SW% <> 0 _ORELSE _
            MOUSE.B1% _ORELSE MOUSE.B2% _ORELSE MOUSE.B3% _ORELSE MOUSE.OLD_B1% _ORELSE MOUSE.OLD_B2% _ORELSE _
            resizePending% _ORELSE (TOOLTIP.HOVER_BTN_IDX% >= 0 _ANDALSO (TOOLTIP.ACTIVE% = 0 _ORELSE TOOLTIP.NEEDS_REDRAW% <> 0)) _ORELSE _
            (HCARD.WANT% <> HCARD_NONE _ANDALSO HCARD.SHOWN% = HCARD_NONE) _ORELSE _
            (PREVIEW.floatTooltipHoverStart# > 0 _ANDALSO PREVIEW.floatTooltipActive% = 0) _ORELSE _
            DROP_QA_WAITING <> 0 _ORELSE LEN(DROP_PENDING_FILE) > 0 _ORELSE DSP.playing <> 0 _ORELSE TMBL.away <> 0 _ORELSE DOCK_grip_busy% _ORELSE _
            (CFG.CANVAS_RECORDING% <> 0 _ANDALSO CREC.pending <> 0 _ANDALSO CREC.paused = 0) ' a canvas-recording frame waits CREC_SETTLE (TOOLS/CANVAS-REC CREC_tick)
    END IF
    
    ' Render FIRST, then limit — this minimizes latency between
    ' reading mouse input and displaying the result on screen.
    ' (_LIMIT before render would add a full frame delay to the pointer)
    
    ' Late mouse drain: re-read cursor position just before render to pick
    ' up any movement that arrived during keyboard/idle-detection processing.
    ' Updates RAW_X/Y (screen coords for cursor drawing); a wheel notch or a click in
    ' it waits for the next frame's MOUSE_input_handler.
    IF NOT FRAME_IDLE% THEN MOUSE_late_drain
    
    ' Skip full render when idle — previous frame remains on display
    IF NOT FRAME_IDLE% THEN
        SCREEN_render
        FPANEL_settle ' first frame + work-area changes: floating windows to free spots
    END IF
    
    ' (deferred glutReshapeWindow removed — SCREEN _NEWIMAGE in SCREEN_init
    '  sets the window to the correct size immediately; no retry needed.)
    
    ' Apply frame rate limit AFTER render+display (reduced when idle).
    ' Cursor-only movement uses CFG.FPS_CURSOR% (default 60) — with the OS
    ' hardware cursor the compositor moves the pointer, so a high software
    ' render rate is no longer needed for cursor responsiveness; 60 keeps the
    ' STATUS-ONLY/dirty-rect coord updates smooth while cutting idle CPU.
    DIM cursorOnlyMove AS INTEGER
    cursorOnlyMove% = (mouseMoved% AND NOT SCENE_CHANGED% _
                       AND NOT MOUSE.B1% AND NOT MOUSE.B2% AND NOT MOUSE.B3%)
    PERF_start PERF_LIMIT_WAIT
    IF FRAME_IDLE% THEN
        _LIMIT CFG.FPS_IDLE%
    ELSEIF resizePending% THEN
        ' Sample _RESIZE finely during a live drag/maximize so the time-based settle
        ' snaps promptly (a low FPS_LIMIT would otherwise coarsen the quiet-period check).
        _LIMIT 60
    ELSEIF cursorOnlyMove% THEN
        _LIMIT CFG.FPS_CURSOR%
    ELSEIF MOVE.ACTIVE AND CURRENT_TOOL% = TOOL_MOVE THEN
        ' Throttle MOVE drag — full-canvas re-composite per frame is expensive
        ' and 30 fps is plenty for drag responsiveness. Cap at min(FPS_LIMIT, 30).
        IF CFG.FPS_LIMIT% < 30 THEN
            _LIMIT CFG.FPS_LIMIT%
        ELSE
            _LIMIT 30
        END IF
    ELSE
        _LIMIT CFG.FPS_LIMIT%
    END IF
    PERF_stop PERF_LIMIT_WAIT
    
    PERF_start PERF_POST_INPUT
    MOUSE_input_handler_loop
    KEYBOARD_input_handler_loop
    STICK_input_handler_loop
    WS_tick ' a workspace's [START] runs once the new chrome has been laid out
    CAP_tick ' DRAW --capture, a few frames after startup
    ANN_tick ' annotate Redact/Callout modes (GUI/ANNOTATE)
    SYMBOL_tick ' an original was changed: its instances follow (GUI/SYMBOL)
    CREC_tick ' canvas recording: a settled new history state becomes a frame (TOOLS/CANVAS-REC)
    TAKE_tick ' RECORD TAKE: a TEXTMODE layer's changed cells become an event (TOOLS/TAKE)
    PERF_stop PERF_POST_INPUT
    PERF_stop PERF_MAIN_LOOP_TOTAL
    PERF_frame_end
    LOOP_end
LOOP

MAIN_shutdown
SYSTEM


' === Runtime error handler ====================================================
' Placed after the last executable line of the main module so normal flow can
' never fall into it.
'
' READ THIS BEFORE ADDING ANYTHING HERE.
'
' QB64-PE sets error_handling=1 the moment it jumps to this label and only
' clears it on RESUME (see fix_error() in libqb/src/error_handle.cpp and the
' RESUME codegen in source/qb64pe.bas). Its guard is:
'
'     if (!error_goto_line || error_handling || prevent_handling) { ...dialog... }
'
' So while we are in here, trapping is OFF: ANY statement that raises produces
' the modal "Unhandled Error #n / Continue?" box — the very dialog this trap
' exists to prevent — and in a headless run nobody is there to click it.
'
' That is not hypothetical. The previous version of this handler opened with
'   _DEST _CONSOLE : PRINT ...
' Console I/O is fallible, and a failure there turned a cleanly-trapped error
' into an unhandled modal. THIS HANDLER THEREFORE PERFORMS NO I/O AT ALL.
'
' It does exactly three things, none of which can raise:
'   * increment a counter
'   * copy the error intrinsics into CRASH.P_* (CRASH_stash_error: assignments)
'   * decide whether to resume or abort
'
' Everything fallible — the console note, the crash report, mkdir, SHELL, the
' message box — happens in CRASH_flush_pending, called from the main loop on the
' next iteration with trapping armed again. The two abort paths below have no
' next iteration, so they flush inline and accept the risk; we are exiting
' either way, and a report we might not get is better than none.
'
' _DEST is deliberately never touched here. The failing statement was drawing
' somewhere and leaving the destination elsewhere would corrupt every later
' frame (CLAUDE.md gotcha #3).
FatalError:
    ' An expected failure (e.g. probing whether a directory is writable). Record
    ' that it tripped and skip the statement — no counter, no stash, no report.
    ' Like everything else in this handler, these are assignments only: nothing
    ' here can itself raise while trapping is disabled.
    IF CRASH.PROBE_ACTIVE THEN
        CRASH.PROBE_TRIPPED = -1
        RESUME NEXT
    END IF
    IF CRASH.SAVE_ACTIVE THEN ' (a project being saved: DRW_embed_to%)
        SELECT CASE ERR
            CASE 52 TO 55, 57, 61, 62, 64, 67, 68, 70, 71, 75, 76
                CRASH.SAVE_TRIPPED = -1
                RESUME NEXT
        END SELECT
    END IF

    err_seen = err_seen + 1
    CRASH_stash_error ERR, _ERRORLINE, _INCLERRORFILE$, _INCLERRORLINE, _ERRORMESSAGE$

    IF NOT screen_shown THEN
        ' No window: a modal dialog would hang forever with nobody to click it.
        ' Fail loudly and let the exit code do the talking.
        CRASH_abort_note "no window is up -- aborting"
        SYSTEM 1
    END IF
    IF err_seen > ERR_MAX THEN
        CRASH_abort_note LTRIM$(STR$(err_seen)) + " runtime errors -- not survivable, aborting"
        SYSTEM 1
    END IF
    ' A human is watching: skip the failed statement so one missing optional
    ' asset does not end their session mid-drawing. The main loop writes the
    ' crash report and the console note on its next pass.
    RESUME NEXT


''
' Runs at the start of the loop before any other code
' 
SUB LOOP_start ()
    DIALOG_DEPTH = 0 ' (no dialog is open out here)
    THC_go 0 ' (nor is a part being drawn)
    $IF MAC THEN
        STATIC lsCursorKept AS LONG ' (asked again until the window is there)
        IF lsCursorKept& = 0 THEN lsCursorKept& = gj_mac_cursor_keep&(_WINDOWHANDLE)
    $END IF
    TRK_start ' two fingers and a pinch [macOS] (INPUT/TRACKPAD)
    PAINT_aam_end ' (last frame's soft-stamp coverage)
    ' A modal dialog (About, message boxes, pickers, file dialogs...) runs its
    ' own loop and sets its own OS cursor, so the main loop stalls while it is
    ' up. After any such stall, re-apply DRAW's cursor: POINTER_render only
    ' issues _MOUSESHOW / _MOUSECURSOR when its cached cursor changes, so a
    ' dialog that hid or replaced the cursor left the pointer missing until the
    ' cursor id happened to change. Catches every dialog, including ones that
    ' never call POINTER_show_after_dialog / MOUSE_cleanup_after_dialog.
    STATIC lsLastT AS DOUBLE
    DIM lsNow AS DOUBLE : lsNow# = TIMER(.001)
    IF lsLastT# > 0 _ANDALSO (lsNow# - lsLastT# > 0.35 OR lsNow# < lsLastT#) THEN
        POINTER_invalidate_os_cursor
        GUI_NEEDS_REDRAW% = TRUE ' survives idle detection: render now so the cursor is re-applied
    END IF
    lsLastT# = lsNow#

    ' Reset undo save flag once per frame
    HISTORY_saved_this_frame% = FALSE
    ' Reset composite dirty rect for this frame
    COMP_DIRTY_VALID% = FALSE
    ' Clear smart guides each frame (re-populated during active move drag)
    IF SMART_GUIDES.hCount% > 0 OR SMART_GUIDES.vCount% > 0 THEN SMART_GUIDES_clear
    ' Don't update MARQUEE here - let mouse handler control it
    
    ' Update title bar when dirty/filename state changes
    TITLE_check
    ' the Text bar's font list follows the TEXTMODE font (TOOLS/TEXTMODE-EDIT)
    TM_font_follow
    ' stacked TEXTMODE layers: which lie under which (TM_BELOW - a clear cell draws the stack)
    TM_stack_follow
    TMA_strip ' (the palette of an Atari's text layer: TOOLS/TEXTMODE-ATARI)
    TMBL_tick ' blinking text comes and goes (TOOLS/TM-BLINK)
    ' a document opened on a TEXTMODE layer: the TEXTMODE workspace (GUI/WORKSPACE-APPLY)
    IF WS_DOC_OPENED THEN WS_after_open
    IF CHARMAP.charGridShow% THEN CHARMAP_char_grid_follow ' (the grid takes a TEXTMODE layer's cells: 9PX)
    ' a stroke on a TEXTMODE layer is over: its grid drawn true again (TOOLS/TEXTMODE-HB)
    IF TM_KEY_SLOT _ANDALSO MOUSE.B1% = 0 _ANDALSO MOUSE.B2% = 0 THEN TM_stroke_unkey
END SUB


''
' Runs at the end of the loop just before next iteration
' 
SUB LOOP_end ()
    STATIC reapAt AS DOUBLE
    WALK_tick ' a walkthrough being recorded (TOOLS/WALK)
    TRK_feel  ' a trackpad's tick when a drag snaps [macOS] (INPUT/TRACKPAD)
    DOCK_dump_refresh ' QA only (DOCK_DUMP=): state lines for hovers / tooltips
    QASYNC_frame_end  ' QA only (QA_SYNC=): the frame-sync record
    ' [Linux / macOS] each SHELL _DONTWAIT (an external editor, xdg-open ...) leaves a
    ' <defunct> child QB64-PE never waits for: collect the ended ones (native/proc_alive.h)
    IF TIMER < reapAt _ORELSE TIMER - reapAt >= 1 THEN
        reapAt = TIMER
        IF gj_reap_children& > 0 _ANDALSO CFG.DEVELOPER_MODE% THEN _LOGINFO "LOOP_end: reaped ended SHELL children"
    END IF
END SUB


''
' Runs at shutdown of main program
' 
SUB MAIN_shutdown ()
    DIM i AS INTEGER

    WALK_stop ' (a walkthrough being recorded ends here: TOOLS/WALK)
    THEMEED_shutdown ' Theme Edit mode: saves unsaved theme edits when autosave is on

    WS_panels_poll TRUE ' in a workspace: a panel change not saved yet goes into it (GUI/WORKSPACE-APPLY)

    ' Always persist preview state on exit
    CFG.PREVIEW_X%       = PREVIEW.x%
    CFG.PREVIEW_Y%       = PREVIEW.y%
    CFG.PREVIEW_W%       = PREVIEW.w%
    CFG.PREVIEW_H%       = PREVIEW.h%
    CFG.PREVIEW_ZOOM!    = PREVIEW.zoom!
    CFG.PREVIEW_FOLLOW%  = PREVIEW.followPointer%
    CFG.PREVIEW_VISIBLE% = PREVIEW.visible%

    ' Persist color mixer state on exit
    CFG.COLOR_MIXER_VISIBLE% = COLORMIXER.visible%
    IF COLORMIXER.initialized% THEN
        CFG.COLOR_MIXER_X% = COLORMIXER.dispX%
        CFG.COLOR_MIXER_Y% = COLORMIXER.dispY%
    END IF

    ' Persist browser panel state on exit.
    ' Geometry is saved ONLY when Auto-Save Size/Position is on — otherwise the fixed
    ' Width/Height/Left/Top the user set in Settings would be clobbered here with the
    ' live panel size every time DRAW exits, so it never "sticks". With auto-save on we
    ' record the live geometry so it is remembered next launch.
    ' BROWSER.dispW/H are viewport pixels after BROWSER_compute_display_size;
    ' CFG.BROWSER_WIDTH/HEIGHT must store FD native pixels for BROWSER_init.
    ' Use FD_STATE.dialogW/H when initialized (authoritative native size).
    CFG.BROWSER_VISIBLE% = BROWSER.visible%
    IF CFG.BROWSER_AUTOSAVE_GEOMETRY% _ANDALSO BROWSER.positioned% _ANDALSO BROWSER.docked% = 0 THEN
        CFG.BROWSER_POS_X% = BROWSER.dispX%
        CFG.BROWSER_POS_Y% = BROWSER.dispY%
        IF BROWSER.initialized% THEN
            CFG.BROWSER_WIDTH%  = FD_STATE.dialogW
            CFG.BROWSER_HEIGHT% = FD_STATE.dialogH
        ELSE
            ' Not initialized: dispW/H still hold native pixels from BROWSER_init
            CFG.BROWSER_WIDTH%  = BROWSER.dispW%
            CFG.BROWSER_HEIGHT% = BROWSER.dispH%
        END IF
    END IF
    CFG.BROWSER_LAST_DIR$             = BROWSER.lastDir$
    CFG.BROWSER_DEFAULT_VIEW_MODE%    = BROWSER.viewMode%
    CFG.BROWSER_DEFAULT_ZOOM_LEVEL%   = BROWSER.zoomLevel%
    CFG.BROWSER_DEFAULT_SORT_TYPE%    = BROWSER.sortType%
    CFG.BROWSER_DEFAULT_SORT_ORDER%   = BROWSER.sortOrder%
    CFG.BROWSER_DEFAULT_PREVIEW_OPEN% = BROWSER.previewOpen%
    CONFIG_save

    ' Free our multi-instance registry slot (after config is persisted). Covers both
    ' exit paths: normal loop-exit and CMD 212, which both funnel through MAIN_shutdown.
    VSV_close ' SVG sources open in the editor: their files
    INSTANCE_shutdown

    BROWSER_cleanup

    _MOUSESHOW "DEFAULT"
    SCREEN 0
    CLS

    ' =====================================================================
    ' FREE MAIN SCREEN BUFFERS
    ' =====================================================================
    IF SCRN.CANVAS& < -1 THEN _FREEIMAGE SCRN.CANVAS&
    IF SCRN.PAINTING& < -1 THEN _FREEIMAGE SCRN.PAINTING&
    IF SCRN.GUI& < -1 THEN _FREEIMAGE SCRN.GUI&
    ' Font / glyph image caches (each holds _NEWIMAGE / _LOADIMAGE handles)
    FONT_PREVIEW_free_cache ' cached font-preview strip images
    TDF_free_cache          ' TheDraw (.TDF) rasterised glyph blocks
    CBF_free_cache          ' colour bitmap font (DPaint .BMP) sheets
    FONT_LIST_free_cache    ' cached _LOADFONT handles (size+style)
    CHARMAP_free_cache      ' character-map glyph cache
    ' SCRN.CURSOR& no longer allocated — cursors draw directly onto SCRN.CANVAS&

    ' =====================================================================
    ' FREE CACHED RENDER BUFFERS
    ' =====================================================================
    IF SCENE_CACHE& < -1 THEN _FREEIMAGE SCENE_CACHE&
    IF PG_CACHE_IMG& < -1 THEN _FREEIMAGE PG_CACHE_IMG&
    IF COMPOSITE_BUFFER& < -1 THEN _FREEIMAGE COMPOSITE_BUFFER&
    IF COMPOSITE_BELOW_CACHE& < -1 THEN _FREEIMAGE COMPOSITE_BELOW_CACHE&

    ' =====================================================================
    ' FREE TOOLBAR BUTTON IMAGES (all used slots)
    ' =====================================================================
    FOR i% = 0 TO UBOUND(GUI_TB) ' every button (TB_TOTAL stopped at 28 and leaked Smart Shapes, 29)
        IF GUI_TB(i%).iHnd& < -1 THEN _FREEIMAGE GUI_TB(i%).iHnd&
        IF GUI_TB(i%).iHndAlt& < -1 THEN _FREEIMAGE GUI_TB(i%).iHndAlt&
        IF i% <= UBOUND(TB_ICON_OVR) THEN
            IF TB_ICON_OVR(i%) < -1 THEN _FREEIMAGE TB_ICON_OVR(i%)
        END IF
    NEXT i%

    ' =====================================================================
    ' FREE LAYER IMAGES (pixel data + opacity cache)
    ' =====================================================================
    DIM li AS INTEGER
    FOR li% = 1 TO MAX_LAYERS
        IF LAYERS(li%).imgHandle& < -1 THEN _FREEIMAGE LAYERS(li%).imgHandle&
        IF LAYERS(li%).opacityCacheImg& < -1 THEN _FREEIMAGE LAYERS(li%).opacityCacheImg&
    NEXT li%

    ' =====================================================================
    ' FREE TOOL STATE IMAGES
    ' =====================================================================
    ' Move tool
    IF MOVE.SELECTION_IMAGE& < -1 THEN _FREEIMAGE MOVE.SELECTION_IMAGE&
    IF MOVE.PREVIEW_BUFFER& < -1 THEN _FREEIMAGE MOVE.PREVIEW_BUFFER&
    IF MOVE.ORIGINAL_IMAGE& < -1 THEN _FREEIMAGE MOVE.ORIGINAL_IMAGE&
    IF SCALE_ORIGINAL_IMAGE& < -1 THEN _FREEIMAGE SCALE_ORIGINAL_IMAGE&
    ' Selection / Clipboard
    IF CLIPBOARD.IMAGE& < -1 THEN _FREEIMAGE CLIPBOARD.IMAGE&
    IF MARQUEE.SELECTION_MASK& < -1 THEN _FREEIMAGE MARQUEE.SELECTION_MASK&
    ' Custom brush
    IF CUSTOM_BRUSH.IMAGE& < -1 THEN _FREEIMAGE CUSTOM_BRUSH.IMAGE&
    ' Image import
    IF IMG_IMPORT.IMAGE& < -1 THEN _FREEIMAGE IMG_IMPORT.IMAGE&
    IF IMG_IMPORT.PREVIEW_IMG& < -1 THEN _FREEIMAGE IMG_IMPORT.PREVIEW_IMG&
    ' Reference image
    IF REFIMG.IMAGE& < -1 THEN _FREEIMAGE REFIMG.IMAGE&
    ' Stroke opacity backup
    IF STROKE_BACKUP& < -1 THEN _FREEIMAGE STROKE_BACKUP&

    ' =====================================================================
    ' FREE GUI OVERLAY IMAGES
    ' =====================================================================
    ' Grid system
    IF GRID.imgHandle& < -1 THEN _FREEIMAGE GRID.imgHandle&
    IF GRID_LINES_IMG(1) < -1 THEN _FREEIMAGE GRID_LINES_IMG(1)
    IF GRID_LINES_IMG(2) < -1 THEN _FREEIMAGE GRID_LINES_IMG(2)
    IF PIXEL_GRID.imgHandle& < -1 THEN _FREEIMAGE PIXEL_GRID.imgHandle&
    ' Symmetry guides
    IF SYMMETRY.imgHandle& < -1 THEN _FREEIMAGE SYMMETRY.imgHandle&
    ' Transparency checkerboard (two-level cache: display + canvas-res blueprint)
    IF TRANSPARENCY.imgHandle& < -1 THEN _FREEIMAGE TRANSPARENCY.imgHandle&
    IF TRANSPARENCY.blueprint& < -1 THEN _FREEIMAGE TRANSPARENCY.blueprint&

    ' =====================================================================
    ' FREE ORGANIZER WIDGET IMAGES
    ' =====================================================================
    DIM oi AS INTEGER
    FOR oi% = 0 TO 7
        IF ORG_WIDGETS(oi%).imgHandles& < -1 THEN _FREEIMAGE ORG_WIDGETS(oi%).imgHandles&
        IF ORG_WIDGETS(oi%).imgHandle2& < -1 THEN _FREEIMAGE ORG_WIDGETS(oi%).imgHandle2&
        IF ORG_WIDGETS(oi%).imgHandle3& < -1 THEN _FREEIMAGE ORG_WIDGETS(oi%).imgHandle3&
        IF ORG_WIDGETS(oi%).imgHandle4& < -1 THEN _FREEIMAGE ORG_WIDGETS(oi%).imgHandle4&
    NEXT oi%
    ' Grid mode/snap organizer icons
    DIM gi AS INTEGER
    FOR gi% = 0 TO 3
        IF GRID_MODE_IMG_OFF&(gi%) < -1 THEN _FREEIMAGE GRID_MODE_IMG_OFF&(gi%)
        IF GRID_MODE_IMG_ON&(gi%) < -1 THEN _FREEIMAGE GRID_MODE_IMG_ON&(gi%)
        IF GRID_SNAP_IMG&(gi%) < -1 THEN _FREEIMAGE GRID_SNAP_IMG&(gi%)
    NEXT gi%

    ' =====================================================================
    ' FREE CURSOR IMAGES + LAYER PANEL ICONS
    ' =====================================================================
    _MOUSESHOW "DEFAULT"    ' Ensure using default system cursor before freeing cursors
    CURSOR_cleanup
    LAYER_PANEL_cleanup_icons

    ' =====================================================================
    ' FREE ALL FONT HANDLES
    ' =====================================================================
    ' _LOADFONT may return shared handle IDs for identical font requests.
    ' Free each loaded handle once to avoid double-free warnings on shutdown.
    DIM freedFontCount AS INTEGER
    DIM freedFontHandle(1 TO 32) AS LONG
    DIM fi             AS INTEGER
    DIM fontHandle     AS LONG
    DIM alreadyFreed   AS INTEGER

    freedFontCount% = 0

    fontHandle& = TEXT.FONT_HANDLE&
    IF fontHandle& > 16 THEN
        alreadyFreed% = FALSE
        FOR fi% = 1 TO freedFontCount%
            IF freedFontHandle(fi%) = fontHandle& THEN alreadyFreed% = TRUE: EXIT FOR
        NEXT fi%
        IF NOT alreadyFreed% THEN
            _FREEFONT fontHandle&
            freedFontCount% = freedFontCount% + 1
            freedFontHandle(freedFontCount%) = fontHandle&
        END IF
    END IF

    fontHandle& = TEXT.CUSTOM_FONT_HANDLE&
    IF fontHandle& > 16 THEN
        alreadyFreed% = FALSE
        FOR fi% = 1 TO freedFontCount%
            IF freedFontHandle(fi%) = fontHandle& THEN alreadyFreed% = TRUE: EXIT FOR
        NEXT fi%
        IF NOT alreadyFreed% THEN
            _FREEFONT fontHandle&
            freedFontCount% = freedFontCount% + 1
            freedFontHandle(freedFontCount%) = fontHandle&
        END IF
    END IF

    fontHandle& = CMD_FONT_HANDLE&
    IF fontHandle& > 16 THEN
        alreadyFreed% = FALSE
        FOR fi% = 1 TO freedFontCount%
            IF freedFontHandle(fi%) = fontHandle& THEN alreadyFreed% = TRUE: EXIT FOR
        NEXT fi%
        IF NOT alreadyFreed% THEN
            _FREEFONT fontHandle&
            freedFontCount% = freedFontCount% + 1
            freedFontHandle(freedFontCount%) = fontHandle&
        END IF
    END IF

    fontHandle& = STATUS_FONT&
    IF fontHandle& > 16 THEN
        alreadyFreed% = FALSE
        FOR fi% = 1 TO freedFontCount%
            IF freedFontHandle(fi%) = fontHandle& THEN alreadyFreed% = TRUE: EXIT FOR
        NEXT fi%
        IF NOT alreadyFreed% THEN
            _FREEFONT fontHandle&
            freedFontCount% = freedFontCount% + 1
            freedFontHandle(freedFontCount%) = fontHandle&
        END IF
    END IF

    fontHandle& = PALETTE_STRIP_FONT&
    IF fontHandle& > 16 THEN
        alreadyFreed% = FALSE
        FOR fi% = 1 TO freedFontCount%
            IF freedFontHandle(fi%) = fontHandle& THEN alreadyFreed% = TRUE: EXIT FOR
        NEXT fi%
        IF NOT alreadyFreed% THEN
            _FREEFONT fontHandle&
            freedFontCount% = freedFontCount% + 1
            freedFontHandle(freedFontCount%) = fontHandle&
        END IF
    END IF

    fontHandle& = MENU_BAR.fontHandle&
    IF fontHandle& > 16 THEN
        alreadyFreed% = FALSE
        FOR fi% = 1 TO freedFontCount%
            IF freedFontHandle(fi%) = fontHandle& THEN alreadyFreed% = TRUE: EXIT FOR
        NEXT fi%
        IF NOT alreadyFreed% THEN
            _FREEFONT fontHandle&
            freedFontCount% = freedFontCount% + 1
            freedFontHandle(freedFontCount%) = fontHandle&
        END IF
    END IF

    fontHandle& = LAYER_PANEL.fontHandle&
    IF fontHandle& > 16 THEN
        alreadyFreed% = FALSE
        FOR fi% = 1 TO freedFontCount%
            IF freedFontHandle(fi%) = fontHandle& THEN alreadyFreed% = TRUE: EXIT FOR
        NEXT fi%
        IF NOT alreadyFreed% THEN
            _FREEFONT fontHandle&
            freedFontCount% = freedFontCount% + 1
            freedFontHandle(freedFontCount%) = fontHandle&
        END IF
    END IF

    ' =====================================================================
    ' FREE SOUND HANDLES
    ' =====================================================================
    SOUND_close_all

    ' Flush + close the --perf log file (no-op when --perf wasn't enabled)
    PERF_log_close

    SYSTEM
END SUB

'$INCLUDE:'./_ALL.BM'
