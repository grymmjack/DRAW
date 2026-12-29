$INCLUDEONCE
' =============================================================================
' TOOLS/WALK-LOOK.BI - how a walkthrough's bubbles and its boxes for keys and mouse look (WLL_): font,
' colors, line, shape, tip, shadow, sharp or smooth edges. Drawn at the picture's own pixels by
' native/walk_box.h (wbx_; unit: DEV/walk/box-unit.cpp).
'
' A look is text, twelve things with | between them:
'   font | size | align | text | fill | line | width | solid | shape | tip | shadow | edges
'   DRAW|24|LEFT|FFEC8B|2B2B2B|8D8DEC|3|100|BOX|WEDGE|NONE|SMOOTH
' font: DRAW, 8X8, VGA, C64 (pixel letters: only ever 1, 2, 3 ... times as large), HAND, PLAIN, or a font file.
' size and width are px of a picture 1080 high, so 720P and 4K look the same.
' Kept: the keys' look and that of the next new bubble in the cfg, a bubble's in its recording, own styles
' as <data>/WALKTHROUGH-STYLES/<NAME>.look.
' =============================================================================
CONST WLL_FONTS = "DRAW|8X8|VGA|C64|HAND|PLAIN"
CONST WLL_ALIGNS = "LEFT|CENTER|RIGHT" ' (their places are the numbers of the native part)
CONST WLL_SHAPES = "BOX|ROUND|PILL|CLOUD|NOTE|NONE"
CONST WLL_TIPS = "WEDGE|LINE|DOTS|NONE"
CONST WLL_SHADOWS = "NONE|HARD|SOFT"
CONST WLL_EDGES = "SHARP|SMOOTH"
CONST WLL_STYLES = "DRAW|PAPER|C=64|COMIC|NOTE|CAPTION|NO BOX"
CONST WLL_BUBBLE = "DRAW|24|LEFT|FFEC8B|2B2B2B|8D8DEC|3|100|BOX|WEDGE|NONE|SMOOTH" ' (Rick, 2026-12-28)
CONST WLL_KEYS = "DRAW|24|CENTER|FFFFFF|2B2B2B|8D8DEC|3|75|BOX|WEDGE|NONE|SHARP"
CONST WLL_OLD = "DRAW|24|LEFT|FFFFFF|444444|8D8DEC|3|75|BOX|WEDGE|NONE|SHARP" ' a bubble from before there were looks
CONST WLL_OLD_ROUND = "DRAW|24|LEFT|FFFFFF|444444|8D8DEC|3|75|ROUND|WEDGE|NONE|SHARP"
CONST WLL_PARTS = 12
CONST WLL_SHAPE_AT = 9 ' which of the twelve
CONST WLL_EDGES_AT = 12

TYPE WLL_OBJ
    fontNm AS STRING
    size   AS INTEGER ' 14 - 72
    align  AS INTEGER
    ink    AS _UNSIGNED LONG
    fill   AS _UNSIGNED LONG
    edge   AS _UNSIGNED LONG
    wide   AS INTEGER ' 0 - 12
    solid  AS INTEGER ' 20 - 100
    shape  AS INTEGER
    tip    AS INTEGER
    shadow AS INTEGER
    smooth AS INTEGER
END TYPE
TYPE WLL_USE_OBJ ' the look in use, worked out for a picture's height
    was   AS STRING
    fnt   AS LONG    ' its font, how many px one of its px is, its height and a line's (its own px)
    fk    AS INTEGER
    fh    AS INTEGER
    lh    AS INTEGER
    dot   AS INTEGER ' px of a dot of sharp edges
    u     AS SINGLE  ' an eighth of the letters' height: what room and shapes are measured in
    ln    AS SINGLE  ' the line, px
    img   AS LONG    ' letters are drawn here first
END TYPE
TYPE WLL_FONT_OBJ
    k AS STRING
    h AS LONG
END TYPE
DIM SHARED WLL AS WLL_OBJ, WLL_NOW AS WLL_USE_OBJ
DIM SHARED WLL_F(1 TO 8) AS WLL_FONT_OBJ, WLL_FN AS INTEGER ' loaded fonts, the one that goes next
DIM SHARED WLL_OWN(1 TO 24) AS STRING, WLL_OWN_LOOK(1 TO 24) AS STRING, WLL_OWN_N AS INTEGER ' own styles, by name

DECLARE LIBRARY "../native/walk_box"
    SUB wbx_look (BYVAL shape AS LONG, BYVAL tip AS LONG, BYVAL shadow AS LONG, BYVAL smooth AS LONG, BYVAL dot AS LONG, BYVAL u AS SINGLE, BYVAL ln AS SINGLE, BYVAL fill AS _UNSIGNED LONG, BYVAL edge AS _UNSIGNED LONG, BYVAL solid AS LONG)
    SUB wbx_box (BYVAL px AS _OFFSET, BYVAL pw AS LONG, BYVAL ph AS LONG, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL tx AS LONG, BYVAL ty AS LONG, BYVAL hasTip AS LONG)
    SUB wbx_text (BYVAL px AS _OFFSET, BYVAL pw AS LONG, BYVAL ph AS LONG, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL from AS _OFFSET, BYVAL sp AS LONG, BYVAL sw AS LONG, BYVAL sh AS LONG, BYVAL k AS LONG, BYVAL ink AS _UNSIGNED LONG, BYVAL ln AS SINGLE)
    SUB wbx_spot (BYVAL px AS _OFFSET, BYVAL pw AS LONG, BYVAL ph AS LONG, BYVAL cx AS LONG, BYVAL cy AS LONG, BYVAL r AS SINGLE, BYVAL c AS _UNSIGNED LONG, BYVAL solid AS LONG)
    SUB wbx_ring (BYVAL px AS _OFFSET, BYVAL pw AS LONG, BYVAL ph AS LONG, BYVAL cx AS LONG, BYVAL cy AS LONG, BYVAL r AS SINGLE, BYVAL w AS SINGLE, BYVAL c AS _UNSIGNED LONG)
END DECLARE
