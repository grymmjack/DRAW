''
' DRAW - TOOLS/QB-GFX-IO.BI
' =============================================================================
' QUICKBASIC HERITAGE, the document side (PLANS/QB-HERITAGE.md): BSAVE files in
' and out. The layouts are TOOLS/QB-GFX (pure).
'
'   in  - DRW_load sniffs the header (whatever the extension: .bsv .pic .scr
'         .p13 ...): SCREEN 13 screens and strips, CGA SCREEN 1 / 2, the four
'         plane files of SCREEN 7 / 8 / 9 / 12 (open any one), a lone plane,
'         &HB800 text pages (a TEXTMODE layer, INPUT/FILE-ANS ANS_parse_raw%).
'         The palette: a .pal / .apf file beside it, one saved after the 64,000
'         bytes, else the mode's own
'   out - File > QUICKBASIC > EXPORT SCREEN and --export NAME.bsv: the flattened
'         picture, or the TEXTMODE layer, for the SCREEN mode of its size. A
'         palette the mode does not start with goes in NAME.pal (6-bit R G B),
'         the 16-colour modes in NAME.blu .grn .red .int, and with LOADER=1
'         NAME-load.bas shows it
'
' Exports take a format and "KEY=VALUE" options (QBGX_OPTS), so the EXPORT dialog
' to come (its QB row: BSAVE, GET / PUT, DATA) calls the same routines.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST QBGX_ACT_BSAVE = 3400 ' File > QUICKBASIC > EXPORT SCREEN (BSAVE)...
CONST QBGX_ACT_GET = 3401   ' ... > EXPORT GET / PUT ARRAY (BSAVE)...
CONST QBGX_ACT_PAL = 3403   ' ... > EXPORT PALETTE (.PAL / DATA)...
CONST QBGX_ACT_TILE = 3404  ' ... > EXPORT PAINT TILE...
CONST QBGX_ACT_DATA = 3402  ' ... > EXPORT GET / PUT ARRAY AS A PROGRAM (DATA)...

CONST QBGX_BAS_HEAD = "' QuickBASIC picture code made with DRAW" ' a program's first line: an export replaces only its own

DIM SHARED QBGX_ERR AS STRING  ' why the last read / export failed
DIM SHARED QBGX_OPEN_FAILED AS STRING ' why the document's file did not open ("" = it did): a batch run stops on it (also set by DRW_load_from_png)
DIM SHARED QBGX_INFO AS STRING ' what it read / wrote, for the status line
DIM SHARED QBGX_OPTS AS STRING ' export options, "KEY=VALUE" + CHR$(0) each: SCREEN=13 (0 = from the picture), LOADER=1; GET arrays: MASK= 0 / 1 (default: when something is transparent), TRIM=, FLAT=1, DEMO=0; READ=9 reads an array as SCREEN 9's; PASSWORD= opens a DirectQB datafile made with one

' The last picture read (QBGX_read%): an index string and its palette
DIM SHARED QBGX_IDX AS STRING, QBGX_PAL AS STRING, QBGX_PW AS LONG, QBGX_PH AS LONG, QBGX_MODE AS INTEGER
DIM SHARED QBGX_FIT  AS DOUBLE ' QBGX_map_fixed&: the summed colour distance of its last match
DIM SHARED QBGX_CGA  AS INTEGER ' SCREEN 1's palette of the last export: 1 = cyan / magenta / white, 0 = green / red / yellow

' The picture QBGX_read% read, when it was GET arrays: 1 byte a pixel, 0 = nothing there
' ("" = all of it is picture), and its frames (FN of FW x FH, 0 = no sheet of frames)
DIM SHARED QBGX_BASPAL AS STRING ' the palette a .bas's DATA lines gave
DIM SHARED QBGX_PALN AS INTEGER ' colours QBGX_add_picture% has put in QBGX_BASPAL
DIM SHARED QBGX_QS_PICK AS INTEGER ' which screen of a QuickScreen library a text page read takes (0 = the first)
DIM SHARED QBGX_ALPHA AS STRING, QBGX_FN AS INTEGER, QBGX_FW AS LONG, QBGX_FH AS LONG

' The sprites of a GET / PUT file, read (QBGX_get_read%) or to write (QBGX_get_take%):
' their pixels as colour numbers, and 1 byte a pixel of mask (0 = transparent), "" = none
CONST QBGX_SP_MAX = 1024
DIM SHARED QBGX_SP(1 TO QBGX_SP_MAX) AS STRING, QBGX_SPM(1 TO QBGX_SP_MAX) AS STRING
DIM SHARED QBGX_SPW(1 TO QBGX_SP_MAX) AS LONG, QBGX_SPH(1 TO QBGX_SP_MAX) AS LONG, QBGX_SPN AS INTEGER
