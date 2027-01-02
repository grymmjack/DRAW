''
' DRAW - GUI/TEXTCONV.BI
' =============================================================================
' CONVERT TO > ANSI... / ASCII... / PETSCII... / UNICODE... / VT-52... / ATASCII... (R4-49, Rick 2026-12-08: "a ANSI
' converter, ASCII converter and PETSCII converter for DRAW though like
' ~/git/kaleidotron has - so then I could generate AI art, right click on the AI
' layer, convert to > ASCII, ANSI, PETSCII"): a picture layer becomes a new
' TEXTMODE layer above it - the other way from RASTERIZE TEXT.
'
' The matching is native/textconv.h (-O3): PETSCII (ported from kaleidotron's
' thumb.rs) = one screen colour, per cell the best C=64 glyph + FG. ANSI and ASCII
' (rewritten 2026-12-08, Rick: "the ANSI conversion sucks ... the petscii is
' AWESOME") use a shape matcher: every glyph's real bitmap scored against the cell
' in OKLab with its best FG / BG solved, plus cell error diffusion. ANSI = shades /
' half blocks (or the whole font) in FG / BG; ASCII = characters by ink on the
' picture's lightness, coloured by its hue. GUI/TEXTCONV.BM (TC_) is the dialog (options + live preview) and makes
' the layer. The window is one UX form (GUI/UX-WINDOW): TC_html$ / TC_push / TC_pull%.
' =============================================================================
$INCLUDEONCE

DECLARE LIBRARY "../native/textconv"
    SUB gj_tc_ansi (BYVAL src AS _OFFSET, BYVAL sw AS LONG, BYVAL sh AS LONG, BYVAL cols AS LONG, BYVAL rows AS LONG, BYVAL gw AS LONG, BYVAL gh AS LONG, BYVAL glyphs AS _OFFSET, BYVAL pal AS _OFFSET, BYVAL palN AS LONG, BYVAL prm AS _OFFSET, BYVAL allowed AS _OFFSET, BYVAL outP AS _OFFSET)
    SUB gj_tc_petscii (BYVAL src AS _OFFSET, BYVAL sw AS LONG, BYVAL sh AS LONG, BYVAL cols AS LONG, BYVAL rows AS LONG, BYVAL gw AS LONG, BYVAL gh AS LONG, BYVAL glyphs AS _OFFSET, BYVAL pal AS _OFFSET, BYVAL palN AS LONG, BYVAL purity AS SINGLE, BYVAL bgIdx AS LONG, BYVAL allowed AS _OFFSET, BYVAL useP AS _OFFSET, BYVAL outP AS _OFFSET, BYVAL bgOut AS _OFFSET)
    SUB gj_tc_ascii (BYVAL src AS _OFFSET, BYVAL sw AS LONG, BYVAL sh AS LONG, BYVAL cols AS LONG, BYVAL rows AS LONG, BYVAL gw AS LONG, BYVAL gh AS LONG, BYVAL glyphs AS _OFFSET, BYVAL pal AS _OFFSET, BYVAL palN AS LONG, BYVAL flags AS LONG, BYVAL ink AS LONG, BYVAL paper AS LONG, BYVAL onlyP AS _OFFSET, BYVAL onlyN AS LONG, BYVAL prm AS _OFFSET, BYVAL allowed AS _OFFSET, BYVAL outP AS _OFFSET)
    SUB gj_tc_adjust (BYVAL img AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL prm AS _OFFSET)
    SUB gj_tc_shrink (BYVAL src AS _OFFSET, BYVAL sw AS LONG, BYVAL sh AS LONG, BYVAL dst AS _OFFSET, BYVAL dw AS LONG, BYVAL dh AS LONG)
    SUB gj_tc_render (BYVAL cells AS _OFFSET, BYVAL cols AS LONG, BYVAL rows AS LONG, BYVAL glyphs AS _OFFSET, BYVAL gw AS LONG, BYVAL gh AS LONG, BYVAL pal AS _OFFSET, BYVAL palN AS LONG, BYVAL dst AS _OFFSET, BYVAL dw AS LONG, BYVAL dh AS LONG, BYVAL nine AS LONG)
