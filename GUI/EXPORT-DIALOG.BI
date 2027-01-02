''
' DRAW - GUI/EXPORT-DIALOG.BI
' =============================================================================
' File > EXPORT... (EXPD_, 3980): every file DRAW writes, picked the way NEW IMAGE picks a picture:
' COMMON / SYSTEMS / QB / TEXT / USER, a system's tile, a format - the converted picture beside the
' original, the places that break the machine's rules marked. PLANS/EXPORT-DIALOG.md. Manual Ch. 27.
'
' A format is a row of EXPD_F_* (EXPD_formats): how it is written -
'   RFM  TOOLS/RETRO-FMT (the machine formats: conversion, preview, verify)
'   IMG  _SAVEIMAGE of the picture (.png .jpg ...); SOURCE, FRAMES and LAYERS AS work as for RFM
'   DOC  the writer --export has for the extension (BATCH_export%); ANI the same, as --export-anim
' and its options, 'KEY=KIND:DEFAULT:LABEL[:choices];' (kinds PEN LIST CHECK NUM; a choice is VALUE or
' VALUE~TEXT, a NUM's are min:max). The form is made from them.
'
' All settings are one text of KEY=VALUE lines, EXPD_VALS: the form's values, a preset's
' (<data>/EXPORT-PRESETS/*.xep), EXPORT AGAIN's. Dump: DOCK_DUMP_PATH + ".export". QA: export-dialog.sh.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST EXPD_ACT_OPEN = 3980 ' (3980 - 3989)
CONST EXPD_W = 860, EXPD_H = 440
CONST EXPD_EXT = ".xep"
CONST EXPD_FMAX = 300, EXPD_SMAX = 120, EXPD_PMAX = 60
CONST EXPD_REST = 0.12       ' seconds a value rests before the preview is made again
CONST EXPD_CLASH_LAYER = "CLASHES" ' the layer CLASH LAYER draws on: EXPORT leaves it out

TYPE EXPD_OBJ
    ready   AS INTEGER ' the formats and systems are listed
    frm     AS LONG
    tabb    AS STRING  ' COMMON SYSTEMS QB TEXT USER
    sys     AS STRING  ' the system on the SYSTEMS / QB tab
    fmt     AS INTEGER ' the format (EXPD_F_*), 0 = none here
    src     AS LONG    ' the picture going in
    res     AS LONG    ' what it becomes (RFM, Netpbm), else 0
    pv      AS LONG    ' what the preview shows
    ok      AS INTEGER ' the conversion made a file
    clash   AS LONG
    shaped  AS INTEGER ' src was stretched for the machine's pixels (its places are not the canvas's)
    fitted  AS INTEGER ' (sixel, FIT TO) the picture was made to fit the screen grid says
    grid    AS SXL_GRID
    bytes   AS LONG    ' a Netpbm file's length (EXPD_netpbm&)
    dirty   AS INTEGER
    dirtyT  AS DOUBLE
    flickT  AS DOUBLE
    flick   AS INTEGER
    said    AS STRING  ' the line beside EXPORT
    held    AS INTEGER
    oldB    AS INTEGER
    again   AS INTEGER ' make the form again
    done    AS INTEGER
    qaWas   AS STRING
    prCur   AS STRING
END TYPE
DIM SHARED EXPD AS EXPD_OBJ
DIM SHARED EXPD_WANT AS STRING ' (EXPD_open_at: the format it opens with)
DIM SHARED EXPD_VALS AS STRING, EXPD_BYTES AS STRING ' (a Netpbm file, made and not written yet)
DIM SHARED EXPD_LAST AS STRING ' EXPORT AGAIN: the settings (the file: EXPORT_LAST_FILE)
DIM SHARED EXPD_FIRST_STEM AS STRING ' the name offered (several files: a name typed instead of it leads theirs)
DIM SHARED EXPD_HID AS INTEGER, EXPD_HID_WAS AS INTEGER ' the marks' layer while it is out of the way
DIM SHARED EXPD_F_N AS INTEGER
DIM SHARED EXPD_F_TAB(1 TO EXPD_FMAX) AS STRING, EXPD_F_SYS(1 TO EXPD_FMAX) AS STRING, EXPD_F_ID(1 TO EXPD_FMAX) AS STRING, EXPD_F_KIND(1 TO EXPD_FMAX) AS STRING
DIM SHARED EXPD_F_NAME(1 TO EXPD_FMAX) AS STRING, EXPD_F_EXT(1 TO EXPD_FMAX) AS STRING, EXPD_F_SIZE(1 TO EXPD_FMAX) AS STRING, EXPD_F_OPTS(1 TO EXPD_FMAX) AS STRING, EXPD_F_NOTE(1 TO EXPD_FMAX) AS STRING
DIM SHARED EXPD_S_N AS INTEGER
DIM SHARED EXPD_S_TAB(1 TO EXPD_SMAX) AS STRING, EXPD_S_NAME(1 TO EXPD_SMAX) AS STRING, EXPD_S_SHORT(1 TO EXPD_SMAX) AS STRING, EXPD_S_ICON(1 TO EXPD_SMAX) AS STRING, EXPD_S_NOTE(1 TO EXPD_SMAX) AS STRING
DIM SHARED EXPD_S_W(1 TO EXPD_SMAX) AS INTEGER, EXPD_S_H(1 TO EXPD_SMAX) AS INTEGER ' its screen
DIM SHARED EXPD_S_PX(1 TO EXPD_SMAX) AS STRING ' its pixel shape ("15:32")
DIM SHARED EXPD_PR_N AS INTEGER, EXPD_PR(1 TO EXPD_PMAX) AS STRING
DIM SHARED BATCH_QUIET AS INTEGER, BATCH_SAID AS STRING ' TRUE: BATCH_say keeps what it would print (the dialog asked)
