''
' DRAW - GUI/IGS-SHEET.BI
' =============================================================================
' The IGS X-SHEET (IGSX_): what an IGS layer's file does in time, and its music. A dock panel (DP_IGSX): floats
' under the canvas at first. PLANS/IGS-LAYERS.md; native/igs_tune.h finds the clips and writes them.
'   rows    PICTURE (what is drawn when, the pauses), IGS MUSIC (tunes), IGS SOUND (effects) over the seconds the
'           file takes at the panel's SPEED. A click on the seconds or PICTURE: the layer as it is then
'   clips   click an empty place: a tune / the sound picked below begins there. Click a clip: picked. Drag: another
'           time. REMOVE. Gray ones (a loop or a buffer that plays) are only shown
'   below   a tune picked: the piano roll - three voices, the twenty instruments, a PLAY string both ways. Press
'           an empty place and drag right: a note that long. A note: drag it, its right end, click it: gone
'           else: the twenty sounds: the one for the next click, or for the sound picked
' Everything is a change of the file (IGSD_store): one undo step each.
' QA: igs-sheet.sh, igs-tune.sh. Dump: IGSX, IGSXB (buttons), IGSXC (clips), IGSXN (notes).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST IGSX_ACT_PANEL = 4059 ' View > PANELS > IGS X-SHEET
CONST IGSX_MIN_W = 240      ' units
CONST IGSX_LW = 52          ' the names' column
CONST IGSX_KH = 6           ' a key of the roll
CONST IGSX_CTLS = 72
CONST IGSX_SOUND = 1, IGSX_TUNE = 2, IGSX_OTHER = 3 ' (native/igs_tune.h)

DECLARE LIBRARY "../native/igs_tune"
    FUNCTION igs_tn_scan& (BYVAL baud AS LONG)
    FUNCTION igs_tn_clip& (BYVAL i AS LONG, BYVAL what AS LONG)
    FUNCTION igs_tn_time# (BYVAL i AS LONG, BYVAL what AS LONG)
    FUNCTION igs_tn_when# (BYVAL item AS LONG)
    FUNCTION igs_tn_ends# ()
    FUNCTION igs_tn_item& (BYVAL t AS DOUBLE)
    FUNCTION igs_tn_mark& (BYVAL t0 AS DOUBLE, BYVAL t1 AS DOUBLE)
    FUNCTION igs_tn_count& ()
    FUNCTION igs_tn_note& (BYVAL k AS LONG, BYVAL what AS LONG)
    SUB igs_tn_none ()
    FUNCTION igs_tn_read& (BYVAL clip AS LONG)
    FUNCTION igs_tn_set& (BYVAL k AS LONG, BYVAL t AS LONG, BYVAL len1 AS LONG, BYVAL voice AS LONG, BYVAL note1 AS LONG, BYVAL inst AS LONG, BYVAL vol AS LONG)
    SUB igs_tn_del (BYVAL k AS LONG)
    FUNCTION igs_tn_hit& (BYVAL t AS LONG, BYVAL note1 AS LONG, BYVAL voice AS LONG)
    FUNCTION igs_tn_long& ()
    FUNCTION igs_tn_bpm& ()
    FUNCTION igs_tn_sel& ()
    SUB igs_tn_store (BYVAL a AS LONG, BYVAL b AS LONG, BYVAL t AS DOUBLE)
    SUB igs_tn_sound (BYVAL fx AS LONG, BYVAL t AS DOUBLE)
    SUB igs_tn_change (BYVAL a AS LONG, BYVAL fx AS LONG)
    SUB igs_tn_cut (BYVAL a AS LONG, BYVAL b AS LONG)
    SUB igs_tn_move (BYVAL clip AS LONG, BYVAL t AS DOUBLE)
    FUNCTION igs_tn_alone& (BYVAL from1 AS LONG)
    SUB igs_tn_get (d AS STRING)
    FUNCTION igs_tn_play_in& (t AS STRING, BYVAL n AS LONG, BYVAL inst AS LONG)
    FUNCTION igs_tn_play_bpm& (t AS STRING, BYVAL n AS LONG)
    FUNCTION igs_tn_play_out& (BYVAL bpm AS LONG)
    SUB igs_tn_play_get (d AS STRING)
