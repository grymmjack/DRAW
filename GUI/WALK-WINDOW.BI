$INCLUDEONCE
' =============================================================================
' GUI/WALK-WINDOW.BI - VIEW > WALKTHROUGH > OPEN: a recording played in DRAW (WLW_), with the pointer,
' keys, mouse and pen on top of it (TOOLS/WALK-SHOW). The picture is drawn over the form at the
' window's own pixels. The window can be dragged larger.
' =============================================================================
TYPE WLW_OBJ
    path  AS STRING
    isOpen AS INTEGER ' TRUE: SHOW LIVE rests
    ms    AS LONG    ' how long it is
    n     AS LONG    ' lines of input
    at    AS LONG    ' the line that comes next, the time the state is at
    t     AS LONG
    frame AS LONG    ' the picture shown
    comp  AS LONG    ' images: the picture with everything on it, as large as the window shows it
    ovl   AS LONG
    was   AS STRING  ' what ovl was made from
    took  AS DOUBLE  ' QA: ms the last one took
    gx    AS LONG    ' where in ovl the picture is, and its scale
    gy    AS LONG
    gs    AS DOUBLE
    lanes AS LONG    ' image: the time line without the line that moves; what it was made from
    laneT AS LONG
    lwas  AS STRING
    rev   AS LONG    ' WLE_REV the plan was made for, -1 = make it
    grab  AS INTEGER ' what the held button drags: WLW_G_*
    gi    AS LONG    ' ... which one, where it was taken, whether it moved
    gdx   AS LONG
    gdy   AS LONG
    moved AS INTEGER
    oldB  AS INTEGER
    fsel  AS LONG    ' the one whose values are in the form, 0 = none
    shownAt AS LONG  ' where the player was when its window closed
    gone  AS INTEGER ' TRUE: the file was deleted
    raw   AS LONG    ' image: the recorded picture, when only a part of it is seen (WALK-ZOOM)
    whole AS INTEGER ' TRUE: all of it is shown, a frame round what the video shows
    zwant AS STRING  ' the zoom settings the ZOOM tab shows
    zsel  AS INTEGER ' ... and the picked one's zoom
    beeps AS INTEGER ' QA: how often it was done with a beep
    editT AS DOUBLE  ' when a value was changed last
    z0    AS DOUBLE  ' the time line shows zms of the play (0 = all of it), from z0 on
    zms   AS DOUBLE
    zt    AS DOUBLE  ' where the play stood when it was drawn last (it follows only when that moved)
    sx    AS LONG    ' where a dragged one sticks to a neighbour (ms of the play), -1 = nowhere
    lfor  AS INTEGER ' the LOOK tab is about: 0 the picked bubble (none: the next new one), 1 all bubbles, 2 keys + mouse
    haloWas AS STRING ' the pointer's spot they show
    lwant AS STRING  ' the look its controls show
    lpart AS INTEGER ' which part of it: 0 the bubble, 1 keys ... 7 the colors (WLL_MARKS)
    mwant AS STRING  ' the look and the part the marks' controls show
END TYPE
CONST WLW_G_SEEK = 1
CONST WLW_G_MARK = 2
CONST WLW_G_ITEM = 3 ' on the time line: all of it, its end
CONST WLW_G_END = 4
CONST WLW_G_BUBBLE = 5 ' on the picture: the bubble, the point it shows at
CONST WLW_G_POINT = 6
CONST WLW_LABEL = 46 ' px of the time line for the words at its left
CONST WLW_LANE_H = 11
CONST WLW_BAR_Y = 80 ' the bar under the rows, for the part shown
CONST WLW_G_BAR = 8
CONST WLW_G_CORNER = 9 ' ALL OF IT: the frame's corner (how near), the frame
CONST WLW_G_FRAME = 10
CONST WLW_G_START = 11 ' a zoom's start on the time line
CONST WLW_ZMIN = 500 ' ms, as near as it gets
CONST WLW_STICK = 6 ' px near a neighbour that catch
DIM SHARED WLW AS WLW_OBJ
DIM SHARED WLW_S AS WALKO_OBJ
REDIM SHARED WLW_MS(0) AS LONG, WLW_K(0) AS INTEGER, WLW_A(0) AS LONG, WLW_B(0) AS LONG, WLW_T(0) AS STRING
