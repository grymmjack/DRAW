''
' DRAW - TOOLS/IGS-LAYER.BI
' =============================================================================
' IGS layers (IGSL_), PLANS/IGS-LAYERS.md: Instant Graphics and Sound, what Atari ST boards sent
' (Larry G. Mears' Instant Graphics!). A code layer (TOOLS/CODE-LAYER-RUN) of kind CLAY_KIND_IGS. Its
' source is the file - CLAY_VALS: "IGS=" + its resolution (0 low, 1 medium, 2 high) + every byte as it
' was read - and native/igs_script.h reads and draws it, by the ST's own rules.
'   size     320 x 200, 640 x 200 or 640 x 400. A file seldom says which: IGSL_open% guesses, the
'            panel changes it (IGSL_set_res, the document follows)
'   shown    the finished picture: the one before the file's last wipe or fade
'   played   PLAY runs the file against the clock at the modem's speed (CFG.MODEM_BAUD), STEP a
'            command at a time (IGSL.at). Only the pixels change: no undo step, and a save, an export
'            or any other command that needs the picture has the finished one (IGSL_rest)
'   export   the bytes as they are
'   asked    a file can wait for its caller (<): PLAY stops there and gives it what is typed (IGSL_key%)
'            or where the picture is clicked (IGSL_mouse); a key also ends a pause (t)
'   palette  while it plays or is stepped through the palette shows the colors of that moment, if it was the
'            picture's (IGSL_strip_*). No undo step
' The model is one for all layers: IGSL_use% puts a layer's file in it, IGSL.ran says it still is where
' the player left it.
' QA: igs-layer.sh; DEV/vector/unit.cpp. Dump: IGSL slot res bytes commands at playing starts soundms asks.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST IGSL_ACT_FIRST = 4050, IGSL_ACT_LAST = 4058
CONST IGSL_ACT_FILE = 4050   ' Layer > NEW LAYER OF KIND > NEW IGS LAYER FROM FILE...
CONST IGSL_ACT_EXPORT = 4051 ' the file
CONST IGSL_ACT_PLAY = 4052   ' play / pause
CONST IGSL_ACT_STEP = 4053   ' the next command
CONST IGSL_ACT_BACK = 4054   ' the one before
CONST IGSL_ACT_ALL = 4055    ' the finished picture
CONST IGSL_ACT_NEW = 4056    ' Layer > NEW IGS LAYER
CONST IGSL_ACT_COMPILE = 4057 ' File > EXPORT IGS PICTURE: what shows, as commands
CONST IGSL_ACT_MAKE = 4058   ' Layer > IGS LAYER FROM THE PICTURE: the same, as a layer
CONST IGSL_START = "G#I>0:s>0:" ' what a new one begins with: the ST's own colors and settings, a clear screen
CONST IGSL_SIZES = "LOW MEDIUM HIGH"
CONST IGSL_FILTER = "|*.ig|*.igs|*.ig0|*.ig1|*.ig2|*.gr1"
CONST IGSL_DONE = -1 ' IGSL.at: the finished picture

DECLARE LIBRARY "../native/igs_script"
    SUB igs_font (g8 AS STRING, g16 AS STRING)
    SUB igs_font_st (g6 AS STRING, g8 AS STRING, g16 AS STRING)
    FUNCTION igs_load& (t AS STRING, BYVAL l AS LONG, BYVAL res AS LONG)
    FUNCTION igs_commands& ()
    FUNCTION igs_res& ()
    FUNCTION igs_w& ()
    FUNCTION igs_h& ()
    SUB igs_still ()
    SUB igs_play_begin (BYVAL res AS LONG, BYVAL baud AS LONG)
    FUNCTION igs_play_to& (BYVAL t AS DOUBLE)
    FUNCTION igs_play_items& (BYVAL n AS LONG)
    FUNCTION igs_clock# ()
    FUNCTION igs_at& ()
    FUNCTION igs_color~& (BYVAL reg AS LONG)
    SUB igs_image (BYVAL dst AS _OFFSET)
    FUNCTION igs_item& (BYVAL i AS LONG, BYVAL what AS LONG)
    FUNCTION igs_words& (BYVAL i AS LONG)
    SUB igs_text (d AS STRING)
    FUNCTION igs_has& ()
    SUB igs_live ()
    FUNCTION igs_asks& ()
    FUNCTION igs_key& (BYVAL c AS LONG)
    FUNCTION igs_click& (BYVAL x AS LONG, BYVAL y AS LONG)
    FUNCTION igs_pause# (BYVAL t AS DOUBLE)
    FUNCTION igs_who& (BYVAL x AS LONG, BYVAL y AS LONG)
