''
' DRAW - TOOLS/IGS-DRAW.BI
' =============================================================================
' Drawing and changing what is on an IGS layer (IGSD_), PLANS/IGS-LAYERS.md. native/igs_edit.h writes the
' commands: a setting only when it is another one, and every byte that is not changed stays.
'   where    after the command the layer shows (its panel, STEP); the finished picture: where it ends. A
'            layer half played stays there, with what was drawn done (IGSD_store)
'   tools    a shape tool makes its object as on a vector layer (TOOLS/VECTOR-TOOLS), IGSD_take writes it.
'            Brush, Eraser (pen 0), Dot, Spray, Fill, Text (typed on the picture, IGSD_text_*): IGSD_mouse.
'            FG = lines, BG = fills. Line style, ends, fill pattern, mode, letters: the panel's PEN tab, CFG.IGS_*
'   colors   the nearest of the screen's; one that is used nowhere becomes it (S) when nothing comes after
'   Move     picks what gave a pixel its color (a line and the lines that go on from it are one): drag,
'            arrows, Del; its panel rows recolor it, draw it earlier or later
'   ADD      the panel's tab: a pause, a sound, the last thing again and again (a loop, &, where one can), a
'            box copied on the screen or through the memory (G): IGSD_stamp waits for the click that places it
' QA: igs-draw.sh, igs-pick.sh, igs-add.sh; DEV/vector/unit.cpp. Dump: IGSD.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST IGSD_UNDOS = 64

DECLARE LIBRARY "../native/igs_edit"
    FUNCTION igs_ed_begin& (BYVAL a AS LONG, BYVAL b AS LONG)
    SUB igs_ed_again ()
    SUB igs_ed_pen (BYVAL which AS LONG, BYVAL pen AS LONG)
    SUB igs_ed_mode (BYVAL m AS LONG, BYVAL solid AS LONG)
    SUB igs_ed_line (BYVAL kind AS LONG, BYVAL wide AS LONG, BYVAL ends AS LONG)
    SUB igs_ed_fill (BYVAL kind AS LONG, BYVAL index AS LONG, BYVAL border AS LONG)
    SUB igs_ed_text (BYVAL effects AS LONG, BYVAL size AS LONG, BYVAL turn AS LONG)
    SUB igs_ed_dot ()
    SUB igs_ed_cmd (t AS STRING, BYVAL n AS LONG)
    SUB igs_ed_write (BYVAL x AS LONG, BYVAL y AS LONG, t AS STRING, BYVAL n AS LONG)
    SUB igs_ed_pt (BYVAL x AS LONG, BYVAL y AS LONG)
    SUB igs_ed_poly (BYVAL filled AS LONG, BYVAL freehand AS LONG)
    FUNCTION igs_ed_near& (BYVAL c AS _UNSIGNED LONG)
    FUNCTION igs_ed_st~& (BYVAL c AS _UNSIGNED LONG)
    FUNCTION igs_ed_reg& (BYVAL reg AS LONG, BYVAL c AS _UNSIGNED LONG)
    FUNCTION igs_ed_pen_of& (BYVAL reg AS LONG)
    FUNCTION igs_ed_used& (BYVAL reg AS LONG)
    FUNCTION igs_ed_set~& (BYVAL reg AS LONG, BYVAL c AS _UNSIGNED LONG)
    FUNCTION igs_ed_size& ()
    FUNCTION igs_ed_last& ()
    FUNCTION igs_ed_mem& (BYVAL down AS LONG)
    SUB igs_ed_show ()
    SUB igs_ed_look (BYVAL upto AS LONG)
    FUNCTION igs_ed_items& ()
    FUNCTION igs_ed_done& ()
    SUB igs_ed_get (d AS STRING)
    FUNCTION igs_ed_at& ()
    FUNCTION igs_ed_textw& (BYVAL n AS LONG)
    FUNCTION igs_ed_texth& (BYVAL up AS LONG)
    FUNCTION igs_who_by& (BYVAL x AS LONG, BYVAL y AS LONG, BYVAL upto AS LONG)
    FUNCTION igs_ob& (BYVAL i AS LONG, BYVAL what AS LONG)
    FUNCTION igs_ob_next& (BYVAL i AS LONG, BYVAL by1 AS LONG)
    FUNCTION igs_ob_move& (BYVAL a AS LONG, BYVAL b AS LONG, BYVAL dx AS LONG, BYVAL dy AS LONG)
    FUNCTION igs_ob_pen& (BYVAL a AS LONG, BYVAL b AS LONG, BYVAL pen AS LONG)
    SUB igs_ob_cut (BYVAL a AS LONG, BYVAL b AS LONG, BYVAL plain AS LONG)
    FUNCTION igs_ob_order& (BYVAL a AS LONG, BYVAL b AS LONG, BYVAL to1 AS LONG)
    FUNCTION igs_ed_along& (BYVAL x0 AS LONG, BYVAL y0 AS LONG, BYVAL x1 AS LONG, BYVAL y1 AS LONG, BYVAL tx AS LONG, BYVAL ty AS LONG, BYVAL step1 AS LONG, BYVAL wait1 AS LONG, BYVAL stays AS LONG)
    FUNCTION igs_zones& (BYVAL upto AS LONG)
    FUNCTION igs_zone& (BYVAL i AS LONG, BYVAL what AS LONG)
    FUNCTION igs_zone_free& ()
    FUNCTION igs_fill_row& (BYVAL fill AS LONG, BYVAL y AS LONG)
    FUNCTION igs_ob_loop& (BYVAL a AS LONG, BYVAL b AS LONG, BYVAL times AS LONG, BYVAL dx AS LONG, BYVAL dy AS LONG, BYVAL wait1 AS LONG)
