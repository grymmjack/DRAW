''
' DRAW - GUI/DRAWER.BI
' =============================================================================
' Mode drawer beneath the organizer. Provides seeded brush, pattern, and
' gradient bins plus a compact mini palette.
'
$INCLUDEONCE

CONST DRAWER_MODE_NONE     = 0
CONST DRAWER_MODE_BRUSH    = 1
CONST DRAWER_MODE_PATTERN  = 2
CONST DRAWER_MODE_GRADIENT = 3
CONST DRAWER_SLOT_COUNT    = 96 ' bins per mode (30 before 2.8)
' The files keep the classic 30 slots where every DRAW reads them; the rest
' ride in an extension older builds skip (a .dset: a block after the 30
' slots, DRAWER_EXT_MAGIC$; a .draw: its own PNG chunk, "drAx").
CONST DRAWER_FILE_SLOTS    = 30
CONST DRAWER_EXT_MAGIC$    = "DSX1"
CONST DRAWER_EXT_VERSION   = 1 ' the drAx chunk's layout
DIM SHARED DRAWER_PENDING_CUSTOM AS INTEGER ' a .draw's custom brush is in a slot past 30: set it up once drAx is read
CONST DRAWER_GRID_COLS     = 3 ' the classic layout; DRAWER_layout reflows to the panel width
CONST DRAWER_GRID_ROWS     = 10
CONST DRAWER_MAX_COLS      = 6
CONST DRAWER_ZOOM_MAX_ROWS = 6 ' Ctrl+wheel in a dock row: bin rows in its height, 1 .. this
CONST DRAWER_ZOOM_MAX_COLS = 12 ' Ctrl+wheel: bins per row, 1 .. this
CONST DRAWER_CONTEXT_BIN_AUTO = 7 ' context menu: Bin Size: Auto
' The bins' filter (right-click > SHOW, Rick 2026-12-13): which kinds of bin the
' drawer shows, per mode - CFG.DRAWER_FILTER_BRUSHES / _PATTERNS / _GRADIENTS.
' Brushes: STATIC / ANIM. Patterns + gradients: ANY (colours of their own), FG +
' transparent, BG + transparent, FG + BG (opaque). A bin shows when every kind it
' is, is on (a pattern of FG, BG and clear pixels is FG_BG + FG_CLEAR).
CONST DRAWER_FLT_STATIC   = 1
CONST DRAWER_FLT_ANIM     = 2
CONST DRAWER_FLT_ANY      = 1
CONST DRAWER_FLT_FG_CLEAR = 2
CONST DRAWER_FLT_BG_CLEAR = 4
CONST DRAWER_FLT_FG_BG    = 8
CONST DRAWER_CONTEXT_FILTER = 20 ' context menu: 20 + the kind's bit number (20 .. 23)
CONST DRAWER_CONTEXT_SETS_UP = 98 ' the SETS column's - MORE ABOVE - row (scrolls it)
CONST DRAWER_CONTEXT_SETS_DOWN = 99 ' ... - MORE BELOW -
CONST DRAWER_CONTEXT_SET = 100 ' context menu, its SETS column: 100 + the set's index in DRAWER_DSET_LIST
' The context menu's second column, the mode's sets (DRAWER_sets_menu_build):
' its box, item count, hovered row; DRAWER_MENU_STAY keeps the menu open after
' a click (the filter's kinds, a set: try several in a row)
DIM SHARED DRAWER_SETS_X AS INTEGER, DRAWER_SETS_Y AS INTEGER, DRAWER_SETS_W AS INTEGER
DIM SHARED DRAWER_SETS_TOP AS INTEGER, DRAWER_SETS_ROWS AS INTEGER, DRAWER_MENU_H AS INTEGER ' the SETS column's first set shown, its rows below the header (beside the menu, its height), the menu's height
DIM SHARED DRAWER_SETS_N AS INTEGER, DRAWER_SETS_HOVER AS INTEGER
DIM SHARED DRAWER_MENU_STAY AS INTEGER
' Live bin grid (DRAWER_layout): columns, rows on screen, first row shown
' (Shift+wheel scrolls when the rows don't fit), and whether the mini palette
' sits UNDER the bins (panel too narrow for the side rail).
DIM SHARED DRAWER_COLS     AS INTEGER
DIM SHARED DRAWER_VIS_ROWS AS INTEGER
DIM SHARED DRAWER_ROW0     AS INTEGER
DIM SHARED DRAWER_STACKED  AS INTEGER
' The drawer panel's rect, set by the layout (TOOLBOX_layout_rects).
DIM SHARED DRW_RECT_X  AS INTEGER
DIM SHARED DRW_RECT_Y  AS INTEGER
DIM SHARED DRW_RECT_W  AS INTEGER
DIM SHARED DRW_RECT_Y2 AS INTEGER ' bottom, inclusive
DRAWER_COLS = DRAWER_GRID_COLS: DRAWER_VIS_ROWS = DRAWER_GRID_ROWS

