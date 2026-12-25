$INCLUDEONCE
' =============================================================================
' GUI/ANSIMATION.BI - the five windows about frames of characters (GUI/ANSIMATION.BM, on
' GUI/ART-WINDOW): ANSMD_ EXPORT ANSIMATION, ANSID_ IMPORT ANSIMATION, TAKED_ EXPORT TAKE,
' TAKEF_ TAKE TO FRAMES, TRFD_ TRANSITION TO FRAMES. Each loads its frames for real when an
' option changes; ANSP_ plays them at the left. QA: <dump>.artw (ARTW_dump).
' =============================================================================

CONST ANSMD_W = 720
CONST ANSP_BAUD_IDS = "BAUD_0|BAUD_2400|BAUD_9600|BAUD_14400|BAUD_28800|BAUD_57600|BAUD_115200"
CONST ANSP_FMT_IDS = "FMT_ANS|FMT_CAST|FMT_BAS|BAUD_0|BAUD_2400|BAUD_9600|BAUD_14400|BAUD_28800|BAUD_57600|BAUD_115200|HIDEC|LOOPS"
CONST ANSP_WAY_IDS = "WAY_RIGHT|WAY_LEFT|WAY_DOWN|WAY_UP|WAY_OUT|WAY_IN"

TYPE ANSP_OBJ
    slot  AS INTEGER ' the layer whose font and colors the frames have
    snap  AS INTEGER ' TRUE: the decoder's screens (ANS_SNAP), else ANSM_F
    n     AS LONG    ' frames
    k     AS LONG    ' the one that shows
    img   AS LONG    ' ... as a picture
    strip AS LONG    ' the strip's picture: first = its first frame, per = how many, tw = how wide each
    first AS LONG
    per   AS INTEGER
    tw    AS INTEGER
    sw    AS INTEGER ' the width it was drawn at
END TYPE
DIM SHARED ANSP AS ANSP_OBJ
REDIM SHARED ANSP_AT(1 TO 1) AS DOUBLE ' frame i starts at (ms)

DIM SHARED ANSMD_SUM(1 TO 4) AS STRING ' the summary lines (measured when an option changes)
DIM SHARED ANSMD_TAG AS INTEGER        ' the selected tag (2+ frames) FRAMES > TAG exports, 0 = none
DIM SHARED ANSID_PAUSE AS INTEGER      ' IMPORT: TRUE = cut at the stream's pauses, else every tick
DIM SHARED ANSID_BAUD AS LONG          ' the modem's speed (bytes are time)
DIM SHARED ANSID_FPS AS INTEGER        ' ticks a second
