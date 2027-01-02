$INCLUDEONCE
' =============================================================================
' TOOLS/WALK-VIDEO.BI - a walkthrough into a video file (WLV_): .mp4 / .webm / .gif through the user's
' ffmpeg, .mp4 through the encoder Windows and macOS have themselves, PNG frames by DRAW alone.
' GUI/WALK-WINDOW loads the recording and makes its pictures (WLW_compose%) by the plan (TOOLS/WALK-EDIT's
' WLV_plan: the still time taken out, the bubbles' pauses in); this hands them over, a batch a pass
' (WLV_step), so the window stays alive. It writes NAME.part.EXT and renames it at the end:
' a video that was there before is only replaced by a finished one.
' =============================================================================
DECLARE LIBRARY "../native/video_os"
    FUNCTION vdo_has_os&
    FUNCTION vdo_open_ffmpeg& (args AS STRING, logTo AS STRING, BYVAL w AS LONG, BYVAL h AS LONG)
    FUNCTION vdo_open_os& (path AS STRING, logTo AS STRING, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL fps AS LONG, BYVAL rate AS LONG, wav AS STRING)
    FUNCTION vdo_wav& (path AS STRING, BYVAL mem AS _OFFSET, BYVAL bytes AS _INTEGER64, BYVAL typ AS LONG, BYVAL each AS LONG, BYVAL rate AS LONG, BYVAL ms AS LONG)
    FUNCTION vdo_frame& (BYVAL px AS _OFFSET)
    SUB vdo_finish
    FUNCTION vdo_state&
    FUNCTION vdo_said$
    SUB vdo_cancel
END DECLARE

CONST WLV_MP4 = 0 ' CFG.WALK_VIDEO_FORMAT
CONST WLV_WEBM = 1
CONST WLV_GIF = 2
CONST WLV_PNG = 3
CONST WLV_BY_FFMPEG = 1 ' WLV.how
CONST WLV_BY_OS = 2
CONST WLV_BY_DRAW = 3

TYPE WLV_OBJ
    src   AS INTEGER ' whose pictures: 0 a walkthrough's, 1 the canvas recording's (TOOLS/CANVAS-REC, CREC_video_*), 2 an IGS layer's (TOOLS/IGS-LAYER, IGSL_video_pic)
    state AS INTEGER ' 0 nothing, 1 at work, 2 done, -1 it went wrong (bad = why)
    bad   AS STRING
    how   AS INTEGER ' WLV_BY_*
    enc   AS INTEGER ' which encoder of ffmpeg's: 0 the good one, then what a build without it has
    path  AS STRING  ' the file (PNG frames: the folder), what is written until it is finished
    part  AS STRING
    fmt   AS INTEGER
    q     AS INTEGER
    w     AS LONG    ' the video's size
    h     AS LONG
    fps   AS INTEGER
    n     AS LONG    ' its pictures; the next one, the one that is in img
    k     AS LONG
    made  AS LONG
    img   AS LONG
    same  AS STRING  ' what img was made from
    copy  AS STRING  ' PNG frames: the last file, written again where nothing changed
    ended AS INTEGER ' TRUE: all of them are handed over
    snd   AS STRING  ' its sound as a .wav (vdo_wav), "" = none
    t0    AS DOUBLE
    trying AS INTEGER ' 1, 2: only WLV.n pictures from ten places, to see how large all of it will be (WLV_try%)
    whole AS LONG    ' how many all of it has
    bytes AS DOUBLE  ' PNG frames: written so far
END TYPE
DIM SHARED WLV AS WLV_OBJ
CONST WLV_TRY_N = 250
DIM SHARED WLV_TRY_WHOLE AS DOUBLE, WLV_TRY_SZ AS INTEGER ' what a whole picture costs, bytes
DIM SHARED WLV_TRIED AS STRING ' what WLV_try% found: "key=bytes seconds" a line, emptied when the window opens
DIM SHARED WLV_FOUND AS STRING ' the ffmpeg found
DIM SHARED WLV_SND_FILE AS STRING, WLV_SND_MS AS LONG ' the sound file chosen (until DRAW ends: a path is nothing for the recording's file)
