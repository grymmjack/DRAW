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

' ANIM > IMPORT ANSIMATION...'s dialog (ANSID_dialog%): CUT AT, BAUD, FPS and
' what the import makes, decoded for real when an option changes.
DIM SHARED ANSID_PAUSE AS INTEGER   ' TRUE: cut at the stream's pauses, else every tick
DIM SHARED ANSID_BAUD AS LONG       ' the modem's speed (bytes are time)
DIM SHARED ANSID_FPS AS INTEGER     ' ticks a second
DIM SHARED ANSID_IS_OPEN AS INTEGER
DIM SHARED ANSID_LAST_RESULT AS INTEGER
DIM SHARED ANSID_H AS INTEGER
DIM SHARED ANSID_SUM(1 TO 3) AS STRING

' ANIM > TRANSITION TO FRAMES (TEXTMODE)...'s dialog (TRFD_dialog%): STYLE,
' TOWARD, STEPS, SHOW (OPEN / CLOSE / BOTH), HOLD, FPS and what it makes - loaded
' (TRFX_frames$) when an option changes. The TRANSITION rows (TRFD_fx_rows) are
' EXPORT ANSIMATION's BETWEEN rows too.
DIM SHARED TRFD_IS_OPEN AS INTEGER
DIM SHARED TRFD_LAST_RESULT AS INTEGER
DIM SHARED TRFD_H AS INTEGER
DIM SHARED TRFD_SUM(1 TO 3) AS STRING
