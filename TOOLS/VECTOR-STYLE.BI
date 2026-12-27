''
' DRAW - TOOLS/VECTOR-STYLE.BI
' =============================================================================
' Vector layers: colours and styles (VECS_). FG is the stroke colour, BG the fill colour, a
' transparent one = none. The Fill tool sets the clicked object's fill to BG (right-click:
' to FG), Shift+click its stroke to FG; the Picker takes an object's stroke and fill (Shift:
' only the stroke). A bin of the Drawer under the Fill tool: TOOLS/VECTOR-FILL. With objects selected a colour that is picked anywhere goes to them:
' FG to the strokes, BG to the fills; swapping FG / BG swaps their stroke and fill.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' VECS_do: what is done to the selected objects
CONST VECS_OP_STROKE = 1, VECS_OP_FILL = 2, VECS_OP_BOTH = 3, VECS_OP_SWAP = 4
CONST VECS_OP_WIDTH = 5, VECS_OP_CAP = 6, VECS_OP_JOIN = 7, VECS_OP_MITER = 8, VECS_OP_DASH = 9, VECS_OP_DOF = 10 ' by VECS.num / .txt
CONST VECS_OP_THICKER = 11, VECS_OP_CORNER = 12 ' (VECD.ct, .r)
CONST VECS_OP_PASTE = 13 ' the style text VECS.txt
CONST VECS_OP_ALIGN = 14
' VECT > STROKE
CONST VECS_ACT_WIDTH = 3535     ' STROKE WIDTH...
CONST VECS_ACT_THINNER = 3536, VECS_ACT_WIDER = 3537
CONST VECS_ACT_CAP = 3538       ' caps: BUTT, ROUND, SQUARE
CONST VECS_ACT_JOIN = 3541      ' joins: MITER, ROUND, BEVEL
CONST VECS_ACT_MITER = 3544     ' MITER LIMIT...
CONST VECS_ACT_DASH = 3545      ' SOLID and the presets (VECS_dash$)
CONST VECS_ACT_DASH_LAST = 3551
CONST VECS_ACT_DASH_ASK = 3552  ' DASHES...
CONST VECS_ACT_DOF = 3553       ' DASH OFFSET...
CONST VECS_ACT_LAST = 3553
CONST VECS_ACT_ALIGN = 3628     ' the stroke lies ON THE OUTLINE, OUTSIDE, INSIDE (VEC_AL_*)
CONST VECS_ACT_COPY = 3592, VECS_ACT_PASTE = 3593 ' COPY STYLE, PASTE STYLE (Ctrl+Shift+C / V with objects selected)

CONST VECS_WHEEL_S = .8 ' this long without a turn: the wheel's undo step

TYPE VECS_OBJ
    lastFg AS _UNSIGNED LONG ' the colours of the last frame (alpha 0 = none)
    lastBg AS _UNSIGNED LONG
    seen AS INTEGER
    hit AS INTEGER           ' VECS_OP_*: a colour was picked this frame, also when it is the one there already
    num AS DOUBLE            ' what VECS_OP_WIDTH ... set
    txt AS STRING
    pend AS INTEGER          ' VECS_OP_*: shown while a button is down, recorded when it is up
    wid AS LONG              ' the wheel is changing this object's stroke width (VECS_wheel%; 0 = no), on layer wlay
    wlay AS LONG
    wt AS DOUBLE             ' when it last did
    wx AS INTEGER            ' where the pointer was then
    wy AS INTEGER
    wk AS INTEGER            ' its stroke's paint before it went to none
    wg AS STRING
END TYPE
DIM SHARED VECS AS VECS_OBJ
DIM SHARED VECS_CLIP AS STRING ' the style copied last (PASTE STYLE when the clipboard has none)