END DECLARE

TYPE IGSX_OBJ
    visible  AS INTEGER
    unplaced AS INTEGER ' no place of its own yet: IGSX_place as it opens
    x        AS INTEGER ' its box (units: GUI/PANEL-SURFACE)
    y        AS INTEGER
    w        AS INTEGER
    h        AS INTEGER
    clips    AS LONG    ' the file's ...
    baud     AS LONG    ' ... at this speed
    kind     AS INTEGER ' what is picked: 0, IGSX_SOUND, IGSX_TUNE
    clip     AS LONG    ' ... its number, -1: a tune without a note, it is not in the file yet
    a        AS LONG    ' ... its items a to b - 1
    b        AS LONG
    t        AS DOUBLE  ' ... when it begins
    layerId  AS LONG    ' ... on this layer
    pps      AS SINGLE  ' units a second; 0 = all of it fits
    scr      AS DOUBLE  ' the second at the left
    ry1      AS INTEGER ' the rows: the seconds' top, a row's height
    rh       AS INTEGER
    gx       AS INTEGER ' where the time begins, how wide
    gw       AS INTEGER
    roll     AS INTEGER ' the piano roll is shown: its top ...
    rollH    AS INTEGER
    top1     AS INTEGER ' ... the note at it (MIDI's numbers, 60 = middle C)
    rscr     AS LONG    ' ... the time at its left, 1/200 s
    rw       AS SINGLE  ' ... units a 1/200 s
    bpm      AS INTEGER
    div      AS INTEGER ' the notes snap to this part of a whole note
    voice    AS INTEGER ' 0 - 2, for the next note
    inst     AS INTEGER
    vol      AS INTEGER
    len1     AS LONG
    gotL     AS INTEGER ' a press for it (IGSX_frame takes it)
    gotR     AS INTEGER
    drag     AS INTEGER ' 1 a clip, 2 a new note's length, 3 a note, 4 a note's end
    moved    AS INTEGER
    px       AS INTEGER
    py       AS INTEGER
    dt       AS DOUBLE  ' the clip dragged: where to
    note     AS LONG    ' the note dragged ...
    nt       AS LONG    ' ... as it was: time, length, pitch
    nl       AS LONG
    nn       AS LONG
    nv       AS INTEGER
    changed  AS INTEGER ' the notes are not in the file yet
    hot      AS INTEGER ' the button under the pointer
    heard    AS DOUBLE  ' when HEAR began, 0 = it is over
    hearLen  AS DOUBLE
    drawn    AS DOUBLE  ' when the playhead was drawn last
END TYPE
DIM SHARED IGSX AS IGSX_OBJ
IGSX.bpm = 120: IGSX.div = 8: IGSX.vol = 15: IGSX.len1 = 50: IGSX.top1 = 75: IGSX.a = -1: IGSX.clip = -1
DIM SHARED IGSX_IN AS STRING ' the file the clips are of
DIM SHARED IGSX_INFO AS STRING ' what the pointer is on
TYPE IGSX_CTL
    code AS STRING
    x    AS INTEGER
    y    AS INTEGER
    w    AS INTEGER
    h    AS INTEGER
END TYPE
DIM SHARED IGSX_C(1 TO IGSX_CTLS) AS IGSX_CTL, IGSX_N AS INTEGER
DIM SHARED IGSX_CX AS INTEGER, IGSX_CY AS INTEGER ' where the next button goes
DIM SHARED IGSX_ICON(0 TO 19) AS LONG, IGSX_ICON_TRY AS STRING ' the sounds' pictures (the theme's), 0 = none: a number
