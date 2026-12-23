''
' DRAW - TOOLS/VECTOR-CONVERT.BI
' =============================================================================
' Vector layers to the other kinds (VECC_; PLANS/VECTOR-LAYERS.md, Converting): VECT >
' CONVERT > RASTERIZE TO TEXTMODE LAYER - a new TEXTMODE layer above it, a cell for a cell's
' worth of the picture: how much of it is covered picks the character of the gradient ramp
' (or a half block), its colours the FG and BG. (To pixels: CLAY_rasterize.)
' QA: vector-convert.sh.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST VECC_ACT_TEXTMODE = 3596
