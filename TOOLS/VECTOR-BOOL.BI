''
' DRAW - TOOLS/VECTOR-BOOL.BI
' =============================================================================
' Booleans of vector objects (VBL_): UNION, SUBTRACT, INTERSECT, EXCLUDE, DIVIDE. The lowest
' selected object takes the result and keeps its style, the ones above are used up. The curves
' are cut exactly (native/vector_bool.h), so the result keeps few nodes. A group counts as all in
' it; a group at the bottom that is cut stays a group, each of its objects cut. An open line with
' no fill at the bottom is cut as a line. Merge drawing's cuts, the vector Eraser and Outline
' Stroke use VBL_run$ too.
' QA: vector-bool.sh; DEV/vector/unit.cpp, DEV/vector/bool-fuzz.cpp.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DECLARE LIBRARY "../native/vector_bool"
    SUB vb_shape (BYVAL which AS LONG, d AS STRING, BYVAL n AS LONG, BYVAL evenodd AS LONG)
    FUNCTION vb_do& (BYVAL op AS LONG, BYVAL apart AS LONG)
    SUB vb_text (t AS STRING)
END DECLARE

CONST VBL_ACT_UNION = 3605, VBL_ACT_SUBTRACT = 3606, VBL_ACT_INTERSECT = 3607, VBL_ACT_EXCLUDE = 3608, VBL_ACT_DIVIDE = 3609 ' VECT > PATH

' VBL_run$'s ops (native vb_do)
CONST VBL_TIDY = 0, VBL_UNION = 1, VBL_SUBTRACT = 2, VBL_INTERSECT = 3, VBL_EXCLUDE = 4, VBL_LINE_IN = 5, VBL_LINE_OUT = 6
