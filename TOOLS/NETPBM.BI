''
' DRAW - TOOLS/NETPBM.BI
' =============================================================================
' The Netpbm pictures (NPM_): .pbm (black + white), .pgm (gray), .ppm (color), .pam (color + transparency)
' and .pnm (the smallest of the first three that holds it). They open, save and export like a .bmp; plain
' text (P1 - P3) or bytes (P4 - P7). native/netpbm.h has the format. The options are QBGX_OPTS (--export-set):
'   PLAIN=0|1 (text)  BW=LEVEL|FS|BAYER4  BW_LEVEL=1..100 (.pbm: white from this brightness on)
'   UNDER=WHITE|BLACK|MAGENTA|BG|RRGGBB (what see-through pixels show; .pam keeps them)
' QA: netpbm.sh; DEV/netpbm/unit.cpp.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DECLARE LIBRARY "../native/netpbm"
    FUNCTION npm_decode& (b AS STRING, BYVAL n AS LONG)
    FUNCTION npm_encode& (BYVAL px AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL kind AS LONG, BYVAL plain AS LONG, BYVAL dith AS LONG, BYVAL lvl AS LONG, BYVAL under AS _UNSIGNED LONG)
    SUB npm_data (b AS STRING)
    SUB npm_image (BYVAL px AS _OFFSET)
    FUNCTION npm_w& ()
    FUNCTION npm_h& ()
    FUNCTION npm_kind& ()
    FUNCTION npm_text& ()
    FUNCTION npm_said$ ()
    FUNCTION npm_error$ ()
END DECLARE

' (in a file dialog's list, after another "*.ext")
CONST NPM_FILTER = "|*.ppm|*.pgm|*.pbm|*.pnm|*.pam"

DIM SHARED NPM_INFO AS STRING ' the last one written or read: "PPM, PLAIN TEXT"
