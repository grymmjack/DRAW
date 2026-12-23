''
' DRAW - TOOLS/VECTOR-RUN.BI
' =============================================================================
' Vector layers, DRAW's side (VECX_; PLANS/VECTOR-LAYERS.md): a code layer of the kind
' CLAY_KIND_VECTOR whose source is one line of SVG (CLAY_VALS: "SVG=<svg ...>"). The
' core (TOOLS/VECTOR, VEC_) holds one layer's objects at a time (VECX_use%).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' Actions 3500 - 3699 (VECX_action; checked free 2026-12-22)
CONST VECX_ACT_FIRST = 3500, VECX_ACT_LAST = 3699
CONST VECX_ACT_NEW = 3500    ' Layer > NEW VECTOR LAYER
CONST VECX_ACT_FROM_SVG = 3501 ' Layer > NEW VECTOR LAYER FROM SVG...
CONST VECX_ACT_RASTERIZE = 3502 ' VECT > CONVERT > RASTERIZE TO PIXEL LAYER

' The layer whose objects are in VEC_O (historyId; 0 = none), and the text they are
DIM SHARED VECX_ID AS LONG, VECX_SRC AS STRING
DIM SHARED VECX_ENTER AS LONG ' the group that is entered (its object id; 0 = the top level)
' A change being made with the mouse: the layer's undo state from before it ("" = none)
DIM SHARED VECX_BEFORE AS STRING
DIM SHARED VECX_CLI_SVG AS STRING ' --vector-svg FILE (repeatable): each + CHR$(0)
DIM SHARED VECX_INFO AS STRING, VECX_ERR AS STRING ' what the last file action did / why not
