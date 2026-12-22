''
' DRAW - TOOLS/BAND-FILL.BI
' =============================================================================
' The Fill tool's STYLE BANDS on a picture layer (`BNDF_`, PLANS/TEXTMODE-GRADIENTS.md):
' the TEXTMODE gradient's core (TOOLS/TM-GRAD) with colours for steps. Press where it
' starts, drag to where it ends; the pixels the fill reaches get CFG.FILL_BANDS_N flat
' bands between the stops, and the rule (stagger, Bayer, a matrix of your own) is an
' ordered dither between neighbouring bands. Shape, repeat, curve, rule and colours are
' the TEXTMODE gradient's settings (TGRXS), so a kept gradient works here too.
'
$INCLUDEONCE

CONST BNDF_MAX = 64
CONST BNDF_COARSE = 300000 ' more pixels than this: the drag shows blocks, the release every pixel

TYPE BNDF_OBJ
    drag  AS INTEGER
    moved AS INTEGER
    layer AS INTEGER
    hid   AS LONG    ' the layer's historyId (it must still be that layer)
    rev   AS INTEGER ' a right click: from the end colour
    x0    AS LONG    ' the drag, canvas pixels
    y0    AS LONG
    x1    AS LONG
    y1    AS LONG
    bx1   AS LONG    ' the flood's box
    by1   AS LONG
    bx2   AS LONG
    by2   AS LONG
    area  AS LONG    ' ...and its pixels
    mask  AS LONG    ' images: the flood, the layer before
    before AS LONG
    flags AS LONG    ' for the history
    laid  AS INTEGER ' bands laid so far (QA)
END TYPE
DIM SHARED BNDF AS BNDF_OBJ
DIM SHARED BNDF_COL(0 TO BNDF_MAX) AS _UNSIGNED LONG
