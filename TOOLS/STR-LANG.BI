''
' DRAW - TOOLS/STR-LANG.BI
' =============================================================================
' String languages (pure): the tokens of a small command language held in a string -
' QB64's DRAW now (TOOLS/DRAW-STR's DSTR_lex), PLAY's MML later - for an editor to
' colour, underline and explain. A lexer fills it: SLX_reset, then SLX_new% a token
' and SLX_put its characters. Every source character has a group (SLX_CLS, one byte
' each - a token's characters may differ: R is a move, its 20 a number) and a token
' (SLX_TID, 0 = none: blanks); a token has its first / last character, its group and
' a key the language's help looks up. Nothing here knows DRAW or PLAY.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST SLX_MAX = 8192 ' tokens kept (the rest of a longer source is left plain)

' Groups (a colour each in the editor). DRAW: the spec's highlight groups.
CONST SLX_G_PLAIN = 0   ' blanks, separators
CONST SLX_G_MOVE = 1    ' U D L R E F G H M
CONST SLX_G_PREFIX = 2  ' B N
CONST SLX_G_STATE = 3   ' C S A TA
CONST SLX_G_PAINT = 4   ' P
CONST SLX_G_CALL = 5    ' X
CONST SLX_G_NUMBER = 6  ' a command's numbers
CONST SLX_G_VAR = 7     ' VARPTR$(name)
CONST SLX_G_SYNTAX = 8  ' an expression's quotes, +, DRAW
CONST SLX_G_COMMENT = 9 ' ' to the end of the line
CONST SLX_G_BAD = 10    ' not the language
CONST SLX_GROUPS = 10

DIM SHARED SLX_SRC AS STRING ' the source lexed
DIM SHARED SLX_CLS AS STRING ' a byte per source character: its group
DIM SHARED SLX_TID AS STRING ' MKI$ per source character: its token (0 = none)
DIM SHARED SLX_N AS INTEGER  ' tokens
DIM SHARED SLX_TA(1 TO SLX_MAX) AS LONG    ' a token's first character
DIM SHARED SLX_TB(1 TO SLX_MAX) AS LONG    ' ... its last
DIM SHARED SLX_TG(1 TO SLX_MAX) AS INTEGER ' ... its group
DIM SHARED SLX_TK(1 TO SLX_MAX) AS STRING  ' ... its key for the help ("R", "TA", "VARPTR$" ...)
DIM SHARED SLX_BYTES AS LONG ' the length of what the language reads (DRAW: the string DRAW gets)

' The error the language's checker found, as a range to underline (SLX_set_error)
DIM SHARED SLX_ERR AS STRING
DIM SHARED SLX_EA AS LONG, SLX_EB AS LONG ' 0 = none
