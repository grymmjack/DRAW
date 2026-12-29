''
' DRAW - TOOLS/MARQUEE.BI
' =============================================================================
' Marquee selection tool.
'
' This tool provides a bounding box marquee selection with:
' - Dotted crosshair cursor (8x8, semi-transparent 33% opaque)
' - White and black outline like the brush cursor
' - MARQUEE_BBOX object for bounding box state
' - Resizing, dragging, and handle management
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' Bounding box state constants (local replacement for GJ_BBX_STATE_* from QB64_GJ_LIB)
CONST MARQUEE_STATE_IDLE     = 0
CONST MARQUEE_STATE_SELECTED = 10

''
' Minimal bounding box rectangle
' (local replacement for GJ_BBX_BBOX from QB64_GJ_LIB)
'
TYPE MARQUEE_BBOX
    x     AS INTEGER
    y     AS INTEGER
    w     AS INTEGER
    h     AS INTEGER
    state AS INTEGER
END TYPE

''
' Bounding box configuration
' (local replacement for GJ_BBX_CFG from QB64_GJ_LIB)
'
TYPE MARQUEE_CFG
    HandleHalfSize       AS INTEGER
    HandleFullSize       AS INTEGER
    EdgeHalfSize         AS INTEGER
    EdgeFullSize         AS INTEGER
    HandleCornerSize     AS INTEGER
    HandleEdgeSize       AS INTEGER
    DragEdgePadding      AS INTEGER
    MinBoxWidth          AS INTEGER
    MinBoxHeight         AS INTEGER
    colorIdle            AS _UNSIGNED LONG
    colorHoverOnly       AS _UNSIGNED LONG
    colorSelectedOnly    AS _UNSIGNED LONG
    colorSelectedHover   AS _UNSIGNED LONG
    colorDragging        AS _UNSIGNED LONG
    colorResizing        AS _UNSIGNED LONG
    HandleFillColor      AS _UNSIGNED LONG
    HandleHoverFillColor AS _UNSIGNED LONG
    HandleBorderColor    AS _UNSIGNED LONG
    initX                AS INTEGER
    initY                AS INTEGER
    initW                AS INTEGER
    initH                AS INTEGER
    KeyRepeatDelay       AS DOUBLE
    KeyRepeatRate        AS DOUBLE
END TYPE

TYPE MARQUEE_OBJ
    ACTIVE             AS INTEGER      ' Whether marquee tool is active
    BOX                AS MARQUEE_BBOX ' The bounding box
    CFG                AS MARQUEE_CFG  ' Configuration for the bounding box
    INITIALIZED        AS INTEGER      ' Whether the marquee has been initialized
    DRAGGING           AS INTEGER      ' Whether currently dragging to create marquee
    DRAG_START_X       AS INTEGER      ' Starting X coordinate of drag
    DRAG_START_Y       AS INTEGER      ' Starting Y coordinate of drag
    DRAG_END_X         AS INTEGER      ' Current/ending X coordinate of drag
    DRAG_END_Y         AS INTEGER      ' Current/ending Y coordinate of drag
    RESIZING           AS INTEGER      ' Whether currently resizing
    RESIZE_HANDLE      AS INTEGER      ' Which handle is being resized (0 = none, 1-8 = handles)
    RESIZE_START_X     AS INTEGER      ' Starting X when resize began
    RESIZE_START_Y     AS INTEGER      ' Starting Y when resize began
    RESIZE_ORIG_X      AS INTEGER      ' Original box X when resize began
    RESIZE_ORIG_Y      AS INTEGER      ' Original box Y when resize began  
    RESIZE_ORIG_W      AS INTEGER      ' Original box W when resize began
    RESIZE_ORIG_H      AS INTEGER      ' Original box H when resize began
    MOVING             AS INTEGER      ' Whether currently moving/dragging the box
    MOVE_START_X       AS INTEGER      ' Starting X when move began
    MOVE_START_Y       AS INTEGER      ' Starting Y when move began
    MOVE_ORIG_X        AS INTEGER      ' Original box X when move began
    MOVE_ORIG_Y        AS INTEGER      ' Original box Y when move began
    ' Single-press key state tracking for nudge keys
    KEY_UP_LAST        AS INTEGER      ' Previous frame's Up arrow state
    KEY_DOWN_LAST      AS INTEGER      ' Previous frame's Down arrow state
    KEY_LEFT_LAST      AS INTEGER      ' Previous frame's Left arrow state
    KEY_RIGHT_LAST     AS INTEGER      ' Previous frame's Right arrow state
    ' Magic Wand mode fields
    MAGIC_WAND_MODE    AS INTEGER      ' Whether magic wand mode is active
    SELECTION_MASK     AS LONG         ' Image handle for per-pixel selection mask (same size as canvas)
    WAND_MIN_X         AS INTEGER      ' Bounding box of mask selection (min X)
    WAND_MIN_Y         AS INTEGER      ' Bounding box of mask selection (min Y)
    WAND_MAX_X         AS INTEGER      ' Bounding box of mask selection (max X)
    WAND_MAX_Y         AS INTEGER      ' Bounding box of mask selection (max Y)
    WAND_HAS_SELECTION AS INTEGER      ' Whether mask-based selection is active
    WAND_EDGE_DIRTY    AS INTEGER      ' TRUE when edge cache needs rebuild
    USER_CREATED       AS INTEGER      ' TRUE if user manually created selection (vs auto for move)
    SELECTION_MODE     AS INTEGER      ' Selection mode: 0 = replace, 1 = add (Shift), 2 = subtract (Alt)
    VARIANT            AS INTEGER      ' Which toolbar selection button is active (TOOL_SELECT_* constant)
    ' Freehand selection fields
    FREE_DRAWING       AS INTEGER      ' Whether actively drawing freehand path
    FREE_POINT_COUNT   AS INTEGER      ' Number of points in freehand path
    ' Polygon selection fields
    POLY_DRAWING       AS INTEGER      ' Whether actively placing polygon vertices
    POLY_POINT_COUNT   AS INTEGER      ' Number of placed vertices
    POLY_CLOSED        AS INTEGER      ' Whether polygon has been closed
    ' Ellipse selection fields
    ELLIP_DRAGGING     AS INTEGER      ' Whether dragging to define ellipse bounds
    ELLIP_START_X      AS INTEGER      ' Start X of ellipse drag
    ELLIP_START_Y      AS INTEGER      ' Start Y of ellipse drag
    ELLIP_END_X        AS INTEGER      ' End X of ellipse drag
    ELLIP_END_Y        AS INTEGER      ' End Y of ellipse drag
    ' Photoshop-style "Hide Selection" — Ctrl+H toggles overlay visibility
    ' without clearing the underlying selection. TRUE = marching ants and
    ' handles drawn; FALSE = fully hidden but selection is still functional.
    SHOW_OVERLAY       AS INTEGER      ' Default TRUE; TRUE on every new selection
