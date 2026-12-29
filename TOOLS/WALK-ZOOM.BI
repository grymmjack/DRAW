$INCLUDEONCE
' =============================================================================
' TOOLS/WALK-ZOOM.BI - a walkthrough moves in on what is drawn (WLZ_): zoom blocks on its time line
' (WLE_OBJ of the kind WLE_ZOOM, WALK-EDIT.BI), made by themselves from the strokes or by hand.
' A block: from t on, d ms of the recording, zoom / 100 times as near, px py in the middle. The view
' glides in at its start and out at its end; where two blocks touch it glides from one place to the
' other: that is the pan. Bubbles, keys and the pointer keep their size and are drawn on top.
' (Rick, 2026-12-28; plan and mockup: the seven answers in PLANS/WALKTHROUGH-RECORDING.md)
'
' By themselves (WLZ_auto): strokes near in time (TOGETHER) and place are one block round all of the
' drawing, and three clicks or more in one place are, too. Only what begins on the canvas counts. At a
' bubble it moves out first, when the bubble or what it points at is not in view. They are made anew
' with every change; a block that was made or changed by hand (own) stays, and none comes back where
' one was removed (WLE_OFF, "O a b" lines).
' Settings, text: ON|near|glide|stays|together|bubble = CFG.WALK_ZOOM$ (ON: new recordings get blocks),
' and as WLE_ZSET in the recording it was made with. Unit test: QA/unit/walk-edit-unit.bas.
' =============================================================================
CONST WLZ_SET = "ON|2.5|0.8|1.0|4|NEEDED"
CONST WLZ_BUBS = "NEEDED|ALWAYS|STAY" ' at a bubble: out if it is not in view, always, never
CONST WLZ_SHORT = 600 ' ms a block lasts at least
CONST WLZ_NEAREST = 800

TYPE WLZ_STROKE_OBJ ' a button held on the canvas: from when to when, round what
    t  AS LONG
    e  AS LONG
    x0 AS LONG
    y0 AS LONG
    x1 AS LONG
    y1 AS LONG
END TYPE
TYPE WLZ_GROUP_OBJ ' strokes that become one block: a to b
    s AS WLZ_STROKE_OBJ
    n AS LONG
    drags AS LONG
    a AS LONG
    b AS LONG
    zoom AS LONG
END TYPE
TYPE WLZ_VIEW_OBJ ' the part of the picture that is seen: w wide, k times as large; isNear = not all of it
    x AS DOUBLE
    y AS DOUBLE
    w AS DOUBLE
    k AS DOUBLE
    isNear AS INTEGER
END TYPE
REDIM SHARED WLZ_ST(1 TO 1) AS WLZ_STROKE_OBJ
DIM SHARED WLZ_STN AS LONG
DIM SHARED WLZ AS WLZ_VIEW_OBJ ' now (WLZ_look, WLZ_all)
DIM SHARED WLE_AUTO AS INTEGER ' TRUE: this recording's blocks are made by themselves
DIM SHARED WLE_ZSET AS STRING
DIM SHARED WLE_OFF AS STRING ' "a b;a b;": no automatic block here
