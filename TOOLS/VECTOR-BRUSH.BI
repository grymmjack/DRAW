''
' DRAW - TOOLS/VECTOR-BRUSH.BI
' =============================================================================
' Vector layers: the Brush tool (VECB_). A stroke makes one path: while it is drawn the layer
' shows it as it will be (its points joined), at the lift VEC_fit_path makes few curves of it
' (CFG.VECTOR_BRUSH_SMOOTH: how far they may leave the hand's line). Pen Control's smoothing
' works on the points as on pixels. The left button paints in FG, the right one in BG; a click
' is a dot, Shift+click a line from the last stroke's end, a stroke that ends where it began
' is closed and gets the fill.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST VECB_ACT_SMOOTH = 3594 ' VECT > BRUSH SMOOTHING...
TYPE VECB_OBJ
    on1 AS INTEGER     ' a stroke: 1 being drawn, 2 dead (nothing to paint with, taken back)
    btn AS INTEGER     ' its button
    id AS LONG         ' its object
    layerId AS LONG    ' its layer (historyId)
    rubs AS INTEGER    ' it is the Eraser's
    swapped AS INTEGER ' the right button's: FG and BG the other way round
    lastX AS DOUBLE    ' where the last stroke ended ...
    lastY AS DOUBLE
    lastLayer AS LONG  ' ... on this layer (0 = none)
END TYPE
DIM SHARED VECB AS VECB_OBJ
DIM SHARED VECB_D AS STRING ' the path so far
