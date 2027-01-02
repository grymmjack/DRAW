''
' DRAW - TOOLS/AA.BI
' =============================================================================
' Anti-aliasing: the one switch (AA_). PLANS/AA-EVERYWHERE.md.
'
' The AA button (action 958) sets every anti-aliasing setting at once: the drawing tools'
' (CFG.ANTIALIAS), new vector objects and text, the Warp tool's HARD PIXELS, CLONE's SMOOTH
' and the wand's soft edge. Each of them can still be changed by itself, until the button is
' pressed again. A vector or text layer that is the current one follows the press; the others
' keep what they have.
'
' PALETTE ONLY (CFG.AA_PALETTE): an in-between color becomes the nearest palette color, and an
' edge over nothing is solid from half coverage on. AA_PAL is TRUE while that counts
' (AA_tick, once a frame): the writers ask it, never the two settings.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST AA_ACT_PALETTE = 2146 ' PALETTE ONLY

DIM SHARED AA_DRAW AS INTEGER      ' TRUE: what is drawn now gets soft edges. Ask this one, not CFG.ANTIALIAS: a cell of a TEXTMODE or teletext layer has no half pixels
AA_DRAW = (CFG.ANTIALIAS% <> 0)
DIM SHARED AA_CELLS AS INTEGER     ' TRUE: the current layer is made of cells (TEXTMODE, teletext): no soft edges at all, no AA and no SOFT offered
DIM SHARED AA_PAL AS INTEGER       ' TRUE: anti-aliasing is on and keeps to the palette
DIM SHARED AA_PALQ AS INTEGER      ' TRUE: PALETTE ONLY is on, the AA button or not: what has an ANTI-ALIAS of its own asks this one
DIM SHARED AA_MENU_NEXT AS INTEGER ' set before DOCK_menu_open: the AA button's menu
DIM SHARED AA_MENU_ON AS INTEGER   ' ... that menu is the open one

DIM SHARED AA_TEXT_NEW AS INTEGER  ' new text layers get soft edges (the button, the Text bar's AA, a text style); 2 = not set yet: as the button
AA_TEXT_NEW = 2

DECLARE LIBRARY "../native/aa_palette"
    SUB aap_set (BYVAL p AS _OFFSET, BYVAL n AS LONG)
    FUNCTION aap_cover~& (BYVAL col AS _UNSIGNED LONG, BYVAL cov AS SINGLE, BYVAL bk AS _UNSIGNED LONG)
    FUNCTION aap_fit~& (BYVAL px AS _UNSIGNED LONG, BYVAL srcPx AS _UNSIGNED LONG)
    SUB aap_fit_image (BYVAL dst AS _OFFSET, BYVAL dw AS LONG, BYVAL dh AS LONG, BYVAL src AS _OFFSET, BYVAL stride AS LONG, BYVAL sx AS LONG, BYVAL sy AS LONG, BYVAL sw AS LONG, BYVAL sh AS LONG)
    SUB aap_box (BYVAL hi AS _OFFSET, BYVAL hw AS LONG, BYVAL hh AS LONG, BYVAL s AS LONG, BYVAL dst AS _OFFSET, BYVAL dw AS LONG, BYVAL dh AS LONG, BYVAL ox AS LONG, BYVAL oy AS LONG)
END DECLARE
