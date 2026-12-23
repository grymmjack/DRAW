''
' DRAW - TOOLS/TELETEXT-LAYER.BI
' =============================================================================
' Teletext layers (TTXL_), PLANS/RETRO-LAYERS.md: a code layer (TOOLS/CODE-LAYER-RUN) of kind
' CLAY_KIND_TELETEXT. Its source (CLAY_VALS: "TTX=" + ttx_save's text) is a page of 40 x 25 cells;
' native/teletext.h has the model, the decoder, the solver that places the control codes, the files.
' Only in a 480 x 500 document: 12 x 20 pixels a cell, 2 x 3 sixels in each.
'   tools    every drawing tool paints pixels on the layer as anywhere; what it changed becomes sixels
'            (ttx_stroke), as on TEXTMODE layers and through the same hooks (TOOLS/TEXTMODE-HB
'            TM_hb_commit%, TM_hb_live, TM_stroke_key, TM_hb_snap% hand over here). Text: typed on
'            the character grid (TTXL_keys%). Sixel Pencil: one sixel at a time, right button = BG.
'   shown    the layer shows what a television would. A cell that cannot be as painted is a clash:
'            framed while the layer is the current one (TTXL_overlay), put right from the panel
'   by hand  MODE CODES: the codes are the source, the Place Code tool sets them
'   flash    is played over the picture (TTXL_overlay): the layer's pixels stay
' QA: teletext-layer.sh, teletext-files.sh; DEV/vector/unit.cpp. Dump: TTX lines.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST TTXL_W = 480, TTXL_H = 500, TTXL_CW = 12, TTXL_CH = 20
CONST TTXL_ACT_FIRST = 3800, TTXL_ACT_LAST = 3839
CONST TTXL_ACT_NEW = 3800    ' Layer > NEW TELETEXT LAYER
CONST TTXL_ACT_FILE = 3801   ' ... FROM FILE...
CONST TTXL_ACT_EXPORT = 3802 ' the page as a file
CONST TTXL_ACT_CODES = 3803  ' SHOW CODES
CONST TTXL_ACT_PENCIL = 3804 ' the Sixel Pencil
CONST TTXL_ACT_CODE = 3805   ' the Place Code tool
CONST TTXL_ACT_COPY = 3806   ' an edit.tf link to the clipboard
CONST TTXL_ACT_PASTE = 3807  ' ... and from it
CONST TTXL_ACT_PICTURE = 3808 ' what the other layers show, as sixels
CONST TTXL_FL_FLASH = 1, TTXL_FL_CONCEAL = 2, TTXL_FL_DOUBLE = 4, TTXL_FL_SEP = 8
' the codes by name, 0 - 31 (what the panel's list and SHOW CODES call them)
CONST TTXL_CODES = "- ALPHA_RED ALPHA_GREEN ALPHA_YELLOW ALPHA_BLUE ALPHA_MAGENTA ALPHA_CYAN ALPHA_WHITE FLASH STEADY END_BOX START_BOX NORMAL_HEIGHT DOUBLE_HEIGHT - - - SIXELS_RED SIXELS_GREEN SIXELS_YELLOW SIXELS_BLUE SIXELS_MAGENTA SIXELS_CYAN SIXELS_WHITE CONCEAL CONTIGUOUS SEPARATED - BLACK_BACKGROUND NEW_BACKGROUND HOLD RELEASE"
CONST TTXL_SHORT = "..ARAGAYABAMACAWFLSTEBSBNHDH......SRSGSYSBSMSCSWCOCTSP..BBNBHGRG"
CONST TTXL_SETS = "ENGLISH GERMAN SWEDISH ITALIAN FRENCH SPANISH CZECH ASCII"