' Maximum color/opacity stops per gradient definition
CONST GRADIENT_MAX_STOPS = 16

' Gradient spatial families (how t is derived from x,y)
CONST GRADIENT_FAMILY_HORIZONTAL  = 1
CONST GRADIENT_FAMILY_VERTICAL    = 2
CONST GRADIENT_FAMILY_DIAGONAL    = 3
CONST GRADIENT_FAMILY_ANTI_DIAG   = 4
CONST GRADIENT_FAMILY_RADIAL      = 5
CONST GRADIENT_FAMILY_REFLECTED_H = 6
CONST GRADIENT_FAMILY_REFLECTED_V = 7
CONST GRADIENT_FAMILY_DIAMOND     = 8

' Per-stop color source type
CONST GRAD_STOP_USER = 0 ' Fixed user-specified color
CONST GRAD_STOP_FG   = 1 ' References current foreground (PAINT_COLOR~&)
CONST GRAD_STOP_BG   = 2 ' References current background (PAINT_BG_COLOR~&)

' A drawer brush slot: image handle plus its dimensions
TYPE DRAW_BRUSH
    IMG  AS LONG
    W    AS INTEGER
    H    AS INTEGER
    CELS AS LONG    ' an AnimBrush's cels side by side (N x CW wide, CH high); IMG is cel 1 (TOOLS/ANIM-BRUSH)
    N    AS INTEGER ' cels (0 = a one-picture brush)
    CW   AS INTEGER
    CH   AS INTEGER
    NM   AS STRING * 32 ' an AnimBrush's name (its tag / file), saved after the slot records (TOOLS/ANIM-BRUSH)
END TYPE

' A single color stop in a gradient definition
TYPE GRADIENT_COLOR_STOP
    position AS SINGLE         ' 0.0 to 1.0
    clr      AS _UNSIGNED LONG ' RGBA color at this stop
END TYPE

' A single opacity stop in a gradient definition
TYPE GRADIENT_OPACITY_STOP
    position AS SINGLE  ' 0.0 to 1.0
    opacity  AS INTEGER ' 0 to 255
END TYPE

' Complete editable gradient definition per slot
TYPE GRADIENT_DEF
    family         AS INTEGER     ' GRADIENT_FAMILY_* constant
    colorCount     AS INTEGER     ' number of active color stops (1..GRADIENT_MAX_STOPS)
    opacityCount   AS INTEGER     ' number of active opacity stops (0..GRADIENT_MAX_STOPS)
    usesFG         AS INTEGER     ' TRUE if preset references PAINT_COLOR~&
    usesBG         AS INTEGER     ' TRUE if preset references PAINT_BG_COLOR~&
    previewDirty   AS INTEGER     ' TRUE when definition changed, preview needs rebuild
    gName          AS STRING * 32 ' user-editable gradient name
    ditherMode     AS INTEGER     ' GJ_IMGADJ_DITHER_* constant or DITHER_NONE (-1)
    ditherStrength AS SINGLE      ' 0.0 (none) to 1.0 (full)
END TYPE

' Operation-bounded gradient context for runtime sampling
TYPE GRADIENT_CONTEXT
    boundsX1 AS INTEGER ' left edge of operation area
    boundsY1 AS INTEGER ' top edge of operation area
    boundsX2 AS INTEGER ' right edge of operation area
    boundsY2 AS INTEGER ' bottom edge of operation area
    active   AS INTEGER ' TRUE when context has valid bounds
END TYPE

TYPE DRAWER_STATE
    visible            AS INTEGER
    mode               AS INTEGER
    paintMode          AS INTEGER
    panelX1            AS INTEGER
    panelY1            AS INTEGER
    panelX2            AS INTEGER
    panelY2            AS INTEGER
    miniPaletteOffset  AS INTEGER
    brushSelected      AS INTEGER
    patternSelected    AS INTEGER
    gradientSelected   AS INTEGER
    paletteFGX         AS INTEGER
    paletteFGY         AS INTEGER
    paletteBGX         AS INTEGER
    paletteBGY         AS INTEGER
    contextMenuOpen    AS INTEGER
    contextMenuSlot    AS INTEGER
    contextMenuX       AS INTEGER
    contextMenuY       AS INTEGER
    contextMenuW       AS INTEGER
    contextMenuHover   AS INTEGER
    contextMenuItems   AS INTEGER
    samplesLoaded      AS INTEGER
    loadedTheme        AS STRING * 64
    ' Bin drag-and-drop reordering state
    dragPending        AS INTEGER ' TRUE when mouse down but not yet moved threshold
    isDragging         AS INTEGER ' TRUE while actively dragging bin for reorder
    dragSourceSlot     AS INTEGER ' Slot index (1-30) being dragged
    dragTargetSlot     AS INTEGER ' Current drop target slot (0 = none)
    dragStartX         AS INTEGER ' Raw X when drag started
    dragStartY         AS INTEGER ' Raw Y when drag started
    ' Per-mode dirty tracking (TRUE when set has been modified since last load/save)
    brushSetDirty      AS INTEGER
    patternSetDirty    AS INTEGER
    gradientSetDirty   AS INTEGER
    ' Wheel tooltip state
    wheelTooltipActive AS INTEGER
    wheelTooltipTimer  AS DOUBLE
