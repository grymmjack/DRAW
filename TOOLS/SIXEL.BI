''
' DRAW - TOOLS/SIXEL.BI
' =============================================================================
' Sixel pictures (SXL_), PLANS/RETRO-LAYERS.md: .six / .sixel / .sxl files open as pictures and go
' out (File > EXPORT SIXEL..., --export): what terminals that show pictures are sent. native/sixel.h
' has the format. The options are QBGX_OPTS, as the QuickBASIC exports':
'   COLORS=2..256 (256)  DITHER=0..100 (0)  SCALE=1..8 (1)  TRANSPARENT=0|1 (1)  SOURCE=DOCUMENT|LAYER|SELECTION
'   FIT=80X24 (letters across x down; then SCALE doesn't count)  LETTER=8X16 (pixels)  PROMPT=0|1 (1: a row stays free)
'   EVEN=0|1 (0; 1: made larger only 2, 3 ... times)
' QA: sixel.sh; DEV/vector/unit.cpp.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST SXL_ACT_EXPORT = 3840 ' (3840 - 3859: sixel, Unicode text)

DECLARE LIBRARY "../native/sixel"
    FUNCTION sxl_encode& (BYVAL src AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL colours AS LONG, BYVAL dith AS LONG, BYVAL seeThrough AS LONG, BYVAL backdrop AS _UNSIGNED LONG, BYVAL sc AS LONG)
    SUB sxl_text (t AS STRING)
    FUNCTION sxl_decode& (t AS STRING, BYVAL l AS LONG)
    FUNCTION sxl_w& ()
    FUNCTION sxl_h& ()
    SUB sxl_image (BYVAL dst AS _OFFSET)
END DECLARE

TYPE SXL_GRID ' the terminal a picture is made to fit (SXL_fit%)
    cols AS LONG ' its screen in letters
    rows AS LONG
    cw   AS LONG ' a letter in pixels
    ch   AS LONG
    w    AS LONG ' the picture's new size
    h    AS LONG
    k    AS DOUBLE ' how many times as large
END TYPE

DIM SHARED SXL_DOC AS INTEGER ' the open document was a sixel file (the modem preview sends it as one)
DIM SHARED SXL_INFO AS STRING, SXL_ERR AS STRING
