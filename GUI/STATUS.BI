''
' DRAW - GUI/STATUS.BI
' =============================================================================
' UDT for status.
'
' @todo
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' Global variables to store swatch positions
DIM SHARED STATUS_TRANS_SWATCH_X AS INTEGER
DIM SHARED STATUS_TRANS_SWATCH_Y AS INTEGER
DIM SHARED STATUS_FG_SWATCH_X    AS INTEGER
DIM SHARED STATUS_WS_BADGE_X1    AS INTEGER ' [WS: name] badge bounds (click = workspace switcher); X2 < X1 = none
DIM SHARED STATUS_WS_BADGE_X2    AS INTEGER
DIM SHARED STATUS_FG_SWATCH_Y    AS INTEGER

' The INSPECTOR's button (Rick 2026-12-24: "that's where it is in the web browser inspectors"):
' left of the palette name, over the color strip and the status bar; with the strip on another
' edge (or off) at the right end of the status bar. STATUS_insp_place says where.
CONST STATUS_INSP_ROOM = 23 ' what the color strip leaves for it
CONST STATUS_INSP_TIPID = 851 ' its tooltip's id (GUI/TOOLTIP)
' [macOS] the window's bottom right corner is round and takes a press as a resize: the bar's end stays clear of it
$IF MAC THEN
    CONST STATUS_CORNER = 10
$ELSE
    CONST STATUS_CORNER = 0
$END IF
DIM SHARED STATUS_INSP_X1    AS INTEGER ' X2 < X1 = not there
DIM SHARED STATUS_INSP_Y1    AS INTEGER
DIM SHARED STATUS_INSP_X2    AS INTEGER
DIM SHARED STATUS_INSP_Y2    AS INTEGER
DIM SHARED STATUS_INSP_TALL  AS INTEGER ' over both rows: the 16 x 16 picture, else the 9 x 9
DIM SHARED STATUS_INSP_BIG   AS LONG ' IMAGES/STATUS/inspector.png, inspector-small.png (0 = the letter i)
DIM SHARED STATUS_INSP_SMALL AS LONG
DIM SHARED STATUS_BG_SWATCH_X    AS INTEGER
DIM SHARED STATUS_BG_SWATCH_Y    AS INTEGER

' Transient status message (STATUS_flash): shown after the tool name until
' STATUS_FLASH_UNTIL (TIMER seconds); DRAW.BAS clears it and repaints on expiry.
DIM SHARED STATUS_MENU_SAYS   AS STRING ' the open menu's lit row, as the bar shows it (MENU_status$)
DIM SHARED STATUS_FLASH_MSG   AS STRING
DIM SHARED STATUS_FLASH_UNTIL AS DOUBLE

' The bar's parts (STATUS_cell): X Y, ZOOM, SIZE ..., each in its own place with a line between
CONST STC_TEXT = 0, STC_POS = 1 ' (only read)
CONST STC_ZOOM = 2, STC_SIZE = 3, STC_GRID = 4, STC_OPACITY = 5, STC_BRUSH = 6 ' (a click opens a list)
CONST STC_MAX = 12, STC_PAD = 4
DIM SHARED STC_N AS INTEGER, STC_TOOL_X2 AS INTEGER ' how many; the right end of the brush's name + size (-1: not the brush)
DIM SHARED STC_KIND(1 TO STC_MAX) AS INTEGER, STC_W(1 TO STC_MAX) AS INTEGER ' its kind, the width it keeps at least
DIM SHARED STC_X1(1 TO STC_MAX) AS INTEGER, STC_X2(1 TO STC_MAX) AS INTEGER ' where it is (X2 < X1 = no room)
DIM SHARED STC_LONG(1 TO STC_MAX) AS STRING, STC_SHORT(1 TO STC_MAX) AS STRING

' Font handle for status bar
DIM SHARED STATUS_FONT AS LONG
CONST STATUS_FONT_SIZE = 8

