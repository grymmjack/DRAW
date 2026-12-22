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
