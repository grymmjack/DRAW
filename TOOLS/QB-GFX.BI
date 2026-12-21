''
' DRAW - TOOLS/QB-GFX.BI
' =============================================================================
' QUICKBASIC HERITAGE, stage 1 (PLANS/QB-HERITAGE.md): the files QBasic /
' QuickBASIC / PDS / VBDOS programs kept their screens in. Pure - strings in,
' strings out, no DRAW globals - so QA/unit/qb-gfx-unit.bas tests it headless.
' The document side (open, export, dialogs) is TOOLS/QB-GFX-IO.
'
' A BSAVE file = &HFD, segment, offset, length (words, low byte first), then
' that much memory; DOS QB adds a &H1A, some programs a few bytes more. What
' the memory is depends on where it came from:
'   &HA000 - VGA / EGA graphics: SCREEN 13 (a byte a pixel, 320 a row) or ONE
'            plane of a 16-colour screen (a bit a pixel), a file per plane
'   &HB800 - CGA graphics (SCREEN 1 / 2: even rows, then odd rows at &H2000)
'            or a text page (character + attribute pairs, 80 or 40 a row)
'   other  - an array: what GET stores (QBG_get_*), or a program's own data
'
' A picture here is an "index string": width * height bytes, row by row, each a
' colour number.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST QBG_K_NONE = 0  ' not a BSAVE file
CONST QBG_K_TEXT = 1  ' a text page (&HB800 / &HB000)
CONST QBG_K_S13 = 2   ' SCREEN 13 rows (&HA000)
CONST QBG_K_CGA = 3   ' SCREEN 1 or 2 (&HB800, 16,000 bytes and up)
CONST QBG_K_PLANE = 4 ' one plane of SCREEN 7 / 8 / 9 / 12, or SCREEN 11 (&HA000)
CONST QBG_K_ARRAY = 5 ' anything else: a GET array, or data
CONST QBG_K_LIB = 6   ' no BSAVE file: a library's own (DirectQB font / cursor / datafile)

DIM SHARED QBG_SEG AS LONG, QBG_OFS AS LONG, QBG_LEN AS LONG ' the last QBG_head%'s header (LEN: the bytes there are)
DIM SHARED QBG_W AS LONG, QBG_H AS LONG ' the size of the picture the last decode gave

' The GET records QBG_get_scan! / QBG_get_walk% found: where each starts in the body
CONST QBG_REC_MAX = 1024
DIM SHARED QBG_REC(1 TO QBG_REC_MAX) AS LONG, QBG_NREC AS INTEGER
DIM SHARED QBG_MISSING AS LONG ' QBG_design$: items whose image was not there
DIM SHARED QBG_QS_END AS LONG ' QBG_qs_screen$: where the screen it read ends
