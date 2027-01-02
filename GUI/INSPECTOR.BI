''
' DRAW - GUI/INSPECTOR.BI
' =============================================================================
' The INSPECTOR (INSP_), PLANS/INSPECTOR.md: what the current layer is made of. It lives in the panel
' of GUI/CODE-VIEW (CODEV_), which draws and scrolls the rows; here is what they are:
'   kind      of the current layer (INSP_K_*), its tabs (INSP_tabs$): HISTORY, the undo history as
'             QB64 statements, is always the last one, LIVE EFFECTS comes before it when the layer has
'             some. The tab picked is kept for each kind
'   rows      a builder a kind (GUI/INSPECT-VIEWS) lists them with INSP_row / INSP_code; what a row
'             stands for - a box on the canvas, a file, a thing to select - is a place (INSP_place%):
'             CODEV_REC(row). Made again when INSP_sig$ changes
'   colours   INSP_token%: the tokens of the tab's language (INSP_L_*), in the CODEV_* theme colours
'   facts     name and value pairs (INSP_fact) beside the rows: a form of the UX library. Beside them
'             in a wide panel, above in a narrow one; the right-click menu hides them
' It reads and explains; EDIT opens the user's editor. QA: inspector*.sh. Dump: INSP lines.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST INSP_K_PIXELS = 1, INSP_K_TEXT = 2, INSP_K_TEXTMODE = 3, INSP_K_VECTOR = 4, INSP_K_RIP = 5, INSP_K_TELETEXT = 6, INSP_K_3D = 7
CONST INSP_K_SHADER = 8, INSP_K_CODE = 9, INSP_K_DRAW = 10, INSP_K_AI = 11, INSP_K_CLIP = 12, INSP_K_GROUP = 13, INSP_K_IGS = 14, INSP_KN = 14
CONST INSP_NAMES = "PIXELS|TEXT|TEXTMODE|VECTOR|RIP|TELETEXT|3D|SHADER|CODE|DRAW STRING|AI|CLIP|GROUP|IGS"

CONST INSP_L_QB64 = 0, INSP_L_GLSL = 1, INSP_L_XML = 2, INSP_L_CSS = 3, INSP_L_RIP = 4, INSP_L_WORDS = 5, INSP_L_CODES = 6, INSP_L_DRAW = 7
CONST INSP_GLSL_WORDS = " void float int bool vec2 vec3 vec4 mat2 mat3 mat4 ivec2 ivec3 ivec4 sampler2D uniform const in out inout if else for while do return break continue discard struct precision highp mediump lowp true false varying attribute layout flat #define #ifdef #ifndef #if #else #elif #endif #version "
CONST INSP_GLSL_FUNCS = " sin cos tan asin acos atan pow exp log exp2 log2 sqrt inversesqrt abs sign floor ceil round fract mod min max clamp mix step smoothstep length distance dot cross normalize reflect refract texture texture2D texelFetch textureSize dFdx dFdy fwidth any all not equal lessThan greaterThan "

CONST INSP_TAB_MAX = 5
CONST INSP_ROWS_MAX = 16000 ' then the listing stops, saying so
CONST INSP_HIT_TAB = 10     ' CODEV_hit%: tab n is this + n
CONST INSP_HIT_FACTS = 20
CONST INSP_HIT_FOLD = 21   ' the divider between the facts and the rows: folds the facts away / brings them back
CONST INSP_FOLD_W = 7      ' ... its thickness
CONST INSP_WIDE = 340       ' a panel this wide (its units) has the facts beside the rows

' what a click on a place's row does
CONST INSP_DO_NONE = 0, INSP_DO_EDIT = 1, INSP_DO_THING = 2, INSP_DO_EFFECT = 3, INSP_DO_LAYER = 4, INSP_DO_FRAME = 5, INSP_DO_IGS = 6
TYPE INSP_PLACE_OBJ
    x1 AS INTEGER ' the box on the canvas (canvas px; x2 < x1: none)
    y1 AS INTEGER
    x2 AS INTEGER
    y2 AS INTEGER
    act AS INTEGER
    arg AS LONG
END TYPE
REDIM SHARED INSP_P(1 TO 64) AS INSP_PLACE_OBJ
REDIM SHARED INSP_PT(1 TO 64) AS STRING ' ... its words (tooltip), its file
REDIM SHARED INSP_PF(1 TO 64) AS STRING