END DECLARE
DECLARE LIBRARY "../native/soft_blur"
    SUB gj_soft_blur (BYVAL img AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL radius AS SINGLE, BYVAL gauss AS LONG)
END DECLARE
DECLARE LIBRARY "../native/unicode_conv"
    FUNCTION uv_convert& (BYVAL src AS _OFFSET, BYVAL sw AS LONG, BYVAL sh AS LONG, BYVAL cols AS LONG, BYVAL rows AS LONG, BYVAL gw AS LONG, BYVAL gh AS LONG, BYVAL atlas AS _OFFSET, BYVAL way AS LONG, BYVAL colours AS LONG, BYVAL fix AS _OFFSET, BYVAL fixN AS LONG, BYVAL codes AS _OFFSET, BYVAL codeN AS LONG, BYVAL behind AS LONG, BYVAL useP AS _OFFSET, BYVAL cells AS _OFFSET, BYVAL pal AS _OFFSET)
    FUNCTION uv_code& (BYVAL way AS LONG, BYVAL bits AS LONG)
    SUB uv_sheet (BYVAL codes AS _OFFSET, BYVAL atlas AS _OFFSET, BYVAL gw AS LONG, BYVAL gh AS LONG, BYVAL bw AS LONG, BYVAL dst AS _OFFSET)
    SUB uv_render (BYVAL cells AS _OFFSET, BYVAL cols AS LONG, BYVAL rows AS LONG, BYVAL atlas AS _OFFSET, BYVAL gw AS LONG, BYVAL gh AS LONG, BYVAL pal AS _OFFSET, BYVAL dst AS _OFFSET, BYVAL dw AS LONG, BYVAL dh AS LONG)
END DECLARE

CONST TC_ANSI = 0
CONST TC_ASCII = 1
CONST TC_PETSCII = 2
CONST TC_UNICODE = 3        ' TC_OUT is the layer's own cells then (native/unicode_conv.h), TC_PAL its colours
CONST TC_VT52 = 4          ' Atari ST: its 16 / 4 / 2 colors, no blocks and shades
CONST TC_ATASCII = 5       ' the 8-bit Ataris: letters and screen in one hue, matched by light and dark (atx_gray)
CONST TC_KINDS = 6
CONST TC_ACT_VT52 = 1015   ' ...and 1016: ATASCII
CONST TC_ACT_UNICODE = 2834
CONST TC_WAY_LETTERS = 5    ' uway: HALF QUADRANT SEXTANT OCTANT BRAILLE LETTERS
CONST TC_PAGES_START = 4097 ' upages: LATIN (1) and BOX DRAWING + BLOCKS (13)
CONST TC_ACT_ANSI = 2830    ' 2830-2832: CONVERT TO > ANSI... / ASCII... / PETSCII... (+ TC_*)
CONST TC_CELL_CLEAR = 16777216 ' native out: bit 24, the source was see-through there

' ASCII flags (gj_tc_ascii); which characters: TC_MASK, the CHARACTERS grid
CONST TC_AF_COLOUR = 16
CONST TC_AF_INVERT = 32