END TYPE

' Per-mode path of currently loaded .dset file (empty = no file loaded / theme defaults)
DIM SHARED DRAWER_BRUSH_SET_PATH    AS STRING
DIM SHARED DRAWER_PATTERN_SET_PATH  AS STRING
DIM SHARED DRAWER_GRADIENT_SET_PATH AS STRING

' Wheel tooltip text (stripped filename, no path/extension)
DIM SHARED DRAWER_WHEEL_TOOLTIP_TEXT AS STRING
DIM SHARED DRAWER_WTT_X AS INTEGER, DRAWER_WTT_Y AS INTEGER ' where it was drawn this frame (canvas px;
DIM SHARED DRAWER_WTT_W AS INTEGER, DRAWER_WTT_H AS INTEGER '  W 0 = none): re-blitted over the windows

DIM SHARED DRAWER                      AS DRAWER_STATE

' Memo cache for OKLab / linear-light gradient blends (DRAWER_gradient_lerp_color).
CONST DRAWER_BLEND_CACHE_N = 8192
DIM SHARED DRAWER_BLEND_C1(0 TO DRAWER_BLEND_CACHE_N - 1)  AS _UNSIGNED LONG
DIM SHARED DRAWER_BLEND_C2(0 TO DRAWER_BLEND_CACHE_N - 1)  AS _UNSIGNED LONG
DIM SHARED DRAWER_BLEND_OUT(0 TO DRAWER_BLEND_CACHE_N - 1) AS _UNSIGNED LONG
DIM SHARED DRAWER_BLEND_T(0 TO DRAWER_BLEND_CACHE_N - 1)   AS INTEGER ' quantized t + 1 (0 = empty)
DIM SHARED DRAWER_BLEND_SP(0 TO DRAWER_BLEND_CACHE_N - 1)  AS INTEGER ' blend space of the entry
DIM SHARED DRAWER_BRUSH_SLOTS(1 TO DRAWER_SLOT_COUNT) AS DRAW_BRUSH
DIM SHARED DRAWER_PATTERN_SLOTS(1 TO DRAWER_SLOT_COUNT) AS LONG
DIM SHARED DRAWER_PATTERN_HAS(1 TO DRAWER_SLOT_COUNT) AS INTEGER
DIM SHARED DRAWER_PATTERN_1BIT(1 TO DRAWER_SLOT_COUNT) AS INTEGER           ' TRUE if pattern is 1-bit
DIM SHARED DRAWER_PATTERN_1BIT_FG(1 TO DRAWER_SLOT_COUNT) AS _UNSIGNED LONG ' Original opaque color in 1-bit pattern
DIM SHARED DRAWER_PATTERN_1BIT_HAS_BG(1 TO DRAWER_SLOT_COUNT) AS INTEGER    ' TRUE if 1-bit pattern has opaque BG (2 colors, not just FG+transparent)
DIM SHARED DRAWER_PATTERN_HAS_CLEAR(1 TO DRAWER_SLOT_COUNT) AS INTEGER      ' TRUE if the pattern has fully transparent pixels (DRAWER_analyze_1bit)
' Ink roles (PLANS/PATTERN-EDITOR.md): a pattern's pixels can each be its own
' colour (DRAWER_ROLE_COLOUR), the FG ink or the BG ink. One byte a pixel, row by
' row, for the image handle DRAWER_PATTERN_ROLES_IMG; "" = none (a pattern
' without roles is read by the 1-bit guess, DRAWER_analyze_1bit). Dropped
' wherever a slot gets another picture. Files: the .dset block DRAWER_ROLES_MAGIC$
' after the slots, the .draw chunk "drPr".
CONST DRAWER_ROLE_COLOUR = 0
CONST DRAWER_ROLE_FG     = 1
CONST DRAWER_ROLE_BG     = 2
CONST DRAWER_ROLES_MAGIC$ = "DSP1"
CONST DRAWER_DRPR_VERSION = 1
DIM SHARED DRAWER_PATTERN_ROLES(1 TO DRAWER_SLOT_COUNT) AS STRING
DIM SHARED DRAWER_PATTERN_ROLES_IMG(1 TO DRAWER_SLOT_COUNT) AS LONG
DIM SHARED DRAWER_PATTERN_ROLES_K(1 TO DRAWER_SLOT_COUNT) AS INTEGER ' its filter kind (DRAWER_pattern_roles_kind%), worked out when the map is set
' The bins the filter shows, in order: DRAWER_SHOWN(position) = slot, 1 .. DRAWER_SHOWN_N
' (every slot, in order, when the mode's filter shows everything) - DRAWER_filter_build
DIM SHARED DRAWER_SHOWN(1 TO DRAWER_SLOT_COUNT) AS INTEGER
DIM SHARED DRAWER_SHOWN_N AS INTEGER
DIM SHARED DRAWER_GRADIENT_SLOTS(1 TO DRAWER_SLOT_COUNT) AS LONG
DIM SHARED DRAWER_GRADIENT_HAS(1 TO DRAWER_SLOT_COUNT) AS INTEGER
DIM SHARED DRAWER_GRADIENT_CUSTOM(1 TO DRAWER_SLOT_COUNT) AS INTEGER
' Which way a gradient IMAGE runs (GRAD_IMG_family%), cached for the image handle
' it was found for - a new image in the slot is looked at again
DIM SHARED DRAWER_GRADIENT_RAMP_IMG(1 TO DRAWER_SLOT_COUNT) AS LONG
DIM SHARED DRAWER_GRADIENT_RAMP_FAM(1 TO DRAWER_SLOT_COUNT) AS INTEGER
DIM SHARED DRAWER_DEFERRED_IMPORT_SLOT AS INTEGER
DIM SHARED DRAWER_DEFERRED_IMPORT_MODE AS INTEGER

