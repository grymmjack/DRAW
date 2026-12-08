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
    SUB gj_tc_adjust (BYVAL img AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL prm AS _OFFSET)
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
DIM SHARED TC_PREV AS LONG           ' the preview at its zoom when it must be shrunk smooth (AA), else -1
DIM SHARED TC_FULL AS LONG           ' the cells drawn at the font's size (1:1), -1 = none
DIM SHARED TC_ADJ AS LONG            ' the source after the adjustments (cached: TC_ADJ_KEY), -1 = none
DIM SHARED TC_ADJ_KEY AS STRING
DIM SHARED TC_PREV_KEY AS STRING     ' what TC_PREV was made for
DIM SHARED TC_W AS INTEGER           ' the dialog's width (from the window)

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
CONST TC_WA = 290                    ' the layout: column A's width (the kind's options), column B's (ADJUST)
CONST TC_WB = 270
CONST TC_LWA = 100                   ' ...their labels' width
CONST TC_LWB = 84
CONST TC_FOOT = 62                   ' the divider, the hint and the buttons under the preview
' a drag in progress: 0 none, TC_DR_PAN the picture, TC_DR_HBAR / TC_DR_VBAR a
' scrollbar thumb, >= TC_DR_SLIDER a slider (+ its TC_SL row)
CONST TC_DR_PAN = 1
CONST TC_DR_HBAR = 2
CONST TC_DR_VBAR = 3
CONST TC_DR_SLIDER = 100
DIM SHARED TC_DRAG AS INTEGER
DIM SHARED TC_DRAG_MX AS INTEGER     ' where it started (dialog px) and the pan then
DIM SHARED TC_DRAG_MY AS INTEGER
DIM SHARED TC_DRAG_PX AS LONG
DIM SHARED TC_DRAG_PY AS LONG

' The sliders (R4-54, Rick: "i'd like sliders with the ability to use my regular old
' mousewheel controls that are all over DRAW, with shift+wheel, wheel, and click to
' edit"): drag the track, wheel +/- a step (Shift x 10), click the value to type it,
' middle-click / double-click the track = its default. One row per key AND kind
' (DITHER is ANSI's and ASCII's, each its own value and default).
CONST TC_SL_MAX = 24
CONST TC_K_ANSI = 1                  ' kinds masks
CONST TC_K_ASCII = 2
CONST TC_K_PETSCII = 4
CONST TC_K_ALL = 7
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
DIM SHARED TC_SLCOL(1 TO TC_SL_MAX) AS INTEGER ' 1 = the kind's options, 2 = ADJUST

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
DIM SHARED TC_PAL(0 TO 15) AS _UNSIGNED LONG
' File > IMPORT IMAGE... onto a TEXTMODE layer (R4-50): the dialog converts the
' picture for that layer - its kind, font, palette (iCE / the screen colour) -
' and the cells come in as a stamp (TC_stamp_picture%)
DIM SHARED TC_STAMP AS INTEGER       ' the layer's TEXTMODE slot (0 = CONVERT TO: a new layer)
DIM SHARED TC_STAMP_NAME AS STRING   ' ...the picture's file name
DIM SHARED TC_PALN AS INTEGER
REDIM SHARED TC_OUT(0) AS LONG       ' the cells (native out)
TC_PREV = -1: TC_SRC = -1: TC_FULL = -1: TC_ADJ = -1: TC_AA = TRUE