TYPE INSP_OBJ
    kind   AS INTEGER
    slot   AS INTEGER ' the layer it is about
    tabN   AS INTEGER
    lang   AS INTEGER ' the listed tab's language
    nums   AS INTEGER ' its rows have line numbers
    line   AS LONG    ' ... the next one
    places AS LONG
    onlySel AS INTEGER ' ONLY SELECTED (vector)
    full   AS INTEGER ' the listing was cut (INSP_ROWS_MAX)
    dirty  AS INTEGER ' list again next frame
    form   AS LONG    ' the facts' form, its generation of the theme
    gen    AS LONG
    fx     AS INTEGER ' ... its rect (the panel's units; fw 0: not shown)
    fy     AS INTEGER
    fw     AS INTEGER
    fh     AS INTEGER
    need   AS INTEGER ' ... how high it wants to be
    dx     AS INTEGER ' the divider's rect (dw 0: none); up: it lies under the facts, not beside them
    dy     AS INTEGER
    dw     AS INTEGER
    dh     AS INTEGER
    up     AS INTEGER
    tabY   AS INTEGER ' the tabs' top, their height (0: no tabs)
    tabH   AS INTEGER
    px     AS LONG    ' the canvas spot pressed last on this layer (-1: none): RIP, TELETEXT and TEXTMODE show what is there
    py     AS LONG
    pid    AS LONG    ' ... the layer
    wasB1  AS INTEGER
    xo     AS INTEGER ' the rows are shown from this character on (Alt + wheel; a block's codes)
    xoMax  AS INTEGER ' ... the furthest that can go (0: every row fits, no bar under them)
    vis    AS INTEGER ' ... how many characters show of the widest row then
    took   AS DOUBLE  ' the last listing took this long (s): a slow one waits until the layer rests
    since  AS DOUBLE
END TYPE
DIM SHARED INSP AS INSP_OBJ
INSP.px = -1

DECLARE LIBRARY "../native/inspect"
    FUNCTION insp_colors& (BYVAL px AS _OFFSET, BYVAL n AS LONG, BYVAL most AS LONG)
END DECLARE
DECLARE LIBRARY "../native/rip_words"
    FUNCTION rip_tell& (t AS STRING, BYVAL n AS LONG, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB rip_told (d AS STRING)
    FUNCTION rip_who& (BYVAL x AS LONG, BYVAL y AS LONG)
END DECLARE
CONST INSP_LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz_#"
DIM SHARED INSP_TABS(1 TO INSP_TAB_MAX) AS STRING
DIM SHARED INSP_TX(1 TO INSP_TAB_MAX) AS INTEGER, INSP_TW(1 TO INSP_TAB_MAX) AS INTEGER, INSP_TY(1 TO INSP_TAB_MAX) AS INTEGER, INSP_TH(1 TO INSP_TAB_MAX) AS INTEGER
DIM SHARED INSP_PICK(1 TO INSP_KN) AS STRING ' the tab picked for each kind ("" = its first)
DIM SHARED INSP_FACTS AS STRING, INSP_FKEY AS STRING, INSP_FVALS AS STRING ' the facts: "NAME", tab, value, LF each; the form's names, its values
DIM SHARED INSP_SEEN AS STRING ' what is listed (INSP_sig$)
DIM SHARED INSP_SEL AS STRING  ' ... what is selected in it: a change scrolls there
DIM SHARED INSP_COPY AS STRING ' what COPY takes, when it is not the rows
CONST INSP_DOC_FILE = "ASSETS/SHADERS/README.md"
DIM SHARED INSP_FOLDS AS STRING ' blocks folded / opened by hand: LF + key + tab + "1" open / "2" folded
REDIM SHARED INSP_KEY(1 TO 64) AS STRING ' a foldable row's key
REDIM SHARED INSP_NO(1 TO 64) AS LONG    ' a row's line number (0 none)
REDIM SHARED INSP_RL(1 TO 64) AS INTEGER ' ... its language
REDIM SHARED INSP_LA(1 TO 64) AS INTEGER ' the part of it that is lit: from this character to that (0: none)
REDIM SHARED INSP_LB(1 TO 64) AS INTEGER
DIM SHARED INSP_PEND AS STRING ' a change seen that is not listed yet
