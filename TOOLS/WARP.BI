$INCLUDEONCE
' =============================================================================
' TOOLS/WARP.BI - the Warp tool (WRP_; PLANS/VECTOR-LAYERS.md, Toolbox): Alt+W. A brush that
' pushes, twirls, pinches, bloats and restores, and a mesh of points to drag.
'   - A picture layer: the pixels bend. HARD PIXELS (CFG.WARP_HARD) takes every pixel from the
'     nearest one of the picture, so no new colour comes up; off, the colours mix. As long as
'     nothing else happens to the layer all strokes bend one kept picture, so it is sampled once,
'     and RESTORE brings it back. A selection, and an animation's frame, hold the warp in.
'   - A vector layer: the nodes and handles move (the selected objects, else all), segments under
'     the brush get nodes of their own; a path stays a path.
' Native part: native/warp.h. QA: WARP / WARPP dump lines, warp-tool.sh.
' =============================================================================

DECLARE LIBRARY "../native/warp"
    SUB wp_open (BYVAL src AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB wp_close
    SUB wp_box (BYVAL x AS LONG, BYVAL y AS LONG, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB wp_mask (BYVAL m AS _OFFSET, BYVAL mw AS LONG, BYVAL mh AS LONG, BYVAL x AS LONG, BYVAL y AS LONG)
    SUB wp_dab (BYVAL kind AS LONG, BYVAL x AS DOUBLE, BYVAL y AS DOUBLE, BYVAL vx AS DOUBLE, BYVAL vy AS DOUBLE, BYVAL r AS DOUBLE, BYVAL s AS DOUBLE)
    SUB wp_draw (BYVAL dst AS _OFFSET, BYVAL hard AS LONG)
    FUNCTION wp_hash& (BYVAL img AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB wp_mesh (BYVAL nx AS LONG, BYVAL ny AS LONG, BYVAL x AS DOUBLE, BYVAL y AS DOUBLE, BYVAL w AS DOUBLE, BYVAL h AS DOUBLE)
    SUB wp_mesh_pt (BYVAL k AS LONG, BYVAL x AS DOUBLE, BYVAL y AS DOUBLE)
    SUB wp_mesh_draw (BYVAL dst AS _OFFSET, BYVAL hard AS LONG)
    SUB wp_mesh_at (BYVAL x AS DOUBLE, BYVAL y AS DOUBLE)
    SUB wp_dab_at (BYVAL kind AS LONG, BYVAL px AS DOUBLE, BYVAL py AS DOUBLE, BYVAL x AS DOUBLE, BYVAL y AS DOUBLE, BYVAL vx AS DOUBLE, BYVAL vy AS DOUBLE, BYVAL r AS DOUBLE, BYVAL s AS DOUBLE)
    FUNCTION wp_x# ()
    FUNCTION wp_y# ()
END DECLARE

CONST WRP_ACT_FIRST = 3720
CONST WRP_ACT_TOOL = 3720
CONST WRP_ACT_MODE0 = 3721 ' PUSH TWIRL PINCH BLOAT RESTORE MESH (3721-3726)
CONST WRP_ACT_HARD = 3727
CONST WRP_ACT_RESET = 3728 ' the mesh flat again
CONST WRP_ACT_LAST = 3739

CONST WRP_PUSH = 0 ' CFG.WARP_MODE
CONST WRP_TWIRL = 1
CONST WRP_PINCH = 2
CONST WRP_BLOAT = 3
CONST WRP_RESTORE = 4
CONST WRP_MESH = 5
CONST WRP_MAX_CELLS = 8
CONST WRP_MAX_STEPS = 64

TYPE WRP_OBJ
    doing AS INTEGER ' 0 nothing, 1 a brush stroke, 2 a mesh point, 3 the button is held, no more
    moved AS INTEGER
    vec   AS INTEGER ' the layer is a vector layer
    lx    AS DOUBLE ' the pointer the last time, canvas places
    ly    AS DOUBLE
    t     AS DOUBLE ' ... and when
    img   AS LONG '   the layer's picture before the stroke
    k     AS INTEGER ' the mesh point dragged
    hov   AS INTEGER
    px    AS DOUBLE ' where the drag began, and the point then
    py    AS DOUBLE
    ox    AS DOUBLE
    oy    AS DOUBLE
    live  AS INTEGER ' what the native part holds: 0 nothing, 1 a picture under the brush, 2 a mesh
    n     AS INTEGER ' the mesh: n x n cells
    x     AS DOUBLE ' ... over this box
    y     AS DOUBLE
    w     AS DOUBLE
    h     AS DOUBLE
    stp   AS INTEGER ' steps noted
END TYPE
DIM SHARED WRP AS WRP_OBJ
DIM SHARED WRP_SEEN AS STRING ' the document as it was after the last stroke
DIM SHARED WRP_PX(0 TO 80) AS DOUBLE ' the mesh's points
DIM SHARED WRP_PY(0 TO 80) AS DOUBLE
DIM SHARED WRP_ST(0 TO WRP_MAX_STEPS) AS STRING ' the points at a step (0 = flat) ...
DIM SHARED WRP_SH(0 TO WRP_MAX_STEPS) AS STRING ' ... and what the layer was like
DIM SHARED WRP_VN AS LONG ' vector: the objects it moves
REDIM SHARED WRP_VI(0) AS LONG ' their ids
REDIM SHARED WRP_VD(0) AS STRING ' their nodes with the mesh flat
REDIM SHARED WRP_VB(0) AS DOUBLE ' their boxes, four each
