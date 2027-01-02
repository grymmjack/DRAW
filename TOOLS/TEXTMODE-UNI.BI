''
' DRAW - TOOLS/TEXTMODE-UNI.BI
' =============================================================================
' The UNICODE kind of TEXTMODE layer (TMU_), PLANS/RETRO-LAYERS.md: text art for terminals of today.
' Its cells hold any character of 31 pages of 256 (TMU_NAMES: Latin, box drawing, quadrants,
' sextants, octants, Braille, symbols ...) and any colour: the layer's palette grows to 256 as
' colours are used (TM_nearest%). A character is a code, TM_code%: 0 - 255 as on an ANSI layer, else
' 256 * page + n; native/uni_cell.h has the pages, the mosaics, GNU Unifont's glyphs.
'   drawing   the tools paint parts of a cell: HALF 1 x 2, QUADRANT 2 x 2, SEXTANT 2 x 3, OCTANT 2 x 4,
'             BRAILLE 2 x 4 dots (TMU_RES). Hooked into TM_hb_convert% / TM_hb_quantize / TM_hb_snap% /
'             TM_fill% (TOOLS/TEXTMODE-HB)
'   picking   the TEXTMODE panel's KEYS section: the pages, a click types the character and makes it the brush
'   wide      Unifont draws many symbols twice as wide: such a character fills its cell and the blank one
'             right of it (TOOLS/TEXTMODE: TM_wide%, TM_tail%, TM_part, TM_put_wide%); no blank there: one
'             cell, halved. In a file a blank follows it, but none after those a terminal gives two columns
'   files     .utf8ans (24-bit colours), .txt (UTF-8) - in and out; every other format gets the nearest
'             ANSI cells (TMU_classic)
' QA: textmode-unicode.sh, DEV/vector/unit.cpp. Dump: TMU lines.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST TMU_ACT_FIRST = 3841, TMU_ACT_LAST = 3851
CONST TMU_ACT_KIND = 3841 ' the UNICODE kind (TM_ACT_KIND's fourth)
CONST TMU_ACT_RES = 3842  ' 3842 - 3846: HALF QUADRANT SEXTANT OCTANT BRAILLE
CONST TMU_ACT_PREV = 3847 ' the page of characters shown
CONST TMU_ACT_NEXT = 3848
CONST TMU_ACT_CODE = 3849 ' U+...: a character by its number
CONST TMU_ACT_ZOOM = 3850 ' the page's characters smaller, 3851 bigger
CONST TMU_HALF = 1, TMU_QUAD = 2, TMU_SEXT = 3, TMU_OCT = 4, TMU_BRAILLE = 5
CONST TMU_RES_NAMES = "HALF QUADRANT SEXTANT OCTANT BRAILLE"
' the pages, in the order of ASSETS/FONTS/UNIFONT/unifont-pages.bin (only ever add: cells keep the number)
CONST TMU_NAMES = "LATIN|LATIN EXTENDED A|IPA + SPACING LETTERS|GREEK|CYRILLIC|ARMENIAN + HEBREW|LATIN ADDITIONAL|PUNCTUATION + CURRENCY|ARROWS + NUMBER FORMS|MATH|TECHNICAL|ENCLOSED + OCR|BOX DRAWING + BLOCKS|SYMBOLS|DINGBATS|BRAILLE|MORE ARROWS + MATH|MORE MATH|SHAPES + ARROWS|OGHAM + RUNIC|SEXTANTS + LEGACY COMPUTING|LEGACY SUPPLEMENT|OCTANTS|LEGACY QUARTERS|CARDS + MAHJONG|ENCLOSED LETTERS|SHAPES EXTENDED|ARROWS EXTENDED|HALF WIDTH|MORE PUNCTUATION|MATH LETTERS|"

DIM SHARED TMU_RES AS INTEGER, TMU_PAGE AS INTEGER ' (page 0: the layer's font, CP437)
DIM SHARED TMU_GLY(1 TO 31) AS STRING, TMU_GW(1 TO 31) AS INTEGER, TMU_GH(1 TO 31) AS INTEGER
DIM SHARED TMU_WGLY(1 TO 31) AS STRING, TMU_WW(1 TO 31) AS INTEGER, TMU_WH(1 TO 31) AS INTEGER ' the wide ones over two cells
DIM SHARED TMU_SHEET AS LONG, TMU_SHEET_KEY AS STRING
DIM SHARED TMU_COLS AS INTEGER ' the panel's page: characters a row (16, or 8 / 4 when they are bigger)
TMU_COLS = 16
DIM SHARED TMU_ROWS AS INTEGER, TMU_TOP AS INTEGER, TMU_TOP_PAGE AS INTEGER ' the rows of it that show, the first character that shows and its page
TMU_ROWS = 16
TMU_RES = TMU_OCT: TMU_PAGE = 13
CONST TMU_KEEP_BLINK = 2 ' TMU_classic$: the first 16 colours, blinking ones still blinking
DIM SHARED TMU_CLIP_PAL AS STRING, TMU_CLIP_KIND AS INTEGER, TMU_CLIP_RICH AS INTEGER ' the copied block's colours (TMU_clip$)
