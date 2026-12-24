''
' DRAW - TOOLS/VECTOR-ARROW.BI
' =============================================================================
' Vector layers: the black arrow (VECA_) - the Move tool on a vector layer. A click selects
' an object (the group it is in), Shift adds / takes away, Alt+click goes to the one under
' it, a drag on nothing (or from off the canvas) draws a box that selects what it touches.
' The selection's box has handles: corners and sides scale; a click on what is already
' selected turns them into rotate (corners) and skew (sides) and back. A double-click enters
' a group, Esc leaves it. The Transform commands (Scale, Rotate, Shear, Distort,
' Perspective) use DRAW's own Transform overlay on the selected objects.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST VECA_DO_NONE = 0, VECA_DO_PRESS = 1, VECA_DO_MOVE = 2, VECA_DO_BAND = 3, VECA_DO_BOX = 4, VECA_DO_DONE = 5, VECA_DO_KEY = 6, VECA_DO_ORG = 7 ' (KEY: TOOLS/VECTOR-ANIM; ORG: the origin's ring, TOOLS/ORIGIN)

TYPE VECA_OBJ
    mode AS INTEGER      ' VECA_DO_*: what the button that is down does
    white AS INTEGER     ' the button went down with the white arrow (TOOLS/VECTOR-DIRECT)
    turn AS INTEGER      ' TRUE: the handles rotate / skew
    hnd AS INTEGER       ' the handle (0 - 7 clockwise from the top left) of VECA_DO_BOX
    px AS DOUBLE         ' where the button went down (canvas; pixels of the screen)
    py AS DOUBLE
    rx AS INTEGER
    ry AS INTEGER
    was AS INTEGER       ' the object under it was selected already
    hit AS LONG          ' that object's id (0 = nothing)
    moved AS INTEGER
    slow AS INTEGER      ' drawing the layer takes too long for a drag: outlines only until it ends
    dup AS INTEGER       ' an Alt drag: a copy is being moved
    nth AS INTEGER       ' Alt+click: how far down
    lastT AS DOUBLE      ' the last press (a double-click)
    lastX AS INTEGER
    lastY AS INTEGER
    hov AS LONG          ' the object under the pointer (id)
    bx1 AS DOUBLE        ' the selection's box when the drag began
    by1 AS DOUBLE
    bx2 AS DOUBLE
    by2 AS DOUBLE
    qx AS DOUBLE         ' the far corner of the selecting box
    qy AS DOUBLE
    og AS INTEGER        ' the selection's origin when the drag began (TRUE = moved off the middle), at gx, gy
    gx AS DOUBLE
    gy AS DOUBLE
END TYPE
DIM SHARED VECA AS VECA_OBJ
DIM SHARED VECA_M AS VEC_MATRIX           ' the drag so far
REDIM SHARED VECA_O(1 TO 1) AS VEC_OBJ    ' the objects from before the drag
DIM SHARED VECA_KSRC AS STRING            ' ... and the layer's text they are from

' What is selected on the other vector layers (CFG.VECTOR_SCOPE: 0 this layer, 1 all vector layers, 2 vector + pixel): MKL$(layer id) + MKL$(n) + its box (4 x MKD$) + n x MKL$(object id), one after the other
DIM SHARED VECX_SELS AS STRING

' DRAW's Transform overlay on the selected objects (TRANSFORM.VECTOR)
DIM SHARED VECA_TX1 AS DOUBLE, VECA_TY1 AS DOUBLE, VECA_TX2 AS DOUBLE, VECA_TY2 AS DOUBLE
DIM SHARED VECA_TF_ID AS LONG             ' the layer it is on
