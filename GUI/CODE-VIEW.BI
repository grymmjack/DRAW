''
' DRAW - GUI/CODE-VIEW.BI
' =============================================================================
' CODE MODE: the INSPECTOR (Rick 2026-12-22: "a CODE MODE inspector -
' where it just keeps showing QB64PE source as the user draws statement by statement"
' / "line, circle, etc. pset, paint, all of that"; plan PLANS/CODE-MODE.md).
'
' A dock panel (DP_CODEVIEW, View > INSPECTOR, CFG.CODE_VIEW_PANEL, a row under
' the canvas beside the DRAW STRING panel) that lists the document's undo history as
' QB64 statements, a statement or a few per record:
'   LINE        LINE (x1, y1)-(x2, y2), c          (one point: PSET)
'   RECTANGLE   LINE (x1, y1)-(x2, y2), c, B / BF
'   ELLIPSE     CIRCLE (cx, cy), r, c[, , , aspect]  (filled: + PAINT (cx, cy), c, c)
'   FILL        PAINT (x, y), c, border            (the whole layer: CLS , c)
'   POLYGON     LINE segments                      (filled: + PAINT inside)
'   BRUSH       the pixels it changed as PSET / LINE runs (a few); more: a comment
'   the rest    a ' comment naming it (MOVE BY (dx, dy), NEW LAYER ..)
' A ' LAYER: name row wherever the layer changes. The newest step lit, steps redo
' brings back dimmed, other layers' rows dimmed. COPY puts the rows (no redo rows) on
' the clipboard; CLEAR hides what is there now (a mark by sequence); ALL shows it again.
' Colours: the CODEV_* theme keys; the panel's own: PANEL_* (buttons, scroll strip).
'
$INCLUDEONCE

CONST CODEV_MIN_W = 120   ' narrowest (its units)
CONST CODEV_COL_W = 320   ' the width it asks of a row
CONST CODEV_SB_W = 4      ' the scroll strip at the right
CONST CODEV_PIX_MAX = 2000 ' a step written as its pixels (spray, eraser, wide brush): statements before it is a comment instead
CONST CODEV_PTS_MAX = 4000 ' a stroke's points kept for its record (more: the pixel diff instead)
CONST CODEV_SEG_MAX = 256  ' a stroke's LINE statements before it is the pixel diff instead
CONST CODEV_EXACT_MAX = 20000 ' EXACT: a step's statements before it is a comment (a picture of noise)

' controls (CODEV.hover / hit ids; rows are CODEVB_ROW0 + the row, 1-based)
CONST CODEVB_COPY = 1
CONST CODEVB_CLEAR = 2
CONST CODEVB_ALL = 3
CONST CODEVB_EXACT = 4
CONST CODEVB_SAVE = 5
CONST CODEVB_SETTINGS = 6
CONST CODEVB_N = 6
CONST CODEVB_SCROLL = 9
CONST CODEVB_HBAR = 8   ' the scroll bar under the rows: sideways
CONST CODEVB_ROW0 = 100

' a row's flags (CODEV_FL)
CONST CODEVF_REDO = 1   ' a step redo brings back
CONST CODEVF_NEW = 2    ' the newest step
CONST CODEVF_OTHER = 4  ' another layer than the current one
CONST CODEVF_LAYER = 8  ' a ' LAYER: name row
CONST CODEVF_FOLD = 16  ' the first row of a step of 2+ rows: its twirl (the gutter's arrow) folds / opens the step
CONST CODEVF_SHUT = 32  ' ... folded: the step's other rows are in CODEV_BODY, not listed

