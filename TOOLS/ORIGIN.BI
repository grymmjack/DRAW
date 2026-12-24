''
' DRAW - TOOLS/ORIGIN.BI
' =============================================================================
' The origin point (ORG_): what a rotation, scale or skew goes round - for the black arrow's
' handles (TOOLS/VECTOR-ARROW) and the Scale / Rotate / Shear overlay (TOOLS/TRANSFORM).
' A ring that is dragged anywhere and snaps to nine spots of the selection's box; the pad
' in the Tool Options bar has the nine as well. In the middle = no origin of its own.
' Where it is kept: one vector object or group: VEC_O().og / gx / gy (its text's
' draw:origin, so undo and the .draw file have it). Several objects and a pixel layer:
' ORG_K(), found again by what is selected and the box round it, so it is right after an
' undo too; only while DRAW runs. PLANS/ORIGIN-POINT.md
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST ORG_REACH = 5  ' how near one of the nine spots catches it (viewport pixels)
CONST ORG_MID = 4    ' the spots: 0 - 8, row by row; this is the middle one
CONST ORG_FREE = 9   ' ORG_CELL: on none of them
CONST ORG_NAMES = "TOP LEFT    TOP         TOP RIGHT   LEFT        CENTER      RIGHT       BOTTOM LEFT BOTTOM      BOTTOM RIGHTFREE        " ' 12 each

TYPE ORG_KEPT
    sig AS STRING      ' what it is the origin of
    x1 AS DOUBLE       ' the box round it then
    y1 AS DOUBLE
    x2 AS DOUBLE
    y2 AS DOUBLE
    og AS INTEGER      ' 0 = it was put back in the middle
    gx AS DOUBLE
    gy AS DOUBLE
END TYPE
CONST ORG_KEEP = 64
DIM SHARED ORG_K(0 TO ORG_KEEP - 1) AS ORG_KEPT, ORG_KN AS LONG ' the last ORG_KEEP of them, round and round

DIM SHARED ORG_CELL AS INTEGER   ' the spot the pad lights: 0 - 8, ORG_FREE, -1 = nothing has an origin now
ORG_CELL = -1
DIM SHARED ORG_QX(0 TO 3) AS DOUBLE, ORG_QY(0 TO 3) AS DOUBLE ' the four corners the spots are of (0 = top left, clockwise)
DIM SHARED ORG_TF0 AS INTEGER, ORG_TFX AS DOUBLE, ORG_TFY AS DOUBLE ' the overlay's origin when it opened
