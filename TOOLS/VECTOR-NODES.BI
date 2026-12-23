''
' DRAW - TOOLS/VECTOR-NODES.BI
' =============================================================================
' Editing the nodes of a path, pure (VEC_, on VEC_ND() - TOOLS/VECTOR; PLANS/VECTOR-LAYERS.md):
' move with the handles, handles tied by the node's type, insert, delete with a refit, break,
' join, segments to lines / curves, bending a segment, the nearest segment. The selected nodes
' are the ones with .sel. DRAW's side: TOOLS/VECTOR-DIRECT (VECD_). Unit test:
' QA/unit/vector-unit.bas.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST VEC_H_IN = 1, VEC_H_OUT = 2 ' a node's handles
CONST VEC_H_CORNER = 3 ' the corner's own (its radius)
' The points a curve is fitted to (VEC_fit1)
REDIM SHARED VEC_FX(1 TO 64) AS DOUBLE, VEC_FY(1 TO 64) AS DOUBLE, VEC_FT(1 TO 64) AS DOUBLE
DIM SHARED VEC_FN AS LONG
