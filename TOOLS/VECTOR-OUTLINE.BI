''
' DRAW - TOOLS/VECTOR-OUTLINE.BI
' =============================================================================
' Vector layers: strokes as shapes (VOL_). native/vector_offset.h makes the outline of what a
' line covers, few curves, no overlaps.
'   OUTLINE STROKE (VECT > PATH): a stroke becomes an object of its own, filled with what it was
'   painted with; an object with a fill keeps it underneath, the two grouped.
'   the Eraser tool: its stroke (TOOLS/VECTOR-BRUSH collects it, the brush's size and shape) is
'   cut out of the objects under it. The pixels go while it is drawn, the objects at the lift,
'   one undo step. What falls apart is objects of its own. A line without a fill is cut; where
'   the eraser only takes a part of its width it becomes a shape first.
' QA: vector-eraser.sh; DEV/vector/unit.cpp, DEV/vector/offset-fuzz.cpp.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DECLARE LIBRARY "../native/vector_offset"
    FUNCTION vo_stroke& (d AS STRING, BYVAL n AS LONG, BYVAL w AS DOUBLE, BYVAL cap AS LONG, BYVAL join AS LONG, BYVAL ml AS DOUBLE, dash AS STRING, BYVAL dn AS LONG, BYVAL dof AS DOUBLE)
    SUB vo_text (t AS STRING)
END DECLARE

REDIM SHARED VOL_KEEP(1 TO 1) AS VEC_OBJ, VOL_KEEPN AS LONG ' the model as it was before VOL_flat
CONST VOL_ACT_STROKE = 3610 ' VECT > PATH > OUTLINE STROKE
