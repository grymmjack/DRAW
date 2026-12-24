''
' DRAW - TOOLS/VECTOR-GRAD.BI
' =============================================================================
' The Gradient tool (VGR_; Alt+G): gradients with handles on the canvas, for a vector
' layer's objects and for a TEXTMODE layer's cells.
'   a drag        lays the gradient along it: over the selected objects (nothing selected:
'                 the object under the press); on a TEXTMODE layer over the grid, or what
'                 is selected of it. Shift / Ctrl+Shift hold the angle, as the Line tool.
'   handles       a square where it starts, a circle where it ends; a radial has a second
'                 radius, and its focus (Shift+drag it out of the middle)
'   stops         diamonds on the line: drag along it, off it = gone (Del too); a double-click
'                 on the line adds one; a click sets it to FG (right-click: BG), Alt+click picks
'                 its colour; a colour dragged from the palette strip, the swatches or the
'                 FG / BG chips drops on a stop, or on the line as a new one
'   midpoints     a small dot between two stops: where the blend is half way (double-click:
'                 back to the middle)
' The gradient itself is VEC_G / VEC_GS (TOOLS/VECTOR). A new one takes its shape, repeat and
' colours from the TEXTMODE gradient's settings (TGRXS), which this tool's options bar shows.
' On a TEXTMODE layer the handles stay until something else changes the cells.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST VGR_ACT_TOOL = 3577     ' Tools > GRADIENT (Alt+G)
CONST VGR_ACT_SHAPE = 3578    ' + 0 linear, 1 radial, 2 conical
CONST VGR_ACT_SPREAD = 3581   ' + 0 clamp, 1 repeat, 2 mirror (TGR_CLAMP ...)
CONST VGR_ACT_COLORS = 3584   ' + 0 FG > BG, 1 drawer, 2 saved (TGRX_COL_*)
CONST VGR_ACT_REVERSE = 3587
CONST VGR_ACT_FILL = 3588     ' what it paints: + 0 the fill, 1 the stroke
CONST VGR_ACT_TAKE = 3590     ' use this gradient for TEXTMODE too (COLORS: SAVED)
CONST VGR_ACT_STOP_DEL = 3591
CONST VGR_ACT_LAST = 3591
' The Transparency tool is this tool with VGR.what = 2: the gradient's alphas fade the selected
' objects (groups too), or the pixels of a picture layer (TOOLS/FADE). A stop is as light as it is
' solid; a double-click or right-click on one asks its opacity, the wheel over it changes it.
' On an object it is the fade of what the drag starts on, its fill or its stroke (VGR.side); a group
' and an object that is faded as one stay that. BOTH / FILL / STROKE: TOOLS/VECTOR-SIDE.
CONST VGT_ACT_TOOL = 3615     ' Tools > TRANSPARENCY (Alt+T)
CONST VGT_ACT_REMOVE = 3616
CONST VGT_ACT_BAKE = 3617     ' a picture layer: its pixels stay faded, the handles go
CONST VGT_ACT_STOP = 3618     ' the picked stop's opacity

CONST VGR_H_A = 1, VGR_H_B = 2, VGR_H_R2 = 3, VGR_H_FOCUS = 4 ' handles
CONST VGR_DO_NONE = 0, VGR_DO_HANDLE = 1, VGR_DO_STOP = 2, VGR_DO_MID = 3, VGR_DO_LINE = 4, VGR_DO_NEW = 5, VGR_DO_DONE = 6
CONST VGR_REACH = 5           ' how near the pointer has to be to a handle, in screen pixels
CONST VGR_OFF = 16            ' a stop dragged this far off the line goes

TYPE VGR_OBJ
    tshape AS INTEGER  ' a new transparency: its shape and repeat, as the actions count them
    trep AS INTEGER
    what AS INTEGER    ' 0 fill, 1 stroke, 2 transparency
    side AS INTEGER    ' ... a transparency's: 0 the object's as one, 1 its fill's, 2 its stroke's
    obj AS LONG        ' the object whose handles show (its id)
    stp AS INTEGER     ' the picked stop (-1 = none)
    mode AS INTEGER    ' VGR_DO_*
    k AS INTEGER       ' the handle / stop / the stop before the midpoint
    gone AS INTEGER    ' the dragged stop is off the line
    moved AS INTEGER
    px AS DOUBLE       ' the press, on the canvas
    py AS DOUBLE
    rx AS INTEGER      ' ... on the screen
    ry AS INTEGER
    lastT AS DOUBLE
    lastX AS INTEGER
    lastY AS INTEGER
    hovK AS INTEGER    ' what the pointer is on (VGR_hit%'s answer)
    circ AS INTEGER    ' the dragged radial was a circle
    slow AS INTEGER
    slot AS INTEGER    ' TEXTMODE: the layer's text slot the handles are for (0 = none)
    layer AS LONG      ' ... and its history id
    c1 AS INTEGER      ' ... the cells it covers
    r1 AS INTEGER
    c2 AS INTEGER
    r2 AS INTEGER
    carry AS INTEGER   ' a colour is being dragged: 1 the palette / swatches, 2 the FG chip, 3 the BG chip
    carryCol AS _UNSIGNED LONG
    cx AS INTEGER      ' where it was picked up
    cy AS INTEGER
    lastFg AS _UNSIGNED LONG
    pend AS INTEGER    ' FG changed: for the picked stop, when the button is up
END TYPE
DIM SHARED VGR AS VGR_OBJ
DIM SHARED VGR_SRC AS STRING  ' the gradient when the drag began
DIM SHARED VGR_TG AS STRING   ' TEXTMODE: the gradient as laid (gradient text) ...
DIM SHARED VGR_TB AS STRING   ' ... the cells under it
DIM SHARED VGR_TA AS STRING   ' ... and with it
DIM SHARED VGR_TM AS STRING   ' ... which of them (a byte a cell, "" = all)
DIM SHARED VGR_TU AS STRING   ' ... the layer's content before this drag (its undo step)
VGR.stp = -1
