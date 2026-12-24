''
' DRAW - TOOLS/VECTOR-SIDE.BI
' =============================================================================
' Which side of a vector object a click changes: its fill or its stroke (VSD_). The Fill and the
' Transparency tool take the one under the pointer; BOTH / FILL / STROKE in Tool Options hold them
' to one (clicked again: let go). A mark beside the cursor shows it, for the Gradient tool too: a
' slanted line = the stroke, a box = the fill, the two = both. The marks are the theme's
' IMAGES/cursor-on-stroke.png and cursor-on-fill.png; without them two simple ones are drawn here.
' QA: vector-fade-sides.sh.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST VSD_FILL = 1, VSD_STROKE = 2, VSD_BOTH = 3 ' (bits; 0 = what is under the pointer)
CONST VSD_ACT_BOTH = 3632 ' + 0 both, 1 the fill, 2 the stroke
CONST VSD_AT_X = 8, VSD_AT_Y = 6 ' the mark, from the pointer

TYPE VSD_OBJ
    hold AS INTEGER  ' what the tools are held to (0 = nothing)
    tried AS INTEGER ' the theme's pictures were looked for
    fillI AS LONG
    strokeI AS LONG
END TYPE
DIM SHARED VSD AS VSD_OBJ