' The options (kept for the session: the next convert starts where the last left).
' Every slider is a row of the TC_SL table below (key, label, range, step, default,
' kinds); TC_get! / TC_put read and write them by key - the sliders, presets and
' QA all go through those.
TYPE TC_OPTS
    kind    AS INTEGER ' TC_*
    cols    AS INTEGER ' 0 = the canvas / the cell (fits it exactly)
    font8   AS INTEGER ' ANSI / ASCII: QB64 8x8 (else 8x16)
    shifted AS INTEGER ' PETSCII: the shifted (lower case) set
    ' all kinds, before matching: kaleidotron's adjustments (gj_tc_adjust prm order)
    aBri    AS SINGLE  ' brightness -1..1
    aCon    AS SINGLE  ' contrast -1..1
    aGam    AS SINGLE  ' gamma 0.1..3 (1 = as it is)
    aSha    AS SINGLE  ' shadows -2..2
    aHil    AS SINGLE  ' highlights -2..2
    aPos    AS SINGLE  ' posterize: levels (< 2 = off)
    aInv    AS SINGLE  ' invert 0..1
    aHue    AS SINGLE  ' hue -1..1
    aSat    AS SINGLE  ' saturation -1..3
    aVib    AS SINGLE  ' vibrance -1..3
    aShp    AS SINGLE  ' sharpen 0..4
    aBlur   AS SINGLE  ' blur, first of all: its radius in pixels of the text art, 0..16
    aBlurK  AS INTEGER ' 0 BOX, 1 GAUSSIAN
    dither  AS SINGLE  ' ANSI 0-1: cell error diffusion
    smooth  AS SINGLE  ' ANSI 0-3
    detail  AS SINGLE  ' ANSI 0-5
    allGl   AS SINGLE  ' ANSI 0-1: the whole font too (0 = blocks only)
    adither AS SINGLE  ' ASCII 0-1
    adetail AS SINGLE  ' ASCII 0-5
    halves  AS INTEGER ' ANSI half blocks
    shade1  AS INTEGER ' ANSI light / medium / dark shade
    shade2  AS INTEGER
    shade3  AS INTEGER
    ice     AS INTEGER ' ANSI: BG 8-15 too
    nine    AS INTEGER ' ANSI / ASCII: 9 px cells (VGA's ninth column; a stamp: the layer's) - not in presets
    ' kaleidotron's controls, ADDED to the ones above (Rick 2026-12-08: "don't lose what we
    ' have but suplement it") - their defaults give today's results exactly
    rows    AS INTEGER ' 0 = the rows keep the picture's shape (COLUMNS' partner)
    sqOn    AS INTEGER ' ANSI: the small square 254 (on)
    hbUp    AS INTEGER ' ANSI: each half block, under HALF BLOCKS (on)
    hbDn    AS INTEGER
    hbLt    AS INTEGER
    hbRt    AS INTEGER
    uLight  AS SINGLE  ' ANSI: how often each shade / half block is used, 0..1 (0.5 = as it is)
    uMedium AS SINGLE
    uDark   AS SINGLE
    uSquare AS SINGLE
    uUp     AS SINGLE
    uDn     AS SINGLE
    uLt     AS SINGLE
    uRt     AS SINGLE
    aspect  AS INTEGER ' MAINTAIN ASPECT: COLUMNS and ROWS both set = the picture's shape kept, centred in that grid
    autoH   AS INTEGER ' FIT's AUTO HEIGHT: FIT keeps the columns chosen, the rows to the picture's shape (dialog state)
    swap    AS INTEGER ' ANSI: INVERT - FG / BG swapped in every cell (kaleidotron's shade_invert)
    c64pal  AS INTEGER ' PETSCII: TC_PAL_C64 / PEPTO / PETMATE / VICE (kaleidotron's palettes)
    purity  AS SINGLE  ' PETSCII 0 (block glyphs) - 1 (the whole set)
    bgAuto  AS INTEGER ' PETSCII: the screen colour picked
    bg      AS INTEGER ' PETSCII: ...else this one (C=64 order)
    aflags  AS LONG    ' ASCII: TC_AF_*
    uway    AS INTEGER ' UNICODE: what a cell is drawn with, 0-5
    ucol    AS INTEGER ' UNICODE: 0 any colour (24-BIT), 1 xterm's 256, 2 the palette strip's
    upages  AS LONG    ' UNICODE, LETTERS: the pages used, bit 0 = page 1 (TMU_NAMES)
    vscr    AS INTEGER ' VT-52: the screen, 0 LOW 1 MEDIUM 2 HIGH
    vshape  AS INTEGER ' VT-52: 1 = its letters, 0 = COLORS ONLY
    atHue    AS INTEGER ' ATASCII: the hue 0-15, the screen's brightness and the letters' 0-7
    atScr    AS INTEGER
    atLet    AS INTEGER
    ubehind AS INTEGER ' UNICODE, LETTERS: 1 = on the color of the cell's dark parts, 0 = on black
