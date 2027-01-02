''
' DRAW - CFG/CONFIG.BI
' =============================================================================
' UDT for configuration.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' Default config filename (can be overridden by --config / -c command line arg)
CONST CONFIG_FILE_DEFAULT$      = "DRAW.cfg"
CONST CONFIG_DEFAULT_FILE$      = "DRAW.cfg.default" ' Factory defaults template (shipped beside exe)
CONST CONFIG_USE_THEME_DEFAULT% = -32768

' Drag + drop results per target (Settings > General > Drag + Drop, [DRAG_DROP] in DRAW.cfg).
' The values are the Settings dropdown order. INPUT/DROP.BM routes by them.
CONST DROP_RES_CURRENT_WINDOW = 0 ' canvas / menu bar: open the file in this window
CONST DROP_RES_NEW_WINDOW     = 1 ' canvas / menu bar: open the file in a new window
CONST DROP_RES_NEW_LAYER      = 2 ' canvas / layer panel: a new layer holding the picture
CONST DROP_RES_FLOAT          = 3 ' canvas / layer panel: a floating selection on the current layer
CONST DROP_BIN_APPEND         = 0 ' bins: the hovered bin if empty, else the first free one
CONST DROP_BIN_DROPPED        = 1 ' bins: the bin under the pointer, replacing its brush

' OS-specific config filenames (checked before falling back to DRAW.cfg)
$IF MAC THEN
    CONST CONFIG_FILE_OS_SPECIFIC$ = "DRAW.macOS.cfg"
$ELSEIF LINUX THEN
    CONST CONFIG_FILE_OS_SPECIFIC$ = "DRAW.linux.cfg"
$ELSEIF WIN THEN
    CONST CONFIG_FILE_OS_SPECIFIC$ = "DRAW.windows.cfg"
$ELSE
    CONST CONFIG_FILE_OS_SPECIFIC$ = ""
$END IF

' Runtime config file path (set by command-line parsing below)
DIM SHARED CONFIG_FILE_PATH$
' Start with native path; fall back to beside-exe if native doesn't exist yet
' (pre-migration state). CONFIG_save will write to whichever path is set here.
IF _FILEEXISTS(PATHS_config$(CONFIG_FILE_DEFAULT$)) THEN
    CONFIG_FILE_PATH$ = PATHS_config$(CONFIG_FILE_DEFAULT$)
ELSEIF _FILEEXISTS(CONFIG_FILE_DEFAULT$) THEN
    ' Beside-exe config exists but hasn't been migrated yet — load from there.
    ' PATHS_migrate (called later from DRAW.BAS) will copy it to native dir.
    CONFIG_FILE_PATH$ = CONFIG_FILE_DEFAULT$
ELSE
    ' Neither exists — fresh install, use native path for initial save
    CONFIG_FILE_PATH$ = PATHS_config$(CONFIG_FILE_DEFAULT$)
END IF

' Flag: TRUE if --config / -c was used (so DRAW.BAS skips those args for file open)
DIM SHARED CMDLINE_CONFIG_ARG_COUNT%
CMDLINE_CONFIG_ARG_COUNT% = 0

' Flag: TRUE if --config-upgrade was requested
DIM SHARED CMDLINE_CONFIG_UPGRADE%
CMDLINE_CONFIG_UPGRADE% = FALSE

' Flag: TRUE if --reset-defaults was requested (delete config, use factory defaults)
DIM SHARED CMDLINE_RESET_DEFAULTS%
CMDLINE_RESET_DEFAULTS% = FALSE

' --option KEY=VALUE overrides are for THIS RUN: CONFIG_save writes the value
' the key had in the file (CFG_cli_guard_begin/_end), so a one-off override -
' or a QA test's - never becomes permanent. Collected by CONFIG_load.
CONST CFG_CLI_MAX = 64
DIM SHARED CFG_CLI_N AS INTEGER
DIM SHARED CFG_CLI_KEY(1 TO CFG_CLI_MAX)     AS STRING ' upper case
DIM SHARED CFG_CLI_VAL(1 TO CFG_CLI_MAX)     AS STRING ' the override
DIM SHARED CFG_CLI_FILEVAL(1 TO CFG_CLI_MAX) AS STRING ' the value in the config file
DIM SHARED CFG_CLI_INFILE(1 TO CFG_CLI_MAX)  AS INTEGER ' the file had the key
DIM SHARED CFG_CLI_GUARD_ON AS INTEGER

' Command-line canvas size override (--canvas-size WWWxHHH)
DIM SHARED CMDLINE_CANVAS_W%
DIM SHARED CMDLINE_CANVAS_H%
CMDLINE_CANVAS_W% = 0                                ' 0 = not specified on command line
CMDLINE_CANVAS_H% = 0

' Parse command-line args: --config / -c, --config-upgrade
' (Executed at include time, BEFORE CONFIG_load runs from SCREEN_init)
DIM CONFIG_cmdArgIdx%
DIM CONFIG_cmdArgCount%
DIM CONFIG_cmdArgVal$
CONFIG_cmdArgCount% = _COMMANDCOUNT
CONFIG_cmdArgIdx%   = 1
DO WHILE CONFIG_cmdArgIdx% <= CONFIG_cmdArgCount%
    CONFIG_cmdArgVal$ = _TRIM$(COMMAND$(CONFIG_cmdArgIdx%))

    IF LCASE$(CONFIG_cmdArgVal$) = "--config-upgrade" THEN
        CMDLINE_CONFIG_UPGRADE% = TRUE
        CMDLINE_CONFIG_ARG_COUNT% = CMDLINE_CONFIG_ARG_COUNT% + 1
        CONFIG_cmdArgIdx% = CONFIG_cmdArgIdx% + 1

    ELSEIF LCASE$(CONFIG_cmdArgVal$) = "--reset-defaults" THEN
        CMDLINE_RESET_DEFAULTS% = TRUE
        CMDLINE_CONFIG_ARG_COUNT% = CMDLINE_CONFIG_ARG_COUNT% + 1
        CONFIG_cmdArgIdx% = CONFIG_cmdArgIdx% + 1

    ELSEIF LCASE$(CONFIG_cmdArgVal$) = "--options-list" OR LCASE$(CONFIG_cmdArgVal$) = "--list-options" THEN
        ' Print the option registry (from DRAW.cfg.default) to the console and exit.
        ' Runs at include time, before any screen/GUI, so it's a clean CLI query.
        CONFIG_options_list_print
        SYSTEM

    ELSEIF LCASE$(CONFIG_cmdArgVal$) = "--canvas-size" THEN
        ' Parse --canvas-size WWWxHHH
        IF CONFIG_cmdArgIdx% + 1 <= CONFIG_cmdArgCount% THEN
            DIM CONFIG_canvasSizeArg$
            DIM CONFIG_canvasXPos%
            CONFIG_canvasSizeArg$ = _TRIM$(COMMAND$(CONFIG_cmdArgIdx% + 1))
            CONFIG_canvasXPos%    = INSTR(UCASE$(CONFIG_canvasSizeArg$), "X")
            IF CONFIG_canvasXPos% >= 2 THEN
                CMDLINE_CANVAS_W% = VAL(LEFT$(CONFIG_canvasSizeArg$, CONFIG_canvasXPos% - 1))
                CMDLINE_CANVAS_H% = VAL(MID$(CONFIG_canvasSizeArg$, CONFIG_canvasXPos% + 1))
                IF CMDLINE_CANVAS_W% < 1 THEN CMDLINE_CANVAS_W% = 0
                IF CMDLINE_CANVAS_H% < 1 THEN CMDLINE_CANVAS_H% = 0
                IF CMDLINE_CANVAS_W% > 4096 THEN CMDLINE_CANVAS_W% = 4096
                IF CMDLINE_CANVAS_H% > 4096 THEN CMDLINE_CANVAS_H% = 4096
            END IF
            CMDLINE_CONFIG_ARG_COUNT% = CMDLINE_CONFIG_ARG_COUNT% + 2
            CONFIG_cmdArgIdx% = CONFIG_cmdArgIdx% + 2
        ELSE
            CONFIG_cmdArgIdx% = CONFIG_cmdArgIdx% + 1
        END IF

    ELSEIF LCASE$(CONFIG_cmdArgVal$) = "--config" OR LCASE$(CONFIG_cmdArgVal$) = "-c" THEN
        ' Found --config / -c flag
        IF CONFIG_cmdArgIdx% + 1 <= CONFIG_cmdArgCount% THEN
            ' Next argument is the config file path
            CONFIG_FILE_PATH$ = _TRIM$(COMMAND$(CONFIG_cmdArgIdx% + 1))
            ' Remove surrounding quotes if present
            IF LEFT$(CONFIG_FILE_PATH$, 1) = CHR$(34) AND RIGHT$(CONFIG_FILE_PATH$, 1) = CHR$(34) THEN
                CONFIG_FILE_PATH$ = MID$(CONFIG_FILE_PATH$, 2, LEN(CONFIG_FILE_PATH$) - 2)
            END IF
            CMDLINE_CONFIG_ARG_COUNT% = CMDLINE_CONFIG_ARG_COUNT% + 2 ' --config + value

            ' Check if the specified config file exists
            IF NOT _FILEEXISTS(CONFIG_FILE_PATH$) THEN
                ' Prompt user: create it or exit?
                DIM CONFIG_msgResult%
                CONFIG_msgResult% = DRAW_message_box_ex%("Config File Not Found", _
                    "Config file not found:" + CHR$(10) + CHR$(10) + _
                    _CWD$ + "/" + CONFIG_FILE_PATH$ + CHR$(10) + CHR$(10) + _
                    "Create it with default settings?", MB_BTN_YES_NO, MB_ICON_WARNING, "CREATE IT|QUIT")
                IF CONFIG_msgResult% = MB_RESULT_1 THEN
                    ' User chose Yes - will be created by CONFIG_load with defaults
                ELSE
                    ' User chose No - exit program
                    SYSTEM
                END IF
            END IF
        ELSE
            ' --config / -c without a value - show error and exit
            DRAW_error "Missing Config Path", _
                "The --config / -c argument requires a file path." + CHR$(10) + CHR$(10) + _
                "Usage: DRAW --config DRAW.macOS.cfg" + CHR$(10) + _
                "       DRAW -c DRAW.linux.cfg"
            SYSTEM
        END IF
        CONFIG_cmdArgIdx% = CONFIG_cmdArgIdx% + 2

    ELSE
        CONFIG_cmdArgIdx% = CONFIG_cmdArgIdx% + 1
    END IF
LOOP

' OS-specific config auto-detection (only if --config was NOT explicitly passed)
' Priority: --config arg > OS-specific file in native dir > OS-specific beside exe > default
IF CMDLINE_CONFIG_ARG_COUNT% = 0 OR (CMDLINE_CONFIG_UPGRADE% AND CMDLINE_CONFIG_ARG_COUNT% = 1) THEN
    ' No --config was specified — check for OS-specific config file
    IF CONFIG_FILE_OS_SPECIFIC$ <> "" THEN
        IF _FILEEXISTS(PATHS_config$(CONFIG_FILE_OS_SPECIFIC$)) THEN
            CONFIG_FILE_PATH$ = PATHS_config$(CONFIG_FILE_OS_SPECIFIC$)
        ELSEIF _FILEEXISTS(CONFIG_FILE_OS_SPECIFIC$) THEN
            ' Fallback: check beside executable (pre-migration)
            CONFIG_FILE_PATH$ = CONFIG_FILE_OS_SPECIFIC$
        END IF
    END IF
END IF

