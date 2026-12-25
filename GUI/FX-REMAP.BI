$INCLUDEONCE
' =============================================================================
' GUI/FX-REMAP.BI - REMAP TO PALETTE's own controls in the effect window (RMP_; mockup and
' answers Rick, 2026-12-25): the palette it goes to (value TO, "" = the one in use) and the
' color pairs (value PAIRS: "RRGGBB>RRGGBB,...", only the ones the user made; the others go to
' the color that looks nearest).
'
' The picture's colors are listed, the most used first, at most RMP_MAX of them; the rest go to
' the nearest. A palette color dragged onto a row, or a row and then a palette color clicked =
' a pair; a row's result dragged onto another swaps the two; right-click = back to the nearest.
' The row under the mouse lights up its pixels in the preview. A pair whose colors the palette or
' the picture has not got does nothing, and is kept: another palette or picture may have them.
' =============================================================================

CONST RMP_MAX = 64            ' colors listed
CONST RMP_RH = 18             ' a row (form px)
CONST RMP_W = 280             ' the two canvases' width
CONST RMP_UNDO = 50

TYPE RMP_OBJ
    n       AS INTEGER ' rows
    all     AS LONG    ' different colors in all
    px      AS LONG    ' pixels in all
    hot     AS INTEGER ' the row under the mouse (-1 = none) ...
    chip    AS INTEGER ' ... the palette color
    sel     AS INTEGER ' the row a clicked palette color goes to
    cs      AS INTEGER ' a palette color's box (form px), how many a line
    cols    AS INTEGER
    ch      AS INTEGER ' the palette's height as the form was made
    dragP   AS INTEGER ' the palette color being dragged (-1 = none) ...
    dragR   AS INTEGER ' ... from this row (-1 = the palette)
    dragOn  AS INTEGER ' ... it moved
    gx      AS INTEGER
    gy      AS INTEGER
    paint   AS INTEGER ' the canvases must be drawn again
    toKey   AS STRING  ' the palette REMAP_C() was read for (CHR$(0) = none)
    undoN   AS INTEGER
END TYPE
DIM SHARED RMP AS RMP_OBJ
DIM SHARED RMP_C(0 TO RMP_MAX - 1) AS LONG      ' a row's color, RRGGBB
DIM SHARED RMP_CNT(0 TO RMP_MAX - 1) AS LONG    ' ... pixels
DIM SHARED RMP_TO(0 TO RMP_MAX - 1) AS INTEGER  ' ... REMAP_C() index it goes to
DIM SHARED RMP_MINE(0 TO RMP_MAX - 1) AS INTEGER ' ... TRUE = the user's pair
DIM SHARED RMP_UN(1 TO RMP_UNDO) AS STRING      ' PAIRS as it was
