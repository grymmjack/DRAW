$INCLUDEONCE
' =============================================================================
' TOOLS/WALK-EDIT.BI - what is added to a walkthrough afterwards (WLE_): speech bubbles that type
' themselves out, pauses, parts cut out or played faster, a marked part. Kept in the recording's own
' file (native/walk_rec.h's X block), the pictures are never touched.
' And the plan (WLV_plan): which moment of the recording the player and the video show when.
'
' Two clocks: ms of the RECORDING (where a thing stands: WLE_OBJ.t) and ms of the PLAY, what is seen:
' cuts taken out, faster parts shorter, the picture held at pauses and while a bubble types.
' WLV_at& = play -> recording, WLV_of& = recording -> play.
'
' Kept as text, a line each:
'   V 1                                         its version, so nothing at all is a choice too
'   B t d types 0 holds px py bx by|text        a bubble: shown d ms, points at px py, its corner at bx by (px of the picture)
'   L look                                      ... how it looks (WALK-LOOK.BI)
'   P t d                                       a pause
'   C t d    F t d speed                        d ms of the recording cut out / played faster
'   M t d                                       the marked part
'   Z t d zoom x y own                          the picture nearer: zoom / 100 times, x y in the middle; own 0 = made by itself
'   A ON|...   O a b                            ... its settings, a to b where none is made by itself (WALK-ZOOM.BI)
' While recording a bubble is only a line of input, "N x y": its words come later.
' =============================================================================
CONST WLE_BUBBLE = 1 ' WLE_OBJ.kind
CONST WLE_PAUSE = 2
CONST WLE_CUT = 3
CONST WLE_FAST = 4
CONST WLE_ZOOM = 5
CONST WLE_MAX = 500

TYPE WLE_OBJ
    kind  AS INTEGER
    t     AS LONG
    d     AS LONG
    types AS INTEGER ' 0 slow, 1 normal, 2 fast, 3 at once
    look  AS STRING  ' WALK-LOOK.BI
    holds AS INTEGER ' the picture: 0 goes on, 1 waits while it types, 2 waits as long as it shows
    px    AS LONG
    py    AS LONG
    bx    AS LONG
    by    AS LONG
    speed AS INTEGER
    zoom  AS INTEGER ' a zoom: 250 = 2.5 times as near; own: TRUE = made or changed by hand
    own   AS INTEGER
    txt   AS STRING
    v     AS LONG    ' when it begins in the play, how long it shows there (WLV_plan)
    shown AS LONG
END TYPE
REDIM SHARED WLE(1 TO 1) AS WLE_OBJ
DIM SHARED WLE_N AS LONG
DIM SHARED WLE_SEL AS LONG   ' the one picked in the player, 0 = none
DIM SHARED WLE_MARK AS LONG, WLE_MARK_D AS LONG ' the marked part (ms of the recording), WLE_MARK_D 0 = none
DIM SHARED WLE_REV AS LONG   ' goes up with every change
DIM SHARED WLE_KEPT AS STRING ' what is in the file
DIM SHARED WLE_FULL AS INTEGER ' TRUE: the picked bubble shows all its words (it is being changed)
DIM SHARED WLE_U(1 TO 50) AS STRING, WLE_UN AS INTEGER ' what Ctrl+Z goes back to

CONST WLV_LONG = 2000 ' ms nothing happens = still time
CONST WLV_FADE = 500 ' ms from the picture to black (WLV_dark%)
TYPE WLV_SEG_OBJ ' a part of the play: a to b of the recording, from v on, d ms long (a = b: the picture is held)
    a AS LONG
    b AS LONG
    v AS LONG
    d AS LONG
END TYPE
REDIM SHARED WLV_S(1 TO 16) AS WLV_SEG_OBJ
DIM SHARED WLV_SN AS LONG, WLV_HERE AS LONG, WLV_SPAN AS LONG ' how many, the one looked at last, how long the play is
