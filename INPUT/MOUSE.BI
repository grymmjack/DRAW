''
' DRAW - INPUT/MOUSE.BI
' =============================================================================
' UDT for mouse input handling.
'
' @todo
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

TYPE MOUSE_OBJ
    X                 AS INTEGER
    Y                 AS INTEGER
    OLD_X             AS INTEGER
    OLD_Y             AS INTEGER
    RAW_X             AS INTEGER ' Raw screen X coordinate (for GUI hover)
    RAW_Y             AS INTEGER ' Raw screen Y coordinate (for GUI hover)
    WIN_X             AS INTEGER ' the pointer in window px (_MOUSEX) - finer than RAW_X at a display scale > 1 (GUI/PANEL-SURFACE)
    WIN_Y             AS INTEGER
    UNSNAPPED_X       AS INTEGER ' Canvas X before grid snap (for fill, picker, etc.)
    UNSNAPPED_Y       AS INTEGER ' Canvas Y before grid snap (for fill, picker, etc.)
    FREE_X            AS INTEGER ' Canvas X, snapped, before it was kept on the canvas (+ apron); HELD_X: after. What is drawn round the pointer asks MOUSE_seen_x%
    FREE_Y            AS INTEGER
    HELD_X            AS INTEGER
    HELD_Y            AS INTEGER
    FX                AS DOUBLE  ' Canvas X with the sub-pixel part (Pen Control smoothing)
    FY                AS DOUBLE
    CON_X             AS INTEGER
    CON_Y             AS INTEGER
    B1                AS INTEGER
    B2                AS INTEGER
    B3                AS INTEGER
    OLD_B1            AS INTEGER
    OLD_B2            AS INTEGER
    OLD_B3            AS INTEGER
    OSW               AS INTEGER
    SW                AS INTEGER
    DRAG              AS STRING
    B3_CLICK_TIME     AS DOUBLE
    B1_CLICK_TIME     AS DOUBLE
    UI_CHROME_CLICKED AS INTEGER
    DEFERRED_ACTION   AS INTEGER ' Action to perform after mouse processing (0 = none, 1 = save, 2 = load, 3 = open DRW, 4 = export, 5 = drawer slot import)
    SUPPRESS_FRAMES   AS INTEGER ' Frames to suppress button input after native dialogs (prevents phantom clicks)
    STARTED_ON_APRON  AS INTEGER ' TRUE when button press began outside canvas bounds (apron area) — blocks tool dispatch for entire stroke
END TYPE

DIM SHARED MOUSE AS MOUSE_OBJ
DIM SHARED MOUSE_ALT_PICK AS INTEGER ' TRUE: Alt held borrowed the Picker (MOUSE_handle_alt_picker)
DIM SHARED MOUSE_B1_ORIGIN AS INTEGER ' where this left press began: 0 = up, 1 = the canvas, 2 = elsewhere (MOUSE_note_b1_origin)

MOUSE_init