END DECLARE
CONST IGSL_HOLD = 2 ' an exported film shows the last picture this long (seconds)
DIM SHARED IGSL_VID_K AS LONG ' the video's last picture
DECLARE LIBRARY "../native/igs_compile"
    FUNCTION igs_compile& (BYVAL px AS _OFFSET, BYVAL res AS LONG, BYVAL hide AS LONG)
    SUB igs_compile_get (d AS STRING)
    FUNCTION igs_compile_says& (BYVAL what AS LONG)
END DECLARE
DECLARE LIBRARY "../native/igs_film"
    FUNCTION igs_gif& (BYVAL res AS LONG, BYVAL baud AS LONG, BYVAL cs AS LONG, BYVAL sx AS LONG, BYVAL sy AS LONG, BYVAL hold AS LONG)
    SUB igs_gif_get (d AS STRING)
    FUNCTION igs_gif_frames& ()
END DECLARE
DECLARE LIBRARY "../native/igs_sound"
    FUNCTION igs_track& (BYVAL res AS LONG, BYVAL baud AS LONG, BYVAL rate AS LONG)
    SUB igs_track_get (BYVAL dst AS _OFFSET, BYVAL n AS LONG)
    SUB igs_track_pcm (d AS STRING)
    SUB igs_track_free ()
END DECLARE

TYPE IGSL_OBJ
    font    AS INTEGER ' the letters are handed over
    n       AS LONG    ' the model's commands (and texts that show something): IGSL_IX(1 TO n), the item of each
    id      AS LONG    ' the layer that is played or stepped through (historyId), 0 = none: every one shows its finished picture
    at      AS LONG    ' ... how many of its commands are done, IGSL_DONE
    playing AS INTEGER
    ran     AS INTEGER ' the model's run is the player's
    clk     AS DOUBLE  ' seconds played
    was     AS DOUBLE  ' TIMER at the last look
    lasts   AS DOUBLE  ' how long the model's file plays at ...
    lastsB  AS LONG    ' ... this speed
    snd     AS LONG    ' its sound: a track from the start to the end, 0 = none made
    sndLen  AS DOUBLE  ' ... seconds
    sndB    AS LONG    ' ... at this speed
    starts  AS LONG    ' how often it was started (QA)
    asks    AS LONG    ' the file waits for its caller: 0 a key, 1 a line, 2 and more a click; -1 = no
    held    AS LONG    ' a key it got that is still down: not DRAW's either
    press   AS INTEGER ' ... and a click
    strip   AS INTEGER ' the palette is the picture's (so many colors) and follows it; negative: in the other order
END TYPE
DIM SHARED IGSL AS IGSL_OBJ
IGSL.at = IGSL_DONE: IGSL.asks = -1
DIM SHARED IGSL_PAL_END(0 TO 15) AS _UNSIGNED LONG, IGSL_PAL_NOW(0 TO 15) AS _UNSIGNED LONG ' the finished picture's, the ones the palette has now
REDIM SHARED IGSL_IX(1 TO 64) AS LONG
DIM SHARED IGSL_IN AS STRING ' the file in the model is this layer text
DIM SHARED IGSL_SND_IN AS STRING ' the file the sound was made of
DIM SHARED IGSL_ERR AS STRING
DIM SHARED IGSL_CLI AS STRING ' --igs FILE (repeatable)
