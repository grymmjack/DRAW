''
' DRAW - CORE/PIXEL-SHAPE.BI
'
' Pixel shape: how wide and how tall one pixel of the picture is on the screen it is for (15:32 on a
' C=128's 640 x 200, 1:1 on a PC). The document has one (PXS_W : PXS_H): a NEW IMAGE preset's
' PIXEL_SHAPE=, an opened machine file's, kept in the .draw (the "drSy" chunk's PIXEL_SHAPE line).
' EXPORT's CORRECT PIXEL SHAPE compares it with the machine's (PXS_size). Not to be mixed up with
' NEW IMAGE's PIXEL 2X1, which is a brush and a grid.
'
' The math is pure (QA/unit/pixel-shape-unit.bas).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST PXS_MAX = 64          ' the biggest number in a shape
CONST PXS_KEY = "PIXEL_SHAPE"
CONST PXS_VIEW_KEY = "PIXEL_VIEW" ' 1 = saved while it was shown in its shape, 0 = switched to square (PXV_DOC%); none = the user's setting

DIM SHARED PXS_W AS INTEGER, PXS_H AS INTEGER ' the document's
PXS_W = 1: PXS_H = 1
