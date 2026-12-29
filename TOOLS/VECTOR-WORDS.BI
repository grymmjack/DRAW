''
' DRAW - TOOLS/VECTOR-WORDS.BI
' =============================================================================
' Text objects on a vector layer (VTO_; PLANS/VECTOR-LAYERS.md, Text objects): a VEC_SMART of the
' kind "text" keeps its words, font, size and style, and is outlines like any other object: fill,
' stroke, gradients, turning. nm2 = "text BIUSA|font|words": B I U S each 0 / 1, A = 0 left, 1
' centered, 2 right; the words are UTF-8, a new line is \n and \ is \\ (the SVG is one line). p1, p2
' = the top left corner, p5 = the size. Its outlines (d) are in the SVG too: where the font is
' missing it looks as it did, it only cannot be retyped in it.
'   new: the Text tool's click on a vector layer, VECT > NEW TEXT OBJECT...
'   change: a double-click, VECT > EDIT TEXT..., FILL AND STROKE's EDIT TEXT
' Letters are TOOLS/VECTOR-TEXT's (VTX_glyph$), on a text layer slot that is given back.
' QA: vector-text-object.sh. Dump <dump>.artw (TEXT_OBJECT), VSM lines.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST VTO_ACT_EDIT = 3636 ' the selected text object, or a new one
CONST VTO_MAX = 1000      ' characters

DIM SHARED VTO_L AS UXW_LIST_OBJ    ' the window's fonts
REDIM SHARED VTO_F(0 TO 0) AS LONG  ' which font each row is
