$INCLUDEONCE
' =============================================================================
' GUI/ART-WINDOW.BI - a window with a picture at the left and its options at the right (ARTW_)
' IMPORT / EXPORT ANSI, the ansimation, take and transition windows (Rick 2026-12-25). On
' GUI/UX-WINDOW (UXW_); this adds the picture (fit, zoom, pan, before | after, a box dragged
' on it), a player (PLAY, a slider, the time), the option rows and the QA dump:
'   UXW_open ctx, ARTW_html$("ID", rows$, "WHAT IT MAKES", 2, "OK", "EXPORT...", "hint", "cap", opts$), ...
'   ARTW_start: DO: ARTW_input ctx: ...events...: ARTW_player: ARTW_draw a, b: ARTW_show ctx: LOOP
' Rows are ARTW_seg_row$ (joined buttons), ARTW_pick_row$ (buttons, a tick and a box for another
' number), ARTW_num_row$ (a typed number, sums too), ARTW_row$ (anything). Labels in one column.
' =============================================================================

CONST ARTW_H_SPLIT = 1 ' what a held button drags on the picture
CONST ARTW_H_PAN = 2
CONST ARTW_H_BOX = 3
CONST ARTW_H_STRIP = 4

TYPE ARTW_OBJ
    img     AS LONG    ' the preview's picture
    bx      AS INTEGER ' its box in the form, and size
    by      AS INTEGER
    bw      AS INTEGER
    bh      AS INTEGER
    zoom    AS SINGLE  ' 1 = all of it fits
    panX    AS INTEGER
    panY    AS INTEGER
    split   AS SINGLE  ' where the line between before and after is (0-1), below 0 = one picture
    held    AS INTEGER ' ARTW_H_*
    oldB    AS INTEGER
    gx      AS INTEGER ' where the drag began, the pan then
    gy      AS INTEGER
    gpx     AS INTEGER
    gpy     AS INTEGER
    paint   AS INTEGER ' TRUE: draw it again
    iw      AS LONG    ' the picture's size, and where it is drawn in the box
    ih      AS LONG
    dx      AS LONG
    dy      AS LONG
    dw      AS LONG
    dh      AS LONG
    boxOn   AS INTEGER ' TRUE: a drag marks a box
    boxHas  AS INTEGER ' TRUE: there is one, its corners as parts (0-1) of the picture
    x0      AS SINGLE
    y0      AS SINGLE
    x1      AS SINGLE
    y1      AS SINGLE
    playing AS INTEGER
    t       AS DOUBLE  ' where it plays, how long it is (ms)
    span    AS DOUBLE
    last    AS DOUBLE
    seek    AS LONG    ' the slider as set last
    clock   AS INTEGER ' TRUE: the time as hours:minutes:seconds
    sx      AS INTEGER ' the strip's box; where on it the button is (0-1), TRUE in its first frame
    sy      AS INTEGER
    sw      AS INTEGER
    sh      AS INTEGER
    sAt     AS SINGLE
    sNew    AS INTEGER
    tick    AS INTEGER ' the pick row's tick last frame
    focus   AS STRING  ' a field that gets the keyboard once it is enabled
    ownPoll AS INTEGER ' TRUE: the owner has polled the mouse itself (a list of its own took its part)
    qx      AS STRING  ' QA: a line of the owner's (ARTWX)
    qa      AS STRING  ' the dump written last
END TYPE
DIM SHARED ARTW AS ARTW_OBJ
DIM SHARED ANSW_EXPORTED AS INTEGER ' (GUI/ANSI-WINDOWS) TRUE: EXPORT ANSI opens with what it was used with
