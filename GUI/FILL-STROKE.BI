''
' DRAW - GUI/FILL-STROKE.BI
' =============================================================================
' FILL AND STROKE (FSP_): what the LAYER PROPERTIES panel (GUI/LAYER-PROPS) shows on a
' vector layer - the selected objects' fill, stroke, stroke style, opacity and fill rule as a
' form (ASSETS/UI/fill-stroke.html), a gradient's stops as numbers. The panel does the
' form's work (mouse, keys, one undo step a gesture); this gives it the values (FSP_vals$)
' and puts a changed one on every selected object, in other layers too (FSP_take%).
' The values shown are the topmost selected object's; only the ones changed are put on the
' others. FSP_form$ is the page with rows for that object's stops: another number of stops
' (FSP_key$) makes the form again.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST FSP_KINDS = "NONE FLAT LINEAR RADIAL CONICAL PATTERN BRUSH" ' the KIND list
CONST FSP_PATTERN = 5, FSP_BRUSH = 6

TYPE FSP_OBJ
    obj AS LONG      ' the object whose values show (its index; 0 = nothing selected)
    seen AS STRING   ' VECX_SRC + the selection FSP_VAL was made for
    label AS STRING  ' the undo step's name for what is being changed
    tabNow AS STRING ' the tab, kept when the form is made again
END TYPE
DIM SHARED FSP AS FSP_OBJ
DIM SHARED FSP_VAL AS STRING   ' ... NAME=value lines
DIM SHARED FSP_OTHER AS STRING ' the other layers a change went to: MKL$(id) + MKL$(len) + their state before, each
