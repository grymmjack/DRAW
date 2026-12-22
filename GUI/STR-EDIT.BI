''
' DRAW - GUI/STR-EDIT.BI
' =============================================================================
' A code editor for the string languages (TOOLS/STR-LANG): a box of text in the 8x8
' monospace font, each character in its SLX_ group's colour (THEME.STRED_*), the
' checker's error underlined, the token under the pointer marked. Wraps at its width
' (a long DRAW string has no line breaks), scrolls, caret + selection by keys and the
' mouse, Ctrl+A / C / X / V. Knows no language: its host lexes the text into SLX_
' before SED_render (DSTR_lex for DRAW), and does undo (DRAW's history) and Ctrl+Z / Y.
' One SED_OBJ per editor, passed to every SED_ call. Coordinates are its host
' panel's units.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST SED_CW = 8  ' a character's width (_FONT 8)
CONST SED_CH = 8  ' ... height
CONST SED_LH = 10 ' a line's height
CONST SED_PAD = 3 ' inside the box's edge
CONST SED_SB = 3  ' the scroll bar's width (shown when it scrolls)

TYPE SED_OBJ
    txt     AS STRING
    caret   AS LONG    ' the insertion point: 0 = before the first character
    anchor  AS LONG    ' the selection's other end (= caret: no selection)
    x       AS INTEGER ' its box
    y       AS INTEGER
    w       AS INTEGER
    h       AS INTEGER
    top     AS LONG    ' the first line shown (0-based)
    focus   AS INTEGER ' it has the keyboard
    drag    AS INTEGER ' a mouse press in it is selecting
    hoverAt AS LONG    ' the character under the pointer (1-based, 0 = none)
    blink   AS DOUBLE  ' TIMER when the caret last moved: solid a moment, then it blinks
    wantCol AS LONG    ' the column Up / Down keep to (-1 = the caret's own)
    lines   AS STRING  ' MKL$ per line: its first character (0-based) - SED_wrap
    cols    AS INTEGER ' characters a line holds
    rows    AS INTEGER ' lines the box shows
    edits   AS LONG    ' counts changes to txt (its host compares)
    clickT  AS DOUBLE  ' the last press: a second one soon on the same place selects its token
    clickAt AS LONG
    hint    AS STRING  ' shown dim while it is empty
    markA   AS LONG    ' a range its host marks (1-based, inclusive; 0 = none): a debugger's step
    markB   AS LONG
END TYPE
