''
' DRAW - TOOLS/VECTOR-WAND.BI
' =============================================================================
' Vector layers: the Magic Wand and SELECT SAME (VECW_). A click takes every object whose
' fill, stroke colour, stroke width (CFG.VECTOR_WAND, any of them together) are the clicked
' one's, within CFG.WAND_TOLERANCE, on the layers the selection scope reaches. Objects in a
' group are taken by themselves.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST VECW_FILL = 1, VECW_STROKE = 2, VECW_WIDTH = 4 ' CFG.VECTOR_WAND's bits
' VECT > SELECT SAME
CONST VECW_ACT_FILL = 3554, VECW_ACT_STROKE = 3555, VECW_ACT_WIDTH = 3556
CONST VECW_ACT_STYLE = 3557    ' fill, stroke colour and width
CONST VECW_ACT_FG = 3558       ' FILL = FG
CONST VECW_ACT_BG = 3559       ' FILL = BG
CONST VECW_ACT_LAST = 3559

REDIM SHARED VECW_R(1 TO 8) AS VEC_OBJ ' what to be the same as
DIM SHARED VECW_N AS LONG
