''
' DRAW - TOOLS/TEXTMODE-FX.BI
' =============================================================================
' TEXTMODE transitions (PLANS/QB-HERITAGE.md stage 4): the ways DOS programs put a
' window or a whole screen up - explode / implode, wipe, dissolve, slide, fade - as
' frames of cells. Pure (it reads the TEXTMODE model of slot s only: its palette,
' half-block glyphs and iCE), so QA/unit/textmode-unit.bas tests it.
'
' Use: TMFX_window s, under$, win$, cols, rows - win$ laid over under$ (its empty
' cells let it show, its shadow cells recolour it) - or TMFX_screens s, a$, b$,
' cols, rows for one screen giving way to the next; then TMFX_frame$(style, d, k, n)
' for k = 0 (the first screen) to n (the second). The same steps backwards close it:
' an explode run backwards is an implode.
'
' The QB64 export of a screen with windows (TOOLS/QB-UI) writes a program that does
' the same sums (TMFX_hash%, the box rule), so what DRAW plays is what it plays.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST TMFX_CUT = 0      ' no steps: the second screen at once
CONST TMFX_EXPLODE = 1  ' the window grows from its middle, its frame and shadow with it
CONST TMFX_WIPE = 2     ' uncovered along d
CONST TMFX_DISSOLVE = 3 ' cell by cell, scattered
CONST TMFX_SLIDE = 4    ' moves into its place along d, as a drawer
CONST TMFX_FADE = 5     ' down to black, up again
CONST TMFX_N = 5

' directions (wipe, slide)
CONST TMFX_RIGHT = 0 ' left to right
CONST TMFX_LEFT = 1
CONST TMFX_DOWN = 2
CONST TMFX_UP = 3
CONST TMFX_OUT = 4   ' wipe only: from the middle out ...
CONST TMFX_IN = 5    ' ... from the edges in
CONST TMFX_LEVELS = 3 ' TMFX_dark%'s darkest level (black)

TYPE TMFX_OBJ
    slot AS INTEGER ' whose palette / glyphs the cells use
    cols AS INTEGER
    rows AS INTEGER
    c1   AS INTEGER ' what changes: the window's box (c2 < c1: nothing does)
    r1   AS INTEGER
    c2   AS INTEGER
    r2   AS INTEGER
END TYPE
DIM SHARED TMFX AS TMFX_OBJ
DIM SHARED TMFX_A AS STRING ' the first screen's cells
DIM SHARED TMFX_W AS STRING ' the window's own cells (screens: the second screen's)
DIM SHARED TMFX_B AS STRING ' the second screen's: W over A
DIM SHARED TMFX_DK(0 TO TMFX_LEVELS, 0 TO TM_PAL_MAX - 1) AS INTEGER ' colour k at darkness level l