' --- Per-instance isolated config (multi-instance support) -----------------------
' A secondary instance (INST.id > 1, from an in-app "New Window" or --instance N) gets
' its OWN config file so concurrent instances never clobber each other's settings /
' recent-files list (CONFIG_save truncate-rewrites at ~100 sites during normal use).
' The file is SEEDED from the primary's current config on first launch, then diverges.
' INST.id == 1 keeps the normal config path (100% backward compatible). An explicit
' --config always wins (the user is managing isolation themselves).
IF INST.id% > 1 AND CMDLINE_CONFIG_ARG_COUNT% = 0 THEN
    DIM instBaseCfg$, instCfgPath$, instTag$
    instBaseCfg$ = CONFIG_FILE_PATH$
    instTag$     = ".instance-" + _TRIM$(STR$(INST.id%))
    IF RIGHT$(UCASE$(instBaseCfg$), 4) = ".CFG" THEN
        instCfgPath$ = LEFT$(instBaseCfg$, LEN(instBaseCfg$) - 4) + instTag$ + ".cfg"
    ELSE
        instCfgPath$ = instBaseCfg$ + instTag$
    END IF
    ' Seed from the primary's config on first launch (if the base exists and ours doesn't).
    IF NOT _FILEEXISTS(instCfgPath$) THEN
        IF _FILEEXISTS(instBaseCfg$) THEN PATHS_copy_file instBaseCfg$, instCfgPath$
    END IF
    CONFIG_FILE_PATH$ = instCfgPath$
END IF

' --reset-defaults: delete existing config file so CONFIG_load regenerates from defaults
IF CMDLINE_RESET_DEFAULTS% THEN
    IF _FILEEXISTS(CONFIG_FILE_PATH$) THEN
        KILL CONFIG_FILE_PATH$
    END IF
    ' Also check for OS-specific config beside exe
    IF CONFIG_FILE_OS_SPECIFIC$ <> "" THEN
        IF _FILEEXISTS(CONFIG_FILE_OS_SPECIFIC$) THEN
            KILL CONFIG_FILE_OS_SPECIFIC$
        END IF
        IF _FILEEXISTS(PATHS_config$(CONFIG_FILE_OS_SPECIFIC$)) THEN
            KILL PATHS_config$(CONFIG_FILE_OS_SPECIFIC$)
        END IF
    END IF
    ' Also delete the base default if it exists beside exe
    IF _FILEEXISTS(CONFIG_FILE_DEFAULT$) THEN
        KILL CONFIG_FILE_DEFAULT$
    END IF
    IF CONFIG_FILE_PATH$ <> PATHS_config$(CONFIG_FILE_DEFAULT$) THEN
        IF _FILEEXISTS(PATHS_config$(CONFIG_FILE_DEFAULT$)) THEN
            KILL PATHS_config$(CONFIG_FILE_DEFAULT$)
        END IF
    END IF
END IF

' Animation: the keyframe lanes' colours out of the box (X Y SCALE X SCALE Y ROTATE OPACITY TINT PIVOT X PIVOT Y VOLUME PAN)
CONST ANIM_LANE_COLORS_DEFAULT = "E06A6A,6AC46A,E0A050,C8C050,6AA6E6,BEBEBE,D27AD2,50C2C2,8C8CE6,90D890,E69090"

TYPE DRAW_CONFIG
    THEME                           AS STRING         ' Active theme directory name (e.g. "DEFAULT")
    WORKSPACE                       AS STRING         ' Last workspace id (CFG/WORKSPACE); DRAW reopens in it. "default" = no overlay
    WORKSPACE_PIXEL                 AS STRING         ' Last workspace that was not TEXTMODE: DRAW starts in it when left in TEXTMODE ("" = home)
    WORKSPACE_HOME                  AS STRING         ' Home workspace (Leave Workspace, a missing remembered one); not "default" = the plain Default is left out of the lists
    STOCK_DEFAULT_LAYOUT            AS INTEGER        ' TRUE = Default keeps the stock panel layout: moving / docking / resizing panels there goes into the CURRENT workspace
    WORKSPACE_TEXTMODE_ON_OPEN      AS INTEGER        ' TRUE = a file opened on a TEXTMODE layer switches to the TEXTMODE workspace (Ctrl+Shift+F12)
    WORKSPACE_SAVE_PROMPT           AS INTEGER        ' TRUE = on exit in a modified CURRENT workspace, offer to save it under a name
    WORKFLOW_BAR                    AS INTEGER        ' TRUE = the workflow buttons strip at the top of the toolbox (GUI/WORKFLOW)
    WORKFLOW_BUTTONS                AS STRING         ' its buttons: workspace ids, comma list (max 8; "" / NONE = no strip)
    FULLSCREEN                      AS INTEGER        ' TRUE = fullscreen, FALSE = windowed
    SPLASH_ENABLED                  AS INTEGER        ' TRUE = show splash screen on startup (default TRUE)
    NEW_IMAGE_ON_STARTUP            AS INTEGER        ' TRUE = File > New's NEW IMAGE dialog opens when DRAW starts with no file (default TRUE; Rick 2026-12-07)
    NEW_IMAGE_FOLDED                AS STRING         ' NEW IMAGE: the sections left folded (|GRID|TEXT|)
    UI_SCALE                        AS INTEGER        ' MASTER scale (0 = auto, 1-8). Drives DISPLAY_SCALE + TOOLBAR_SCALE; dialog/browser scales derive from it.
    HIDPI_AWARE                     AS INTEGER        ' OBSOLETE (QB64-PE #786 handles DPI): read from old configs, ignored
    LAYOUT_LOCKED                   AS INTEGER        ' TRUE = panels / floating windows cannot be dragged or resized (View > Lock Layout, Ctrl+Shift+L)
    PANEL_HANDLE_DWELL_MS            AS INTEGER        ' ms the pointer rests on a dock handle before its grip / outline shows (0 = at once; GUI/DOCK DOCK_grip_busy%)
    SNAP_PANEL_EDGES                AS INTEGER        ' TRUE = a dragged floating window snaps to other windows' edges and is kept from overlapping them (View > Snap Panel Edges)
    LINUX_HIDPI_SCALE               AS INTEGER        ' [Linux] TRUE = auto-detect the desktop's display-scale (KDE Xft.dpi / Qt/GDK scale) and apply it so a fractional-scaled (e.g. Kubuntu 150%) display sizes DRAW's UI correctly. Default FALSE (opt-in; no effect at 100% or on Windows/macOS).
    DISPLAY_SCALE                   AS INTEGER        ' 0 = auto-detect, 1-8 = explicit scale (canvas magnification)
    DISPLAY_SCALE_MAX               AS INTEGER        ' Maximum allowed scale (default 8)
    DISPLAY_SCALE_CHANGED           AS INTEGER        ' Runtime flag: scale changed during session
    TOOLBAR_SCALE                   AS INTEGER        ' RESOLVED toolbar/chrome scale (runtime; written by SCALE_resolve). Read by chrome widgets + dialog auto-derive.
    TOOLBAR_SCALE_OVR               AS INTEGER        ' OVERRIDE: persisted "TOOLBAR_SCALE" key (0 = use SCALE_RATIO_*, 1-4 = force chrome scale)
    FD_FONT_SCALE                   AS INTEGER        ' OVERRIDE: modal file dialog font scale (0 = use SCALE_RATIO_FD_FONT, 1-4 explicit)
    FD_ICON_SCALE                   AS INTEGER        ' OVERRIDE: modal file dialog icon scale (0 = use SCALE_RATIO_FD_ICON, 1-4 explicit)
    ' --- Per-widget UI scale ratios (unified scaling) -----------------------
    ' Effective scale for each widget = ROUND(master * ratio), clamped 1-4
    ' (canvas 1-8). master = UI_SCALE (or the auto-detected display scale when
    ' UI_SCALE = 0). A legacy *_SCALE override (>0) wins over its ratio. Tune
    ' these in DRAW.cfg to resize individual widgets; defaults keep the UI
    ' unified. See OUTPUT/SCALE.BM (SCALE_resolve_all).
    SCALE_RATIO_CANVAS              AS SINGLE         ' canvas/window magnification vs master (1.0 = equal to master)
    SCALE_RATIO_TOOLBAR             AS SINGLE         ' toolbar icons/buttons
    SCALE_RATIO_ORGANIZER           AS SINGLE         ' organizer strip
    SCALE_RATIO_DRAWER              AS SINGLE         ' drawer bins
    SCALE_RATIO_FLYOUT              AS SINGLE         ' subtool flyout
    SCALE_RATIO_TOOLTIP             AS SINGLE         ' tooltips
    SCALE_RATIO_PREVIEW             AS SINGLE         ' preview window chrome
    SCALE_RATIO_MIXER               AS SINGLE         ' color mixer chrome
    SCALE_RATIO_DIALOG              AS SINGLE         ' generic modal dialog chrome
    SCALE_RATIO_ABOUT               AS SINGLE         ' about dialog
    SCALE_RATIO_NEW_IMAGE           AS SINGLE         ' File > New's NEW IMAGE dialog
    SCALE_RATIO_PALETTE_PICKER      AS SINGLE         ' palette picker dialog
    SCALE_RATIO_FD_FONT             AS SINGLE         ' modal file dialog font
    SCALE_RATIO_FD_ICON             AS SINGLE         ' modal file dialog icons
    SCALE_RATIO_COLORPICK           AS SINGLE         ' color picker dialog
    SCALE_RATIO_MSGBOX              AS SINGLE         ' message box dialog
    SCALE_RATIO_INPUTBOX            AS SINGLE         ' input box dialog
    SCALE_RATIO_BROWSER             AS SINGLE         ' docked browser render scale
    SCALE_RATIO_BROWSER_FONT        AS SINGLE         ' docked browser font
    SCALE_RATIO_BROWSER_ICON        AS SINGLE         ' docked browser icons
    FD_FONT                         AS INTEGER        ' File dialog font (0 = default 16, 8 = 8x8, 16 = 8x16)
    FD_DIALOG_W                     AS INTEGER        ' File dialog width in pixels (0 = auto 60% of window)
    FD_DIALOG_H                     AS INTEGER        ' File dialog height in pixels (0 = auto 70% of window)
    FD_DIALOG_LAST_X                AS INTEGER        ' Last modal file dialog X position (−1 = auto-center)
    FD_DIALOG_LAST_Y                AS INTEGER        ' Last modal file dialog Y position (−1 = auto-center)
    FILE_ICONS_LIST                 AS INTEGER        ' Icon size 1-5 in LIST of the file windows and the BROWSER panel (Ctrl+wheel there)
    FILE_ICONS_DETAILS              AS INTEGER        ' ... in DETAILS
    FILE_ICONS_PLACES               AS INTEGER        ' ... in the places at the left
    FD_DIALOG_PLACES_W              AS INTEGER        ' Last modal file dialog places pane width (0 = auto)
    FD_DIALOG_PREVIEW_W             AS INTEGER        ' Last modal file dialog preview pane width (0 = auto)
    FD_DIALOG_PLACES_MIN_W          AS INTEGER        ' Minimum modal file dialog places pane width (0 = library default)
    FD_DIALOG_PREVIEW_MIN_W         AS INTEGER        ' Minimum modal file dialog preview pane width (0 = library default)
    NUDGE_N                         AS INTEGER        ' Multi-pixel nudge distance (default 10)
    TRACKPAD_PAN                    AS INTEGER        ' [macOS] two fingers move the canvas, a pinch zooms; FALSE = they are a mouse wheel (INPUT/TRACKPAD)
    TRACKPAD_GLIDE                  AS INTEGER        ' [macOS] ... and after a flick it glides on a little
    SIXEL_FIT                       AS STRING         ' EXPORT, sixel: FIT TO, LETTER, prompt row, even pixels, own columns, own rows
    TRACKPAD_HAPTIC                 AS INTEGER        ' [macOS] the trackpad ticks when a drag snaps, a pinch comes to 100%
    MOUSE_TILT_AXIS                 AS INTEGER        ' _MOUSEWHEEL axis for horizontal wheel-tilt (default 1 = horizontal; 0 = disable tilt).
    NUM_LAYERS                      AS INTEGER        ' Initial number of layers on new file
    FPS_LIMIT                       AS INTEGER        ' Maximum frames per second when active (default 30)
    FPS_IDLE                        AS INTEGER        ' Reduced FPS when idle - also how often input is polled then (default 60)
    FPS_CURSOR                      AS INTEGER        ' Frame rate for cursor-only movement / hover (default 60)
    FPS_DIALOG                      AS INTEGER        ' FPS for modal dialogs (default 60)
    SCREEN_WIDTH                    AS INTEGER        ' Viewport width in pixels (0 = auto-detect)
    SCREEN_HEIGHT                   AS INTEGER        ' Viewport height in pixels (0 = auto-detect)
    WIN_MIN_WIDTH                   AS INTEGER        ' Minimum viewport width (0 = use 320)
    WIN_MIN_HEIGHT                  AS INTEGER        ' Minimum viewport height (0 = use 200)
    WIN_MAX_WIDTH                   AS INTEGER        ' Maximum viewport width (0 = unlimited)
    WIN_MAX_HEIGHT                  AS INTEGER        ' Maximum viewport height (0 = unlimited)
    DEFAULT_PALETTE                 AS STRING         ' Default palette name to load on startup
    PALETTE_CHIP_WIDTH              AS INTEGER        ' Width of each color chip in palette strip
    PALETTE_CHIP_HEIGHT             AS INTEGER        ' Height of each color chip in palette strip
    PALETTE_MAX_CHIPS_PER_ROW       AS INTEGER        ' Maximum color chips per row in strip
    PALETTE_MAX_ROWS                AS INTEGER        ' Maximum palette strip rows (1-8)
    PALETTE_STRIP_EDGE              AS INTEGER        ' where the palette strip docks: 0 bottom, 1 top, 2 left, 3 right (PSTRIP_*)
    PALETTE_MIN_ROWS                AS INTEGER        ' Minimum palette strip rows always shown
    PALETTE_CHIPS_ROW_THRESHOLD     AS INTEGER        ' Start new row every N chips
    PALETTE_DEFAULT_BG_TRANSPARENT  AS INTEGER        ' TRUE = default BG is transparent
    PALETTE_PICKER_CHIP_SIZE        AS INTEGER        ' Chip size in palette picker dialog (8-48)
    PALETTE_PICKER_CHIP_PADDING     AS INTEGER        ' Padding between chips in palette picker
    PALETTE_PICKER_COLUMNS          AS INTEGER        ' Number of columns in palette picker grid
    ANGLE_SNAP_DEGREES              AS INTEGER        ' Angle snapping increment in degrees
    ANGLE_SNAP_PIXEL_ART            AS INTEGER        ' TRUE = snap to pixel-art angles (integer slope ratios)
    ' Layer panel settings
    LAYER_PANEL_WIDTH               AS INTEGER        ' Width of layer panel in pixels (min 100)
    LAYER_NAME_MAX_LEN              AS INTEGER        ' Max layer name length (1-64, default 32)
    LAYER_GROUP_INDENT              AS INTEGER        ' Per-level indent for nested groups in px (0 = use theme, 4-32)
    LAYER_THUMBNAILS                AS INTEGER        ' Layer panel thumbnails: 0 off, 1 tiny (16 px), 2 small (32 px), 3 medium (48 px)
    LAYER_THUMB_FIT                 AS INTEGER        ' What a thumbnail shows: 0 the layer's content (zoomed), 1 the whole canvas / frame
    LAYER_THUMB_MIN_CROP            AS INTEGER        ' Content thumbnails: the crop is at least this many canvas px each way (caps the zoom; 1 = no cap)
    LAYER_PANEL_BAR                 AS INTEGER        ' The layer bar (blend / show-hide all / lock all / opacity): 0 off, 1 at the top of the Layers panel, 2 at the bottom
    GROUP_DRAW_NOTIFY               AS INTEGER        ' TRUE = alert when a drawing tool is used on a group header layer
    GROUP_DRAW_AUTO_LAYER           AS INTEGER        ' TRUE = auto-create a layer inside the group and draw on that instead
    DOCK_ROWS_FULL_WIDTH            AS INTEGER        ' (Settings only - never its own key: the arrangement's ROWSPAN, GUI/DOCK DOCK_ROWS_FULL) top / bottom dock rows span the window
    LAYERS_PANEL_DOCK_EDGE          AS STRING         ' "LEFT" or "RIGHT" (default : "LEFT")
    TOOLBOX_DOCK_EDGE               AS STRING         ' "LEFT" or "RIGHT" (default : "RIGHT")
    TOOLBOX_COLUMNS                 AS INTEGER        ' Toolbox button columns (1-8, default 4; more are added when the buttons don't fit the height)
    TOOLBARS_ZOOM                   AS INTEGER        ' Customize Toolbars: the pictures in its lists 1-8 times their size
    TOOLBARS_SIMULATED              AS INTEGER        ' Customize Toolbars' lists show the buttons' state (framed = on, dim = not available); off = just the pictures
    BUTTONS_UNIVERSAL               AS INTEGER        ' the toolbox / edit bar / advanced bar show the lists below in every workspace (View > Same Buttons in Every Workspace)
    TOOLBOX_BUTTONS                 AS STRING         ' ... the toolbox's buttons ([TOOLBOX] BUTTONS= names; "" = the stock ones)
    EDIT_BAR_ORDER                  AS STRING         ' ... the edit bar's ([EDIT_BAR] ORDER= names)
    ADV_BAR_ORDER                   AS STRING         ' ... the advanced bar's ([ADVANCED_BAR] ORDER= names)
    PANELS_BAR_ORDER                AS STRING         ' ... the PANELS bar's ([PANELS_BAR] ORDER= names; GUI/CMDBARS)
    IO_BAR_ORDER                    AS STRING         ' ... the I/O bar's ([IO_BAR] ORDER= names)
    ' Grid settings
    GRID_COLOR_FG                   AS _UNSIGNED LONG ' Grid foreground color (hex RGB, 0 = use theme)
    GRID_OPACITY                    AS INTEGER        ' Grid line opacity 0-255 (0 = use theme)
    GRID_SIZE_X                     AS INTEGER        ' Grid cell width in pixels (0 = use theme)
    GRID_SIZE_Y                     AS INTEGER        ' Grid cell height in pixels (0 = use theme)
    GRID_OFFSET_X                   AS INTEGER        ' Grid X origin offset in canvas pixels (can be negative)
    GRID_OFFSET_Y                   AS INTEGER        ' Grid Y origin offset in canvas pixels (can be negative)
    FILL_DITHER                     AS STRING         ' Fill Adjust's dither: "mode,amount%,offsetX,offsetY" (mode -1 = off)
    FILL_PRESETS                    AS STRING         ' Fill Adjust presets 1-9 (D+Shift+1-9 / D+1-9), "|" between them
    ' Pixel grid settings
    PIXELGRID_COLOR_FG              AS _UNSIGNED LONG ' Pixel grid line color (hex RGB, 0 = use theme)
    PIXELGRID_OPACITY               AS INTEGER        ' Pixel grid line opacity 0-255 (0 = use theme)
    ' Crosshair settings
    CROSSHAIR_FG                    AS _UNSIGNED LONG ' Crosshair line color (hex RGB, 0 = use theme)
    CROSSHAIR_OPACITY               AS INTEGER        ' Crosshair line opacity 0-255 (0 = use theme)
    CROSSHAIR_FONT                  AS STRING         ' Crosshair text font filename (empty = use theme/global font)
    CROSSHAIR_FONT_SIZE             AS INTEGER        ' Crosshair text font size in pixels
    CROSSHAIR_FONT_FG               AS _UNSIGNED LONG ' Crosshair text color (hex RGB, 0 = use theme)
    CROSSHAIR_FONT_STROKE_FG        AS _UNSIGNED LONG ' Crosshair text outline color (hex RGB, 0 = use theme)
    CROSSHAIR_FONT_STROKE_WIDTH     AS INTEGER        ' Crosshair text outline width in pixels
    CROSSHAIR_FONT_OFFSET_X         AS INTEGER        ' Crosshair text X offset from cursor (CONFIG_USE_THEME_DEFAULT = use theme)
    CROSSHAIR_FONT_OFFSET_Y         AS INTEGER        ' Crosshair text Y offset from cursor (CONFIG_USE_THEME_DEFAULT = use theme)
    CROSSHAIR_ANGLE                 AS SINGLE         ' Crosshair rotation angle in degrees (0 = use theme)
    CROSSHAIR_OUTLINE_FG            AS _UNSIGNED LONG ' Crosshair outline stroke color (hex RGB, 0 = use theme)
    CROSSHAIR_OUTLINE_OPACITY       AS INTEGER        ' Crosshair outline stroke opacity 0-255 (0 = use theme)
    CROSSHAIR_OUTLINE_WIDTH         AS INTEGER        ' Crosshair outline stroke width in pixels
    ' Picker loupe settings
    PICKER_LOUPE_ZOOM_LEVEL         AS INTEGER        ' Loupe zoom factor (1-8)
    PICKER_LOUPE_RECT_X_OFFSET      AS INTEGER        ' Loupe X offset from cursor in screen pixels
    PICKER_LOUPE_RECT_Y_OFFSET      AS INTEGER        ' Loupe Y offset from cursor in screen pixels
    PICKER_LOUPE_RECT_WIDTH         AS INTEGER        ' Loupe rectangle width in screen pixels
    PICKER_LOUPE_RECT_HEIGHT        AS INTEGER        ' Loupe rectangle height in screen pixels
    PICKER_LOUPE_RGBA_X             AS INTEGER        ' RGB text X offset relative to loupe
    PICKER_LOUPE_RGBA_Y             AS INTEGER        ' RGB text Y offset relative to loupe
    PICKER_LOUPE_FONT               AS STRING         ' Loupe font filename override (empty = global)
    PICKER_LOUPE_FONT_SIZE          AS INTEGER        ' Loupe font size in pixels
    PICKER_LOUPE_FONT_FG            AS _UNSIGNED LONG ' Loupe label foreground color
    PICKER_LOUPE_FONT_BG            AS _UNSIGNED LONG ' Loupe label background color
    PICKER_LOUPE_FONT_STROKE_FG     AS _UNSIGNED LONG ' Loupe label outline color
    PICKER_LOUPE_FONT_STROKE_WIDTH  AS INTEGER        ' Loupe label outline width in pixels
    PICKER_LOUPE_RECT_STROKE_FG     AS _UNSIGNED LONG ' Loupe border color
    PICKER_LOUPE_RECT_STROKE_WIDTH  AS INTEGER        ' Loupe border width in pixels
    PICKER_LOUPE_PIXEL_PICKUP_COLOR AS _UNSIGNED LONG ' Loupe sampled-pixel marker color
    ' Grid mode and angle
    GRID_ANGLE                      AS SINGLE         ' Grid rotation angle in degrees (0 = use theme)
    GRID_MODE                       AS INTEGER        ' Grid geometry mode (0 = square,1 = diagonal,2 = iso,3 = hex)
    GRID_CELL_FILL                  AS INTEGER        ' Grid cell fill mode (0 = off, 1 = on)
    GRID_ON_TOP                     AS INTEGER        ' Grid renders on top of art (1 = on top, 0 = behind art)
    PREVIEW_SHOWS_FRAME             AS INTEGER        ' Animation: the Preview window shows the current frame on a sheet with frames (ANIM > Preview Shows Frame)
    FRAME_GRID                      AS INTEGER        ' Animation: show the frame grid (cell borders, numbers, current frame) on a sheet with frames (View > Frame Grid)
    LIGHTBOX                        AS INTEGER        ' Animation: lightbox view (strip, transport bar, 3/5/7 panes) on a sheet with frames (ANIM > Lightbox, Num 0)
    XSHEET                          AS INTEGER        ' Animation: the lightbox's top band is the X-sheet (frames x layers), not the strip (ANIM > X-Sheet, Num 8)
    LIGHTBOX_PANES                  AS INTEGER        ' Animation: lightbox editor panes 1 / 3 / 5 / 7 (ANIM > Lightbox Panes, Num *; 1 = ANIM > Big Frame + X-Sheet)
    LB_STRIP_PCT                    AS SINGLE         ' Animation: the lightbox's frame strip, % of the height the transport bar leaves (0 = auto); drag its edge
    LB_STRIP_FLOW                   AS INTEGER        ' Animation: the strip's cells: 0 a tray (across, then down), 1 one row (across only)
    LB_STRIP_MIN_CELL               AS INTEGER        ' Animation: the tray shrinks its cells to fit every frame, down to this height (px)
    LB_STRIP_CELL                   AS INTEGER        ' Animation: the strip's cell height, px (0 = fitted to the band); Ctrl+wheel over the strip
    XSHEET_BAND_PCT                 AS SINGLE         ' Animation: the X-sheet band, % of the height the transport bar leaves (0 = auto); drag its edge
    XSHEET_ROWS                     AS INTEGER        ' Animation: the X-sheet's layer and SOUND rows: 0 text height, 1 / 2 / 3 a tiny / small / medium thumbnail (Ctrl+Shift+wheel)
    XSHEET_FIT_ALL                  AS INTEGER        ' Animation: the X-sheet's default zoom shows every frame across (Settings > Animation; the slider / Ctrl+wheel still zoom)
    XSHEET_LANE_THUMBS              AS INTEGER        ' Animation: the X-sheet's main layer row on a layer with lanes: 0 off, 1 a thumbnail at each lane key, 2 at each frame the lanes change the layer (drawn through the lanes)
    XSHEET_CONTRAST                 AS INTEGER        ' Animation: the X-sheet's grid / guides / faint lines, -80..100 (0 = the theme as is; Ctrl+Alt+Shift+wheel over the X-sheet, Settings > Animation)
    ANIM_LANE_THICKNESS             AS INTEGER        ' Animation: the X-sheet's keyframe lane curves, in px (1..4; Settings > Animation)
    ANIM_WIDGET_OPACITY             AS INTEGER        ' Animation: the transform widget's opacity, % (10..100) at start and after Ctrl+Alt+Shift+middle-click (Settings > Animation)
    ANIM_LANE_COLORS                AS STRING         ' Animation: each keyframe lane's colour (X Y SCALE X SCALE Y ROTATE OPACITY TINT PIVOT X PIVOT Y VOLUME PAN), RRGGBB comma list; empty / 0 = the theme (Settings > Animation)
    XSHEET_ZOOM                     AS SINGLE         ' Animation: the X-sheet's time line, px per tick (0 = the default, a thumbnail a tick); its header slider / Ctrl+wheel
    XSHEET_NAME_W                   AS INTEGER        ' Animation: the X-sheet's layer-name column, px (0 = auto); drag its edge
    CLIP_FRAME_LIGHTBOX             AS INTEGER        ' Animation: a stroke in a lightbox pane stays inside its frame (ANIM > Clip Strokes to the Frame in the Lightbox)
    CLIP_FRAME_SHEET                AS INTEGER        ' Animation: a stroke in sheet view stays inside the frame it starts in (ANIM > Clip Strokes to the Frame in Sheet View)
    ONION_SKIN                      AS INTEGER        ' Animation: the lightbox's current pane shows the frames before / after it (ANIM > Onion Skin, Num /)
    ANIM_SOUND_VOLUME               AS INTEGER        ' Animation: the soundtrack's volume 0-100 (ANIM > Soundtrack...)
    ONION_BEFORE                    AS INTEGER        ' Animation: onion skin frames before the current one (0-5)
    ONION_AFTER                     AS INTEGER        ' Animation: onion skin frames after the current one (0-5)
    ONION_OPACITY                   AS INTEGER        ' Animation: onion skin opacity % of the nearest frame (5-100; farther frames fade)
    ONION_TINT                      AS INTEGER        ' Animation: onion skin tint - frames before red, after blue (ANIM > Onion Skin Red / Blue Tint)
    ANIM_EXPORT_SCALE               AS INTEGER        ' Animation: exports scale every pixel 1x / 2x / 4x, nearest (ANIM > Export Scale)
    ' Transparency checkerboard settings
    TRANSPARENCY_CHECK_COLOR1       AS _UNSIGNED LONG ' Light checkerboard color
    TRANSPARENCY_CHECK_COLOR2       AS _UNSIGNED LONG ' Dark checkerboard color
    TRANSPARENCY_FLAT_COLOR         AS _UNSIGNED LONG ' Checks off: what see-through looks like (0 = the two check colors' average)
    TRANSPARENCY_CHECK_SIZE_X       AS INTEGER        ' Checkerboard square width (0 = use theme)
    TRANSPARENCY_CHECK_SIZE_Y       AS INTEGER        ' Checkerboard square height (0 = use theme)
    SYSTEM_SHOW_CLASHES             AS INTEGER        ' a document whose system has rules: outline the cells that break them (View > SYSTEM CLASHES)
    TRANSPARENCY_SHOW               AS INTEGER        ' Checkerboard shown (FALSE = one flat tone, the two colors' average)
    TRANSPARENCY_OPACITY            AS INTEGER        ' Checkerboard strength 0-255 (255 = the colors as set, 0 = one flat tone)
    ' Scrollbar settings
    SCROLLBAR_BG                    AS _UNSIGNED LONG ' Scrollbar track background color (hex RGB, 0 = default)
    SCROLLBAR_HANDLE_FG             AS _UNSIGNED LONG ' Scrollbar thumb/handle color (hex RGB, 0 = default)
    SCROLLBAR_OPACITY               AS INTEGER        ' Scrollbar overall opacity 0-255 (0 = use default 180)
    ' Sound / music settings
    SOUNDS_ENABLED                  AS INTEGER        ' TRUE = -1 / FALSE = 0 (default 0 = off)
    SOUNDS_VOLUME                   AS INTEGER        ' Volume percent 0-100 (default 35)
    SOUNDS_MUTED                    AS INTEGER        ' TRUE = -1 / FALSE = 0 (mute SFX without disabling)
    MUSIC_ENABLED                   AS INTEGER        ' TRUE = -1 / FALSE = 0 (default 0 = off)
    MUSIC_VOLUME                    AS INTEGER        ' Volume percent 0-100 for music (default 35)
    MUSIC_MUTED                     AS INTEGER        ' TRUE = -1 / FALSE = 0 (mute music without stopping)
    MUSIC_LOOP                      AS INTEGER        ' TRUE = the playing track starts again at its end (no next one)
    MIDI_SF2_FILE                   AS STRING * 256   ' Optional SoundFont2 path for MIDI playback; empty = built-in OPL3
    SEASONAL_MUSIC                  AS INTEGER        ' TRUE = the seasonal playlist plays in place of the theme's music (CORE/SEASONS-MUSIC)
    SEASONAL_MUSIC_PLAYLIST         AS STRING         ' its ticked holiday years, "CHRISTMAS/2026,HALLOWEEN/2026" (none = the holiday in season)
    SEASONAL_MUSIC_DIR              AS STRING         ' the seasons music folder ("" = ASSETS/MUSIC/SEASONS)
    SEASONAL_EMOJI                  AS INTEGER        ' the menu bar's holiday emoji: 0 in season, 1 always, 2 never
    SEASONAL_MUSIC_AUTO             AS INTEGER        ' TRUE = a holiday in season plays its music by itself while music is on
    SEASONAL_MUSIC_SKIP             AS STRING         ' the season turned off from the emoji ("CHRISTMAS 2026"): no auto music in it
    ' Default startup settings
    DEFAULT_TOOL                    AS INTEGER        ' Default tool on startup (1 = brush, 2 = fill, 3 = dot, etc.)
    DEFAULT_BRUSH_SIZE              AS INTEGER        ' Default brush size index (1-BRUSH_SIZE_COUNT = 1..101 px)
    DEFAULT_BRUSH_SHAPE             AS INTEGER        ' Default brush shape (0 = circle, 1 = square)
    DEFAULT_BRUSH_EDGES             AS INTEGER        ' TRUE = show brush edge preview (` toggle); persisted across restarts
    DEFAULT_DRAW_MODE               AS INTEGER        ' Default paint mode on startup (1 = color, 2 = gradient, 3 = pattern)
    DEFAULT_BIN_MODE                AS INTEGER        ' Default bins panel on startup (1 = brush, 2 = pattern, 3 = gradient)
    DEFAULT_LAYER_BG_COLOR          AS _UNSIGNED LONG ' Default layer background color
    BAS_EXPORT_BG_COLOR             AS _UNSIGNED LONG ' Default generated BAS screen background color
    BAS_WIP_ENABLED                 AS INTEGER        ' TRUE = keep live *-wip.bas stream in sync with history
    DEFAULT_SAVE_DIR                AS STRING         ' Default directory for save dialogs
    DEFAULT_OPEN_DIR                AS STRING         ' Default directory for open dialogs
    ' Per-operation last-used directories (persisted to DRAW.cfg)
    LAST_DIR_OPEN                   AS STRING         ' Last directory for File Open / Load Image
    LAST_DIR_SAVE                   AS STRING         ' Last directory for File Save / Save As
    LAST_DIR_IMPORT                 AS STRING         ' Last directory for Import Image / Ref Image
    LAST_DIR_KIT                    AS STRING         ' Last directory for Export/Install DRAW Kit
    LAST_DIR_EXPORT_BRUSH           AS STRING         ' Last directory for Export Brush
    LAST_DIR_EXPORT_LAYER           AS STRING         ' Last directory for Export Layer / Selection
    LAST_DIR_EXTRACT                AS STRING         ' Last directory for Extract Images
    LAST_DIR_PALETTE                AS STRING         ' Last directory for Palette Import / Export
    TEMPLATE_DIR                    AS STRING         ' Default directory for New from Template dialog
    ' User palette visibility settings
    PALETTE_SHOW_LOSPEC             AS INTEGER        ' TRUE = include USER/PALETTES/*.gpl in picker
    PALETTE_SHOW_CREATED            AS INTEGER        ' TRUE = include USER/PALETTES/CREATED/*.gpl in picker
    PALETTE_MENU_SHOW_CHIPS         AS INTEGER        ' TRUE = draw color chips beside names in the palette dropdown
    ' AI integration — OFF by default and completely invisible when off.
    ' Some users want nothing to do with generative AI; when this is FALSE no AI
    ' menu, command, layer option or status text is registered or shown at all.
    AI_ENABLED                      AS INTEGER        ' TRUE = surface AI features
    ' Color extraction max for "Create from image"
    PALETTE_CREATE_MAX_COLORS       AS INTEGER        ' Default max colors for Create from Image (default 32)
    ' Preview Window settings
    PREVIEW_VISIBLE                 AS INTEGER        ' TRUE = preview window open at startup
    PREVIEW_X                       AS INTEGER        ' Last window X (-1 = use auto-position)
    PREVIEW_Y                       AS INTEGER        ' Last window Y (-1 = use auto-position)
    PREVIEW_W                       AS INTEGER        ' Last window width
    PREVIEW_H                       AS INTEGER        ' Last window height
    PREVIEW_FOLLOW                  AS INTEGER        ' TRUE = follow-pointer magnifier mode
    PREVIEW_ZOOM                    AS SINGLE         ' Independent preview zoom level
    PREVIEW_PAN_X                   AS SINGLE         ' Independent preview pan X (canvas pixels)
    PREVIEW_PAN_Y                   AS SINGLE         ' Independent preview pan Y (canvas pixels)
    PREVIEW_MODE                    AS INTEGER        ' 0 = Follow, 1 = Floating Image
    PREVIEW_COLOR_PICK              AS INTEGER        ' TRUE = allow color picking from preview
    PREVIEW_AA                      AS INTEGER        ' TRUE = zoomed out or at an in-between zoom (132%), the Preview averages the pixels (smooth), not nearest-neighbour
    PREVIEW_VIEW_BOX                AS INTEGER        ' TRUE = the Preview outlines the part of the canvas the canvas view shows (THEME PREVIEW_VIEW_OUTLINE)
    PREVIEW_FILL                    AS INTEGER        ' what shows through transparency: 0 checks, 1 black, 2 white, 3 PREVIEW_FILL_COLOR
    PREVIEW_FILL_COLOR              AS _UNSIGNED LONG ' PREVIEW_FILL 3's colour
    PREVIEW_BIN_QUICK_LOOK          AS INTEGER        ' TRUE = enable Bin Quick Look hover preview
    PREVIEW_FLOAT_IMAGE_PATH        AS STRING         ' Last loaded floating image path
    PREVIEW_FLOAT_LAST_DIR          AS STRING         ' Last directory used for Load Image dialog
    ' Color Mixer settings
    COLOR_MIXER_VISIBLE             AS INTEGER        ' TRUE = color mixer panel open at startup
    COLOR_MIXER_SCALE               AS SINGLE         ' Color Mixer scale: 0 = the UI Scale, 1-8 in half steps (1.5 ..) = that many screen px a panel px
    COLOR_MIXER_X                   AS INTEGER        ' Last panel X (-1 = auto-position)
    COLOR_MIXER_Y                   AS INTEGER        ' Last panel Y (-1 = auto-position)
    ADV_COLOR_PICKER_VISIBLE        AS INTEGER        ' TRUE = advanced color picker panel open at startup
    ADV_COLOR_PICKER_SCALE          AS SINGLE         ' Advanced Color Picker scale: 0 = the UI Scale, 1-8 in half steps (1.5 ..) = that many screen px a panel px
    ADV_COLOR_PICKER_X              AS INTEGER        ' Last panel X (-1 = auto-position)
    ADV_COLOR_PICKER_Y              AS INTEGER        ' Last panel Y (-1 = auto-position)
    ADV_COLOR_PICKER_SHADE_PATCHES  AS INTEGER        ' Shade selector: patches per row (3-15)
    ADV_COLOR_PICKER_SHADE_SPREAD_V AS INTEGER        ' Shade value ramp half-range, percent (0-100)
    ADV_COLOR_PICKER_SHADE_SPREAD_S AS INTEGER        ' Shade saturation ramp half-range, percent (0-100)
    ADV_COLOR_PICKER_SHADE_SPREAD_H AS INTEGER        ' Shade hue ramp half-range, degrees (0-180)
    ADV_COLOR_PICKER_QUANTIZE       AS INTEGER        ' Quantize triangle S/V + hue ring to N steps (0=off, 2-32)
    ADV_COLOR_PICKER_QUANTIZE_BAR   AS INTEGER        ' TRUE = show the Quantize Steps slider under the wheel
    ADV_COLOR_PICKER_RING           AS INTEGER        ' the hue ring's thickness, % (30-100; thinner = a bigger triangle; Ctrl+wheel over it)
    ADV_COLOR_PICKER_BG_CUSTOM      AS INTEGER        ' TRUE = draw the wheel/shades on a custom background color
    ADV_COLOR_PICKER_BG_COLOR       AS _UNSIGNED LONG ' Custom selector background color
    ADV_COLOR_PICKER_SHADE_PRESET   AS INTEGER        ' Shade line-set: 0=Basic, 1=+Warm/Cool, 2=Full
    ADV_COLOR_PICKER_WARMCOOL       AS INTEGER        ' Warm/cool hue shift for those lines, degrees (0-60)
    ADV_COLOR_PICKER_HISTORY        AS INTEGER        ' TRUE = show the recent-colors history strip
    ADV_COLOR_PICKER_VARIATIONS     AS INTEGER        ' TRUE = the VARIATIONS rows (shades + history) are open; FALSE = just the wheel + quantize
    COLOR_MIXER_MORE                AS INTEGER        ' TRUE = the Color Mixer's MORE rows (sliders, hex, snap, history, FG<>BG) are open; FALSE = the field, hue bar, OLD / NEW
    ADV_COLOR_PICKER_SHADE_LABELS   AS INTEGER        ' TRUE = show a name label above each shade row
    ADV_COLOR_PICKER_SHADE_CURVE    AS INTEGER        ' 0 = linear spread; 1 = exponential (ends more severe)
    ADV_COLOR_PICKER_HUE_NEIGHBORS  AS INTEGER        ' Hue-neighbors ± range (deg); draggable on the ring
    ' 3D Color Space picker (GUI/COLOR-SPACE-3D, QB64_GJ_LIB COLOR-3D widget)
    COLOR_SPACE_3D_VISIBLE          AS INTEGER        ' TRUE = 3D color space panel open at startup
    COLOR_SPACE_3D_SCALE            AS SINGLE         ' 3D Color Space panel scale: 0 = the UI Scale, 1-8 in half steps (1.5 ..) = that many screen px a panel px
    COLOR_SPACE_3D_X                AS INTEGER        ' Last panel X (-1 = auto-position)
    COLOR_SPACE_3D_Y                AS INTEGER        ' Last panel Y (-1 = auto-position)
    COLOR_SPACE_3D_SPACE            AS INTEGER        ' 0=OKLab, 1=CIELAB, 2=XYZ, 3=RGB
    COLOR_SPACE_3D_VIEW             AS INTEGER        ' 0=solid, 1=point cloud
    COLOR_SPACE_3D_SLICE_ON         AS INTEGER        ' TRUE = lightness slice cuts the solid
    COLOR_SPACE_3D_SLICE            AS INTEGER        ' Slice lightness, percent (0-100)
    COLOR_SPACE_3D_YAW              AS INTEGER        ' View yaw, degrees
    COLOR_SPACE_3D_PITCH            AS INTEGER        ' View pitch, degrees (-89..89)
    COLOR_SPACE_3D_ZOOM             AS INTEGER        ' View zoom, percent (40-300)
    ' Color blending / ramps (QB64_GJ_LIB COLOR-SPACES)
    GRADIENT_BLEND_SPACE            AS INTEGER        ' Gradient fill blend space: 0=sRGB, 1=OKLab (perceptual), 2=linear light, 3=pigment
    RAMP_STEPS                      AS INTEGER        ' OKLCh ramp: colors generated (2-32)
    RAMP_L_MIN                      AS INTEGER        ' OKLCh ramp: darkest lightness, percent (0-100)
    RAMP_L_MAX                      AS INTEGER        ' OKLCh ramp: lightest lightness, percent (0-100)
    RAMP_HUE_SHIFT                  AS INTEGER        ' OKLCh ramp: hue shift at the ends, degrees (-60..60; + = warm lights/cool darks)
    RAMP_CHROMA_END                 AS INTEGER        ' OKLCh ramp: chroma kept at the ends, percent of the base (0-100)
    BRUSH_MIX                       AS INTEGER        ' Mix brush: the brush picks up and smears the colors it crosses, mixing like paint (pigment)
    BRUSH_MIX_SMUDGE                AS INTEGER        ' Mix brush: smudge color's share of each dab, percent (0 = plain paint, 100 = pure smudge)
    BRUSH_MIX_LENGTH                AS INTEGER        ' Mix brush: share of the smudge color kept at each sample, percent (0 = follows the canvas instantly, 100 = never changes)
    BRUSH_MIX_RADIUS                AS INTEGER        ' Mix brush: canvas sample disc, percent of the brush radius (25-400)
    PEN_PRESSURE                    AS INTEGER        ' Pen tablet pressure (QB64_GJ_LIB PRESSURE_DEVICE); no effect with a mouse
    PEN_PRESSURE_SIZE               AS INTEGER        ' Pressure scales the Brush / Eraser size per dab
    PEN_MIN_SIZE                    AS INTEGER        ' Brush size at the lightest touch, percent of the brush size (0-100)
    PEN_PRESSURE_CURVE              AS INTEGER        ' Pressure curve, gamma x100 (100 = linear, <100 = light touches heavier, >100 = lighter)
    PEN_PRESSURE_MIX                AS INTEGER        ' Mix brush: a light touch smears more, full pressure lays the Smudge setting
    PEN_MIX_MIN                     AS INTEGER        ' Mix brush: paint laid at the lightest touch, percent of the full amount (0-100)
    PEN_PRESSURE_OPACITY            AS INTEGER        ' Pressure scales the Brush / Eraser opacity (applied live, no compounding)
    PEN_MIN_OPACITY                 AS INTEGER        ' Opacity at the lightest touch, percent (0-100)
    PEN_TIP_THRESHOLD               AS INTEGER        ' Pen draws only once pressure reaches this percent (0-50); ignores grazes that register as clicks
    PEN_STAB                        AS INTEGER        ' Position smoothing on for Brush / Eraser strokes (pen and mouse)
    PEN_STAB_MODE                   AS INTEGER        ' Smoothing mode: 1 Pulled String, 2 Moving Average, 3 Exponential MA, 4 Inertia
    PEN_STAB_AMOUNT                 AS INTEGER        ' Smoothing amount 0-100 (Pulled String: string length, screen px)
    PEN_STAB_CATCHUP                AS INTEGER        ' Catch Up (MA / EMA): the line catches up when the pointer rests or lifts
    PEN_STAB_GUIDE_LINE             AS INTEGER        ' Smoothing guide: a line from the drawing point to the pointer
    PEN_STAB_GUIDE_CURSOR           AS INTEGER        ' Smoothing guide: a ring at the drawing point
    PEN_STAB_GUIDE_COLOR            AS _UNSIGNED LONG ' Smoothing guide color (RRGGBB)
    PEN_PROC                        AS INTEGER        ' Pressure processing on
    PEN_PROC_MODE                   AS INTEGER        ' Pressure processing: 1 Fixed Value, 2 Sample & Hold, 3 Moving Average, 4 Exponential MA
    PEN_PROC_AMOUNT                 AS INTEGER        ' Pressure processing amount 0-100 (Fixed Value: the pressure %)
    PEN_SPEED                       AS INTEGER        ' Pressure speed scaling on: pressure gain from how fast the pen moves
    PEN_SPEED_SLOW                  AS INTEGER        ' Speed scaling: gain at rest x100 (10-100)
    PEN_SPEED_FAST                  AS INTEGER        ' Speed scaling: gain at Fast Speed x100 (100-500)
    PEN_SPEED_FAST_AT               AS INTEGER        ' Speed scaling: Fast Speed, screen px per second (50-3000)
    PEN_SPEED_SMOOTH                AS INTEGER        ' Speed scaling: speed smoothing x100 (0-100)
    PEN_MOUSE                       AS INTEGER        ' Mouse expression: a made-up pressure for mouse strokes - 0 off, 1 Fixed, 2 Speed, 3 Wheel
    PEN_MOUSE_LEVEL                 AS INTEGER        ' Mouse expression: Fixed pressure / where Wheel starts, % (2-100)
    PEN_MOUSE_LIGHT                 AS INTEGER        ' Mouse expression, Speed: the pressure when moving fast, % (2-100)
    PEN_MOUSE_FAST_AT               AS INTEGER        ' Mouse expression, Speed: the speed that is fast, screen px per second (50-5000)
    PEN_MOUSE_SMOOTH                AS INTEGER        ' Mouse expression, Speed: speed smoothing x100 (0-100)
    PEN_MOUSE_INVERT                AS INTEGER        ' Mouse expression, Speed: TRUE = fast is heavy
    PEN_MOUSE_WHEEL_STEP            AS INTEGER        ' Mouse expression, Wheel: pressure % a wheel notch (1-50; Shift x4)
    PEN_MOUSE_TAPER_IN              AS INTEGER        ' Mouse expression: canvas px a stroke takes to grow from a point (0 = none, up to 1000)
    PEN_MOUSE_TAPER_OUT             AS INTEGER        ' Mouse expression: canvas px a stroke takes to shrink to a point (0 = none, up to 1000)
    PEN_PANEL_TAB                   AS INTEGER        ' Pen Control panel tab: 0 Pressure, 1 Smoothing, 2 Speed, 3 Mouse
    PEN_PANEL_VISIBLE               AS INTEGER        ' TRUE = Pen Control panel open at startup
    PEN_PANEL_SCALE                 AS SINGLE         ' Pen Control panel scale: 0 = the UI Scale, 1-8 in half steps (1.5 ..) = that many screen px a panel px
    PEN_PANEL_X                     AS INTEGER        ' Last panel X (-1 = auto-position)
    PEN_PANEL_Y                     AS INTEGER        ' Last panel Y (-1 = auto-position)
    ANIM_PANEL_VISIBLE              AS INTEGER        ' TRUE = Animation panel open at startup
    ANIM_PANEL_SCALE                AS SINGLE         ' Animation panel scale: 0 = the UI Scale, 1-8 in half steps (1.5 ..) = that many screen px a panel px
    ANIM_PANEL_X                    AS INTEGER        ' Last Animation panel X (-1 = auto-position)
    ANIM_PANEL_Y                    AS INTEGER        ' Last Animation panel Y (-1 = auto-position)
    SWATCHES_VISIBLE                AS INTEGER        ' TRUE = Swatches panel open at startup
    SWATCHES_SCALE                  AS SINGLE         ' Swatches panel scale: 0 = the UI Scale, 1-8 in half steps (1.5 ..) = that many screen px a panel px
    PREVIEW_SCALE                   AS SINGLE         ' Preview window scale: 0 = auto (the UI Scale ratio), 1-8 in half steps = fixed
    BROWSER_SCALE                   AS SINGLE         ' Browser scale: 0 = auto (the UI Scale ratio), 1-8 in half steps = fixed
    TOOLBOX_PANEL_SCALE             AS SINGLE         ' Toolbox scale: 0 = Auto (drawn in the viewport), 1-8 in half steps (1.5 ..) = that many screen px a panel px (GUI/PANEL-SURFACE)
    ORGANIZER_PANEL_SCALE           AS SINGLE         ' Organizer scale: 0 = Auto (drawn in the viewport), 1-8 in half steps (1.5 ..) = that many screen px a panel px (GUI/PANEL-SURFACE)
    DRAWER_PANEL_SCALE              AS SINGLE         ' Drawer scale: 0 = Auto (drawn in the viewport), 1-8 in half steps (1.5 ..) = that many screen px a panel px (GUI/PANEL-SURFACE)
    LAYER_PANEL_SCALE               AS SINGLE         ' Layers panel scale: 0 = Auto (drawn in the viewport), 1-8 in half steps (1.5 ..) = that many screen px a panel px (GUI/PANEL-SURFACE)
    EDIT_BAR_SCALE                  AS SINGLE         ' Edit bar scale: 0 = Auto (drawn in the viewport), 1-8 in half steps (1.5 ..) = that many screen px a panel px (GUI/PANEL-SURFACE)
    ADV_BAR_SCALE                   AS SINGLE         ' Advanced bar scale: 0 = Auto (drawn in the viewport), 1-8 in half steps (1.5 ..) = that many screen px a panel px (GUI/PANEL-SURFACE)
    CHARMAP_PANEL_SCALE             AS SINGLE         ' Character map scale: 0 = Auto (drawn in the viewport), 1-8 in half steps (1.5 ..) = that many screen px a panel px (GUI/PANEL-SURFACE)
    SELECTION_BAR_SCALE             AS SINGLE         ' Selection Bar scale: 0 = Auto, 1-8 in half steps (GUI/PANEL-SURFACE)
    TEXT_BAR_SCALE                  AS SINGLE         ' Text bar scale: 0 = Auto (drawn in the viewport), 1-8 in half steps (1.5 ..) = that many screen px a panel px (GUI/PANEL-SURFACE)
    WORKFLOW_PANEL_SCALE            AS SINGLE         ' Workflow buttons scale: 0 = Auto (drawn in the viewport), 1-8 in half steps (1.5 ..) = that many screen px a panel px (GUI/PANEL-SURFACE)
    SWATCHES_X                      AS INTEGER        ' Last Swatches panel X (-1 = auto-position)
    SWATCHES_Y                      AS INTEGER        ' Last Swatches panel Y (-1 = auto-position)
    SWATCHES_W                      AS INTEGER        ' Floating size, native px (0 = default)
    SWATCHES_H                      AS INTEGER
    SWATCHES_SET                    AS STRING         ' The set shown: a file path ("" = the document palette)
    SWATCHES_COLS                   AS INTEGER        ' 0 = the set's own layout, -1 = as many as fit, N = N columns
    SWATCHES_CELL                   AS INTEGER        ' Cell size, native px (3-64)
    SWATCHES_GAP                    AS INTEGER        ' Gap between cells, native px (0-4)
    SWATCHES_STRETCH                AS INTEGER        ' Cells stretch to fill the panel's width
    SWATCHES_SQUARE                 AS INTEGER        ' Cells as tall as wide (else CELL tall)
    SWATCHES_BORDER                 AS INTEGER        ' A 1px border round each cell
    SWATCHES_BLACK_SPACERS          AS INTEGER        ' Importing a Photoshop .aco: black filler becomes empty cells (the first black stays)
    SWATCHES_LIVE_EDIT              AS INTEGER        ' One swatch selected: the Color Mixer / Advanced Color Picker / 3D Color Space change it live
    SWATCHES_VIEW                   AS INTEGER        ' 0 = a grid of swatches, 1 = a list (swatch + hex + name rows)
    SWATCHES_RECENT                 AS INTEGER        ' A row of the FG colors used last, above the swatches
    SWATCHES_OVERWRITE              AS INTEGER        ' Ins overwrites the selected swatches with the FG (Shift+Ins adds); FALSE: the other way round
    THEME_COLORS                    AS STRING         ' STYLE MAP: what is changed, per theme (DARK:ACCENT=FF8800,EDIT_BAR.HUE=20|TEAL:..; CFG/THEME-COLORS)
    THEME_LOOKS                     AS STRING         ' ... its MY LOOKS (NAME:ACCENT=..,HUE=..|NAME:..)
    MY_COLORS                       AS STRING         ' MY COLORS: the 16 places (RRGGBB, comma separated; an empty one = its gray)
    LAST_COLORS                     AS STRING         ' LAST USED, newest first (the same way)
    SWATCHES_RECENT_COLORS          AS STRING         ' Those colors, newest first (RRGGBB, comma separated)
    ' Browser panel settings
    BROWSER_VISIBLE                 AS INTEGER        ' TRUE = browser panel open at startup
    BROWSER_POS_X                   AS INTEGER        ' Last browser panel X (-1 = auto-position)
    BROWSER_POS_Y                   AS INTEGER        ' Last browser panel Y (-1 = auto-position)
    BROWSER_WIDTH                   AS INTEGER        ' Browser panel width
    BROWSER_HEIGHT                  AS INTEGER        ' Browser panel height
    BROWSER_DEFAULT_FOLDER          AS STRING         ' Preferred startup folder for browser
    BROWSER_LAST_DIR                AS STRING         ' Last active browser directory
    BROWSER_DEFAULT_VIEW_MODE       AS INTEGER        ' 0=list, 1=details, 2=thumbnails
    BROWSER_DEFAULT_ZOOM_LEVEL      AS INTEGER        ' Thumbnail zoom level (1-8)
    BROWSER_DEFAULT_SORT_TYPE       AS INTEGER        ' 0=name,1=type,2=size,3=date
    BROWSER_DEFAULT_SORT_ORDER      AS INTEGER        ' 0=ascending, 1=descending
    BROWSER_DEFAULT_PREVIEW_OPEN    AS INTEGER        ' TRUE = preview pane open by default
    BROWSER_FONT_SCALE              AS INTEGER        ' Browser UI/font scale (1-4 explicit, 0=compact compat fallback)
    BROWSER_ICON_SCALE              AS INTEGER        ' Browser icon scale (1-4 explicit, 0=compact compat fallback)
    BROWSER_PLACES_MIN_W            AS INTEGER        ' Minimum places pane width in FD native pixels (0=auto)
    BROWSER_PREVIEW_MIN_W           AS INTEGER        ' Minimum preview pane width in FD native pixels (0=auto)
    BROWSER_PLACES_W                AS INTEGER        ' the places' width as it was dragged (0 = not dragged: the default)
    BROWSER_PREVIEW_W               AS INTEGER        ' ... the preview's
    BROWSER_PREVIEW_H               AS INTEGER        ' ... its height under the places (docked in a side column)
    BROWSER_AUTOSAVE_GEOMETRY       AS INTEGER        ' TRUE = remember panel size/pos on move/resize; FALSE = always open at the fixed WIDTH/HEIGHT/POS below
    BROWSER_SHOW_HIDDEN             AS INTEGER        ' TRUE = show dotfiles/hidden entries in the browser
    PIXEL_ANALYZER_CONFIDENCE       AS INTEGER        ' Pixel analyzer confidence threshold percent (10-90)
    EDIT_BAR_VISIBLE                AS INTEGER        ' TRUE = edit bar visible at startup
    EDIT_BAR_DOCK_POSITION          AS STRING         ' "LEFT" or "RIGHT"
    ADV_BAR_VISIBLE                 AS INTEGER        ' TRUE = advanced bar visible at startup
    ADV_BAR_DOCK_POSITION           AS STRING         ' "LEFT" or "RIGHT"
    EDIT_BAR_COLUMNS                AS INTEGER        ' Edit bar icon columns (1-4, default 1)
    ADV_BAR_COLUMNS                 AS INTEGER        ' Advanced bar icon columns (1-4, default 1)
    ' Default drawer set files (path to .dset, empty = use built-in samples)
    DRAWER_BIN_COLS                 AS INTEGER        ' bins per row (Ctrl+wheel over the bins; 0 = as many as the theme's bin size fits)
    DRAWER_FILTER_BRUSHES           AS INTEGER        ' bins the drawer shows (right-click > SHOW): DRAWER_FLT_STATIC / _ANIM bits
    DRAWER_FILTER_PATTERNS          AS INTEGER        ' DRAWER_FLT_ANY / _FG_CLEAR / _BG_CLEAR / _FG_BG bits
    DRAWER_FILTER_GRADIENTS         AS INTEGER        ' (the same bits)
    DRAWER_ROW_BIN_ROWS             AS INTEGER        ' docked in a top / bottom row: bin rows in its height (Ctrl+wheel there; 0 = 1, bins as tall as the row)
    DRAWER_MINI_PALETTE             AS INTEGER        ' TRUE = the Drawer shows its mini palette beside / under the bins (off = the bins take its space)
    DEFAULT_DSET_BRUSHES_FILE       AS STRING         ' Default brush drawer set (.dset)
    DEFAULT_DSET_PATTERNS_FILE      AS STRING         ' Default pattern drawer set (.dset)
    DEFAULT_DSET_GRADIENTS_FILE     AS STRING         ' Default gradient drawer set (.dset)
    ' Canvas size settings
    DEFAULT_CANVAS_SIZE_W           AS INTEGER        ' Default canvas width (0 = fill viewport, >0 = explicit)
    DEFAULT_CANVAS_SIZE_H           AS INTEGER        ' Default canvas height (>0 = explicit)
    CANVAS_APRON_COLOR              AS _UNSIGNED LONG ' Background color around canvas when smaller than viewport
    APRON_ENABLED                   AS INTEGER        ' TRUE = preserve off-canvas pixels in per-layer apron buffer (Hybrid lazy-promote)
    APRON_SIZE_RATIO                AS SINGLE         ' Apron size as fraction of canvas (e.g. 0.5 = +50% on each side, total buffer = 2x canvas)
    DEVELOPER_MODE                  AS INTEGER        ' TRUE = enable inputs.log + audit + consistency checks (also via --developer CLI)
    CRASH_LOGS_ENABLED              AS INTEGER        ' TRUE = write crash reports to <Desktop>/DRAW-log/DRAW-crash-logs/ (Help > Capture Crash Logs)
    ALLOW_MULTIPLE_INSTANCES        AS INTEGER        ' TRUE = enable the in-app "New Window" command (run several isolated DRAW copies at once). A manually-launched 2nd copy is always allowed + auto-isolated regardless.
    ' Tooltip settings
    TOOLTIP_HOVER_DELAY_MS          AS INTEGER        ' Milliseconds before tooltip appears (default 500)
    HELP_CARD_ENABLED               AS INTEGER        ' TRUE = gesture help card on hover (Palette Ops strip) (GUI/HELP-CARD)
    HELP_CARD_EDGE                  AS INTEGER        ' HCARD_EDGE_*: 0 bottom, 1 top, 2 left, 3 right of the canvas area
    HELP_CARD_DELAY_MS              AS INTEGER        ' Milliseconds of hover before the help card appears (default 350)
    ' Screen capture (GUI/CAPTURE)
    CAPTURE_BACKEND                 AS INTEGER        ' CAP_BACKEND_*: 0 auto (per OS/desktop), 1 native (_SCREENIMAGE, Windows), 2 custom command
    CAPTURE_COMMAND                 AS STRING         ' Custom capture command; {file} = the PNG path DRAW reads back
    CAPTURE_DELAY_MS                AS INTEGER        ' Wait after hiding DRAW before grabbing (0-5000, default 250)
    CAPTURE_HIDE_DRAW               AS INTEGER        ' TRUE = hide DRAW's window during the grab
    CAPTURE_WORKSPACE               AS STRING         ' Workspace to switch to after a capture ("" = stay)
    CAPTURE_SAVE_DIR                AS STRING         ' Where Ctrl+S quick-saves captures ("" = Pictures/DRAW Screenshots)
    DROP_CANVAS                     AS INTEGER        ' DROP_RES_*: a file dropped on the canvas (default FLOAT)
    DROP_BINS                       AS INTEGER        ' DROP_BIN_*: a file dropped on the brush bins (default APPEND)
    DROP_LAYER                      AS INTEGER        ' DROP_RES_NEW_LAYER / DROP_RES_FLOAT: a file dropped on the layer panel
    DROP_MENUBAR                    AS INTEGER        ' DROP_RES_CURRENT_WINDOW / DROP_RES_NEW_WINDOW: a file dropped on the menu bar
    SAVE_DRAW_SIDECAR               AS INTEGER        ' Ctrl+S on a non-DRAW image (GIF/BMP/JPG...): TRUE = save layers to a .draw beside it, FALSE = overwrite the image itself (flattened)
    TOOLTIPS_DISABLED               AS INTEGER        ' TRUE = hide toolbar tooltips entirely
    ' Text tool default font settings
    FONT_DEFAULT_FONT               AS STRING         ' Default font name for text tool (empty = use Tiny5 Regular)
    FONT_DEFAULT_SIZE               AS INTEGER        ' Default font size for text tool (4-128, 0 = use program default 8)
    TEXT_SYNC_STYLE                 AS INTEGER        ' TRUE = auto-sync TEXT_BAR style toggles when cursor moves
    TEXTMODE_FKEY_SET               AS INTEGER        ' TEXTMODE F1-F12 set: 0-11 (SET 1-12), 16 = the char map row (TOOLS/TEXTMODE-EDIT)
    TEXTMODE_FKEYS                  AS STRING         ' the 12 F-key sets: 12 x 24 hex, comma split ("" = the defaults; FKEYS dialog)
    TEXTMODE_PETSCII_FKEY_SET       AS INTEGER        ' ...a PETSCII layer's: its set (screen codes, TM_fkeys_follow)
    TEXTMODE_PETSCII_FKEYS          AS STRING         ' ...and its 12 sets ("" = the defaults)
    TEXTMODE_ATASCII_FKEY_SET       AS INTEGER        ' ...an ATASCII layer's: its set
    TEXTMODE_ATASCII_FKEYS          AS STRING         ' ...and its 12 sets ("" = the defaults)
    TEXTMODE_FKEY_ROW               AS INTEGER        ' the char map row set's first character (0-255)
    TEXTMODE_EDITORS                AS STRING         ' external editors for [EDITOR...]: NAME|PATH[|ARGS|ENV];... (TOOLS/TEXTMODE-IO)
    TEXTMODE_SAUCE_AUTHOR           AS STRING         ' a new TEXTMODE layer's SAUCE author (Settings > TEXTMODE)
    TEXTMODE_SAUCE_GROUP            AS STRING         ' ... and group
    TEXTMODE_SHOW_CHARMAP           AS INTEGER        ' [TEXTMODE] on: TRUE shows the Character Map (FALSE leaves it)
    TEXTMODE_CHARMAP_PAGES          AS INTEGER        ' ... turns its PAGES on (every page stacked)
    TEXTMODE_UNICODE_ZOOM           AS INTEGER        ' [TEXTMODE] the panel's page of Unicode characters: 1 - 4 times
    TEXTMODE_CHAR_GRID              AS INTEGER        ' ... the character grid shown
    TEXTMODE_CHAR_SNAP              AS INTEGER        ' ... turns snapping to it on
    TEXTMODE_ALT_FKEYS              AS INTEGER        ' F-key sets on Ctrl+Alt+Shift+F1-F12 (FALSE: Alt+ / Ctrl+F1-F12)
    TEXTMODE_STAMP_SINGLE           AS INTEGER        ' a stamp in DRAW's FG / BG (TEXTMODE_STAMP_COLORS=SINGLE; FALSE: MULTI, the block's own)
    TEXTMODE_EXPORT_VISIBLE         AS INTEGER        ' EXPORT / Save as text art writes every visible TEXTMODE layer stacked (FALSE: the current layer)
    TEXTMODE_PANEL                  AS INTEGER        ' TRUE = View > TEXTMODE: the panel shows with a TEXTMODE layer (GUI/TEXTMODE-PANEL)
    TEXTMODE_PANEL_SCALE            AS SINGLE         ' its own Scale (0 = the UI Scale)
    LAYER_PROPS_PANEL               AS INTEGER        ' TRUE = View > Layer Properties: the panel shows with a code layer (GUI/LAYER-PROPS)
    LAYER_PROPS_PANEL_SCALE         AS SINGLE         ' its own Scale (0 = the UI Scale)
    DRAW_STRING_PANEL               AS INTEGER        ' TRUE = View > DRAW String: the panel shows with a DRAW string layer (GUI/DRAW-STR-PANEL)
    DRAW_STRING_PANEL_SCALE         AS SINGLE         ' its own Scale (0 = the UI Scale)
    CODE_VIEW_PANEL                 AS INTEGER        ' TRUE = View > Inspector: CODE MODE's panel (GUI/CODE-VIEW)
    CODE_VIEW_PANEL_SCALE           AS SINGLE         ' its own Scale (0 = the UI Scale)
    TEXTMODE_BIG_FONT               AS STRING         ' big letters (TOOLS/TM-BIG): the 8 x 8 font they are, "" = the C=64's
    TEXTMODE_BIG_TWO                AS INTEGER        ' TRUE = their top half in FG, the bottom half in BG
    TEXTMODE_HELP                   AS INTEGER        ' TRUE = TEXTMODE HELP is open (GUI/TEXTMODE-HELP)
    TEXTMODE_HELP_PLACED            AS INTEGER        ' TRUE = the user moved / sized it: it opens there (FALSE: as large as it needs, over the canvas)
    TEXTMODE_HELP_SCALE             AS SINGLE         ' its own Scale (0 = the UI Scale)
    IGS_SHEET                       AS INTEGER        ' TRUE = View > PANELS > IGS X-SHEET: it shows with an IGS layer (GUI/IGS-SHEET)
    IGS_SHEET_SCALE                 AS SINGLE         ' its own Scale (0 = the UI Scale)
    CODE_VIEW_EXACT                 AS INTEGER        ' TRUE = its statements are the pixels each step changed (EXACT), not QB64's shapes
    CODE_VIEW_FONT                  AS INTEGER        ' its font: 8 / 14 / 16 = QB64's built-in 8x8 / 8x14 / 8x16, 0 = CODE_VIEW_FONT_FILE
    CODE_VIEW_FONT_FILE             AS STRING         ' a TTF / OTF font file (CODE_VIEW_FONT = 0), loaded monospaced
    CODE_VIEW_FONT_SIZE             AS INTEGER        ' that file's size (its units, 6-64)
    CODE_VIEW_FOLD                  AS INTEGER        ' a step of more than CODE_VIEW_FOLD_ROWS statements starts folded (its twirl opens it)
    CODE_VIEW_FOLD_ROWS             AS INTEGER        ' ... that many (2-9999)
    PREVIEW_GROUND                  AS INTEGER        ' what an effect's preview is seen on: PVG_* (GUI/TRANSPARENCY)
    INSPECTOR_FACTS                 AS INTEGER        ' the INSPECTOR's facts show beside (above) its rows
    CODE_VIEW_FONT_MONO             AS INTEGER        ' that file loaded MONOSPACE (every character one width); FALSE = its own spacing
    DRAW_STRING_STEP_SPEED          AS INTEGER        ' the panel's step-through PLAY: steps a second (1-60)
    LAYER_PROPS_RANDOM              AS INTEGER        ' its bar's RANDOM AMOUNT, 0-100 % (GUI/LAYER-PROPS)
    TEXTMODE_PANEL_TAB              AS STRING         ' its tab: DRAW, BLOCK, FILL, PAGE, INFO
    TEXTMODE_GRADIENT               AS STRING         ' the TEXTMODE gradient's settings: SHAPE=,REPEAT=,REVERSE=,CURVE=,GAMMA=,RULE=,EDGE=,COLORS=,MEASURE=,MODE= (TOOLS/TM-GRAD-RUN)
    TEXTMODE_GRADIENT_RAMPS         AS STRING         ' its ramp per kind, hex glyph codes: ANSI=20B0B1B2DB,ASCII=...,PETSCII=... ("" = the factory ramps)
    TEXTMODE_PATTERN                AS STRING         ' TEXTMODE patterns (TOOLS/TM-GRAD-PAT): ANCHOR=,X=,Y=,STAGGER=,MIRRORX=,MIRRORY=,CLEAR=
    ' VECTOR LAYERS (Settings > VECTOR, TOOLS/VECTOR-MENU; PLANS/VECTOR-LAYERS.md)
    VECTOR_ANTIALIAS                AS INTEGER        ' TRUE = soft edges (a document may have its own value)
    VECTOR_MODE                     AS INTEGER        ' marquees and lassos: 0 MERGE (they cut), 1 OBJECT (they select)
    VECTOR_CUT_STROKED              AS INTEGER        ' TRUE = a new cut edge gets the stroke too
    VECTOR_SNAP                     AS INTEGER        ' TRUE = objects and nodes land on whole pixels
    VECTOR_SVG_DRAW                 AS INTEGER        ' TRUE = exported .svg files keep DRAW's own data (draw: attributes)
    WARP_MODE                       AS INTEGER        ' the Warp tool (TOOLS/WARP): 0 push 1 twirl 2 pinch 3 bloat 4 restore 5 mesh
    WARP_SIZE                       AS INTEGER        ' ... its brush, pixels across (4-400)
    WARP_STRENGTH                   AS INTEGER        ' ... 1-100
    WARP_HARD                       AS INTEGER        ' ... TRUE = nearest pixel, no new colours
    WARP_MESH                       AS INTEGER        ' ... the mesh's cells a side (1-8)
    RETOUCH_TOOL                    AS INTEGER        ' the retouch tools (TOOLS/RETOUCH): 0 clone 1 heal 2 dodge 3 burn 4 sharpen 5 blur 6 pixelate 7 scramble
    RETOUCH_SHAPE                   AS INTEGER        ' ... their brush: 0 soft round, 1 the current brush, 2 the custom brush
    RETOUCH_RADIUS                  AS INTEGER        ' ... 2-64 px
    RETOUCH_FEATHER                 AS INTEGER        ' ... 0-100 %
    RETOUCH_STRENGTHS               AS STRING         ' ... one a tool, 5-100 %, with commas
    RETOUCH_KEEP                    AS INTEGER        ' ... TRUE = rubbing adds up, FALSE = once a stroke
    RETOUCH_PALETTE                 AS INTEGER        ' ... TRUE = only colors of the palette
    RETOUCH_PREVIEW                 AS INTEGER        ' ... TRUE = the result shows in the brush before a click
    RETOUCH_ALIGNED                 AS INTEGER        ' CLONE: TRUE = the source moves along, stroke after stroke
    RETOUCH_CLONE_STAMP             AS INTEGER        ' CLONE, not aligned: TRUE = one press, one copy
    RETOUCH_CLONE_SMOOTH            AS INTEGER        ' CLONE: a scaled copy mixes colors
    RETOUCH_ALL_LAYERS              AS INTEGER        ' CLONE, HEAL: TRUE = they look at all layers
    RETOUCH_OUTLINE                 AS INTEGER        ' HEAL: TRUE = a line round the thing instead of a brush
    RETOUCH_HEAL_ALL                AS INTEGER        ' HEAL: TRUE = all under the brush goes, FALSE = what stands out
    RETOUCH_FINDS                   AS INTEGER        ' ... how faint a spot it finds, 10-95
    RETOUCH_RANGE                   AS INTEGER        ' DODGE, BURN: 0 all, 1 shadows, 2 midtones, 3 highlights
    RETOUCH_BOX                     AS INTEGER        ' BLUR: TRUE = box, FALSE = gaussian
    RETOUCH_BLUR                    AS INTEGER        ' ... 1-16 px
    RETOUCH_SHARPEN                 AS INTEGER        ' SHARPEN: 10-400 %
    RETOUCH_SQUARES                 AS INTEGER        ' PIXELATE: 2-32 px
    RETOUCH_REACH                   AS INTEGER        ' SCRAMBLE: 1-32 px
    RIP_FILL                        AS INTEGER        ' RIP layers: the fill pattern, 0 - 11 (1 = solid)
    RIP_LINE                        AS INTEGER        ' ... the line style, 0 - 3 (0 = solid)
    WALK_AREA                       AS INTEGER        ' a walkthrough records 0 the whole window, 1 the canvas (TOOLS/WALK)
    WALK_FPS                        AS INTEGER        ' ... at most this many pictures a second (15 30 60)
    WALK_COUNTDOWN                  AS INTEGER        ' ... starts after 0, 3 or 5 seconds
    WALK_HOLD_FILES                 AS INTEGER        ' ... TRUE: nothing is recorded while OPEN / SAVE is up
    WALK_ALL_KEYS                   AS INTEGER        ' ... TRUE: the letters that are typed are kept too
    WALK_SHOW                       AS INTEGER        ' what is shown on a walkthrough: 1 pointer + 2 keys + 4 mouse buttons + 8 pen (TOOLS/WALK-SHOW)
    WALK_PLACE                      AS INTEGER        ' ... in which corner of the canvas: 1 right + 2 bottom
    WALK_KEYS_LOOK                  AS STRING         ' ... how its boxes for keys, mouse and pen look (TOOLS/WALK-LOOK.BI)
    WALK_BUBBLE_LOOK                AS STRING         ' ... how the next new speech bubble looks
    WALK_HALO                       AS STRING         ' ... the spot of color round its pointer (TOOLS/WALK-SHOW.BI)
    WALK_SNAP                       AS INTEGER        ' its time line: what is dragged sticks to its neighbours - 0 no, 1 in the same row, 2 in all
    WALK_ZOOM                       AS STRING         ' ... moves in on what is drawn: new recordings by themselves or not | how near | glide | stays | together | at a bubble (TOOLS/WALK-ZOOM.BI)
    WALK_LIVE                       AS INTEGER        ' ... on DRAW's own window too while it records (now: WALK_ON_SCREEN): 0 off, 1 keys, 2 keys + pen, 3 all
    WALK_VIDEO_FORMAT               AS INTEGER        ' SAVE VIDEO: 0 = MP4, 1 = WEBM, 2 = GIF, 3 = PNG frames
    WALK_VIDEO_SIZE                 AS INTEGER        ' SAVE VIDEO: 0 = fits 1280 x 720, 1 = fits 1920 x 1080, 2 = as recorded, 3 = sharp (a dot of DRAW's = 2 x 2 px)
    WALK_VIDEO_QUALITY              AS INTEGER        ' SAVE VIDEO: 0 small, 1 good, 2 best
    WALK_VIDEO_STILL                AS INTEGER        ' SAVE VIDEO: where nothing happens for 2 seconds: 0 = keep it, 1 = one second of it, 2 = cut it out
    WALK_VIDEO_SHOW                 AS INTEGER        ' SAVE VIDEO: TRUE = its window shows the picture it is at (slower), FALSE = only the bar
    WALK_VIDEO_FADE                 AS INTEGER        ' SAVE VIDEO: 0 = no fades, 1 = at the start and the end, 2 = at every cut too
    WALK_VIDEO_BEEP                 AS INTEGER        ' SAVE VIDEO: TRUE = a beep when it is done
    WALK_FFMPEG                     AS STRING         ' the ffmpeg SAVE VIDEO runs ("" = found on its own, NONE = as if there were none)
    MODEM_BAUD                      AS LONG           ' the modem preview's speed (0 = all at once; TOOLS/MODEM)
    MODEM_COMPRESSION               AS INTEGER        ' ... a compressing modem's, up to 4 times it
    MODEM_LOOP                      AS INTEGER        ' ... starts over at the end
    MODEM_CODE                      AS INTEGER        ' ... the code shows while it plays too
    IGS_SOUND                       AS INTEGER        ' IGS layers: PLAY and the modem preview have the file's sound
    IGS_LINE                        AS INTEGER        ' ... the line style, 1 - 6 (1 = solid)
    IGS_ENDS                        AS INTEGER        ' ... its ends: 0 none, 50 - 54 arrows, 60 - 64 round
    IGS_FILL                        AS INTEGER        ' ... the fill: kind * 100 + pattern (0 none, 101 solid, 201 - 224, 301 - 312)
    IGS_BORDER                      AS INTEGER        ' ... TRUE = a pattern has its edge drawn
    IGS_MODE                        AS INTEGER        ' ... 1 replace, 2 transparent, 3 xor, 4 reverse
    IGS_TEXT_SIZE                   AS INTEGER        ' ... the Text tool's size in points: 8 9 10 16 18 20
    IGS_TEXT_FX                     AS INTEGER        ' ... 1 bold + 2 light + 4 slanted + 8 underlined + 16 outlined
    IGS_TEXT_TURN                   AS INTEGER        ' ... 0 - 3 quarter turns to the left
    IGS_COPY                        AS INTEGER        ' ... how a copied box goes down, 0 - 15 (3 = replace)
    RIP_XOR                         AS INTEGER        ' ... TRUE = lines turn what is under them
    RIP_ONE_UNDO                    AS INTEGER        ' ... TRUE = one step back only
    RIP_FONT                        AS INTEGER        ' ... the Text tool's font: 0 the 8x8 one, 1 - 10 the BGI's stroke fonts
    RIP_TEXT_SIZE                   AS INTEGER        ' ... its size, 1 - 10
    RIP_TEXT_DOWN                   AS INTEGER        ' ... TRUE = the text runs up and down
    VECTOR_BRUSH_SMOOTH             AS INTEGER        ' the Brush on a vector layer: 0-100, how far the curves may leave the stroke
    VECTOR_SCOPE                    AS INTEGER        ' what a selection reaches: 0 this layer, 1 all vector layers, 2 vector + pixel
    VECTOR_WAND                     AS INTEGER        ' the Magic Wand takes objects with the same 1 fill, 2 stroke colour, 4 stroke width (added up)
    VECTOR_STYLE                    AS STRING         ' the style of new objects as CSS ("" = FG stroke, BG fill)
    ' CODE LAYERS (Settings > CODE, TOOLS/CODE-LAYER-RUN; PLANS/CODE-LAYER.md)
    CODE_REFRESH                    AS INTEGER        ' cache refresh: 0 MANUAL, CODEL_RF_AUTO (file modified), CODEL_RF_EVERY (every n s)
    CODE_REFRESH_SECS               AS INTEGER        ' ... EVERY n seconds (1-32767)
    CODE_EMBED                      AS INTEGER        ' source embedding: CODEL_EM_MANUAL or CODEL_EM_AUTO
    CODE_EMBED_SIZE                 AS INTEGER        ' ... AUTO only while the source is under CODE_EMBED_KB
    CODE_EMBED_KB                   AS LONG           ' ... that size, KB
    CODE_EMBED_NETWORK              AS INTEGER        ' ... always embed a source on a network file system
    CODE_QB64PE                     AS STRING         ' the qb64pe compiler ("" = found on its own: PATH, ~/git/qb64pe, ...)
    CODE_COMPILER_ENV               AS STRING         ' NAME=VALUE;NAME=VALUE set for the compiler (@VAR@ substituted)
    CODE_COMPILER_ARGS              AS STRING         ' extra qb64pe arguments (DRAW always passes -w -x -m -o)
    CODE_RUN_ARGS                   AS STRING         ' the program's command line (@VAR@ substituted)
    CODE_EDITOR                     AS STRING         ' EDIT SOURCE's editor program ("" = the system's text editor; a bare name is looked up on the PATH)
    CODE_EDITOR_ENV                 AS STRING         ' NAME=VALUE;NAME=VALUE set for the editor (@VAR@ substituted)
    CODE_EDITOR_ARGS                AS STRING         ' the editor's arguments (@VAR@ substituted; "@S_FQPN@" = the source)
    CODE_TIMEOUT                    AS INTEGER        ' seconds a compile / a run may take before it is stopped
    CODE_EFFECT_W                   AS INTEGER        ' the CODE EFFECT window as it was dragged, window px (0 = its own size)
    CODE_EFFECT_H                   AS INTEGER
    FX_WINDOW_W                     AS INTEGER        ' the built-in effects' window, the same
    FX_WINDOW_H                     AS INTEGER
    ANSIMATION_FORMAT               AS STRING         ' ANIM > EXPORT > ANSIMATION...: ANS / CAST / BAS
    ANSIMATION_BAUD                 AS LONG           ' ... .ans padded to this modem speed (0 = no padding)
    ANSIMATION_HIDE_CURSOR          AS INTEGER        ' ... ESC[?25l while it plays (modern viewers)
    ANSIMATION_LOOP                 AS INTEGER        ' ... the .bas player loops (FALSE: plays once)
    ANSIMATION_FX                   AS STRING         ' ... a transition between frames: NONE / EXPLODE / WIPE / DISSOLVE / SLIDE / FADE (TOOLS/TEXTMODE-FX)
    ANSIMATION_FX_DIR               AS STRING         ' ... its direction (WIPE: RIGHT LEFT DOWN UP OUT IN; SLIDE: the first four)
    ANSIMATION_FX_STEPS             AS INTEGER        ' ... its steps (frames of one tick each), 2-40
    TAKE_CURSOR_MOVES               AS INTEGER        ' RECORD TAKE (TEXTMODE): a cursor move that changes nothing is in the take too
    TAKE_IDLE_CAP                   AS SINGLE         ' ... EXPORT TAKE's CAPPED timing shortens a pause to this many seconds (0 = never)
    TAKE_TIMING                     AS STRING         ' ... EXPORT TAKE's timing: REAL / CAPPED / EVEN
    TAKE_EVEN                       AS SINGLE         ' ... EVEN: seconds a change
    TAKE_SPEED                      AS SINGLE         ' ... played this many times as fast
    TAKE_FPS                        AS INTEGER        ' ... ticks a second (changes in one tick are one frame)
    TAKE_MAX_KB                     AS LONG           ' ... the most a take keeps (its start + changes); full = recording stops
    TEXTMODE_9PX                    AS INTEGER        ' ... ASCII / ANSI layers 9 px cells (FALSE 8 px)
    TEXTMODE_ANSI_FG                AS INTEGER        ' a new ASCII / ANSI layer's FG / BG (EGA colours 0-15, VGA order; -1 keep DRAW's)
    TEXTMODE_ANSI_BG                AS INTEGER
    TEXTMODE_PETSCII_FG             AS INTEGER        ' a new PETSCII layer's FG / BG (the C=64's colours 0-15)
    TEXTMODE_PETSCII_BG             AS INTEGER
    TEXTMODE_PETSCII_ORDER          AS INTEGER        ' the PETSCII colours' order in the Character Map / TEXTMODE panel / colour keys: 0 the C=64's, 1 EGA (TM_ord_*; the cells keep C=64 numbers)
    TEXTMODE_PETSCII_BG_MODE        AS INTEGER        ' a new PETSCII layer's BG mode: 0 FREE (any BG per cell), 1 ONE screen colour, 2 ECM (4 screen colours)
    ' Character Map panel settings
    CHARMAP_VISIBLE                 AS INTEGER        ' TRUE = character map panel visible at startup
    CHARMAP_PANEL_DOCK_EDGE         AS STRING         ' "LEFT" or "RIGHT" (default: "LEFT")
    CHARMAP_CELLS_PER_ROW           AS INTEGER        ' Glyph cells per row (4-16, default 16)
    CHARMAP_ZOOM_LEVEL              AS SINGLE         ' Character map zoom multiplier (0.25-4.0, default 1.0)
    CHARMAP_SHOW_PAGES              AS INTEGER        ' TRUE = every page the font has, stacked down the map (its bottom bar's PAGES box)
    CHARMAP_CELL_W                  AS INTEGER        ' Cell width in pixels (default 8)
    CHARMAP_CELL_H                  AS INTEGER        ' Cell height in pixels (default 8)
    CHARMAP_CELL_PADDING            AS INTEGER        ' Padding between cells (default 1)
    CHARMAP_DEFAULT_FONT            AS STRING         ' Default font name for charmap (empty = use text tool font)
    CHARMAP_MIN_FONT_SIZE           AS INTEGER        ' Minimum font size used by charmap preview (default 4)
    CHARMAP_MAX_FONT_SIZE           AS INTEGER        ' Maximum font size used by charmap preview (default 16)
    CHARMAP_CHAR_SELECTED           AS INTEGER        ' Last selected character index (0-255, -1 = none)
    CHARMAP_USE_CHARS               AS INTEGER        ' TRUE = Character Mode (Use Chars) active
    ' Character Grid settings
    CHAR_GRID_WIDTH                 AS INTEGER        ' Character grid cell width (0 = match font)
    CHAR_GRID_HEIGHT                AS INTEGER        ' Character grid cell height (0 = match font)
    CHAR_GRID_OPACITY               AS INTEGER        ' Character grid opacity 0-255 (0 = use theme)
    CHAR_GRID_COLOR_FG              AS _UNSIGNED LONG ' Character grid line color (hex RGB, 0 = use theme)
    ' Tab width in Character Mode
    CHARMAP_TAB_CHARS               AS INTEGER        ' Number of characters per TAB (default 4)
    ' Font source toggles (all TRUE by default)
    FONTS_INCLUDE_OS_INSTALLED      AS INTEGER        ' TRUE = include OS system fonts
    FONTS_INCLUDE_DRAW_BITMAP       AS INTEGER        ' TRUE = include ASSETS/FONTS/BITMAP fonts
    FONTS_INCLUDE_DRAW_EXTRAS       AS INTEGER        ' TRUE = include extra ASSETS/FONTS TTFs (beyond required Tiny5/PICO-8)
    FONTS_INCLUDE_USER              AS INTEGER        ' TRUE = include USER/FONTS TTF/OTF fonts
    FONTS_INCLUDE_USER_BITMAP       AS INTEGER        ' TRUE = include USER/FONTS bitmap + color-bitmap (CBF) fonts
    FONTS_INCLUDE_USER_TDF          AS INTEGER        ' TRUE = include USER/FONTS/THEDRAW .TDF fonts
    FONT_PREVIEW_ENABLED            AS INTEGER        ' TRUE = render font previews in the font-picker dropdown
    FONT_PREVIEW_SIZE               AS INTEGER        ' Preview render height in px (8-64)
    FONT_PREVIEW_MAX_W              AS INTEGER        ' Max preview strip width in px
    FONT_PREVIEW_MAX_H              AS INTEGER        ' Max preview strip height in px
    FONT_PREVIEW_FG                 AS _UNSIGNED LONG ' Preview text color (hex RGB, 0 = use theme)
    FONT_PREVIEW_BG                 AS _UNSIGNED LONG ' Preview background color (hex RGB, 0 = use theme)
    FONT_PREVIEW_DIVIDER            AS _UNSIGNED LONG ' Preview row divider color (hex RGB, 0 = use theme)
    FONT_PREVIEW_SAMPLE             AS STRING         ' Preview sample template ({font}/{FONT}/{Font}/{NumGlyphs})
    ' Smart Guides (persisted toggles)
    SMART_GUIDES_ENABLED            AS INTEGER        ' Toggle smart guide display
    SMART_GUIDES_SNAP               AS INTEGER        ' Toggle snap-to-smart-guides
    RULERS                          AS INTEGER        ' View > GUIDES + RULERS: rulers along the canvas area's top and left (drag a guide from one)
    GUIDES_SHOW                     AS INTEGER        ' Guides are drawn (and pulled to)
    GUIDES_LOCK                     AS INTEGER        ' Guides can not be dragged
    GUIDES_SNAP                     AS INTEGER        ' Tools, moves and slices are pulled to the guides (Ctrl+Shift goes past them)
    SLICES_SNAP                     AS INTEGER        ' ... and to the edges of the slices
    SNAP_ALL                        AS INTEGER        ' ALL SNAPPING (FALSE: nothing snaps; each keeps its own switch)
    SNAP_OBJECTS                    AS INTEGER        ' SNAP TO OBJECTS (TOOLS/SNAP)
    SNAP_ANGLES                     AS INTEGER        ' SNAP ANGLES: lines and turns go by the angles without a key
    SNAP_REACH                      AS INTEGER        ' how near an object, a guide, a slice pulls (screen pixels)
    SMART_GUIDES_DISTANCE           AS INTEGER        ' Detection distance override (0 = use theme)
    SMART_GUIDES_COLOR_FG           AS _UNSIGNED LONG ' Guide line color override (0 = use theme)
    SMART_GUIDES_OPACITY            AS INTEGER        ' Opacity override (0 = use theme)
    ' Opacity slider settings
    BLEND_WHEEL_ROUND               AS INTEGER        ' TRUE: the wheel over a blend mode goes on from the last to the first; FALSE (default): it stops at both ends
    OPACITY_WARN_THRESHOLD          AS INTEGER        ' Opacity level at or below which warning colors show (default 10)
    ' Anti-aliasing (experimental) — coverage-weighted edge blending for drawing tools.
    ' Default OFF to protect the hard-edged pixel-art identity; per-document toggle.
    ANTIALIAS                       AS INTEGER        ' TRUE = soft (AA) edges on supported tools
    TEXT_BLINKING                   AS INTEGER        ' View > BLINKING: blinking text and teletext's flash come and go (TOOLS/TM-BLINK)
    TRUE_PIXEL_SHAPE                AS INTEGER        ' TRUE = pixels that are not square are shown in their shape (OUTPUT/PIXEL-VIEW)
    AA_PALETTE                      AS INTEGER        ' ... TRUE = in-between colors come from the palette (TOOLS/AA)
    ' Selection tools (the Selection Bar, GUI/SEL-BAR)
    SELECTION_BAR                   AS INTEGER        ' TRUE = the Selection Bar shows with a selection tool (View > Selection Bar)
    ANTS_COLOR_1                    AS _UNSIGNED LONG ' a selection's outline: its two colors (OUTPUT/ANTS)
    ANTS_COLOR_2                    AS _UNSIGNED LONG
    ANTS_WIDTH                      AS INTEGER        ' ... and how wide, 1 - 3
    SELECTION_FEATHER               AS INTEGER        ' px each new selection is feathered by (0 = hard)
    SELECTION_MODE                  AS INTEGER        ' the mode with no modifier held: SEL_MODE_REPLACE / ADD / SUBTRACT / INTERSECT
    SELECTION_GROW                  AS INTEGER        ' px GROW / SHRINK move the selection's edge
    SELECTION_SMOOTH                AS INTEGER        ' lasso / polygon corner-cutting passes 0..4
    SELECTION_SHAPE                 AS INTEGER        ' rectangle / ellipse drag: 0 free, 1 fixed ratio, 2 fixed size
    SELECTION_SHAPE_W               AS INTEGER        ' the ratio's / size's width
    SELECTION_SHAPE_H               AS INTEGER        ' the ratio's / size's height
    SELECTION_FROM_CENTER           AS INTEGER        ' TRUE = rectangle / ellipse drags from the centre (Ctrl = the corner)
    WAND_TOLERANCE                  AS INTEGER        ' 0..255: largest channel difference the wand takes in
    WAND_CONTIGUOUS                 AS INTEGER        ' TRUE = only pixels joined to the clicked one
    WAND_SAMPLE_MERGED              AS INTEGER        ' TRUE = the wand reads every visible layer merged
    WAND_ANTIALIAS                  AS INTEGER        ' TRUE = the wand's selection gets a 1px soft rim
    ' Tool Options (GUI/SEL-BAR): the fill, the spray and the picker
    FILL_SAMPLE                     AS INTEGER        ' a plain fill click: 0 the layer, 1 merged (as Shift), 2 all layers (as F), 3 replace all (as Shift+F)
    FILL_TOLERANCE                  AS INTEGER        ' 0..255: largest channel difference a filled pixel may have (layer / merged fills)
    FILL_CONTIGUOUS                 AS INTEGER        ' TRUE = only pixels joined to the clicked one (FALSE: every match)
    FILL_TEXTMODE_STOP              AS INTEGER        ' a fill on a TEXTMODE layer stops where 0 the CHARACTER, 1 the COLOR, 2 BOTH change (TM_fill%)
    FILL_TEXTMODE_PUT               AS INTEGER        ' what a fill on a TEXTMODE layer writes: 0 the CHARACTER, 1 the COLOR (FG), 2 BOTH, 3 COLOR: FG, 4 COLOR: BG (TM_fill%)
    FILL_TEXTMODE_STYLE             AS INTEGER        ' a fill on a TEXTMODE layer: 0 SOLID (FILL_TEXTMODE_PUT), 1 GRADIENT (the TEXTMODE gradient over the flood: TOOLS/TM-GRAD-RUN), 2 PATTERN
    FILL_BANDS                      AS INTEGER        ' a fill on a picture layer: TRUE = STYLE BANDS (a banded gradient, press - drag: TOOLS/BAND-FILL)
    FILL_BANDS_N                    AS INTEGER        ' ...its bands, 2-64
    PAINT_TEXTMODE_PUT              AS INTEGER        ' PAINT WITH: what the drawing tools write on a TEXTMODE layer: 0 the CHARACTER, 1 the COLOR, 2 BOTH, 3 COLOR: FG, 4 COLOR: BG (TM_paint_put%)
    WAND_TEXTMODE_BY                AS INTEGER        ' SELECT BY: the magic wand on a TEXTMODE layer takes cells with 0 its CHARACTER, 1 its COLORS, 2 BOTH (TM_wand_mask&)
    SPRAY_SPREAD                    AS INTEGER        ' % of the spray's radius (25..400; 100 = from the brush size, as before)
    SPRAY_DENSITY                   AS INTEGER        ' % of the dots / droplets a frame (10..400; 100 = as before)
    SPRAY_FLOW                      AS INTEGER        ' % of the paint each airbrush droplet leaves (10..400; 100 = as before)
    PICKER_SAMPLE                   AS INTEGER        ' 0 every visible layer, 1 the current layer, 2 the reference image (R held: the reference)
    PICKER_SAMPLE_SIZE              AS INTEGER        ' 1 / 3 / 5: the average of that many px square
    ' MyPaint brushes (TOOLS/MYPAINT, GUI/MYPAINT-PANEL; PLANS/MYPAINT.md)
    MYPAINT_BRUSH                   AS STRING         ' the .myb in use ("" = the classic pencil)
    MYPAINT_SIZE                    AS INTEGER        ' radius offset in tenths of a log step (-40..40, 0 = as the brush was made); only when MYPAINT_SIZE_FROM_BRUSH = FALSE
    MYPAINT_SIZE_FROM_BRUSH         AS INTEGER        ' TRUE = the MyPaint brush is DRAW's brush size (diameter px); FALSE = its file's radius + MYPAINT_SIZE
    MYPAINT_PANEL                   AS INTEGER        ' TRUE = the MyPaint Brushes palette shows
    MYPAINT_SET                     AS STRING         ' the set the palette shows (folder name, "" = all)
    MYPAINT_CELL                    AS INTEGER        ' palette thumbnail size, px (24..128)
    PANEL_HALF_FILTER               AS INTEGER        ' a panel at a half-step Scale (1.5x ..): 0 = NEAREST (sharp, uneven pixels), 1 = SMOOTH (bicubic), 2 = SHARP (the default: nearest to the next whole scale, then bicubic down)
    MYPAINT_PANEL_SCALE             AS SINGLE         ' the palette's own Scale (0 = the UI Scale; 1 .. 8 in half steps: 1.5, 2.5 ..)
    MYPAINT_SETTINGS                AS INTEGER        ' TRUE = the MyPaint Brush Settings panel shows (GUI/MYPAINT-SET)
    MYPAINT_SETTINGS_SCALE          AS SINGLE         ' its own Scale (0 = the UI Scale)
    MYPAINT_MOUSE_PRESSURE          AS INTEGER        ' the pressure a mouse paints with, % (0..100; MyPaint's own is 50)
    MYPAINT_TWIST                   AS INTEGER        ' the pen barrel rotation every stroke gets, degrees (0..359)
    ' The brush palette (GUI/BRUSH-PANEL): shapes x sizes for the brush / eraser / shapes
    BRUSH_PANEL                     AS INTEGER        ' TRUE = View > Brush Palette shows
    BRUSH_PANEL_SCALE               AS SINGLE         ' its own Scale (0 = the UI Scale)
    BRUSH_PANEL_CELL                AS INTEGER        ' its thumbnail cells, px (16..64)
    HISTORY_PANEL                   AS INTEGER        ' TRUE = View > History shows (GUI/HISTORY-PANEL)
    HISTORY_PANEL_SCALE             AS SINGLE         ' its own Scale (0 = the UI Scale)
    ACTIONS_PANEL                   AS INTEGER        ' TRUE = View > Actions shows (GUI/ACTIONS-PANEL)
    ACTIONS_PANEL_SCALE             AS SINGLE         ' its own Scale (0 = the UI Scale)
    PANELS_BAR                      AS INTEGER        ' TRUE = View > PANELS Bar shows (GUI/CMDBARS: a button per View panel)
    PANELS_BAR_SCALE                AS SINGLE         ' its own Scale (0 = the UI Scale)
    PANELS_BAR_COLUMNS              AS INTEGER        ' its icon columns (1-4)
    IO_BAR                          AS INTEGER        ' TRUE = View > I/O Bar shows (GUI/CMDBARS: New / Open / Import / Save / Export)
    IO_BAR_SCALE                    AS SINGLE         ' its own Scale (0 = the UI Scale)
    IO_BAR_COLUMNS                  AS INTEGER        ' its icon columns (1-4)
    CANVAS_RECORDING                AS INTEGER        ' TRUE = every committed change adds a time-lapse frame (TOOLS/CANVAS-REC)
    CANVAS_RECORDING_MB             AS INTEGER        ' a document's recording above this many MB thins its oldest frames
    CANVAS_RECORDING_OPEN_EXPORT    AS INTEGER        ' TRUE = the viewer opens what it exported in the OS's default app
    CANVAS_RECORDING_LOOP           AS INTEGER        ' TRUE = an exported APNG / GIF loops (FALSE = it plays once)
    CANVAS_RECORDING_LOOP_COUNT     AS INTEGER        ' how many times it plays when it loops, not forever (1 - 999)
    CANVAS_RECORDING_LOOP_FOREVER   AS INTEGER        ' TRUE = a looping export loops forever, not LOOP_COUNT times
    BRUSH_SOFT                      AS INTEGER        ' the brush's edge softness, % (0 = hard .. 100; round and slant brushes)
    ' CRT overlay effect settings (presentation-only, never written to canvas)
    CRT_ENABLED                     AS INTEGER        ' Master on/off
    CRT_INTENSITY                   AS INTEGER        ' Global intensity 0-100 (scales scanlines, phosphor, vignette)
    CRT_SCANLINES                   AS INTEGER        ' TRUE = draw scanlines
    CRT_PHOSPHOR                    AS INTEGER        ' TRUE = draw RGB phosphor mask
    CRT_VIGNETTE                    AS INTEGER        ' TRUE = draw vignette edge darkening
    CRT_TINT                        AS INTEGER        ' 0 = none, 1 = amber, 2 = green, 3 = cool, 4 = custom
    CRT_TINT_AMOUNT                 AS INTEGER        ' Tint opacity 0-100 (independent of CRT_INTENSITY)
    CRT_TINT_CUSTOM_COLOR           AS _UNSIGNED LONG ' RGB used when CRT_TINT = 4 (custom)
    CRT_SCANLINE_COLOR              AS _UNSIGNED LONG ' RGB scanline override (0 = use theme default)
    CRT_VIGNETTE_AMOUNT             AS INTEGER        ' Vignette edge opacity 0-100 (independent of CRT_INTENSITY)
    CRT_VIGNETTE_COLOR              AS _UNSIGNED LONG ' RGB vignette override (0 = use theme default)
    CRT_SCANLINE_THICKNESS          AS INTEGER        ' Viewport pixels per scanline (1-3)
    CRT_SCANLINE_GAP                AS INTEGER        ' Viewport pixels between scanlines (1-8)
    CRT_SCANLINE_VERTICAL           AS INTEGER        ' FALSE = horizontal (TV/CRT), TRUE = vertical (aperture grille / Trinitron)
END TYPE

DIM SHARED CFG AS DRAW_CONFIG
DIM SHARED CFG_CLI_LIVE AS DRAW_CONFIG ' CONFIG_save with --option overrides: the live values, put back after the write
DIM SHARED CONFIG_NEEDS_INITIAL_SAVE% ' Deferred save flag: set when config file doesn't exist yet


' The dock arrangement saved in DRAW.cfg (DOCK_* keys -> a GUI/DOCK-TREE snapshot:
' CUSTOM=1, LEFT.1=..., FLOAT.pen=...). Empty = the default tree from the
' *_DOCK_EDGE keys. Not a CFG field: the key set is open-ended.
DIM SHARED CFG_DOCK_SPEC AS STRING
