''
' DRAW - TOOLS/VECTOR-RASTER.BI
' =============================================================================
' Vector layers: DRAW's own drawing of the model (VECR_), by native/vector_geom.h. It
' draws every Pixel-Perfect layer (no anti-aliasing: a pixel is in or out, a 1 px stroke
' is a clean 1 px line), and the anti-aliased ones with something in them QB64-PE's SVG
' loader leaves out: a gradient that repeats, reflects, is conical or has its focus off
' the middle, a gradient with a dither, transparency, a see-through object or group with paint over paint, a pattern, a
' stroke outside or inside its outline, a brush along the line.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DECLARE LIBRARY "../native/vector_geom"
    SUB vg_begin (BYVAL w AS LONG, BYVAL h AS LONG, BYVAL aa AS LONG)
    SUB vg_end (BYVAL dst AS _OFFSET)
    SUB vg_push
    SUB vg_pop (BYVAL op AS DOUBLE)
    SUB vg_flat (BYVAL col AS _UNSIGNED LONG)
    SUB vg_grad (BYVAL mask AS LONG, BYVAL shp AS LONG, BYVAL spr AS LONG, BYVAL x1 AS DOUBLE, BYVAL y1 AS DOUBLE, BYVAL x2 AS DOUBLE, BYVAL y2 AS DOUBLE, BYVAL fx AS DOUBLE, BYVAL fy AS DOUBLE)
    SUB vg_grad_m (BYVAL mask AS LONG, BYVAL a AS DOUBLE, BYVAL b AS DOUBLE, BYVAL c AS DOUBLE, BYVAL d AS DOUBLE, BYVAL e AS DOUBLE, BYVAL f AS DOUBLE)
    SUB vg_grad_lut (BYVAL mask AS LONG, lut AS STRING, BYVAL n AS LONG)
    SUB vg_dither (mix AS STRING, BYVAL n AS LONG, thr AS STRING, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL k AS DOUBLE)
    SUB vg_tile (px AS STRING, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL alpha AS LONG)
    SUB vg_soft
    FUNCTION vg_along& (BYVAL a AS DOUBLE, BYVAL b AS DOUBLE, BYVAL c AS DOUBLE, BYVAL d AS DOUBLE, BYVAL gap AS DOUBLE, BYVAL face AS LONG, BYVAL op AS DOUBLE)
    SUB vg_side (BYVAL side AS LONG, BYVAL evenodd AS LONG)
    SUB vg_nomask
    SUB vg_path (d AS STRING, BYVAL n AS LONG)
    SUB vg_fill (BYVAL evenodd AS LONG, BYVAL op AS DOUBLE)
    SUB vg_stroke (BYVAL w AS DOUBLE, BYVAL cp AS LONG, BYVAL jn AS LONG, BYVAL ml AS DOUBLE, dash AS STRING, BYVAL n AS LONG, BYVAL dof AS DOUBLE, BYVAL op AS DOUBLE)
END DECLARE

CONST VECR_LUT = 1024 ' colours along a gradient
' The dither's thresholds last asked for (SINGLEs, a row after the other) and which: mode + 1, size.
DIM SHARED VECR_THR AS STRING, VECR_THR_M AS INTEGER, VECR_THR_W AS LONG, VECR_THR_H AS LONG
DIM SHARED VECR_W AS LONG, VECR_H AS LONG ' the picture being drawn
