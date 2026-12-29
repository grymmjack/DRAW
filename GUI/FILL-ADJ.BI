''
' DRAW - GUI/FILL-ADJ.BI
' =============================================================================
' Interactive fill adjustment overlay mode.
' Toggled ON/OFF with F8. When enabled, every filled shape + custom brush
' release enters interactive adjustment mode (wheel=scale, drag=pan,
' Enter=commit, Esc=cancel).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST FILL_ADJ_SHAPE_RECT    = 0
CONST FILL_ADJ_SHAPE_ELLIPSE = 1
CONST FILL_ADJ_SHAPE_POLYGON = 2
CONST FILL_ADJ_SHAPE_FLOOD   = 3

' Paint source mode (what is being tiled/sampled)
CONST FILL_ADJ_PAINT_BRUSH    = 0 ' Custom brush tiling
CONST FILL_ADJ_PAINT_PATTERN  = 1 ' Drawer pattern tiling
CONST FILL_ADJ_PAINT_GRADIENT = 2 ' Drawer gradient mapping

' Drag mode constants (the vector fills' box: TOOLS/VECTOR-FILL)
CONST FILL_ADJ_DRAG_NONE    = 0   ' Not dragging
CONST FILL_ADJ_DRAG_PAN     = 1   ' Dragging background = pan origin
CONST FILL_ADJ_DRAG_UNIFORM = 2   ' The far corner = uniform scale
CONST FILL_ADJ_DRAG_SCALE_X = 3   ' The first side's end = scale X only
CONST FILL_ADJ_DRAG_SCALE_Y = 4   ' The second side's end = scale Y only
CONST FILL_ADJ_DRAG_ROTATE  = 5   ' Dragging rotation handle = rotate tile
CONST FILL_ADJ_DRAG_DITHER  = 6   ' D held + drag = move the dither pattern
CONST FILL_ADJ_ROT_SNAP     = 15  ' Ctrl + rotate drag: degrees a step

TYPE FILL_ADJ_OBJ
    ENABLED        AS INTEGER ' Toggle: F8 latches this on/off
    ACTIVE         AS INTEGER ' Whether interactive adjustment mode is on
    SHAPE_TYPE     AS INTEGER ' FILL_ADJ_SHAPE_*
    ' Rect geometry
    RECT_X1        AS INTEGER
    RECT_Y1        AS INTEGER
    RECT_X2        AS INTEGER
    RECT_Y2        AS INTEGER
    RECT_HDIV      AS INTEGER ' shape parameterization: horizontal divisions
    RECT_VDIV      AS INTEGER ' shape parameterization: vertical divisions
    ' Ellipse geometry
    ELL_CX         AS INTEGER
    ELL_CY         AS INTEGER
    ELL_RX         AS SINGLE
    ELL_RY         AS SINGLE
    ELL_SLICES     AS INTEGER ' shape parameterization: pie slices
    ELL_RINGS      AS INTEGER ' shape parameterization: concentric rings
    ' Polygon vertex count (vertices in FILL_ADJ_POLY_X/Y arrays)
    POLY_COUNT     AS INTEGER
    ' Flood fill mask (canvas-sized image: white=filled, transparent=skip)
    FILL_MASK      AS LONG
    FLOOD_X1       AS INTEGER ' Flood fill bounding box
    FLOOD_Y1       AS INTEGER
    FLOOD_X2       AS INTEGER
    FLOOD_Y2       AS INTEGER
    ' Paint source mode
    PAINT_MODE     AS INTEGER ' FILL_ADJ_PAINT_* — what type of fill
    ' Tile adjustment parameters
    TILE_W         AS SINGLE  ' Current tile width (starts at brush width)
    TILE_H         AS SINGLE  ' Current tile height (starts at brush height)
    ORIGIN_X       AS SINGLE  ' Tile origin X offset (canvas pixels)
    ORIGIN_Y       AS SINGLE  ' Tile origin Y offset (canvas pixels)
    ROTATION       AS SINGLE  ' Tile rotation in degrees (0 = no rotation)
    ' Undo/restore images
    REDRAW_IMG     AS LONG    ' Layer state to restore before each re-render
    CANCEL_IMG     AS LONG    ' Layer state for full cancel (pre-shape)
    LAYER_IDX      AS INTEGER ' Which layer index
    HISTORY_FLAGS  AS LONG    ' History flags for commit
    ' Drag state
    DRAGGING       AS INTEGER ' Whether currently dragging
    DRAG_MODE      AS INTEGER ' FILL_ADJ_DRAG_* — what's being dragged
    DRAG_START_MX  AS INTEGER ' Screen X when drag started
    DRAG_START_MY  AS INTEGER ' Screen Y when drag started
    DRAG_START_CX  AS INTEGER ' Canvas X when drag started
    DRAG_START_CY  AS INTEGER ' Canvas Y when drag started
    START_ORIGIN_X AS SINGLE  ' Origin X at drag start
    START_ORIGIN_Y AS SINGLE  ' Origin Y at drag start
    START_TILE_W   AS SINGLE  ' Tile W at drag start (for scale drags)
    START_TILE_H   AS SINGLE  ' Tile H at drag start (for scale drags)
    START_ROTATION AS SINGLE  ' Rotation at drag start (for rotate drags)
    MOVED          AS INTEGER ' the drag has moved the pointer
    BOX_NX         AS INTEGER ' the box: how many tiles wide and high ...
    BOX_NY         AS INTEGER
    BOX_I          AS LONG    ' ... from which tile on (FILL_ADJ_frame)
    BOX_J          AS LONG
