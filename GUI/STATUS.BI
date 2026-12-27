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

' Font handle for status bar
DIM SHARED STATUS_FONT AS LONG
CONST STATUS_FONT_SIZE = 8

