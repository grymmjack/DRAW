''
' DRAW - INPUT/ANS-PARSE.BI
' =============================================================================
' The ANSI interpreter's state (INPUT/ANS-PARSE.BM): the SGR-order palette and
' the cell grid every ANSI import / export shares. Nothing here reads any other
' DRAW name, so a unit test can include it alone.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST ANS_IMPORT_MAX_ROWS = 10000 ' runaway-cursor safety cap

' -----------------------------------------------------------------------------
' Standard 16-color ANSI palette, in SGR index order (0=black .. 15=white).
' Index maps directly: fg SGR n (30-37) -> n-30; bright (90-97) -> n-90+8.
' -----------------------------------------------------------------------------
DIM SHARED ANS_PAL(0 TO 15) AS _UNSIGNED LONG

' -----------------------------------------------------------------------------
' Cell grid — the intermediate representation shared by every export mode and
' produced by ANS_build_cells. One cell = one CP437 character position.
' -----------------------------------------------------------------------------
TYPE ANS_CELL
    ch    AS INTEGER        ' CP437 glyph: 223 ▀ (fg=top,bg=bottom) or 219 █ (solid)
    fg    AS _UNSIGNED LONG ' foreground RGB (top half, or whole cell if solid)
    bg    AS _UNSIGNED LONG ' background RGB (bottom half)
    fgIdx AS INTEGER        ' nearest ANS_PAL index for fg (16/iCE modes)
    bgIdx AS INTEGER        ' nearest ANS_PAL index for bg
END TYPE
REDIM SHARED ANS_CELLS(0, 0) AS ANS_CELL
DIM SHARED ANS_GRID_COLS      AS INTEGER
DIM SHARED ANS_GRID_ROWS      AS INTEGER
DIM SHARED ANS_PARSE_ROW_CAP  AS INTEGER ' > 0: parsers stop after this many rows (the file dialog's text-art thumbnails: 100 - R4-45); 0 = the whole file
' TRUE: ESC[2J clears the grid and homes the cursor, as a terminal does. Off for
' importing art (an ansimation file then shows every frame drawn over the last,
' as before); on to read a stream up to a point - the ansimation round trip.
DIM SHARED ANS_PARSE_CLEAR    AS INTEGER

' Snapshots (IMPORT ANSIMATION, TOOLS/ANSIMATE ANSM_decode%): with ANS_SNAP_N > 0
' the screen's top ANS_SNAP_W x ANS_SNAP_H cells are recorded once the stream
' has been read past each cut ANS_SNAP_AT(k) (byte offsets, ascending; a cut
' inside an escape sequence takes the screen after it). A screen is kept only
' when it differs from the last one kept: ANS_SNAP_OF(k) = cut k's screen in
' ANS_SNAP (0 = past ANS_SNAP_MAX). A screen is ANS_SNAP_CELL bytes a cell:
' the glyph (0 = never written), fg, bg (_MK$(_UNSIGNED LONG): RGB, as ANS_CELLS).
CONST ANS_SNAP_CELL = 9
REDIM SHARED ANS_SNAP_AT(1 TO 1) AS LONG
REDIM SHARED ANS_SNAP_OF(1 TO 1) AS LONG
REDIM SHARED ANS_SNAP(1 TO 1) AS STRING
DIM SHARED ANS_SNAP_N AS LONG     ' cuts (0 = no snapshots: a plain parse)
DIM SHARED ANS_SNAP_W AS INTEGER  ' the screen recorded: columns ...
DIM SHARED ANS_SNAP_H AS INTEGER  ' ... and rows
DIM SHARED ANS_SNAP_MAX AS LONG   ' keep at most this many screens (0 = no cap)
DIM SHARED ANS_SNAP_COUNT AS LONG ' screens kept
DIM SHARED ANS_SNAP_ROWS AS INTEGER ' rows down to the lowest written cell in any kept screen
DIM SHARED ANS_SNAP_LAST AS STRING  ' (the last snapshot taken: the next one = it + the rows written since)
DIM SHARED ANS_SNAP_LO AS LONG, ANS_SNAP_HI AS LONG ' ... rows written since it (HI < LO: none)
DIM SHARED ANS_SNAP_STOP AS INTEGER ' (ANS_SNAP_MAX screens kept and a new one: the rest of the stream cannot count)

ANS_palette_init
