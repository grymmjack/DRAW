$INCLUDEONCE
' =============================================================================
' GUI/CANVAS-WINDOW.BI - small windows that show their result on the canvas (CVW_)
' CRT EFFECT, STROKE SELECTION, RESIZE IMAGE WITH CONTENT, BLEND LAST EFFECT: each a UX form
' (GUI/UX-WINDOW) at the right of the canvas; what it does shows behind it while you change it.
' CVW_run% only asks and shows: the owner keeps the result (undo, Actions) or puts all back.
'   CVW_CRT     the owner: DIALOG_CRT_open, here          values: CFG.CRT_*
'   CVW_STROKE  GUI/STROKE-SEL                            CVW.col, CVW.anyC, CVW.where, CVW.wide
'   CVW_SIZE    TOOLS/CROP                                CVW.nw, CVW.nh, CVW.dbl, CVW.typed
'   CVW_BLEND   GUI/IMAGE-ADJ                             CVW.opac, CVW.mode
' CRT presets: <data>/CRT-PRESETS/<name>.uxp, beside the built-in TV, AMBER, GREEN SCREEN.
' QA (DOCK_DUMP): <dump>.cvw - CVW 1 kind | CVWV NAME=value | CVWB ID x y w h (viewport px)
' =============================================================================

CONST CVW_CRT = 1, CVW_STROKE = 2, CVW_SIZE = 3, CVW_BLEND = 4
CONST CVW_PR_MAX = 100

TYPE CVW_OBJ
    kind   AS INTEGER
    was    AS STRING  ' the values shown now
    late   AS DOUBLE  ' TIMER of a change not shown yet (0 = none): a slow one waits for the hand
    secs   AS DOUBLE  ' what the last showing cost
    layer  AS INTEGER ' the layer it changes, its pixels before
    pxWas  AS LONG
    ' STROKE SELECTION: 0 FG, 1 BG, 2 erase, 3 any color; STROKE_TYPE_*; px
    col    AS INTEGER
    anyC   AS _UNSIGNED LONG
    where  AS INTEGER
    wide   AS INTEGER
    wide0  AS INTEGER ' (the brush's: RESET)
    ' RESIZE: the size now and then, and how it came about
    ow     AS LONG
    oh     AS LONG
    nw     AS LONG
    nh     AS LONG
    tw     AS STRING  ' the texts in the boxes
    th     AS STRING
    unit   AS STRING
    keep   AS INTEGER
    dbl    AS INTEGER ' X2 presses less /2 presses
    typed  AS INTEGER ' a size was typed
    flat   AS LONG    ' the picture, the screen without the window, the screenshot it was taken from
    clean  AS LONG
    mine   AS LONG
    ax     AS LONG    ' the canvas area left of the window (screen 0 px)
    ay     AS LONG
    aw     AS LONG
    ah     AS LONG
    afw    AS LONG    ' (all of it)
    ' BLEND LAST EFFECT
    opac   AS INTEGER
    mode   AS INTEGER
    hold   AS INTEGER
    ' CRT presets
    prN    AS INTEGER
    prCur  AS STRING
    qaWas  AS STRING
END TYPE
DIM SHARED CVW AS CVW_OBJ
DIM SHARED CVW_PR(1 TO CVW_PR_MAX) AS STRING, CVW_PRV(1 TO CVW_PR_MAX) AS STRING ' the saved ones: name, values
CVW.anyC = _RGB32(255, 255, 85): CVW.keep = TRUE
