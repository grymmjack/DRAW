''
' DRAW - TOOLS/DRAW-STR.BI
' =============================================================================
' DRAW STRING layers (PLANS/DRAW-STRING.md): the string side, pure - reads no DRAW
' global, so QA/unit/draw-str-unit.bas tests it headless against QB64-PE's own DRAW.
'
' A source is a plain DRAW string ("C14 R20 D20") or a QB64 string expression of
' literals and VARPTR$(name) joined by + ("R=" + VARPTR$(size%) + "D10"), a leading
' DRAW allowed - or the two mixed: plain DRAW text with VARPTR$(name) right in it
' ("N15 X + VARPTR$(T$)", "R=VARPTR$(n) D10"), the + beside a VARPTR$ / quote optional. DSTR_parse% reads it; DSTR_compile% checks it the way QB64-PE's
' sub_draw / draw_num (libqb.cpp) read a string - every error(5) they raise, with its
' place - and makes the string to hand DRAW: palette colours translated, each variable
' a mark (CHR$(1) + slot: =VARPTR$ of a number, CHR$(2) + slot: X + VARPTR$ of a
' string) that the caller swaps for VARPTR$ of its own variables (DSTR_NUM / DSTR_STR
' hold their values). Then nothing QB64 would refuse ever reaches it.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST DSTR_VAR_MAX = 16 ' VARPTR$ variables in a source
CONST DSTR_NUM_MAX = 24 ' number slots (one for each =VARPTR$ used, and the start's five)
CONST DSTR_STR_MAX = 8  ' string slots (X + VARPTR$)

CONST DSTR_REF_ROWS = 12 ' the reference card's rows (DSTR_ref$)
CONST DSTR_STEP_MAX = 4096 ' steps kept for the step-through (more draw, but are not steps)

CONST DSTR_K_NUM = 1 ' a variable read by = (a number)
CONST DSTR_K_STR = 2 ' ... by X (a DRAW substring)

CONST DSTR_RGB = 0     ' C / P numbers as QB64 takes them on a 32-bit image
CONST DSTR_PALETTE = 1 ' C / P numbers are indexes into the palette given

' DSTR_parse%: the source as the characters DRAW reads, a variable as CHR$(1) + its index
DIM SHARED DSTR_S AS STRING     ' the stream
DIM SHARED DSTR_AT AS STRING    ' MKL$ per stream character: its place in the source (1-based)
DIM SHARED DSTR_EXPR AS INTEGER ' TRUE: the source was an expression ("..." + VARPTR$(...))
DIM SHARED DSTR_VN AS INTEGER
DIM SHARED DSTR_VNAME(1 TO DSTR_VAR_MAX) AS STRING ' as written: size%
DIM SHARED DSTR_VKIND(1 TO DSTR_VAR_MAX) AS INTEGER ' DSTR_K_*
DIM SHARED DSTR_VVAL(1 TO DSTR_VAR_MAX) AS STRING ' its value (DSTR_set_var)

' What went wrong (DSTR_parse% / DSTR_compile% FALSE)
DIM SHARED DSTR_ERR AS STRING
DIM SHARED DSTR_ERR_AT AS LONG ' its place in the source (1-based; 0 = none)
DIM SHARED DSTR_FIX AS LONG ' a VARPTR$ with no = before it (DSTR_parse%): its place, 0 = none - DSTR_vp_fix$ writes the = (Rick 2026-12-22: P=VARPTR$(F),VARPTR$(B))

' DSTR_compile%: the string for DRAW and its slots' values
DIM SHARED DSTR_OUT AS STRING
DIM SHARED DSTR_NN AS INTEGER, DSTR_SN AS INTEGER
DIM SHARED DSTR_NUM(1 TO DSTR_NUM_MAX) AS DOUBLE
DIM SHARED DSTR_STR(1 TO DSTR_STR_MAX) AS STRING
DIM SHARED DSTR_CMDS AS LONG ' commands read (moves, colours ...) - 0 = a string that draws nothing

