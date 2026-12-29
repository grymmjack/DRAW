$INCLUDEONCE
' =============================================================================
' TOOLS/WALK.BI - walkthrough recording (WALK_): the whole DRAW window as it changes, with the
' pointer, the keys and the pen kept beside it, in a .walk file (native/walk_rec.h, wlk_).
' Plan: PLANS/WALKTHROUGH-RECORDING.md. View > WALKTHROUGH. Unit test: DEV/walk/unit.cpp.
'
' The picture: DRAW draws its window into screen 0, so WALK_flip (every _DISPLAY of DRAW's is one)
' hands screen 0 to the recorder, at most CFG.WALK_FPS times a second; one that came too soon is
' taken by WALK_tick. Only the 64 x 64 parts that changed are kept, a thread writes them.
' DRAW's own controls while it records (REC 01:24 PAUSE STOP, over the status bar) are drawn after
' the picture was taken and taken off before the next one: they are never in it.
' Input goes in as lines "ms KIND ..." (WALK_note):
'   P x y       the pointer, px of the recorded picture     B n       buttons held (1 left, 2 right, 4 middle)
'   W n         the wheel, notches (-1 = up)                 T n       pen pressure, 0 - 1000
'   K keys      a key went down (Ctrl+Z)                     U key     ... came up
'   M n         Ctrl 1, Shift 2, Alt 4, Cmd 16 held          H 1 / H 0 the picture is held (a file window is open)
'   A id|name   a command ran, or a tool was picked in the toolbox (id 0)
'   Z x y w h   the part of the window that is recorded, when it changes
'   C x y w h   the canvas between the panels, in the recorded picture
'   J n         the pointer's look: 0 arrow, -1 none, -2 for text, -3 a cross, else picture n
'   I n w h hx hy k RUNS   that picture, before it is used first: hot spot hx hy, shown k times as large; a run = 2 hex
'               digits how many, RRGGBBAA
'   O 1 / O 0   the button that goes down next does so on a window, a menu or a panel / on the canvas
'   N x y       a speech bubble was dropped here (its words: TOOLS/WALK-EDIT)
' Privacy: while OPEN / SAVE is up nothing is taken (CFG.WALK_HOLD_FILES), and a letter that is typed
' somewhere is not kept at all unless CFG.WALK_ALL_KEYS (WALK_key_shows%).
' =============================================================================
DECLARE LIBRARY "../native/walk_rec"
    FUNCTION wlk_ms&
    FUNCTION wlk_open& (path AS STRING, head AS STRING)
    FUNCTION wlk_frame& (BYVAL px AS _OFFSET, BYVAL stride AS LONG, BYVAL x0 AS LONG, BYVAL y0 AS LONG, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL ms AS LONG)
    SUB wlk_event (BYVAL ms AS LONG, t AS STRING)
    FUNCTION wlk_frames&
    FUNCTION wlk_size#
    FUNCTION wlk_close& (BYVAL ms AS LONG)
    SUB wlk_uncover (BYVAL px AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB wlk_cover (BYVAL px AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL cw AS LONG, BYVAL ch AS LONG, BYVAL after AS LONG)
    FUNCTION wlk_play_open& (path AS STRING)
    SUB wlk_play_close
    FUNCTION wlk_info& (BYVAL what AS LONG)
    FUNCTION wlk_text$ (BYVAL what AS LONG)
    FUNCTION wlk_frame_ms& (BYVAL i AS LONG)
    FUNCTION wlk_seek& (BYVAL ms AS LONG)
    SUB wlk_pic (BYVAL px AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB wlk_view (BYVAL dst AS _OFFSET, BYVAL dw AS LONG, BYVAL dh AS LONG, BYVAL src AS _OFFSET, BYVAL sw AS LONG, BYVAL sh AS LONG, BYVAL x AS DOUBLE, BYVAL y AS DOUBLE, BYVAL w AS DOUBLE, BYVAL h AS DOUBLE)
    SUB wlk_shrink (BYVAL dst AS _OFFSET, BYVAL dw AS LONG, BYVAL dh AS LONG, BYVAL src AS _OFFSET, BYVAL sw AS LONG, BYVAL cw AS LONG, BYVAL ch AS LONG)
    FUNCTION wlk_keep& (path AS STRING, t AS STRING)
END DECLARE

CONST WALK_ACT_RECORD = 4040 ' VIEW > WALKTHROUGH > RECORD... (its window); while it records: stop
CONST WALK_ACT_PAUSE  = 4041
CONST WALK_ACT_STOP   = 4042
CONST WALK_ACT_FOLDER = 4043 ' SHOW THE FOLDER
CONST WALK_ACT_OPEN   = 4044 ' OPEN...: played in DRAW (GUI/WALK-WINDOW)
CONST WALK_ACT_LIVE   = 4045 ' KEYS ON THE SCREEN on / off (SHOW LIVE)
CONST WALK_ACT_BUBBLE = 4046 ' a speech bubble here, its words later (Ctrl+Alt+B while it records)
CONST WALK_KEYS_MAX = 128
DIM SHARED WALK_NEXT AS STRING     ' a .walk that was opened as a file: the player opens it as soon as DRAW's window is drawn
DIM SHARED WALK_NEXT_IN AS INTEGER ' ... in so many frames

TYPE WALK_OBJ
    live   AS INTEGER ' TRUE: recording (paused or not)
    paused AS INTEGER
    path   AS STRING
    t0     AS LONG    ' wlk_ms when it began, less the pauses
    pauseT AS LONG    ' ... when the pause began
    lastT  AS LONG    ' the last picture taken
    due    AS INTEGER ' TRUE: the window changed since
    held   AS INTEGER ' TRUE: a file window is open
    ax     AS LONG    ' the recorded part of the window (px)
    ay     AS LONG
    aw     AS LONG
    ah     AS LONG
    canv   AS STRING  ' the canvas noted last
    mx     AS LONG    ' what was noted last
    my     AS LONG
    mb     AS INTEGER
    cur    AS INTEGER ' the pointer's look noted last (the J lines), the pictures kept so far ("5;12;")
    curs   AS STRING
    onUi   AS INTEGER ' TRUE: the last press was on a window, menu or panel (the O lines)
    mods   AS INTEGER
    pen    AS INTEGER
    strip  AS LONG    ' image: the controls
    said   AS STRING  ' what is on them
    x1     AS INTEGER ' PAUSE and STOP on the status bar (GUI px), for clicks
    x2     AS INTEGER
    x3     AS INTEGER
    x4     AS INTEGER
    x5     AS INTEGER ' BUBBLE, left of PAUSE
    x6     AS INTEGER
    bubN   AS INTEGER ' bubbles dropped; where the pointer was last above the status bar (px of the picture)
    bubX   AS LONG
    bubY   AS LONG
    takes  AS LONG    ' pictures taken; how long they took together, the longest (ms / 1000), for the dump
    us     AS DOUBLE
    worst  AS DOUBLE
    bytes  AS DOUBLE  ' the last recording's size
END TYPE
DIM SHARED WALK AS WALK_OBJ
DIM SHARED WALK_INP AS WALKO_OBJ ' SHOW LIVE: the input's state now, what is on the screen of it
DIM SHARED WALK_INP_SIG AS STRING
DIM SHARED WALK_ON_SCREEN AS INTEGER ' SHOW LIVE now (0 off, 1 keys, 2 keys + pen, 3 all): CFG.WALK_LIVE while it records, off when it stops; else only by KEYS ON THE SCREEN, never kept
DIM SHARED WALK_KC(1 TO WALK_KEYS_MAX) AS LONG, WALK_KD(1 TO WALK_KEYS_MAX) AS INTEGER, WALK_KN AS INTEGER ' the keys looked at: code, 0 up / 1 down / 2 down and noted
