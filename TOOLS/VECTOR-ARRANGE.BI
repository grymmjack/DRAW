''
' DRAW - TOOLS/VECTOR-ARRANGE.BI
' =============================================================================
' Vector layers: the objects' order and place (VECG_): group / ungroup, front / back, align,
' distribute, duplicate, to path, to a symbol layer: one undo step, on every layer of the
' selection. What they do to the model is pure and in VECTOR-NODES (VEC_group_sel& ...).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' VECT > ARRANGE; the keys are the layers' own (VECG_key%), objects first while some are selected
CONST VECG_ACT_GROUP = 3560     ' Ctrl+G
CONST VECG_ACT_UNGROUP = 3561   ' Ctrl+Shift+G, Ctrl+Shift+U
CONST VECG_ACT_FRONT = 3562     ' Ctrl+Shift+]
CONST VECG_ACT_RAISE = 3563     ' Ctrl+PgUp
CONST VECG_ACT_LOWER = 3564     ' Ctrl+PgDn
CONST VECG_ACT_BACK = 3565      ' Ctrl+Shift+[
CONST VECG_ACT_ALIGN = 3566     ' + 0 left, 1 center, 2 right, 3 top, 4 middle, 5 bottom (as 1901-1906)
CONST VECG_ACT_DIST_H = 3572, VECG_ACT_DIST_V = 3573 ' equal gaps
CONST VECG_ACT_DUP = 3574       ' Ctrl+Shift+D
CONST VECG_ACT_PATH = 3575      ' CONVERT > OBJECTS TO PATHS
CONST VECG_ACT_SYMBOL = 3576    ' CONVERT > OBJECTS TO SYMBOL LAYER
CONST VECG_ACT_LAST = 3576

TYPE VECG_BOX ' ALIGN / DISTRIBUTE: a selected object
    layer AS LONG
    id AS LONG
    x1 AS DOUBLE
    y1 AS DOUBLE
    x2 AS DOUBLE
    y2 AS DOUBLE
    dx AS DOUBLE
    dy AS DOUBLE
END TYPE
REDIM SHARED VECG_B(1 TO 16) AS VECG_BOX
DIM SHARED VECG_BN AS LONG
DIM SHARED INPUT_BY_KEY AS INTEGER ' TRUE while the input table runs a bound action (INPUT_dispatch_frame)
