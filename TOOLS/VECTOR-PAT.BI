''
' DRAW - TOOLS/VECTOR-PAT.BI
' =============================================================================
' Vector layers: a pattern as paint (VPT_, pure): a small picture laid in tiles, the fill (or
' stroke) of an object whose fk / sk is VEC_P_PAT. In its fg / sg as text,
'   "P a b c d e f|<the tile as a PNG, base64>"
' a - f: where the tile's pixels lie on the picture (1 0 0 1 0 0 = a tile pixel is a picture
' pixel, the first tile at the top left, so neighbours with one pattern join). In SVG it is a
' <pattern> with an <image> in it, which other programs show too.
' The custom brush as paint (FILL AND STROKE's BRUSH) is a pattern with a mark before the "|":
' " B0" in tiles, " B1 gap face" (a stroke) laid along the line - gap pixels between two, face 0
' turned with the line, 1 upright -, one on every corner and end. Along the line only the
' matrix's scale, turn and flips count, and an object's own transform leaves them as they are.
' Unit test: QA/unit/vector-unit.bas.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST VPT_MAX = 1024  ' a tile's widest / highest
CONST VPT_KEEP = 8    ' tiles kept read
DIM SHARED VPT_M AS VEC_MATRIX           ' the pattern being worked on (VPT_get)
DIM SHARED VPT_W AS LONG, VPT_H AS LONG  ' ... its tile's size
DIM SHARED VPT_PX AS STRING              ' ... and pixels, 4 bytes each
DIM SHARED VPT_CK(1 TO VPT_KEEP) AS STRING, VPT_CP(1 TO VPT_KEEP) AS STRING ' read before: base64, MKL$(w) + MKL$(h) + pixels
DIM SHARED VPT_GAP AS DOUBLE, VPT_FACE AS INTEGER ' ... along the line (VPT_along%)
DIM SHARED VPT_CN AS INTEGER             ' the one replaced last
