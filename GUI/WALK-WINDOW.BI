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
    pict  AS LONG    ' images: that picture, with everything on it, as large as the window shows it
    comp  AS LONG
    ovl   AS LONG
    was   AS STRING  ' what ovl was made from
    took  AS DOUBLE  ' QA: ms the last one took
END TYPE
DIM SHARED WLW AS WLW_OBJ
DIM SHARED WLW_S AS WALKO_OBJ
REDIM SHARED WLW_MS(0) AS LONG, WLW_K(0) AS INTEGER, WLW_A(0) AS LONG, WLW_B(0) AS LONG, WLW_T(0) AS STRING