END TYPE
DIM SHARED TC AS TC_OPTS
DIM SHARED TC_ONLY AS STRING ' ASCII: USE ONLY these characters ("" = the grid's) - kaleidotron's "Use only chars"
' CHARACTERS (R4-64): which glyphs each kind may use, 1 = allowed (kaleidotron's glyph picker);
' TC_MASK(code, kind) - every one allowed = as before
DIM SHARED TC_MASK(0 TO 255, 0 TO TC_KINDS - 1) AS _UNSIGNED _BYTE
DIM SHARED TC_PICK AS INTEGER     ' column B's view: 0 ADJUST, 1 BLOCKS (ANSI: each block on + its USE; PETSCII, UNICODE: the characters picked), 2 CHARS (the grid)
DIM SHARED TC_PICK_HOT AS INTEGER ' the code under the pointer on the grid last frame (-1 = none)
' BLOCKS locks (Rick 2026-12-08): a locked block keeps its on / off and USE when a
' preset loads, so presets can be stepped through with the block choices kept.
' 0 LIGHT, 1 MEDIUM, 2 DARK, 3 SQUARE, 4 HALVES, 5-8 the half blocks UP DN LT RT.
' Not saved in presets; kept for the session.
CONST TC_LOCKS = 8
DIM SHARED TC_BLOCK_LOCK(0 TO TC_LOCKS) AS INTEGER
' BLOCKS of PETSCII and UNICODE (Rick 2026-12-27: "when i have custom characters selected besides ALL
' that i can have the blocks tab back and have percentage sliders", "the same option for unicode
' letters, and blocks"): a row for each character picked. A character's key: PETSCII its code; UNICODE
' 256 + way * 256 + its pattern of parts (HALF ... BRAILLE), LETTERS 1280 + page * 256 + its place.
CONST TC_PU_MAX = 9471, TC_PU_LETTERS = 1280
CONST TC_PU_ROWS = 128                    ' UNICODE: more picked than this = no rows
DIM SHARED TC_PU(0 TO TC_PU_MAX) AS INTEGER ' how much of the picture it gets: 0-100, 50 = what it wins by itself
DIM SHARED TC_PU_LOCK(0 TO TC_PU_MAX) AS INTEGER ' locked: presets leave its on / off and use
DIM SHARED TC_PU_WAS(0 TO TC_PU_MAX) AS INTEGER ' the use the form shows (-1 = none yet)
DIM SHARED TC_UM(0 TO TC_PU_MAX) AS _BYTE ' UNICODE: picked (LETTERS: and its page ticked); PETSCII: TC_MASK
DIM SHARED TC_PU_LIST AS STRING           ' the keys with a row in the form, 2 bytes each (a row stays while it is unticked)
DIM SHARED TC_PU_SIG AS STRING            ' the font and rows their glyphs were drawn for
DIM SHARED TC_PU_NEW AS INTEGER           ' a preset or RESET changed what is picked: the rows are made again
DIM SHARED TC_UPG AS INTEGER              ' LETTERS: the page the CHARACTERS grid shows, 1-31
DIM SHARED TC_LET_NEW AS INTEGER          ' LETTERS: pages or characters changed (TC_letters)
DIM SHARED TC_LETK(0 TO 7999) AS INTEGER  ' TC_LET's keys
DIM SHARED TC_LETU(0 TO 7999) AS SINGLE   ' ...and uses 0-1
DIM SHARED TC_PGN(1 TO 31) AS INTEGER, TC_PGT(1 TO 31) AS INTEGER ' LETTERS: characters picked / there on a page
DIM SHARED TC_PICK_BW AS INTEGER          ' the grid sheet's box width (a page of wide characters: two cells)
DIM SHARED TC_PICK_IMG AS LONG    ' ...its 16 x 16 glyph sheet, for TC_PICK_KEY
DIM SHARED TC_PICK_KEY AS STRING
DIM SHARED TC_PICK_PAINT AS INTEGER ' a drag over it sets this (1 allow / 0 leave out)
DIM SHARED TC_PGX AS INTEGER      ' the grid this frame: top left (dialog px; a cell is TC_PK_CW x TC_PK_CH)
DIM SHARED TC_PGY AS INTEGER
CONST TC_PAL_C64 = 0              ' PETSCII palettes, VIC-II order (kaleidotron's .GPL files)
CONST TC_PAL_PEPTO = 1
CONST TC_PAL_PETMATE = 2
CONST TC_PAL_VICE = 3
CONST TC_HEX_PEPTO = "000000 FFFFFF 67372D 73A3B1 6E3E83 5B8D48 362976 B7C576 6C4F2A 423908 98675B 444444 6C6C6C 9DD28A 6D5FB0 959595"
CONST TC_HEX_PETMATE = "000000 FFFFFF 924A40 84C5CC 9351B6 72B14B 483AA4 D5DF7C 99692D 675201 C08178 606060 8A8A8A B2EC91 867ADE AEAEAE"
CONST TC_HEX_VICE = "000000 FFFFFF B96A54 ACF3FE BE73F8 9AE35B 695AF1 FFFD84 C5913C 8C7817 F3AB98 818181 B6B6B6 DCFEA3 B1A0FC E0E0E0"
DIM SHARED TC_INITED AS INTEGER
' Each kind keeps its own options and preset (Rick 2026-12-08: "it should use the last used preset
' or the default for each type, never a ASCII preset for ANSI"): TC_kind_to saves the kind left
' and brings back the one switched to (its defaults the first time)
DIM SHARED TC_KOPT(0 TO TC_KINDS - 1) AS TC_OPTS
DIM SHARED TC_KPRESET(0 TO TC_KINDS - 1) AS STRING
DIM SHARED TC_KMOD(0 TO TC_KINDS - 1) AS INTEGER
DIM SHARED TC_KSEEN(0 TO TC_KINDS - 1) AS INTEGER

