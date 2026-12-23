$INCLUDEONCE
' =============================================================================
' GUI/TRACE-BITMAP.BI - TRACE BITMAP... (TRB_, action 3614; PLANS/VECTOR-LAYERS.md, Tracing)
' A picture as a new vector layer, seen before it is made: the source and the trace side by
' side, split where you drag. One UX form in a DIALOG_CTX.
'   MODE    OUTLINE  what is darker than a value, one smooth shape (native/vector_smooth.h)
'           COLORS   cut down to N colors, a smooth shape each, stacked or cut out
'           EXACT    the pixels' own edges (native/vector_trace.h: TRACE PIXELS EXACTLY)
'           ART      pixel art made smooth (native/vector_pixelart.h)
'   SOURCE  the current layer, or all that is visible; with a selection: only what is in it
' The preview is the model the layer will have (VEC_), drawn as DRAW draws vector layers.
' Presets: <data>/TRACE-PRESETS/*.uxp (from ASSETS/PRESETS/TRACE, once a name), .last = the last
' values. QA dump: DOCK_DUMP + ".trace"; vector-trace-bitmap.sh.
' =============================================================================

CONST TRB_ACT = 3614 ' VECT > CONVERT > TRACE BITMAP...
CONST TRB_W = 726, TRB_H = 420 ' the dialog (dialog px)
CONST TRB_REST = 0.15 ' seconds a value must rest before it is traced
CONST TRB_FACTORY_DIR = "ASSETS/PRESETS/TRACE/"
CONST TRB_EXT = ".uxp"

TYPE TRB_OBJ
    frm    AS LONG
    li     AS INTEGER ' the layer
    layer  AS LONG    ' its picture (what the selection leaves of it): 0 = not made yet
    seen   AS LONG    ' all that is visible
    lx     AS LONG    ' the layer's picture starts here on the canvas
    ly     AS LONG
    sx     AS LONG    ' ... the other's
    sy     AS LONG
    made   AS LONG    ' the trace, drawn, canvas size
    show   AS LONG    ' what the canvas has
    was    AS STRING  ' the values it was traced with
    dirty  AS INTEGER
    t      AS DOUBLE  ' ... since
    zm     AS INTEGER ' the preview: so many pixels for one of the canvas's (FINE)
    split  AS SINGLE  ' 0 .. 1 of the picture's width
    n      AS LONG    ' shapes, nodes, colors of the trace
    nodes  AS LONG
    cols   AS LONG
    say    AS STRING
    prs    AS STRING  ' the presets' names, each with a chr$(10) after it
    qa     AS STRING
END TYPE
DIM SHARED TRB AS TRB_OBJ