' Dset file list cache for wheel cycling
CONST DRAWER_MAX_DSET_FILES = 200
DIM SHARED DRAWER_DSET_LIST(1 TO DRAWER_MAX_DSET_FILES) AS STRING
DIM SHARED DRAWER_DSET_COUNT      AS INTEGER
DIM SHARED DRAWER_DSET_CACHE_MODE AS INTEGER                                ' mode the cache was built for (0 = invalid)

' Gradient definition arrays — parallel to DRAWER_GRADIENT_SLOTS
DIM SHARED GRAD_DEFS(1 TO DRAWER_SLOT_COUNT) AS GRADIENT_DEF
DIM SHARED GRAD_COLOR_STOPS(1 TO DRAWER_SLOT_COUNT, 1 TO GRADIENT_MAX_STOPS) AS GRADIENT_COLOR_STOP
DIM SHARED GRAD_OPACITY_STOPS(1 TO DRAWER_SLOT_COUNT, 1 TO GRADIENT_MAX_STOPS) AS GRADIENT_OPACITY_STOP
DIM SHARED GRAD_STOP_TYPES(1 TO DRAWER_SLOT_COUNT, 1 TO GRADIENT_MAX_STOPS) AS INTEGER

' Shared gradient context for operation-bounded sampling
DIM SHARED GRAD_CTX AS GRADIENT_CONTEXT


' Context menu constants
CONST DRAWER_CONTEXT_ITEM_H         = 12                                    ' Must match MENU_ITEM_HEIGHT in MENUBAR.BI
CONST DRAWER_CONTEXT_MAX_ITEMS      = 14
CONST DRAWER_CONTEXT_LOAD_SET       = 1
CONST DRAWER_CONTEXT_SAVE_SET       = 2
CONST DRAWER_CONTEXT_CLEAR_SET      = 3
CONST DRAWER_CONTEXT_EXPLORE_FOLDER = 4
CONST DRAWER_CONTEXT_EDIT_GRADIENT  = 5
CONST DRAWER_CONTEXT_LOAD_IMAGES    = 6
CONST DRAWER_CONTEXT_EDIT_PATTERN   = 10 ' EDIT PATTERN... / NEW PATTERN... (GUI/PATTERN-EDIT)
CONST DRAWER_CONTEXT_PATTERN_DONE   = 11 ' while one is edited: DONE
CONST DRAWER_CONTEXT_PATTERN_CANCEL = 12 ' ... CANCEL

' Forward declarations for internal helpers

' Palette/gradient rendering state (lazily initialized)
DIM SHARED DRAWER_PALETTE_IMG       AS LONG
DIM SHARED DRAWER_PALETTE_LEFT_IMG  AS LONG
DIM SHARED DRAWER_PALETTE_RIGHT_IMG AS LONG
DIM SHARED DRAWER_GRADIENT_LAST_FG  AS _UNSIGNED LONG
DIM SHARED DRAWER_GRADIENT_LAST_BG  AS _UNSIGNED LONG

DRAWER_init