DIM SHARED TC_LET(0 TO 7999) AS INTEGER, TC_LETN AS LONG ' UNICODE: the characters LETTERS may use (TC_letters)
DIM SHARED TC_IS_OPEN AS INTEGER     ' TRUE while the dialog is up
DIM SHARED TC_LAST_RESULT AS INTEGER ' 1 = the last one converted (QA)
DIM SHARED TC_SRC AS LONG            ' the source layer's pixels, canvas-sized (-1 = none)
DIM SHARED TC_SRC_LAYER AS INTEGER   ' ...its layer
DIM SHARED TC_COLS AS INTEGER        ' the grid the options give
DIM SHARED TC_FRM AS LONG ' the source centred in the grid (MAINTAIN ASPECT, TC_framed&), -1 = none
DIM SHARED TC_FRM_KEY AS STRING
DIM SHARED TC_ROWS AS INTEGER
DIM SHARED TC_GW AS INTEGER          ' ...its font's cell
DIM SHARED TC_GH AS INTEGER
DIM SHARED TC_BG AS INTEGER          ' PETSCII: the screen colour used
DIM SHARED TC_MS AS LONG             ' the last conversion's time (ms)
DIM SHARED TC_PREV AS LONG           ' the preview at its zoom when it must be shrunk smooth (AA), else -1
DIM SHARED TC_FULL AS LONG           ' the cells drawn at the font's size (1:1), -1 = none
DIM SHARED TC_ADJ AS LONG            ' the source after the adjustments (cached: TC_ADJ_KEY), -1 = none
DIM SHARED TC_ADJ_KEY AS STRING
DIM SHARED TC_PREV_KEY AS STRING     ' what TC_PREV was made for
' Source and text (Rick 2026-12-08: "a raster pixel preview toggle to see them side by side ... with
' linked panning like photoshop export jpeg"; 2026-12-24: the yellow line, BOTH as a button): the
' source (wB, with the adjustments made) left and the cells (wA) right, one pan and zoom.
CONST TC_V_LINE = 0                  ' one picture, the line where source becomes text
CONST TC_V_BOTH = 1                  ' side by side
CONST TC_V_TEXT = 2
CONST TC_V_SOURCE = 3
DIM SHARED TC_VIEW AS INTEGER
' TC_SPLIT = the text's share of the box (1 = all text)
DIM SHARED TC_SPLIT AS SINGLE
DIM SHARED TC_SFULL AS LONG          ' the source at TC_FULL's size (-1 = none), for TC_SFULL_KEY
DIM SHARED TC_SFULL_KEY AS STRING
DIM SHARED TC_SPREV AS LONG          ' ...shrunk smooth for the zoom (as TC_PREV), for TC_SPREV_KEY
DIM SHARED TC_SPREV_KEY AS STRING
DIM SHARED TC_RUN_N AS LONG          ' conversions so far (TC_run)
CONST TC_SPLIT_DIV = 3               ' the line between the two panes (px)

