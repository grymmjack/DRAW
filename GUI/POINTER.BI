''
' DRAW - GUI/POINTER.BI
' =============================================================================
' UDT for pointer.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

TYPE POINTER_OBJ
    W                    AS INTEGER        ' Width of pointer
    H                    AS INTEGER        ' Height of pointer
    S                    AS STRING         ' DRAW string used to render pointer (fallback)
    C                    AS _UNSIGNED LONG ' Pointer color chip (RGB color value)
    O                    AS INTEGER        ' Pointer outline
    OC                   AS _UNSIGNED LONG ' Old pointer color chip
    CURSOR_ID            AS INTEGER        ' Active cursor index (CURSOR_NULL, CURSOR_BRUSH, etc.)
    CURSOR_FLIP          AS INTEGER        ' 0 = none, 1 = flip horiz, 2 = flip vert, 3 = flip both
    HIDDEN               AS INTEGER        ' TRUE when pointer is hidden for native dialogs
    PREV_DRAW_X          AS INTEGER        ' Previous frame pointer X (canvas coords) for dirty-rect
    PREV_DRAW_Y          AS INTEGER        ' Previous frame pointer Y (canvas coords) for dirty-rect
    DENIED_OVERLAY       AS INTEGER        ' TRUE = stamp CURSOR_DENIED_SMALL over the tool cursor this frame
    CANVAS_X             AS INTEGER        ' where POINTER_build last found the pointer over the canvas, not chrome
    CANVAS_Y             AS INTEGER        ' (viewport px; CANVAS_X -32768 = it was over chrome / not looked at)
    USING_SYSTEM_CURSOR  AS INTEGER        ' TRUE when OS system cursor is active this frame
    PREV_SYS_CURSOR      AS STRING * 24    ' Previous _MOUSESHOW string to skip redundant SDL calls
    PREV_HW_CURSOR_ID    AS INTEGER        ' Last cursor index set as an OS hardware cursor (-999 = none)
    PREV_HW_CURSOR_SCALE AS INTEGER        ' displayScale the last hardware cursor was built at
    PREV_HW_CURSOR_FLIP  AS INTEGER        ' CURSOR_FLIP the last hardware cursor was issued with (so a corner change re-issues)
    HW_ICON_ACTIVE       AS INTEGER        ' TRUE this frame: HW icon cursor over canvas, no per-frame software feedback -> a bare mouse move needs NO render
    ' Flipped-hardware-cursor cache — the OS cursor image is a single unflipped PNG, so
    ' CURSOR_FLIP (used by every resize-corner) must be baked into a mirrored copy here.
    FLIP_IMG             AS LONG           ' Cached flipped hw image (0 = none)
    FLIP_IMG_ID          AS INTEGER        ' Cursor index the flip cache was built for
    FLIP_IMG_VAL         AS INTEGER        ' CURSOR_FLIP value the cache was built for
    FLIP_IMG_SCALE       AS INTEGER        ' displayScale the cache was built at
    FLIP_HX              AS INTEGER        ' Hotspot X, reflected for the flip
    FLIP_HY              AS INTEGER        ' Hotspot Y, reflected for the flip
END TYPE

DIM SHARED POINTER AS POINTER_OBJ
' POINTER.HIDDEN as it was before a dialog hid the pointer (POINTER_dialog_hide /
' POINTER_dialog_unhide). HIDDEN doubles as the brush-edges-off state, so a
' dialog must restore the old value, never force it either way.
DIM SHARED POINTER_HIDDEN_PREV  AS INTEGER
DIM SHARED POINTER_HIDDEN_SAVED AS INTEGER

POINTER_init
