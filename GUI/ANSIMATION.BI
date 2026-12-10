''
' DRAW - GUI/ANSIMATION.BI
' =============================================================================
' ANIM > EXPORT > ANSIMATION...'s dialog (GUI/ANSIMATION.BM, ANSMD_): format,
' baud, cursor, loop, and what it will write (frames, bytes, play time,
' frames that run long), measured with the real encoder. Its controls are the
' Export Layers dialog's (EXPL_*), as EDIT SAUCE's.
' =============================================================================
$INCLUDEONCE

CONST ANSMD_W = 600
DIM SHARED ANSMD_IS_OPEN AS INTEGER     ' TRUE while it is up
DIM SHARED ANSMD_LAST_RESULT AS INTEGER ' 1 = the last one was EXPORTed (QA)
DIM SHARED ANSMD_H AS INTEGER           ' its height (from the layout)
DIM SHARED ANSMD_SUM(1 TO 4) AS STRING  ' the summary lines (measured when an option changes)
DIM SHARED ANSMD_TAG AS INTEGER         ' the selected tag (2+ frames) FRAMES > TAG exports, 0 = none