' The preview (R4-53, Rick 2026-12-08: "a way to zoom in to see the actual rendered
' ansi at 50% and 100% with the ability to pan that preview, and scroll it
' horizontally/vertically ... the ability to toggle AA"): FIT / 50% / 100% / 200%,
' smooth (AA) shrinking or nearest, panned by dragging, the wheel, the scrollbars
CONST TC_Z_FIT = 0
CONST TC_Z_50 = 1
CONST TC_Z_100 = 2
CONST TC_Z_200 = 3
DIM SHARED TC_ZOOM AS INTEGER        ' TC_Z_*
DIM SHARED TC_AA AS INTEGER          ' TRUE: shrunk views are area-averaged (else nearest)
DIM SHARED TC_PANX AS LONG           ' the view's top left in zoomed px
DIM SHARED TC_PANY AS LONG
DIM SHARED TC_PVX AS INTEGER         ' the preview box this frame (dialog px)
DIM SHARED TC_PVY AS INTEGER
DIM SHARED TC_PVW AS INTEGER
DIM SHARED TC_PVH AS INTEGER
CONST TC_SB = 8                      ' a scrollbar's thickness
CONST TC_COL_W = 340                 ' the options' column
' a drag in progress: 0 none, TC_DR_PAN the picture, TC_DR_HBAR / TC_DR_VBAR a
' scrollbar thumb, TC_DR_SPLIT the line
CONST TC_DR_PAN = 1
CONST TC_DR_HBAR = 2
CONST TC_DR_VBAR = 3
CONST TC_DR_CHARS = 4              ' (painting the CHARACTERS grid)
CONST TC_PK_CW = 16                  ' a CHARS grid cell (dialog px): 16 x 16 of them
CONST TC_PK_CH = 18
CONST TC_DR_SPLIT = 5
DIM SHARED TC_DRAG AS INTEGER
DIM SHARED TC_DRAG_MX AS INTEGER     ' where it started (dialog px) and the pan then
DIM SHARED TC_DRAG_MY AS INTEGER
DIM SHARED TC_DRAG_PX AS LONG
DIM SHARED TC_DRAG_PY AS LONG

