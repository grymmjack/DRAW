''
' DRAW - TOOLS/QB-UI.BI
' =============================================================================
' File > QUICKBASIC > EXPORT SCREEN + WINDOWS (PLANS/QB-HERITAGE.md stage 4: "a
' screen with its windows as save / restore code, so a designed UI runs, not just
' shows"): the TEXTMODE layers of a grid as a QuickBASIC / QB64 program. The lowest
' visible one is the screen, every visible one above it on the same grid a window
' (its name the layer's; a style named in it - "HELP (WIPE DOWN)" - is its FX).
' The program POKEs the screen into text memory (&HB800), keeps what a window
' covers when it opens and puts it back when it closes, with DRAW's transitions
' (TOOLS/TEXTMODE-FX: the same sums, so it plays as ANIM > TRANSITION TO FRAMES
' shows). QuickBASIC 4.5 / PDS 7.1 syntax; QB64 runs it as it is.
'
' Options (QBGX_OPTS = --export-set): FX= (EXPLODE) the windows' FX, DIR=, STEPS=
' (8), DELAY= (0.03 s a step). CLI: --export NAME.ui.bas.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST QBUI_ACT = 3405 ' File > QUICKBASIC > EXPORT SCREEN + WINDOWS (PROGRAM)...
CONST QBUI_CHUNK = 40 ' cells a DATA string (160 hex digits: a line stays under QuickBASIC's 255)