END TYPE

DIM SHARED FILL_ADJ             AS FILL_ADJ_OBJ
DIM SHARED FILL_ADJ_POLY_X(999) AS INTEGER
DIM SHARED FILL_ADJ_POLY_Y(999) AS INTEGER

' The fill's own dither (BUGS.md 2026-11-15), set while a fill is adjusted:
'   D tap = cycle the mode (the per-pixel ones, then the error diffusions
'   Floyd-Steinberg ... Shiau-Fan: FILL_ADJ_render_paint_mode), D+wheel =
'   amount, D+drag = move the pattern, D+Shift+1-9 = save a preset, D+1-9 =
'   recall it. A gradient fill takes it in place of the gradient's own dither
'   (the gradient is not changed); a pattern / brush fill is thinned by it
'   (amount = how much of the fill stays). Kept in DRAW.cfg (FILL_DITHER,
'   FILL_PRESETS), so it is the same on the next fill and the next run.
TYPE FILL_DITHER_OBJ
    mode   AS INTEGER ' GJ_IMGADJ_DITHER_* (per-pixel or error diffusion), or DITHER_NONE = off (a gradient keeps its own)
    amount AS SINGLE  ' 0..1
    ox     AS INTEGER ' the pattern's offset, canvas px
    oy     AS INTEGER
    sox    AS INTEGER ' the offset when the D+drag began
    soy    AS INTEGER
    baseW  AS SINGLE  ' the fill's tile when it began (a preset keeps its scale, not a size)
    baseH  AS SINGLE
    dDown  AS INTEGER ' D held while a fill is adjusted (FILL_ADJ_keys%)
    dUsed  AS INTEGER ' ...with the wheel / a drag / a digit: no cycle when D goes up
    ovr    AS INTEGER ' the gradient resolver takes this dither (FILL_ADJ_render_paint_mode)
    loaded AS INTEGER ' read from the cfg (FILL_DITHER_load)
END TYPE
DIM SHARED FILL_DITHER AS FILL_DITHER_OBJ
DIM SHARED FILL_PRESET(1 TO 9) AS STRING ' "mode,amount%,ox,oy,rotation,scaleX%,scaleY%,originX,originY" or ""

' Anti-aliasing: a scaled / turned tile read smoothly, soft shape edges (native/tile_soft.h)
CONST FILL_ADJ_SOFT_PSET = 1 ' FILL_ADJ_soft_put: a whole pixel replaces what is there (patterns, gradients)
DECLARE LIBRARY "../native/tile_soft"
    FUNCTION tls_need& (BYVAL w AS LONG, BYVAL h AS LONG, BYVAL bw AS LONG, BYVAL bh AS LONG, BYVAL deg AS SINGLE)
    SUB tls_set (BYVAL px AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL stride AS LONG, BYVAL bw AS LONG, BYVAL bh AS LONG, BYVAL deg AS SINGLE, BYVAL fx AS LONG, BYVAL fy AS LONG, BYVAL pal AS LONG)
    SUB tls_ink (BYVAL c AS _UNSIGNED LONG)
    SUB tls_poly (BYVAL xs AS _OFFSET, BYVAL ys AS _OFFSET, BYVAL n AS LONG)
    FUNCTION tls_poly_cover! (BYVAL x AS SINGLE, BYVAL y AS SINGLE)
    FUNCTION tls_px~& (BYVAL x AS SINGLE, BYVAL y AS SINGLE)
    FUNCTION tls_cover! ()
END DECLARE