CONST CODEV_ACT_PANEL = 2962 ' View > INSPECTOR (free range 2962-3039 checked 2026-12-22)
CONST CODEV_ACT_COPY = 2963  ' copy its statements to the clipboard
CONST CODEV_ACT_CLEAR = 2964 ' hide what it lists now (CODEV.fromSeq)
CONST CODEV_ACT_ALL = 2965   ' show the whole history again
CONST CODEV_ACT_EXACT = 2966 ' EXACT on / off (CFG.CODE_VIEW_EXACT)
CONST CODEV_ACT_SAVE = 2967  ' SAVE .BAS: the whole program
CONST CODEV_ACT_SETTINGS = 2968 ' Settings > CODE, scrolled to INSPECTOR (its font ...)
CONST CODEV_SETTINGS_SECTION = "Inspector" ' that section's name (SETTINGS_open_at / SETTINGS_jump_mark / SETUX_jumps$)
CONST CODEV_ACT_INSPECT = 2969 ' the panel, showing the layer's codes ([INSPECT] in the TEXTMODE panel)
' its right-click menu's rows (DOCK_UI.menuCodev; values above the dock menu's own)
CONST CODEV_MV_GOTO = 9201
CONST CODEV_MV_COPYLINE = 9202
CONST CODEV_MV_COPY = 9203
CONST CODEV_MV_CLEAR = 9204
CONST CODEV_MV_ALL = 9205
CONST CODEV_MV_EXACT = 9206
CONST CODEV_MV_SAVE = 9207
CONST CODEV_MV_SETTINGS = 9208
CONST CODEV_MV_EDIT = 9209 ' (its SVG: EDIT SVG SOURCE)
CONST CODEV_MV_FACTS = 9219 ' the facts on / off
CONST CODEV_MV_TAB0 = 9210 ' + n: the inspector's tab n
CONST CODEV_MV_BTN0 = 9220 ' + b: button b, on a tab that is not the history
DIM SHARED CODEV_MENU_NEXT AS INTEGER ' DOCK_menu_open: the right-click menu, not the dock's (GUI/DOCK)
DIM SHARED CODEV_TE(1 TO 4) AS LONG    ' the outline drawn last (screen px x y w h), Theme Edit's part
' The list's font (CODEV_font_ensure, from CFG.CODE_VIEW_FONT / _FILE / _SIZE): its handle (a
' built-in 8 / 14 / 16, or a loaded file's), its cell (the code is monospaced), what it was made
' from (a change of the settings loads it again), and a loaded file's handle to free (0 none).
DIM SHARED CODEV_FONT AS LONG
DIM SHARED CODEV_CW AS INTEGER, CODEV_CH AS INTEGER
DIM SHARED CODEV_FONT_SIG AS STRING
DIM SHARED CODEV_FONT_OWN AS LONG

TYPE CODEV_OBJ
    x       AS INTEGER ' the rect it was given (its units)
    y       AS INTEGER
    w       AS INTEGER
    h       AS INTEGER
    visible AS INTEGER
    hover   AS INTEGER ' the control / row under the pointer (CODEVB_*)
    drag    AS INTEGER ' the scroll strip held
    scroll  AS INTEGER ' first row shown (0-based)
    rowH    AS INTEGER ' last laid out: a row's height, rows that fit, rows in all
    rowsFit AS INTEGER
    rowsAll AS INTEGER
    listY   AS INTEGER ' the list's top, its height
    listH   AS INTEGER
    lx      AS INTEGER ' ... its left, its width (the INSPECTOR's facts may be beside it)
    lw      AS INTEGER
    btnY    AS INTEGER ' the button row's top
    btnH    AS INTEGER
    newLast AS INTEGER ' the newest step's last row (0 = none): the list follows it
    fromSeq AS LONG    ' CLEAR: records of this sequence and before are not listed (0 = all)
    seen    AS STRING  ' the history as last listed: a change lists it again
    olRec   AS INTEGER ' the record whose step is outlined on the canvas (a hovered row; 0 none)
    olX1    AS INTEGER ' what it covers (canvas px; olX2 < olX1: nothing to outline)
    olY1    AS INTEGER
    olX2    AS INTEGER
    olY2    AS INTEGER
    menuRow AS INTEGER ' the row the right-click menu is for (0 none)
