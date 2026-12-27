''
' DRAW - TOOLS/VECTOR.BI
' =============================================================================
' Vector objects, the pure core (VEC_; PLANS/VECTOR-LAYERS.md): the object list of one
' vector layer - paths with nodes, rects, ellipses, stars, groups -, their styles and
' gradients, SVG out and in, bounding boxes, flattening, hit tests. No DRAW globals
' and no drawing: TOOLS/VECTOR-RUN (VECX_) is DRAW's side. Uses TOOLS/DRAW-STR's SVG
' readers (DSTR_sv_*). Unit test: QA/unit/vector-unit.bas.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' Kinds of object
CONST VEC_PATH = 1, VEC_RECT = 2, VEC_ELLIPSE = 3, VEC_STAR = 4, VEC_SMART = 5, VEC_GROUP = 9
' Node types (Inkscape's): handles free / in line / in line + equal / worked out from the neighbours
CONST VEC_CUSP = 0, VEC_SMOOTH = 1, VEC_SYMM = 2, VEC_AUTO = 3
' Corner types (baked at the write; the node keeps its sharp place)
CONST VEC_CR_SHARP = 0, VEC_CR_FILLET = 1, VEC_CR_CHAMFER = 2, VEC_CR_INVERT = 3
' Paint
CONST VEC_P_NONE = 0, VEC_P_FLAT = 1, VEC_P_GRAD = 2, VEC_P_PAT = 3 ' (a pattern: a picture in tiles, TOOLS/VECTOR-PAT)
CONST VEC_AL_ON = 0, VEC_AL_OUT = 1, VEC_AL_IN = 2 ' where a closed outline's stroke lies
CONST VEC_ALIGNS = "on outside inside"
CONST VEC_CAP_BUTT = 0, VEC_CAP_ROUND = 1, VEC_CAP_SQUARE = 2
CONST VEC_JOIN_MITER = 0, VEC_JOIN_ROUND = 1, VEC_JOIN_BEVEL = 2
CONST VEC_NONZERO = 0, VEC_EVENODD = 1

' An object. The list is in drawing order (the first is at the bottom); a group stands
' before its members, whose par is its id (so a group and all in it are one run of the
' list). A path's nodes are packed in d; the other kinds have parameters:
'   RECT    p1 x, p2 y, p3 w, p4 h, p5 rx, p6 ry
'   ELLIPSE p1 cx, p2 cy, p3 rx, p4 ry
'   STAR    p1 cx, p2 cy, p3 r, p4 inner r (0 = a plain polygon), p5 points, p6 turn (radians)
'   SMART   nm2 the shape, p1 - p8 its own (TOOLS/VECTOR-RUN bakes d from them)
' m is for the kinds with parameters: a turn / slant (a path's nodes are moved instead, a
' group has none), so a 1 px stroke stays 1 px whatever is done to the shape.
TYPE VEC_OBJ
    id AS LONG
    par AS LONG
    kind AS INTEGER
    nm AS STRING
    nm2 AS STRING
    sel AS INTEGER
    hid AS INTEGER
    lck AS INTEGER
    p1 AS DOUBLE
    p2 AS DOUBLE
    p3 AS DOUBLE
    p4 AS DOUBLE
    p5 AS DOUBLE
    p6 AS DOUBLE
    p7 AS DOUBLE
    p8 AS DOUBLE
    d AS STRING
    ma AS DOUBLE
    mb AS DOUBLE
    mc AS DOUBLE
    md AS DOUBLE
    me AS DOUBLE
    mf AS DOUBLE
    fk AS INTEGER           ' fill: VEC_P_*
    fc AS _UNSIGNED LONG    ' its colour (alpha in it)
    fg AS STRING            ' its gradient (VEC_grad_*) or pattern (VPT_*; fc's alpha is then its opacity)
    sk AS INTEGER           ' stroke paint
    sc AS _UNSIGNED LONG
    sg AS STRING
    sw AS DOUBLE            ' stroke width
    al AS INTEGER           ' VEC_AL_*: on, outside, inside the outline (VEC_align% = what counts)
    cap AS INTEGER
    jn AS INTEGER
    ml AS DOUBLE            ' miter limit
    dash AS STRING          ' "4 2" ("" = solid)
    dof AS DOUBLE           ' dash offset
    op AS DOUBLE            ' opacity 0 - 1
    rule AS INTEGER         ' VEC_NONZERO / VEC_EVENODD
    fr AS INTEGER           ' the frame it belongs to when its middle is not in it (0 = where the middle is; TOOLS/VECTOR-ANIM)
    tg AS STRING            ' its transparency (a gradient whose alphas count; "" = none)
    tf AS STRING            ' ... its fill's own, and its stroke's (no group has them); tg fades the two together
    ts AS STRING
    og AS INTEGER           ' TRUE: it has an origin of its own (TOOLS/ORIGIN), at gx, gy; else its box's middle
    gx AS DOUBLE
    gy AS DOUBLE