' The sliders (R4-54): one row per key AND kind (DITHER is ANSI's and ASCII's, each its own
' value and default).
CONST TC_SL_MAX = 48
CONST TC_K_ANSI = 1                  ' kinds masks
CONST TC_K_ASCII = 2
CONST TC_K_PETSCII = 4
CONST TC_K_UNICODE = 8
CONST TC_K_VT52 = 16
CONST TC_K_ATASCII = 32
CONST TC_K_ALL = 63
CONST TC_F_NUM = 0                   ' how a value shows: 0.25
CONST TC_F_PCT = 1                   ' 25%
CONST TC_F_INT = 2                   ' 25
DIM SHARED TC_SLN AS INTEGER
DIM SHARED TC_SLK(1 TO TC_SL_MAX) AS STRING   ' key (the preset file's too)
DIM SHARED TC_SLL(1 TO TC_SL_MAX) AS STRING   ' label
DIM SHARED TC_SLLO(1 TO TC_SL_MAX) AS SINGLE
DIM SHARED TC_SLHI(1 TO TC_SL_MAX) AS SINGLE
DIM SHARED TC_SLST(1 TO TC_SL_MAX) AS SINGLE  ' one wheel step
DIM SHARED TC_SLDEF(1 TO TC_SL_MAX) AS SINGLE
DIM SHARED TC_SLFMT(1 TO TC_SL_MAX) AS INTEGER ' TC_F_*
DIM SHARED TC_SLKIND(1 TO TC_SL_MAX) AS INTEGER ' TC_K_* mask
DIM SHARED TC_SLCOL(1 TO TC_SL_MAX) AS INTEGER ' 1 = the kind's options, 2 = ADJUST, 3 = BLOCKS

' Presets (R4-55, Rick: "presets for this converter by type, ansi, ascii, petscii
' each have their own, names, and settings ... saved, overwritten, and deleted in
' this dialog"): <data>/CONVERT-PRESETS/<KIND>/<name>.tcp, KEY=VALUE lines; the
' shipped ones (ASSETS/PRESETS/CONVERT/<KIND>/, some from Rick's kaleidotron
' presets) copied in once per name (TCP_SEEDED), so a deleted one stays deleted
CONST TCP_DIRNAME = "CONVERT-PRESETS"
CONST TCP_EXT = ".tcp"
CONST TCP_EXAMPLES_DIR = "ASSETS/PRESETS/CONVERT/"
CONST TCP_SEEDED = ".examples-copied"
DIM SHARED TC_PRESET AS STRING       ' the preset last loaded / saved for the kind ("" = none)
DIM SHARED TC_PRESET_MOD AS INTEGER  ' ...changed since
DIM SHARED TC_FLASH AS STRING        ' a message in the hint line for a moment
DIM SHARED TC_FLASH_T AS DOUBLE
DIM SHARED TC_PAL(0 TO 255) AS _UNSIGNED LONG
' File > IMPORT IMAGE... onto a TEXTMODE layer (R4-50): the dialog converts the
' picture for that layer - its kind, font, palette (iCE / the screen colour) -
' and the cells come in as a stamp (TC_stamp_picture%)
DIM SHARED TC_STAMP AS INTEGER       ' the layer's TEXTMODE slot (0 = CONVERT TO: a new layer)
DIM SHARED TC_STAMP_NAME AS STRING   ' ...the picture's file name
DIM SHARED TC_PALN AS INTEGER
REDIM SHARED TC_OUT(0) AS LONG       ' the cells (native out)
DIM SHARED TC_PVIMG AS LONG          ' the preview's canvas, and the text's side of it
DIM SHARED TC_PVHALF AS LONG
DIM SHARED TC_PAINT_SIG AS STRING    ' ...what it shows
DIM SHARED TC_GRID_SIG AS STRING     ' ...the CHARACTERS grid
DIM SHARED TC_WAS(1 TO TC_SL_MAX) AS STRING ' the sliders' values in the form
DIM SHARED TC_ONLY_WAS AS STRING
DIM SHARED TC_PR_WAS AS STRING
CONST TCP_LAST = ".last"             ' the settings of the last CONVERT, a preset file of its own
TC_PREV = -1: TC_SRC = -1: TC_FULL = -1: TC_ADJ = -1: TC_AA = TRUE: TC_PICK_IMG = -1: TC_PICK_HOT = -1: TC_UPG = 1: TC_SFULL = -1: TC_SPREV = -1: TC_FRM = -1: TC_SPLIT = 0.5
TC_PVIMG = -1: TC_PVHALF = -1
