''
' DRAW - TOOLS/VECTOR-SHAPES.BI
' =============================================================================
' Smart shapes as vector objects, the pure part (VSH_; PLANS/VECTOR-LAYERS.md, Smart
' Shapes): a VEC_SMART object keeps its numbers (p1 - p8, in the shape's own place; its
' matrix puts it on the canvas) and its nodes are made from them again when one changes.
' No DRAW globals; TOOLS/VECTOR-SMART (VSM_) is DRAW's side and draws the solid ones.
' Unit test: QA/unit/vector-unit.bas.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' Which arrow keys change a number (VSH_spec$'s last word)
CONST VSH_UP = 1, VSH_RIGHT = 2, VSH_ROUND = 3 ' (ROUND: right / left, from the last to the first)
TYPE VSH_NUM ' one number of a shape
    nm AS STRING
    p AS INTEGER    ' which of p1 - p8
    lo AS DOUBLE
    hi AS DOUBLE
    stp AS DOUBLE
    ky AS INTEGER   ' VSH_UP ... (0 = no key)
END TYPE
DIM SHARED VSH_T(1 TO 6) AS VSH_NUM ' the shape's numbers (VSH_table)
DIM SHARED VSH_TN AS INTEGER
