''
' DRAW - TOOLS/CANVAS-REC.BI
' =============================================================================
' Canvas recording (time-lapse). Every committed change (a new history state:
' a step, an undo, a redo - and, while a text layer is edited, each step of the
' Text tool's own undo stack, so TEXTMODE art records as it is typed: R4-39,
' Rick 2026-12-08) adds a frame: the rect of the flattened picture that
' changed since the frame before, deflated. Frame 1 is the whole picture as the
' recording started; a canvas size change is a whole-picture frame too. The
' frames replay in order onto one image, so frame N is the picture after N.
'
' On by default (CFG.CANVAS_RECORDING); the REC badge in the status bar pauses /
' resumes it for the document. Saved inside the .draw in its own PNG chunk
' "drRc" (an older DRAW skips it). Over CFG.CANVAS_RECORDING_MB the oldest
' frames are merged in pairs (thinned), never dropped from the end.
' View > Canvas Recording... plays / scrubs it and exports APNG or a PNG
' sequence. PLANS/HISTORY-ACTIONS-PALETTES.md section 3.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST CREC_CHUNK_VERSION = 1
CONST CREC_MAX_FRAMES    = 30000 ' INTEGER slider range in the viewer; thinned past it
CONST CREC_SETTLE        = 0.15  ' seconds a new state waits before it is captured (off the stroke's frame)
CONST CREC_FPS_DEFAULT   = 10    ' the viewer's playback / export rate (as --recording-fps)
CONST CREC_OPEN_LABEL    = "OPEN AFTER EXPORT" ' the viewer's checkbox (CFG.CANVAS_RECORDING_OPEN_EXPORT)
CONST CREC_FPS_MAX       = 240   ' the most the viewer's FPS field takes (a GIF still tops out at 50)
CONST CREC_LOOP_LABEL    = "LOOP" ' the viewer's LOOP [n] TIMES | FOREVER row (APNG + GIF exports)
CONST CREC_LOOP_MAX      = 999   ' the most plays its TIMES field takes
CONST CREC_LOOP_DEFAULT  = 3     ' its count by default (a middle-click on the field)
CONST CREC_LOOP_HOLD     = 2     ' seconds the last frame shows before a loop starts again (as the exports)

CONST CREC_ACT_VIEW   = 2710 ' View > Canvas Recording...
CONST CREC_ACT_PAUSE  = 2711 ' Pause / Resume Recording (the status bar REC badge)
CONST CREC_ACT_DELETE = 2712 ' Delete Recording...
CONST CREC_ACT_TOGGLE = 2713 ' Canvas Recording on / off (the setting)
CONST CREC_ACT_RESTART = 2714 ' Restart Canvas Recording Here... (frame 1 = the picture now; asks)

TYPE CREC_OBJ
    n        AS LONG    ' frames
    bytes    AS LONG    ' deflated bytes held (the frames' data)
    paused   AS INTEGER ' this document's recording is paused (saved with it)
    last     AS LONG    ' image: the picture after the last frame (= every frame replayed)
    pending  AS INTEGER ' a new state waits to be captured
    pendingT AS DOUBLE  ' TIMER when it was seen
    thinned  AS LONG    ' frames merged away by the size cap (saved: the viewer says so)
    omit     AS INTEGER ' the next save leaves the recording out (Save As asked)
    prevCur  AS INTEGER ' HISTORY.current at the last capture (UNDO / REDO labels)
    prevCnt  AS INTEGER ' HISTORY.count at the last capture
    prevTxt  AS LONG    ' TEXT_UNDO_SEQ at the last capture (a text edit: TEXTMODE / TEXT)
    prevRen  AS LONG    ' CLAY_RENDERS at the last capture (a code layer drew itself: CODE LAYER)
    capMs    AS LONG    ' the last capture took (ms; QA dump CRECT)
    flatMs   AS LONG    ' ... of it the flatten
    diffMs   AS LONG    ' ... of it the compare
END TYPE
DIM SHARED CREC AS CREC_OBJ
DIM SHARED CREC_SEEN AS STRING ' the history state last seen (HISTP_watch's key)

' Per frame (1..CREC.n): the canvas size, the changed rect, its deflated BGRA
' rows (w * h * 4 raw bytes) and the step's name.
DIM SHARED CREC_CW(1 TO 1) AS LONG, CREC_CH(1 TO 1) AS LONG
DIM SHARED CREC_FX(1 TO 1) AS LONG, CREC_FY(1 TO 1) AS LONG
DIM SHARED CREC_FW(1 TO 1) AS LONG, CREC_FH(1 TO 1) AS LONG
DIM SHARED CREC_FD(1 TO 1) AS STRING, CREC_LB(1 TO 1) AS STRING
DIM SHARED CREC_ROOMS AS LONG ' the arrays' size
DIM SHARED CREC_IN AS LONG, CREC_OUT AS LONG ' the part that is played and exported (the viewer's trim markers): its first and last frame, 0 = the recording's own
DIM SHARED CREC_GIF_INFO AS STRING ' the last GIF export's colours ("40 colours", "256 colours (adaptive)")

' The video (WLV_ makes it, WLV.src): its pictures come from here
DIM SHARED CREC_VID_IMG AS LONG, CREC_VID_CK AS LONG ' the picture after frame CREC_VID_F; the checkers under it
DIM SHARED CREC_VID_F AS LONG, CREC_VID_SC AS INTEGER, CREC_VID_DUP AS INTEGER ' ... times as large, each shown so often
DIM SHARED CREC_VID_A AS LONG, CREC_VID_B AS LONG
CONST CREC_VID_MAX = 16384 ' H.264 has no larger picture
CONST CREC_TRIM_FLAG = 8   ' the trim markers' size (form px)

' Status bar badge bounds (click = pause / resume); X2 < X1 = none drawn
DIM SHARED CREC_BADGE_X1 AS INTEGER, CREC_BADGE_X2 AS INTEGER

CREC_ROOMS = 1
