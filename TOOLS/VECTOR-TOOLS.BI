''
' DRAW - TOOLS/VECTOR-TOOLS.BI
' =============================================================================
' Vector layers: what the drawing tools make (VECT_). The tools run as on a picture
' layer - the same drag, modifiers, preview; where they would commit pixels they call
' VECT_line / _rect / _ellipse / _poly / _bezier, which add an object to the layer.
'   FG = stroke, BG = fill (none when it is the transparent colour). A FILLED tool makes
'   a shape in FG without a stroke. The right button swaps the two colours, as on pixels.
'   A line, an open polygon and an open curve have no fill.
'   Pixel (3, 4) is the point (3.5, 4.5): a 1 px stroke covers its pixels exactly; a shape
'   without a stroke runs along the pixels' outer edges.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DIM SHARED VECT_LAST AS LONG ' the id of the object made last
