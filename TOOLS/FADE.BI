$INCLUDEONCE
' =============================================================================
' TOOLS/FADE.BI - a picture layer's transparency gradient (FAD_; the Transparency tool of
' TOOLS/VECTOR-GRAD on a layer of pixels). The layer's own pixels are the faded ones, so every
' other part of DRAW sees them as they are; beside them this keeps the picture without the fade
' and the gradient, which is what makes the handles live. Pixels painted since (FAD_sync) go
' into that picture and fade with the rest from the next change of the gradient; a layer that
' was moved takes the gradient along; one that became another picture (flipped, scaled, filled)
' keeps its pixels and loses the handles.
' Saved in the .draw's "drFd" chunk; undo: HISTORY_KIND_FADE (state before + after).
' QA: FADE dump line, transparency-tool.sh. Native part: vg_fade_* in native/vector_geom.h.
' =============================================================================

DECLARE LIBRARY "../native/vector_geom"
    SUB vg_fade_mul (BYVAL src AS _OFFSET, BYVAL dst AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    FUNCTION vg_fade_diff& (BYVAL src AS _OFFSET, BYVAL cur AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB vg_fade_take (BYVAL src AS _OFFSET, BYVAL cur AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    FUNCTION vg_fade_shift& (BYVAL src AS _OFFSET, BYVAL cur AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    FUNCTION vg_fade_dx& ()
    FUNCTION vg_fade_dy& ()
END DECLARE

CONST FAD_MAX = 256
TYPE FAD_ITEM
    id  AS LONG ' the layer's history id (0 = free)
    img AS LONG ' the picture without the fade, as big as the layer's buffer
    ax  AS LONG ' the buffer's apron
    ay  AS LONG
    cw  AS LONG ' the canvas it is for
    ch  AS LONG
END TYPE
DIM SHARED FAD(1 TO FAD_MAX) AS FAD_ITEM
DIM SHARED FAD_G(1 TO FAD_MAX) AS STRING ' the gradient; its alphas count
DIM SHARED FAD_BEFORE AS STRING ' the layer's state when the change began
DIM SHARED FAD_SEEN AS STRING '   the layer and undo step looked at last
DIM SHARED FAD_SLOW AS INTEGER '  the layer is too big to redraw while dragging
