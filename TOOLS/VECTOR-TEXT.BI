''
' DRAW - TOOLS/VECTOR-TEXT.BI
' =============================================================================
' Text to outlines (VTX_; PLANS/VECTOR-LAYERS.md): a text layer becomes a vector layer in its
' place, each line a group, each glyph one path (one undo step brings the text back).
'   TrueType / OpenType: the font's own curves (native/font_outline.h, stb_truetype).
'   Bitmap, built-in and color bitmap fonts: along the glyph's pixels (native/vector_trace.h);
'   a color one is a path per color.
' Where a character goes is TEXT_LAYER_render's own arithmetic: with TL_TAP_ON it writes each
' character's place to TL_TAP$ instead of drawing it.
' QA: vector-text.sh; DEV/vector/unit.cpp.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DECLARE LIBRARY "../native/font_outline"
    FUNCTION fo_font& (fileBytes AS STRING, BYVAL n AS LONG)
    FUNCTION fo_base& (BYVAL size AS LONG)
    FUNCTION fo_wide& (BYVAL cp AS LONG, BYVAL size AS LONG)
    FUNCTION fo_glyph& (BYVAL cp AS LONG, BYVAL size AS LONG)
    SUB fo_text (t AS STRING)
END DECLARE

CONST VTX_ACT_OUTLINES = 3611 ' VECT > CONVERT > TEXT TO OUTLINES

TYPE VTX_CELL ' a character, as TEXT_LAYER_render places it (canvas pixels)
    c AS INTEGER
    ln AS INTEGER
    x AS INTEGER
    y AS INTEGER
    w AS INTEGER
    h AS INTEGER
    bold AS INTEGER  ' made bold: once more a pixel to the right
    shear AS INTEGER ' made italic: the top row this far to the right
END TYPE
CONST VTX_CELL_SZ = 16

DIM SHARED VTX_FILE AS STRING, VTX_FILE_OK AS INTEGER ' the font file native/font_outline.h holds