END TYPE

DIM SHARED MARQUEE_MV_MASK AS LONG                       ' while the outline is dragged: the mask as it was (0 = a box, no mask)
DIM SHARED MARQUEE_MV_X AS INTEGER, MARQUEE_MV_Y AS INTEGER ' the box's place the mask was last put at

' Selection mode constants
CONST SEL_MODE_REPLACE  = 0 ' Default   : replace existing selection
CONST SEL_MODE_ADD      = 1 ' Shift : add to existing selection
CONST SEL_MODE_SUBTRACT = 2 ' Alt        : subtract from existing selection
CONST SEL_MODE_INTERSECT = 3 ' Selection Bar: keep only what both select

DIM SHARED MARQUEE AS MARQUEE_OBJ

' Select > RESELECT: the selections that went away (RESEL_note). (1) = the last one, (2) = the one
' before it, (0) = in between while they swap.
CONST RESEL_ACT = 1415
TYPE RESEL_OBJ
    has  AS INTEGER ' there is one
    mask AS LONG    ' its mask (canvas-sized), 0 = a plain box
    x    AS INTEGER ' the box
    y    AS INTEGER
    w    AS INTEGER
    h    AS INTEGER
END TYPE
DIM SHARED RESEL(0 TO 2) AS RESEL_OBJ
DIM SHARED RESEL_OFF     AS INTEGER ' TRUE: what is cleared now is no selection the user made
' Export Selection with nothing selected: the marquee is picked and the next
' selection made is exported (SAVE_selection / SAVE_selection_tick, TOOLS/SAVE.BM)
DIM SHARED EXPORT_SEL_ARMED   AS INTEGER
DIM SHARED EXPORT_SEL_SIG     AS STRING  ' the selection there was when it was armed
DIM SHARED EXPORT_SEL_PRESSED AS INTEGER ' the mouse went down on the canvas since

' Shared point arrays for freehand and polygon selection paths
CONST SEL_MAX_POINTS = 4000
DIM SHARED SEL_POINTS_X(SEL_MAX_POINTS) AS INTEGER
DIM SHARED SEL_POINTS_Y(SEL_MAX_POINTS) AS INTEGER

' Cached edge pixel coordinates for wand outline (rebuilt when selection changes)


' Magic Wand functions

' Freehand selection functions

' Polygon selection functions

' Ellipse selection functions

' Selection mask merge helper

' Selection operations

' Selection clipping (shared between marquee and wand)

