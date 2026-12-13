''
' DRAW - TOOLS/TAKE.BI
' =============================================================================
' RECORD TAKE (PLANS/ANSIMATION.md part 3): while on, every change to a
' TEXTMODE layer's cells is logged with its time and the cursor - typing,
' deletes, blocks, stamps, fills, colour changes, undo / redo (an undo is just
' more changes) - so the edits themselves play back as an ansimation (EXPORT
' TAKE..., TAKE TO FRAMES...).
'
' No hook in each tool: TAKE_tick (the main loop, each pass) compares the
' layer's cells with the take's shadow copy - whole rows first - and logs what
' changed as one event. The take lives with the grid (TOOLS/TEXTMODE.BI TAKE_*;
' TM_take_clear when the text slot is made / freed and on a document load -
' never in TM_on / TM_off, which an undo goes through); the pure parts are in
' TOOLS/ANSIMATE (ANSM_cells_diff$, ANSM_take_apply&, ANSM_take_pack$ /
' _unpack&). RECORD again after a stop goes on with the same take (the time
' stopped does not count); DELETE TAKE starts over. Saved in the .draw: a TK01
' block after the layer's TM02 grid (TAKE_serialize$ / TAKE_deserialize).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST TAKE_ACT_REC    = 2911 ' RECORD TAKE on / off (the TEXTMODE layer in front; the status bar TAKE badge)
CONST TAKE_ACT_DELETE = 2912 ' DELETE TAKE
CONST TAKE_ACT_EXPORT = 2913 ' EXPORT TAKE... (AN-17)
CONST TAKE_ACT_FRAMES = 2914 ' TAKE TO FRAMES... (AN-18)

DIM SHARED TAKE_ANY AS INTEGER ' a layer is recording (TAKE_tick's quick way out)
DIM SHARED TAKE_BADGE_X1 AS INTEGER, TAKE_BADGE_X2 AS INTEGER ' the status bar badge (click = RECORD on / off); X2 < X1 = none drawn

' EXPORT TAKE (AN-17): TAKEX_ glue, the dialog TAKED_ in GUI/ANSIMATION
CONST TAKEX_MEM_MAX = 67108864 ' the frames' cells at most (64 MB: 8000+ frames of 80 x 25)
DIM SHARED TAKEX_BATCH_SLOT AS INTEGER ' (--export-take: the slot TAKEX_batch% exported, for its note)
DIM SHARED TAKED_FROM AS LONG, TAKED_TO AS LONG ' TRIM: ms from the take's start (TO 0 = its end)
CONST TAKED_STEP_MS = 1000 ' a TRIM click moves a second
DIM SHARED TAKED_IS_OPEN AS INTEGER
DIM SHARED TAKED_LAST_RESULT AS INTEGER
DIM SHARED TAKED_H AS INTEGER
DIM SHARED TAKED_SUM(1 TO 5) AS STRING

' TAKE TO FRAMES (AN-18): TAKEF_ glue + dialog (GUI/ANSIMATION); the choice
' lasts the session
DIM SHARED TAKEF_BYPAUSE AS INTEGER ' TRUE: a frame at each pause, else every TAKEF_EVERY changes
DIM SHARED TAKEF_PAUSE AS SINGLE    ' a pause, seconds
DIM SHARED TAKEF_EVERY AS LONG      ' changes a frame
DIM SHARED TAKEF_FPS AS INTEGER     ' the new document's FPS
DIM SHARED TAKEF_IS_OPEN AS INTEGER
DIM SHARED TAKEF_LAST_RESULT AS INTEGER
DIM SHARED TAKEF_H AS INTEGER
DIM SHARED TAKEF_SUM(1 TO 3) AS STRING
TAKEF_BYPAUSE = TRUE: TAKEF_PAUSE = 1: TAKEF_EVERY = 10: TAKEF_FPS = 4