END TYPE

TYPE VEC_NODE ' handles are places, not offsets; one on its node = none
    x AS DOUBLE
    y AS DOUBLE
    ix AS DOUBLE ' the handle before it
    iy AS DOUBLE
    ox AS DOUBLE ' the handle after it
    oy AS DOUBLE
    tp AS INTEGER ' VEC_CUSP ...
    ct AS INTEGER ' VEC_CR_*
    cr AS DOUBLE  ' the corner's radius
    st AS INTEGER ' TRUE: a subpath starts here
    cl AS INTEGER ' (on the first) TRUE: the subpath is closed
    sel AS INTEGER
END TYPE
CONST VEC_NODE_SZ = 60 ' bytes of a packed node

TYPE VEC_MATRIX ' x' = a x + c y + e, y' = b x + d y + f
    a AS DOUBLE
    b AS DOUBLE
    c AS DOUBLE
    d AS DOUBLE
    e AS DOUBLE
    f AS DOUBLE
END TYPE

TYPE VEC_STOP
    pos AS DOUBLE
    col AS _UNSIGNED LONG
    md AS DOUBLE ' where the blend to the next stop is half way (0 - 1, 0.5 = the middle)
END TYPE

REDIM SHARED VEC_O(1 TO 32) AS VEC_OBJ
DIM SHARED VEC_N AS LONG
DIM SHARED VEC_W AS LONG, VEC_H AS LONG ' the picture's size
DIM SHARED VEC_AA AS INTEGER             ' drawn with soft edges: 0 / 1, -1 = its SVG does not say (draw:aa on <svg>)
VEC_AA = -1
DIM SHARED VEC_NEXT AS LONG             ' the next object's id
DIM SHARED VEC_ERR AS STRING            ' why VEC_read% failed
DIM SHARED VEC_SKIP AS STRING           ' what VEC_read% left out: "<text> <image>"
' The nodes being worked on (VEC_nodes_get / VEC_nodes$)
REDIM SHARED VEC_ND(1 TO 64) AS VEC_NODE
DIM SHARED VEC_NC AS LONG
' A flattened outline: points in the picture's pixels; VEC_PS TRUE = a subpath starts here
REDIM SHARED VEC_PX(1 TO 256) AS DOUBLE, VEC_PY(1 TO 256) AS DOUBLE, VEC_PS(1 TO 256) AS INTEGER, VEC_PCL(1 TO 256) AS INTEGER
DIM SHARED VEC_PN AS LONG
' A gradient being worked on: kind 1 linear (x1, y1 -> x2, y2), 2 radial (x1, y1 the
' centre, x2 the radius, fx, fy the focus), 3 conical (centre x1, y1, start at x2, y2)
TYPE VEC_GRAD_OBJ
    kind AS INTEGER
    x1 AS DOUBLE
    y1 AS DOUBLE
    x2 AS DOUBLE
    y2 AS DOUBLE
    fx AS DOUBLE
    fy AS DOUBLE
    spread AS INTEGER ' 0 pad, 1 reflect, 2 repeat
    m AS VEC_MATRIX
    n AS INTEGER
    dm AS INTEGER ' its dither: 0 none, else a GJ_IMGADJ_DITHER_* + 1 (one DITHER_get_threshold! knows)
    ds AS DOUBLE ' how strong, 0 - 1
END TYPE
CONST VEC_STOP_MAX = 64
DIM SHARED VEC_G AS VEC_GRAD_OBJ, VEC_GS(0 TO VEC_STOP_MAX) AS VEC_STOP

' VEC_svg$'s flags
CONST VEC_SVG_DRAW = 1  ' keep DRAW's own data (the draw: namespace)
CONST VEC_SVG_SEL = 2   ' only the selected objects
CONST VEC_SVG_PRETTY = 4 ' one element a line, indented
CONST VEC_NS = "https://github.com/grymmjack/DRAW"
' string building (a big SVG: no quadratic +)
DIM SHARED VEC_SB AS STRING, VEC_SBN AS LONG
DIM SHARED VEC_CSS AS STRING ' the <style> sheet being read: LF + "class{" + declarations + "}"
DIM SHARED VEC_COLS AS STRING ' the CSS colour names (" red:FF0000 "...)