END TYPE
DIM SHARED CODEV AS CODEV_OBJ
' It is the HISTORY tab of the INSPECTOR (GUI/INSPECTOR): the other tabs' rows are made there and
' shown, scrolled and copied here. CODEV_IS_SVG: a vector layer's SVG / CSS STYLE tab (then
' CODEV_REC = the row's object, a VEC_O index; on the other tabs an INSP_P place).
DIM SHARED CODEV_IS_SVG AS INTEGER
REDIM SHARED CODEV_TXT(1 TO 64) AS STRING  ' a row's statement
' The brush / dot stroke being drawn (CODEV_stroke_seg from PAINT_on, after smoothing): canvas
' points "x,y" joined by CHR$(30), a gap "-32768,-32768" where the pen jumped; taken as its
' BRUSH record's payload (CODEV_stroke_take in HISTORY_record_brush), cleared on release.
DIM SHARED CODEV_SPTS AS STRING
DIM SHARED CODEV_SN AS LONG
DIM SHARED CODEV_SOVER AS INTEGER
DIM SHARED CODEV_SLX AS INTEGER, CODEV_SLY AS INTEGER
' A smart shape being committed (CODEV_ss_begin ... SS_history_finalize): what it drew - "P,closed,
' x,y,..." an outline, "F,x,y,..." a filled polygon, "A,cx,cy,rx,ry,a0,a1" an arc, "L,x0,y0,x1,y1"
' a line - joined by CHR$(30); taken as its BRUSH record's payload "SHP1" (CODEV_ss_take).
' CODEV_SSD > 0 while an outline / arc draws its own lines (those are not steps of their own).
DIM SHARED CODEV_SSOPS AS STRING
DIM SHARED CODEV_SSN AS LONG
DIM SHARED CODEV_SSON AS INTEGER
DIM SHARED CODEV_SSD AS INTEGER
CONST CODEV_SS_ROWS = 400 ' a shape's statements at most (then its pixels)
CONST CODEV_SS_SEEDS = 64 ' PAINTs at most
REDIM SHARED CODEV_REC(1 TO 64) AS INTEGER ' its record (HISTORY_RECORDS index)
REDIM SHARED CODEV_FL(1 TO 64) AS INTEGER  ' its CODEVF_* flags
REDIM SHARED CODEV_BODY(1 TO 64) AS STRING ' a folded row: the step's rows it hides (LF between) - COPY takes them
REDIM SHARED CODEV_NHID(1 TO 64) AS INTEGER ' ... how many
' Steps folded / opened by hand (the twirl): CODEV_FST 1 open, 2 folded, for the record whose
' sequence is CODEV_FSQ (else the setting decides: CODE_VIEW_FOLD, more than CODE_VIEW_FOLD_ROWS rows)
DIM SHARED CODEV_FST(1 TO HISTORY_MAX_RECORDS) AS INTEGER
DIM SHARED CODEV_FSQ(1 TO HISTORY_MAX_RECORDS) AS LONG
DIM SHARED CODEV_NOFOLD AS INTEGER ' build every row unfolded (SAVE .BAS)
DIM SHARED CODEV_DX1 AS LONG, CODEV_DY1 AS LONG, CODEV_DX2 AS LONG, CODEV_DY2 AS LONG ' CODEV_brush_diff$'s last box (canvas px)
DIM SHARED CODEV_CK(1 TO HISTORY_MAX_RECORDS) AS STRING ' a record's statements as last made, and their key
DIM SHARED CODEV_CL(1 TO HISTORY_MAX_RECORDS) AS STRING
DIM SHARED CODEV_BX(1 TO CODEVB_N) AS INTEGER, CODEV_BW(1 TO CODEVB_N) AS INTEGER, CODEV_BY(1 TO CODEVB_N) AS INTEGER, CODEV_BH(1 TO CODEVB_N) AS INTEGER ' the buttons (its units)