' DSTR_compile%'s steps (the step-through, PLANS/DRAW-STRING.md phase 3): every command in
' the order DRAW runs it - an X's substring after the X, one level deeper - and DSTR_FLAT,
' DSTR_OUT with each X's substring put in its place (DRAW reads an X the same way), so
' LEFT$(DSTR_FLAT, DSTR_STEP_FLAT(h)) draws the first h steps. A B / N prefix belongs to
' the command after it; blanks are no step.
DIM SHARED DSTR_FLAT AS STRING
DIM SHARED DSTR_FLAT0 AS LONG     ' its start's length (BM x,y C S TA: step 0)
DIM SHARED DSTR_STEPS AS LONG     ' steps kept (at most DSTR_STEP_MAX)
DIM SHARED DSTR_STEP_FLAT(1 TO DSTR_STEP_MAX) AS LONG   ' DSTR_FLAT's length after it
DIM SHARED DSTR_STEP_DEPTH(1 TO DSTR_STEP_MAX) AS INTEGER ' 0 = the string, 1 = in an X's substring
DIM SHARED DSTR_STEP_A(1 TO DSTR_STEP_MAX) AS LONG      ' its first / last character in the source (a substring's: its X)
DIM SHARED DSTR_STEP_B(1 TO DSTR_STEP_MAX) AS LONG
DIM SHARED DSTR_STEP_TXT(1 TO DSTR_STEP_MAX) AS STRING  ' as written, blanks out, a variable by its name
DIM SHARED DSTR_STEP_SUB(1 TO DSTR_STEP_MAX) AS STRING  ' the substring's variable ("" = the string)
DIM SHARED DSTR_STEP_TA(1 TO DSTR_STEP_MAX) AS DOUBLE   ' the pen after it: angle (A n = n x 90), scale, colour (as drawn)
DIM SHARED DSTR_STEP_S(1 TO DSTR_STEP_MAX) AS DOUBLE
DIM SHARED DSTR_STEP_C(1 TO DSTR_STEP_MAX) AS DOUBLE
' Each step's stroke (the pen's path, worked out as sub_draw does - 32-bit, aspect 1: the
' vectors turned by TA, a unit S/4 pixels, an absolute M unscaled): where it went from and
' to (canvas px, floats), and what it was - DSTR_SK_NONE (no move: C, S, TA, A, X), _LINE (a
' drawn line), _MOVE (B: the pen went, nothing drawn), _FILL (P, at x0,y0).
CONST DSTR_SK_NONE = 0, DSTR_SK_LINE = 1, DSTR_SK_MOVE = 2, DSTR_SK_FILL = 3
' Import (phase 5): the DRAW statements of a QB64 program (DSTR_scan_bas%)
CONST DSTR_IMP_MAX = 64
DIM SHARED DSTR_IMP_N AS INTEGER, DSTR_IMP_SKIPPED AS INTEGER, DSTR_IMP_WHY AS STRING ' found; left out (the first one's reason)
DIM SHARED DSTR_IMP_SRC(1 TO DSTR_IMP_MAX) AS STRING  ' each as a source: plain DRAW, or literals + VARPTR$ joined by +
DIM SHARED DSTR_IMP_VARS(1 TO DSTR_IMP_MAX) AS STRING ' its VARPTR$ variables' values: "name=value" + LF each
DIM SHARED DSTR_IMP_LN(1 TO DSTR_IMP_MAX) AS LONG     ' its line in the file
DIM SHARED DSTR_IMP_RAW(1 TO DSTR_IMP_MAX) AS STRING  ' its expression as written (upper case: DRAW HOUSE$ -> "HOUSE$")
DIM SHARED DSTR_IMP_ORD(1 TO DSTR_IMP_MAX) AS INTEGER ' which DRAW of the program it is (1 = the first, those left out counted too)
DIM SHARED DSTR_IMP_ALL AS INTEGER                     ' every DRAW statement, read or left out
' A linked file's string (DSTR_link_pick%): the source, its VARPTR$ variables' "name=value" lines
DIM SHARED DSTR_LINK_SRC AS STRING, DSTR_LINK_VARS AS STRING
DIM SHARED DSTR_IMP_HASXY(1 TO DSTR_IMP_MAX) AS INTEGER, DSTR_IMP_X(1 TO DSTR_IMP_MAX) AS DOUBLE, DSTR_IMP_Y(1 TO DSTR_IMP_MAX) AS DOUBLE ' a PSET / PRESET (x, y) since the last DRAW
DIM SHARED DSTR_IMP_SW AS LONG, DSTR_IMP_SH AS LONG, DSTR_IMP_RGB AS INTEGER ' its SCREEN's size (0 = not known), 32-bit colours
DIM SHARED DSTR_SYM_N AS INTEGER, DSTR_SYM_K(1 TO 256) AS STRING, DSTR_SYM_V(1 TO 256) AS STRING ' the program's simple assignments (NAME, its value)
' Tracing pixels (DSTR_trace$): the start, colours, pixels, the mode it chose
CONST DSTR_TR_COLS_MAX = 256 ' colours a traced picture may have (more: it is no pixel art - DSTR_ERR)
CONST DSTR_TR_PX_MAX = 1048576 ' lit pixels it traces at most
DIM SHARED DSTR_TR_X AS LONG, DSTR_TR_Y AS LONG, DSTR_TR_RGB AS INTEGER, DSTR_TR_COLS AS INTEGER, DSTR_TR_PX AS LONG, DSTR_TR_SOFT AS LONG
DIM SHARED DSTR_TR_COL(0 TO DSTR_TR_COLS_MAX - 1) AS _UNSIGNED LONG ' the colours, in the order they are drawn
DIM SHARED DSTR_TB AS STRING, DSTR_TBN AS LONG ' its output buffer (DSTR_tb_add)
' SVG to DRAW (DSTR_svg$): what it made - the size in pixels, the start, shapes drawn / left out, colours
DIM SHARED DSTR_SVG_W AS LONG, DSTR_SVG_H AS LONG, DSTR_SVG_X AS LONG, DSTR_SVG_Y AS LONG, DSTR_SVG_N AS LONG, DSTR_SVG_SKIP AS LONG
DIM SHARED DSTR_SVG_C0 AS _UNSIGNED LONG, DSTR_SVG_COLS AS INTEGER, DSTR_SVG_RGB AS INTEGER, DSTR_SVG_SKIPPED AS STRING
DIM SHARED DSTR_SVM(0 TO 5) AS DOUBLE ' the current transform: x' = a x + c y + e, y' = b x + d y + f
DIM SHARED DSTR_SV_CX AS LONG, DSTR_SV_CY AS LONG, DSTR_SV_HAVE AS INTEGER, DSTR_SV_RD AS INTEGER, DSTR_SV_RN AS LONG, DSTR_SV_TOL AS DOUBLE
DIM SHARED DSTR_SV_CUR AS _UNSIGNED LONG, DSTR_SV_CURSET AS INTEGER, DSTR_SV_WANT AS STRING ' the colour asked for, its C (written before the next drawn move)
DIM SHARED DSTR_SV_PEND AS INTEGER, DSTR_SV_WX AS LONG, DSTR_SV_WY AS LONG ' a pen-up move not written yet (moves in a row are one BM)
CONST DSTR_REC_TOL = 0.5 ' recording: a stroke's point this near the line past it goes (DSTR_rec_encode$)
DIM SHARED DSTR_STEP_K(1 TO DSTR_STEP_MAX) AS INTEGER
DIM SHARED DSTR_STEP_X0(1 TO DSTR_STEP_MAX) AS SINGLE, DSTR_STEP_Y0(1 TO DSTR_STEP_MAX) AS SINGLE
DIM SHARED DSTR_STEP_X1(1 TO DSTR_STEP_MAX) AS SINGLE, DSTR_STEP_Y1(1 TO DSTR_STEP_MAX) AS SINGLE
DIM SHARED DSTR_STEP_PX(1 TO DSTR_STEP_MAX) AS SINGLE, DSTR_STEP_PY(1 TO DSTR_STEP_MAX) AS SINGLE ' the pen after it (N: back where it was)
DIM SHARED DSTR_PX AS DOUBLE, DSTR_PY AS DOUBLE ' the pen while reading
DIM SHARED DSTR_PB AS INTEGER, DSTR_PN AS INTEGER ' a B / N prefix waiting for its move
DIM SHARED DSTR_SG_K AS INTEGER, DSTR_SG_X0 AS DOUBLE, DSTR_SG_Y0 AS DOUBLE, DSTR_SG_X1 AS DOUBLE, DSTR_SG_Y1 AS DOUBLE ' the command being read's stroke (DSTR_step_rec takes it)
DIM SHARED DSTR_ST_TA AS DOUBLE, DSTR_ST_S AS DOUBLE, DSTR_ST_C AS DOUBLE ' the pen's state while reading (step 0: the start's)
DIM SHARED DSTR_ST0_TA AS DOUBLE, DSTR_ST0_S AS DOUBLE, DSTR_ST0_C AS DOUBLE

' The reader's state (DSTR_compile% and what it calls)
DIM SHARED DSTR_I AS LONG          ' where it is in the stream being read
DIM SHARED DSTR_CUR AS STRING      ' that stream
DIM SHARED DSTR_CUR_AT AS STRING   ' its places in the source
DIM SHARED DSTR_N_INV AS INTEGER, DSTR_N_UNDEF AS INTEGER, DSTR_N_VAR AS INTEGER ' draw_num's flags; the number was a variable's
DIM SHARED DSTR_N_TXT AS STRING    ' the characters draw_num read (a variable: its mark)
DIM SHARED DSTR_N_VI AS INTEGER    ' ... the variable
DIM SHARED DSTR_MODE AS INTEGER, DSTR_PAL AS STRING ' colours: DSTR_RGB / DSTR_PALETTE, the palette (MKL$ each)
DIM SHARED DSTR_SUB AS STRING      ' "" = the source; else the variable whose substring is being read
