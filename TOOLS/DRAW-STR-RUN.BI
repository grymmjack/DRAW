''
' DRAW - TOOLS/DRAW-STR-RUN.BI
' =============================================================================
' DRAW STRING layers, DRAW's side (DSTRX_; PLANS/DRAW-STRING.md): a code layer of the
' kind CLAY_KIND_DRAW drawn in DRAW's own process by QB64-PE's DRAW. The string and
' its inputs are its LAYER PROPERTIES form's values (form DRAWSTRING, made here);
' TOOLS/DRAW-STR (pure) checks the string and makes what DRAW gets.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST DSTRX_ACT_NEW = 2951 ' Layer > NEW DRAW STRING LAYER
CONST DSTRX_FORM = "DRAWSTRING"
CONST DSTRX_STAR = "TA72 R40 TA288 R40 TA144 R40 TA0 R40 TA216 R40" ' a new layer's string: an upright star (one point at the top), from its bottom-left point

' The variables the string's VARPTR$ marks point at (TOOLS/DRAW-STR's slots): VARPTR$
' takes a plain variable, so one of each
DIM SHARED DSTRX_N1 AS DOUBLE, DSTRX_N2 AS DOUBLE, DSTRX_N3 AS DOUBLE, DSTRX_N4 AS DOUBLE, DSTRX_N5 AS DOUBLE, DSTRX_N6 AS DOUBLE, DSTRX_N7 AS DOUBLE, DSTRX_N8 AS DOUBLE, DSTRX_N9 AS DOUBLE, DSTRX_N10 AS DOUBLE, DSTRX_N11 AS DOUBLE, DSTRX_N12 AS DOUBLE, DSTRX_N13 AS DOUBLE, DSTRX_N14 AS DOUBLE, DSTRX_N15 AS DOUBLE, DSTRX_N16 AS DOUBLE, DSTRX_N17 AS DOUBLE, DSTRX_N18 AS DOUBLE, DSTRX_N19 AS DOUBLE, DSTRX_N20 AS DOUBLE, DSTRX_N21 AS DOUBLE, DSTRX_N22 AS DOUBLE, DSTRX_N23 AS DOUBLE, DSTRX_N24 AS DOUBLE
DIM SHARED DSTRX_S1 AS STRING, DSTRX_S2 AS STRING, DSTRX_S3 AS STRING, DSTRX_S4 AS STRING, DSTRX_S5 AS STRING, DSTRX_S6 AS STRING, DSTRX_S7 AS STRING, DSTRX_S8 AS STRING

DIM SHARED DSTRX_CLI_SRC AS STRING ' --draw-string: each a layer (CHR$(0) after each)
DIM SHARED DSTRX_CLI_SET AS STRING ' --draw-string-set KEY=VALUE: their values (LF after each)
' The Move tool dragging a DRAW STRING layer (DSTRX_move_hold / DSTRX_move_end)
DIM SHARED DSTRX_MV_ON AS INTEGER, DSTRX_MV_ID AS LONG, DSTRX_MV_MX AS LONG, DSTRX_MV_MY AS LONG
DIM SHARED DSTRX_MV_X0 AS DOUBLE, DSTRX_MV_Y0 AS DOUBLE, DSTRX_MV_BEFORE AS STRING
' The step-through (GUI/DRAW-STR-PANEL): layer DSTRX_STEP_ID (historyId, 0 = none) draws its
' first DSTRX_STEP_H steps solid over the whole drawing ghosted; DSTRX_render leaves the pen
' there (the turtle) and the step count.
CONST DSTRX_GHOST = 56 ' alpha of what is not drawn yet
DIM SHARED DSTRX_STEP_ID AS LONG, DSTRX_STEP_H AS LONG, DSTRX_STEP_N AS LONG
DIM SHARED DSTRX_PEN_X AS SINGLE, DSTRX_PEN_Y AS SINGLE ' canvas px (POINT(2) / (3) after those steps)
DIM SHARED DSTRX_PEN_TA AS DOUBLE, DSTRX_PEN_S AS DOUBLE, DSTRX_PEN_C AS DOUBLE ' angle, scale, colour (as drawn)
DIM SHARED DSTRX_PAL_SEEN AS STRING ' the palette PALETTE-mode layers last drew with (CLAY_schedule)
