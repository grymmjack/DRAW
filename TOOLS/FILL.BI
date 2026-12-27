''
' DRAW - TOOLS/FILL.BI
' =============================================================================
' UDT for fill (PAINT) tool.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

TYPE FILL_POINT
    x AS INTEGER
    y AS INTEGER
END TYPE

TYPE FILL_TOOL
    ACTIVE   AS INTEGER        ' Is the fill tool currently active?
    CLR      AS _UNSIGNED LONG ' Color to fill with
    BOUNDARY AS _UNSIGNED LONG ' Boundary color (0 = any different color)
END TYPE

DIM SHARED FILL AS FILL_TOOL
DIM SHARED FILL_W_USED AS INTEGER ' a fill was made while W / G / F was held (FILL_hold_w: then W's release is no tap)


' Anti-aliasing: the fill goes in under soft edges (FILL_soft_edges%)
DECLARE LIBRARY "../native/fill_soft"
    FUNCTION fls_find& (BYVAL seen AS _OFFSET, BYVAL before AS _OFFSET, BYVAL after AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL was AS _UNSIGNED LONG, BYVAL bx1 AS LONG, BYVAL by1 AS LONG, BYVAL bx2 AS LONG, BYVAL by2 AS LONG)
    FUNCTION fls_x& (BYVAL i AS LONG)
    FUNCTION fls_y& (BYVAL i AS LONG)
    FUNCTION fls_c! (BYVAL i AS LONG)
    FUNCTION fls_e~& (BYVAL i AS LONG)
    FUNCTION fls_mix~& (BYVAL c AS SINGLE, BYVAL e AS _UNSIGNED LONG, BYVAL f AS _UNSIGNED LONG)
    FUNCTION fls_first& (BYVAL before AS _OFFSET, BYVAL after AS _OFFSET, BYVAL n AS LONG)
    FUNCTION fls_near~& (BYVAL before AS _OFFSET, BYVAL after AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL x AS LONG, BYVAL y AS LONG)
END DECLARE

FILL_init
