''
' DRAW - TOOLS/ANSIMATE-IO.BI
' =============================================================================
' ANIM > EXPORT > ANSIMATION... (ANIM_ACT_EXPORT_ANSI, PLANS/ANSIMATION.md part
' 2): the document's frames - each one the visible TEXTMODE layers stacked
' (part 1's composite) inside that frame's cell - handed to the encoder
' (TOOLS/ANSIMATE, pure) and written as .ans (+ SAUCE), .cast or .bas. The
' dialog: GUI/ANSIMATION (ANSMD_).
' =============================================================================
$INCLUDEONCE

DIM SHARED ANSMX_NOTE AS STRING  ' which layers the frames are made of (TM_EXPORT_NOTE)
DIM SHARED ANSMX_INFO AS STRING  ' the last export's summary (status line, log)
