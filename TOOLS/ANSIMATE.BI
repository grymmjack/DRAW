''
' DRAW - TOOLS/ANSIMATE.BI
' =============================================================================
' ANSIMATION encoder (PLANS/ANSIMATION.md part 2): frames of TEXTMODE cells in,
' one .ans byte stream out. Frame 1 is drawn on a cleared screen; every frame
' after it writes only the cells that changed on the screen as written (the
' encoder's own model), reaching each with the cheapest cursor move, colours
' changed only where they change, then padded to its hold at the baud rate
' with ESC[s ESC[u pairs (the modem was the clock).
'
' Pure: reads and writes only the ANSM names below, the TEXTMODE cell
' constants (TOOLS/TEXTMODE.BI) and the ANSI interpreter's (INPUT/ANS-PARSE), so QA/unit/ansimate-unit.bas tests it
' headless and plays its stream back through the importer (INPUT/ANS-PARSE).
'
' Use: ANSM_begin cols, rows, n (FALSE = too big for a screen), set ANSM_F(i)
' (a frame's cells, TM cell format, row-major) and ANSM_HOLD(i), ANSM.fps /
' .baud / options, then s$ = ANSM_encode$. Results: ANSM.bytes / .secs /
' .overruns / .lastCellSkipped / .ice, ANSM_DRAWN(i) / ANSM_END(i) (stream
' length after frame i's changes / after its padding), ANSM_REPORT (one line
' per overrun). ANSM_cast$ (an asciinema v2 recording) and ANSM_bas$ (a QB64
' player program) build the other two formats from the same frames.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST ANSM_SCR_W = 80   ' the screen is 80 columns; frames are drawn from its top left
CONST ANSM_REPRINT_MAX = 6 ' a gap this short may be re-printed instead of jumped

TYPE ANSM_OBJ
    cols            AS INTEGER ' frame size in cells (<= 80 x 50)
    rows            AS INTEGER
    n               AS INTEGER ' frames
    scrRows         AS INTEGER ' 25, or 50 for a frame taller than 25 rows
    fps             AS INTEGER ' ticks a second (a hold is in ticks)
    baud            AS LONG    ' 0 = no padding (the bare change stream)
    hideCursor      AS INTEGER ' ESC[?25l first, ESC[?25h at the end (modern viewers)
    clearWhenSmaller AS INTEGER ' a frame may be ESC[2J + itself when that is shorter
    modern          AS INTEGER ' SGR 90-97 / 100-107 for bright colours (no bold / blink): a terminal (.cast)
    utf8            AS INTEGER ' glyphs as UTF-8 (CP437's own characters): a terminal (.cast)
    ' results
    bytes           AS LONG
    secs            AS DOUBLE  ' play time (at the baud: a long frame takes its bytes' time)
    overruns        AS INTEGER ' frames whose changes take longer than their hold
    lastCellSkipped AS INTEGER ' a frame changed the screen's last cell, left as it was
    ice             AS INTEGER ' a bright BG was written (iCE colours: blink = bright BG)
END TYPE
DIM SHARED ANSM AS ANSM_OBJ

' the screen as the stream leaves it: cursor + colours
TYPE ANSM_ST
    cx    AS INTEGER
    cy    AS INTEGER
    known AS INTEGER ' FALSE after the last column (ANSI.SYS wraps at once, a VT100 later) / ESC[2J
    afg   AS INTEGER ' VGA order 0-15 (8+ = bright, SGR 1)
    abg   AS INTEGER ' 0-15 (8+ = blink, read as bright with iCE)
END TYPE

REDIM SHARED ANSM_F(1 TO 1) AS STRING     ' frame i's cells (TM_CELL_BYTES each, row-major)
REDIM SHARED ANSM_HOLD(1 TO 1) AS INTEGER ' frame i's hold in ticks (< 1 = 1)
REDIM SHARED ANSM_DRAWN(1 TO 1) AS LONG   ' stream length after frame i's changes
REDIM SHARED ANSM_END(1 TO 1) AS LONG     ' ... and after its padding
DIM SHARED ANSM_REPORT AS STRING          ' overruns, one line each (CHR$(10))

' The other way (IMPORT ANSIMATION): ANSM_decode% plays a stream through the
' ANSI interpreter (INPUT/ANS-PARSE, its snapshots) and cuts it into frames -
' at its pauses (ESC[s ESC[u padding runs, a clear after something was drawn:
' how DRAW and other players write it) or at every tick of a modem at a baud
' (a stream with no pauses: how it looked on the line). A run of the same
' screen is one frame held longer.
DIM SHARED ANSM_GAP AS LONG ' cutting at pauses: cuts nearer than so many ticks are one (0 = all of them)
REDIM SHARED ANSM_CKEEP(1 TO 1) AS INTEGER ' ... but the screen before a clear stays
REDIM SHARED ANSM_CT(1 TO 1) AS LONG     ' cut k's time: ticks from the start
REDIM SHARED ANSM_DS(1 TO 1) AS LONG     ' decoded frame i: its screen in ANS_SNAP
REDIM SHARED ANSM_DH(1 TO 1) AS INTEGER  ' ... and its hold in ticks (<= ANSM_HOLD_MAX)
DIM SHARED ANSM_DN AS LONG               ' decoded frames
DIM SHARED ANSM_DCUT AS INTEGER          ' TRUE: the stream had more frames than asked for
CONST ANSM_HOLD_MAX = 99                 ' a frame's longest hold (ANIM_HOLD_MAX); longer = the same screen again
CONST ANSM_TAKE_HEAD = 12                ' a take event's head: ms, cursor col / row, changes (TOOLS/TEXTMODE.BI TAKE_*)
CONST ANSM_TAKE_CH = 4 + TM_CELL_BYTES   ' a take change: the cell index + the new cell
CONST ANSM_TIME_REAL = 0                 ' EXPORT TAKE timing: the recorded gaps
CONST ANSM_TIME_CAPPED = 1               ' ... a gap longer than the cap is the cap
CONST ANSM_TIME_EVEN = 2                 ' ... the same time for every event
DIM SHARED ANSM_TCUT AS INTEGER          ' ANSM_take_frames&: the take had more frames than asked for
DIM SHARED ANSM_TUSED AS LONG            ' ... the events in the frames
