$INCLUDEONCE
CONST WALKO_HALO = "NONE|FFEC8B|40|36" ' CFG.WALK_HALO: a spot of color round the pointer - NONE / SPOT, its color, how solid (%), its radius in a picture 1080 high
' =============================================================================
' TOOLS/WALK-SHOW.BI - what is shown on top of a walkthrough (WALKO_): the pointer, clicks, the keys
' with the command they ran, the mouse buttons, the pen. Played back (GUI/WALK-WINDOW), in the saved
' video, and on DRAW's own window while you work (SHOW LIVE, TOOLS/WALK).
' The lines of input (WALK.BI's list) go through WALKO_feed into a state, WALKO_paint draws a state.
' =============================================================================
CONST WALKO_ALONE = -4 ' WALKO_OBJ.cur: the picture alone, full screen (TOOLS/ANIM-FS, H): nothing is shown over it
CONST WALKO_POINTER = 1 ' CFG.WALK_SHOW, bits
CONST WALKO_KEYS = 2
CONST WALKO_MOUSE = 4
CONST WALKO_PEN = 8
CONST WALKO_STAY = 1600 ' ms a key and its command stay
CONST WALKO_TURN = 900 ' ms a turn of the wheel stays
CONST WALKO_HELD = 120 ' ms Ctrl, Shift or Alt is held before it shows by itself (Ctrl+Z is one thing)
CONST WALKO_RING = 450 ' ms the ring round a click grows

TYPE WALKO_OBJ
    x      AS LONG    ' the pointer (px of the picture); onIt = it was there at all
    y      AS LONG
    onIt   AS INTEGER
    cur    AS INTEGER ' how it looks: 0 the arrow, -1 not at all, -2 for text, -3 a cross, else WALKO_CUR(cur)
    b      AS INTEGER ' buttons held
    pen    AS INTEGER ' pressure 0-1000; hasPen = a pen was used
    hasPen AS INTEGER
    ink    AS STRING  ' the keys, what they did, how often in a row, how many are held, since when
    did    AS STRING
    n      AS INTEGER
    held   AS INTEGER
    keyT   AS LONG
    mods   AS INTEGER ' Ctrl 1, Shift 2, Alt 4, Cmd 16 held; since when the last of them is
    modT   AS LONG
    didT   AS LONG
    ringT  AS LONG    ' the last click: when, where, which button
    rx     AS LONG
    ry     AS LONG
    rb     AS INTEGER
    wheelT AS LONG
    wheelD AS INTEGER
    cx     AS LONG    ' the canvas in the picture: the keys and the rest go in its corner (cw = 0: all of the picture)
    cy     AS LONG
    cw     AS LONG
    ch     AS LONG
END TYPE
TYPE WALKO_BOX_OBJ
    img  AS LONG    ' the boxes, w x h px of the picture, m px round them (a shadow's room)
    w    AS INTEGER
    h    AS INTEGER
    m    AS INTEGER
    arrow AS LONG   ' the pointer's picture
    x    AS LONG    ' where the boxes go
    y    AS LONG
END TYPE
DIM SHARED WALKO AS WALKO_BOX_OBJ
CONST WALKO_TAKES = 8
TYPE WALKO_TAKEN_OBJ
    x AS LONG
    y AS LONG
    w AS LONG
    h AS LONG
END TYPE
DIM SHARED WALKO_TAKEN(1 TO WALKO_TAKES) AS WALKO_TAKEN_OBJ, WALKO_TAKEN_N AS INTEGER ' the bubbles in this picture (WLE_paint): the boxes stand beside them, never over their words
CONST WALKO_CURS = 80
TYPE WALKO_CUR_OBJ ' DRAW's own cursors, as the recording has them: image, hot spot, shown k times as large
    img AS LONG
    hx  AS INTEGER
    hy  AS INTEGER
    k   AS INTEGER
END TYPE
DIM SHARED WALKO_CUR(1 TO WALKO_CURS) AS WALKO_CUR_OBJ
