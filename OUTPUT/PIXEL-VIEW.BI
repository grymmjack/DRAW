''
' DRAW - OUTPUT/PIXEL-VIEW.BI
' =============================================================================
' View > TRUE PIXEL SHAPE (OUTPUT/PIXEL-VIEW.BM): how much wider / taller than its zoom the canvas
' is drawn. A canvas px is SCRN.zoom! * PXV_X! viewport px wide and SCRN.zoom! * PXV_Y! tall; both
' are 1 with the switch off or square pixels, and one of the two is always 1. Every canvas <->
' screen sum has them. Before OUTPUT/SCREEN.BI: SCREEN_init runs at include time.
'
$INCLUDEONCE

CONST PXV_ACT = 4012 ' View > TRUE PIXEL SHAPE (GUI/COMMAND.BM)

DIM SHARED PXV_X AS SINGLE, PXV_Y AS SINGLE
PXV_X! = 1: PXV_Y! = 1
DIM SHARED PXV_DOC AS INTEGER ' this document's own view: -1 = its shape (an old machine's file), 1 = switched to square, 0 = as CFG.TRUE_PIXEL_SHAPE% says
DIM SHARED PXV_CHECK AS INTEGER ' a document came in (PXS_set): is all of it in the view?
DIM SHARED PXV_OLDZ AS SINGLE, PXV_FITZ AS SINGLE ' the zoom before the canvas was made to fit, and that fit's
DIM SHARED PXV_BOX_X1 AS INTEGER, PXV_BOX_X2 AS INTEGER ' the status bar's PX box (X2 < X1 = none)
PXV_BOX_X2% = -1
