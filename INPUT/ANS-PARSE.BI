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

ANS_palette_init
