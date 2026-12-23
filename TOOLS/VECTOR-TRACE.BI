''
' DRAW - TOOLS/VECTOR-TRACE.BI
' =============================================================================
' Pixels to vectors (VTR_; PLANS/VECTOR-LAYERS.md, Tracing), a new vector layer above the source:
'   TRACE PIXELS EXACTLY: every area of one color along its pixels' edges, a group a color -
'   the layer drawn again is the same pixels. A marquee selection limits it.
'   TEXTMODE TO RECTANGLES: a TEXTMODE layer's full cells, blanks, blocks and lines as
'   rectangles, a run of the same one rectangle; other characters as paths. A group a row.
' The areas come from native/vector_trace.h; smooth outlines from native/vector_smooth.h,
' pixel art as smooth shapes from native/vector_pixelart.h (the TRACE BITMAP dialog, GUI/TRACE-BITMAP). QA: vector-trace.sh; DEV/vector/unit.cpp.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DECLARE LIBRARY "../native/vector_trace"
    FUNCTION vt_split& (BYVAL src AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL apart AS LONG)
    FUNCTION vt_color~& (BYVAL i AS LONG)
    FUNCTION vt_color_no& (BYVAL i AS LONG)
    FUNCTION vt_color_d& (BYVAL i AS LONG)
    FUNCTION vt_cells& (BYVAL src AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL cw AS LONG, BYVAL ch AS LONG)
    FUNCTION vt_cell& (BYVAL i AS LONG, BYVAL k AS LONG)
END DECLARE
DECLARE LIBRARY "../native/vector_pixelart"
    FUNCTION vp_trace& (BYVAL src AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL sharp AS LONG)
    FUNCTION vp_color~& (BYVAL i AS LONG)
    FUNCTION vp_color_no& (BYVAL i AS LONG)
    FUNCTION vp_d& (BYVAL i AS LONG)
    SUB vp_text (BYVAL i AS LONG, dst AS STRING)
END DECLARE
DECLARE LIBRARY "../native/vector_smooth"
    SUB vs_options (BYVAL speck AS DOUBLE, BYVAL round1 AS DOUBLE, BYVAL tol AS DOUBLE, BYVAL touch AS LONG)
    FUNCTION vs_light& (BYVAL src AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    FUNCTION vs_mask& (BYVAL src AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL light AS DOUBLE, BYVAL inv AS LONG)
    FUNCTION vs_colors& (BYVAL src AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL n AS LONG, BYVAL stack AS LONG)
    FUNCTION vs_color~& (BYVAL i AS LONG)
    FUNCTION vs_nodes& (BYVAL i AS LONG)
    FUNCTION vs_d& (BYVAL i AS LONG)
    SUB vs_text (BYVAL i AS LONG, dst AS STRING)
END DECLARE

CONST VTR_ACT_PIXELS = 3612 ' VECT > CONVERT > TRACE PIXELS EXACTLY
CONST VTR_ACT_CELLS = 3613 '  VECT > CONVERT > TEXTMODE TO RECTANGLES
CONST VTR_MANY = 4000 '       more areas than this: a path a color instead
CONST VTR_MANY_COLORS = 4096

DIM SHARED VTR_OX AS LONG, VTR_OY AS LONG ' VTR_source&: the picture's first pixel on the canvas
