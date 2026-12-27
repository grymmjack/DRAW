''
' DRAW - OUTPUT/SHARP.BI
' =============================================================================
' The canvas at the window's own pixels (OUTPUT/SHARP.BM, PLANS/SHARP-ZOOM.md).
'
$INCLUDEONCE

DIM SHARED SHZ_ON AS INTEGER ' TRUE from SHZ_begin to SHZ_end: RENDER_layers hands its picture over
CONST SHZ_ACT_ACTUAL = 4011 ' View > ACTUAL PIXELS (GUI/COMMAND.BM; free 4011-8000 checked 2026-12-27)