DECLARE LIBRARY "../native/teletext"
    SUB ttx_load (t AS STRING, BYVAL l AS LONG)
    FUNCTION ttx_save& ()
    SUB ttx_text (t AS STRING)
    FUNCTION ttx_solve& ()
    FUNCTION ttx_clash& (BYVAL c AS LONG, BYVAL r AS LONG)
    FUNCTION ttx_code& (BYVAL c AS LONG, BYVAL r AS LONG)
    FUNCTION ttx_manual& (BYVAL v AS LONG)
    FUNCTION ttx_set& (BYVAL v AS LONG)
    SUB ttx_put_code (BYVAL c AS LONG, BYVAL r AS LONG, BYVAL v AS LONG)
    SUB ttx_char (BYVAL c AS LONG, BYVAL r AS LONG, BYVAL ch AS LONG, BYVAL fg AS LONG, BYVAL bg AS LONG)
    SUB ttx_dot (BYVAL x AS LONG, BYVAL y AS LONG, BYVAL c AS LONG)
    FUNCTION ttx_attr& (BYVAL c AS LONG, BYVAL r AS LONG, BYVAL fl AS LONG, BYVAL onOff AS LONG)
    FUNCTION ttx_char_at& (BYVAL c AS LONG, BYVAL r AS LONG)
    FUNCTION ttx_color_at& (BYVAL c AS LONG, BYVAL r AS LONG, BYVAL k AS LONG)
    SUB ttx_image (BYVAL dst AS _OFFSET, BYVAL phase AS LONG, BYVAL reveal AS LONG, BYVAL truth AS LONG)
    FUNCTION ttx_stroke& (BYVAL was AS _OFFSET, BYVAL nowImg AS _OFFSET)
    FUNCTION ttx_import& (t AS STRING, BYVAL l AS LONG, BYVAL which AS LONG)
    FUNCTION ttx_export& (BYVAL kind AS LONG, BYVAL sb AS LONG, BYVAL many AS LONG, BYVAL more AS LONG)
    FUNCTION ttx_key& (k AS STRING, v AS STRING, BYVAL setIt AS LONG)
    SUB ttx_from (BYVAL src AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL dith AS LONG)
    SUB ttx_pen (BYVAL fl AS LONG)
    SUB ttx_side (BYVAL onOff AS LONG)
    SUB ttx_pixels (d AS STRING, BYVAL phase AS LONG)
    FUNCTION ttx_fix& (BYVAL how AS LONG)
    FUNCTION ttx_level& (BYVAL v AS LONG)
    FUNCTION ttx_own& (BYVAL i AS LONG, BYVAL v AS LONG)
    FUNCTION ttx_extras& ()
    FUNCTION ttx_rgb~& (BYVAL c AS LONG)
    FUNCTION ttx_near& (BYVAL c AS _UNSIGNED LONG)
END DECLARE

TYPE TTXL_OBJ
    live    AS LONG    ' a stroke shows live on this layer (historyId): TTXL_BEFORE is from before it
    pen     AS INTEGER ' the Sixel Pencil is down: 1 the left button, 2 the right
    px      AS INTEGER ' ... its last sixel
    py      AS INTEGER
    tx      AS INTEGER ' text is being typed: its colours are 1 FG on BG, 2 BG on FG
    txC     AS INTEGER ' ... the next letter's cell
    txR     AS INTEGER
    txC0    AS INTEGER ' ... where the line began (Enter goes back under it)
    txId    AS LONG    ' ... its layer
    attr    AS INTEGER ' what new letters and sixels are: TTXL_FL_* bits
    code    AS INTEGER ' the Place Code tool's code
    codes   AS INTEGER ' SHOW CODES
    reveal  AS INTEGER ' concealed things show
    clashes AS LONG    ' the current page's
    flashes AS INTEGER ' ... it has flashing cells
    phase   AS INTEGER ' ... and they are away
    seen    AS LONG    ' the layer they were counted on
    dither  AS INTEGER ' a picture turned into sixels: how much, %
    idle    AS INTEGER ' frames since a button was last down (a stroke let go of without landing)
    typedAt AS DOUBLE  ' the panel's PAGE / LINKS typed, its colours changed: one undo step a second after it
END TYPE
DIM SHARED TTXL AS TTXL_OBJ
TTXL.code = 17: TTXL.dither = 60
DIM SHARED TTXL_SRC AS STRING    ' the page in the model is this layer text
DIM SHARED TTXL_BEFORE AS STRING ' the layer as it was before the stroke / the typing (CLAY_state$)
DIM SHARED TTXL_ERR AS STRING
DIM SHARED TTXL_CLI AS STRING    ' --teletext FILE (repeatable; "new" = an empty page)