END DECLARE

TYPE IGSD_OBJ
    on1     AS INTEGER ' a stroke: 1 being drawn, 2 over (nothing till the button is up)
    btn     AS INTEGER ' its button
    tool    AS INTEGER ' its tool
    ink     AS INTEGER ' its color register
    n       AS LONG    ' its points (IGSD_X ...)
    layerId AS LONG    ' its layer (historyId)
    lastX   AS INTEGER ' where the last stroke ended (Shift+click goes on from there) ...
    lastY   AS INTEGER
    lastId  AS LONG    ' ... on this layer
    sets    AS INTEGER ' color registers it sets: IGSD_SREG, IGSD_SCOL
    note    AS INTEGER ' a color was not there: the nearest one taken
    tx      AS INTEGER ' text is being typed (IGSD_TX): 1 with the left button's color, 2 the right's
    txX     AS INTEGER ' ... from here: its letters' top left corner (turned ones: their baseline's start)
    txY     AS INTEGER
    txLook  AS STRING  ' ... as the panel and the colors had it when it was drawn last
    a       AS LONG    ' what is picked: items a to b - 1 of the file, -1 = nothing
    b       AS LONG
    pickId  AS LONG    ' ... on this layer
    pickLen AS LONG    ' ... while its file is this long and is at ...
    pickAt  AS LONG
    x0      AS LONG    ' ... the box of it
    y0      AS LONG
    x1      AS LONG
    y1      AS LONG
    drag    AS INTEGER ' it is being dragged: 1 pressed, 2 moved
    px      AS LONG    ' ... from here
    py      AS LONG
    dx      AS LONG    ' ... so far
    dy      AS LONG
    slow    AS INTEGER ' ... a long file: only its box goes along
    zone    AS INTEGER ' what is picked is a click zone
    stamp   AS INTEGER ' a click places a copy: 1 of the box x0 ... of the screen, 2 of what is in memory; 3 the box goes there step by step
    sx0     AS LONG
    sy0     AS LONG
    sx1     AS LONG
    sy1     AS LONG
END TYPE
DIM SHARED IGSD AS IGSD_OBJ
IGSD.a = -1
DIM SHARED IGSD_X(1 TO RIPL_PTS) AS INTEGER, IGSD_Y(1 TO RIPL_PTS) AS INTEGER
DIM SHARED IGSD_SREG(1 TO 16) AS INTEGER, IGSD_SCOL(1 TO 16) AS _UNSIGNED LONG
DIM SHARED IGSD_TX AS STRING   ' the text being typed
DIM SHARED IGSD_DOTS AS STRING ' the spray's dots so far: their commands ...
DIM SHARED IGSD_SEEN AS STRING ' ... and a byte a pixel: 1 = there is one
DIM SHARED IGSD_UID(1 TO IGSD_UNDOS) AS LONG, IGSD_ULEN(1 TO IGSD_UNDOS) AS LONG, IGSD_UAT(1 TO IGSD_UNDOS) AS LONG, IGSD_UN AS LONG ' where a layer half played was with a file this long (undo goes there)
' what the panel's ADD tab has
TYPE IGSD_ADD_OBJ
    secs  AS SINGLE ' PAUSE
    times AS INTEGER ' REPEAT: so often in all ...
    dx    AS INTEGER ' ... each so far from the one before
    dy    AS INTEGER
    wait1 AS SINGLE ' ... after so many seconds
    snd   AS INTEGER ' SOUND, 0 - 19
    step1 AS INTEGER ' MOVE: so many pixels a step ...
    wait2 AS SINGLE ' ... after so many seconds
    stays AS INTEGER ' ... its place keeps a copy
    tells AS INTEGER ' WAIT FOR: the answer goes to the BBS
    enter1 AS INTEGER ' a zone sends ENTER after its text
    send1 AS STRING ' ... its text
END TYPE
DIM SHARED IGSD_ADD AS IGSD_ADD_OBJ
IGSD_ADD.secs = 1: IGSD_ADD.times = 5: IGSD_ADD.dx = 8: IGSD_ADD.wait1 = .1: IGSD_ADD.step1 = 4: IGSD_ADD.wait2 = .05: IGSD_ADD.tells = -1
TYPE IGSD_ZONE_OBJ
    id   AS INTEGER ' its number, 0 - 47: where zones overlap the lowest one counts
    x0   AS INTEGER
    y0   AS INTEGER
    x1   AS INTEGER
    y1   AS INTEGER
    item AS LONG ' the item of the file that made it
    says AS STRING ' what it sends
END TYPE
DIM SHARED IGSD_ZS(1 TO 48) AS IGSD_ZONE_OBJ, IGSD_ZN AS INTEGER, IGSD_ZKEY AS STRING ' the click zones there are at what shows, and of what they were read
