''
' DRAW - TOOLS/VECTOR-CUT.BI
' =============================================================================
' The marquees and lassos on a vector layer (VMC_). VECT > DRAWING MODE:
'   MERGE    a selection stays marching ants; the first drag inside it (also with the Move tool),
'            nudge, Delete, Cut or Copy cuts every object under it in two along the selection's
'            outline - curves stay curves (TOOLS/VECTOR-BOOL) -, and what is inside is then the
'            selected objects. The cut and what follows are one undo step.
'   OBJECT   a selection picks the objects it touches (Shift / Alt / both as always) and is gone.
' STROKE CUT EDGES: a filled object's stroke runs along the cut too; off: each half keeps only the
' stroke it had, as a line grouped with its fill. The right button drags with that turned round. An
' object without a fill is cut as a line. Objects all inside are taken whole, unchanged.
' SELECTION SCOPE: the current layer, every vector layer, or the pixel layers' selected pixels too.
' QA: vector-cut.sh.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DECLARE LIBRARY "../native/vector_trace"
    FUNCTION vt_outline& (BYVAL src AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL least AS LONG)
    SUB vt_text (t AS STRING)
END DECLARE

CONST VMC_MOVE = 1, VMC_DELETE = 2, VMC_KEEP = 3 ' VMC_run%: what happens to the inside pieces

TYPE VMC_OBJ
    mode AS INTEGER   ' 0 nothing, 1 pressed in the selection, 2 dragging the pieces, 3 an object that is selected is dragged, 4 waiting for the button to go up
    btn AS INTEGER    ' 1 / 2
    bare AS INTEGER   ' the cut edges get no stroke (this cut)
    clip AS INTEGER ' 1 = what VMC_run deletes goes to the clipboard first (Ctrl+X)
    px AS DOUBLE
    py AS DOUBLE
    rx AS INTEGER
    ry AS INTEGER
END TYPE
DIM SHARED VMC AS VMC_OBJ
DIM SHARED VMC_NEW AS STRING   ' the outline of the selection being finished (exact: curves)
DIM SHARED VMC_P AS STRING     ' the whole selection's exact outline ...
DIM SHARED VMC_SIG AS STRING   ' ... true while its pixels' outline is this
DIM SHARED VMC_CUT AS STRING   ' the outline that is cut with
