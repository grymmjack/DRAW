''
' DRAW - GUI/TEXTCONV.BI
' =============================================================================
' CONVERT TO > ANSI... / ASCII... / PETSCII... (R4-49, Rick 2026-12-08: "a ANSI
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
' the layer. Its controls are the Export Layers dialog's (EXPL_reg / EXPL_at% /
' EXPL_button): one modal dialog at a time shares them.
' =============================================================================
$INCLUDEONCE

DECLARE LIBRARY "../native/textconv"
    SUB gj_tc_ansi (BYVAL src AS _OFFSET, BYVAL sw AS LONG, BYVAL sh AS LONG, BYVAL cols AS LONG, BYVAL rows AS LONG, BYVAL gw AS LONG, BYVAL gh AS LONG, BYVAL glyphs AS _OFFSET, BYVAL pal AS _OFFSET, BYVAL palN AS LONG, BYVAL prm AS _OFFSET, BYVAL allowed AS _OFFSET, BYVAL outP AS _OFFSET)
    SUB gj_tc_petscii (BYVAL src AS _OFFSET, BYVAL sw AS LONG, BYVAL sh AS LONG, BYVAL cols AS LONG, BYVAL rows AS LONG, BYVAL gw AS LONG, BYVAL gh AS LONG, BYVAL glyphs AS _OFFSET, BYVAL pal AS _OFFSET, BYVAL palN AS LONG, BYVAL purity AS SINGLE, BYVAL bgIdx AS LONG, BYVAL allowed AS _OFFSET, BYVAL outP AS _OFFSET, BYVAL bgOut AS _OFFSET)
    SUB gj_tc_ascii (BYVAL src AS _OFFSET, BYVAL sw AS LONG, BYVAL sh AS LONG, BYVAL cols AS LONG, BYVAL rows AS LONG, BYVAL gw AS LONG, BYVAL gh AS LONG, BYVAL glyphs AS _OFFSET, BYVAL pal AS _OFFSET, BYVAL palN AS LONG, BYVAL flags AS LONG, BYVAL ink AS LONG, BYVAL paper AS LONG, BYVAL onlyP AS _OFFSET, BYVAL onlyN AS LONG, BYVAL prm AS _OFFSET, BYVAL allowed AS _OFFSET, BYVAL outP AS _OFFSET)
    SUB gj_tc_adjust (BYVAL img AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL sat AS SINGLE, BYVAL con AS SINGLE)
    SUB gj_tc_shrink (BYVAL src AS _OFFSET, BYVAL sw AS LONG, BYVAL sh AS LONG, BYVAL dst AS _OFFSET, BYVAL dw AS LONG, BYVAL dh AS LONG)
    SUB gj_tc_render (BYVAL cells AS _OFFSET, BYVAL cols AS LONG, BYVAL rows AS LONG, BYVAL glyphs AS _OFFSET, BYVAL gw AS LONG, BYVAL gh AS LONG, BYVAL pal AS _OFFSET, BYVAL palN AS LONG, BYVAL dst AS _OFFSET, BYVAL dw AS LONG, BYVAL dh AS LONG)
END DECLARE

CONST TC_ANSI = 0
CONST TC_ASCII = 1
CONST TC_PETSCII = 2
CONST TC_ACT_ANSI = 2830    ' 2830-2832: CONVERT TO > ANSI... / ASCII... / PETSCII... (+ TC_*)
CONST TC_CELL_CLEAR = 16777216 ' native out: bit 24, the source was see-through there

' ASCII flags (gj_tc_ascii)
CONST TC_AF_UPPER = 1
CONST TC_AF_CONTROL = 2
CONST TC_AF_BLOCKS = 4
CONST TC_AF_BOX = 8
CONST TC_AF_COLOUR = 16
CONST TC_AF_INVERT = 32

' The options (kept for the session: the next convert starts where the last left)
TYPE TC_OPTS
    kind    AS INTEGER ' TC_*
    cols    AS INTEGER ' 0 = the canvas / the cell (fits it exactly)
    font8   AS INTEGER ' ANSI / ASCII: QB64 8x8 (else 8x16)
    shifted AS INTEGER ' PETSCII: the shifted (lower case) set
    sat     AS SINGLE  ' all: saturation 0-3 (1 = as it is), before matching
    con     AS SINGLE  ' all: contrast 0.5-2 (1 = as it is)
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
    purity  AS SINGLE  ' PETSCII 0 (block glyphs) - 1 (the whole set)
    bgAuto  AS INTEGER ' PETSCII: the screen colour picked
    bg      AS INTEGER ' PETSCII: ...else this one (C=64 order)
    aflags  AS LONG    ' ASCII: TC_AF_*
END TYPE
DIM SHARED TC AS TC_OPTS
DIM SHARED TC_INITED AS INTEGER

DIM SHARED TC_IS_OPEN AS INTEGER     ' TRUE while the dialog is up
DIM SHARED TC_LAST_RESULT AS INTEGER ' 1 = the last one converted (QA)
DIM SHARED TC_H AS INTEGER           ' the dialog's height (from the layout)
DIM SHARED TC_SRC AS LONG            ' the source layer's pixels, canvas-sized (-1 = none)
DIM SHARED TC_SRC_LAYER AS INTEGER   ' ...its layer
DIM SHARED TC_COLS AS INTEGER        ' the grid the options give
DIM SHARED TC_ROWS AS INTEGER
DIM SHARED TC_GW AS INTEGER          ' ...its font's cell
DIM SHARED TC_GH AS INTEGER
DIM SHARED TC_BG AS INTEGER          ' PETSCII: the screen colour used
DIM SHARED TC_MS AS LONG             ' the last conversion's time (ms)
DIM SHARED TC_PREV AS LONG           ' the preview: the cells drawn, fit in the box (-1 = none)
CONST TC_PV_X = 330                  ' the preview box (dialog px)
CONST TC_PV_W = 376
CONST TC_PV_H = 300
DIM SHARED TC_PAL(0 TO 15) AS _UNSIGNED LONG
' File > IMPORT IMAGE... onto a TEXTMODE layer (R4-50): the dialog converts the
' picture for that layer - its kind, font, palette (iCE / the screen colour) -
' and the cells come in as a stamp (TC_stamp_picture%)
DIM SHARED TC_STAMP AS INTEGER       ' the layer's TEXTMODE slot (0 = CONVERT TO: a new layer)
DIM SHARED TC_STAMP_NAME AS STRING   ' ...the picture's file name
DIM SHARED TC_PALN AS INTEGER
REDIM SHARED TC_OUT(0) AS LONG       ' the cells (native out)
TC_PREV = -1: TC_SRC = -1
