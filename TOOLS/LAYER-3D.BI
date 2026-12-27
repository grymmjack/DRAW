''
' DRAW - TOOLS/LAYER-3D.BI
' =============================================================================
' 3D layers (L3D_), PLANS/LAYER-3D.md: a code layer (TOOLS/CODE-LAYER-RUN) of kind CLAY_KIND_3D.
' Its source (CLAY_VALS: "R3D=" + r3d_text's text) is a scene: models, lights, empties, a camera, the
' pixel-art settings. native/r3d.h has the scene, the files, the software renderer (the same pixels
' on every system, no window needed).
'   models    are kept by the hash of what they hold, one copy however many use them; the .draw has
'             the ones its scenes name (L3D_chunk$, in drCd). The scene remembers the file too: a
'             changed file is read again (LINKED)
'   canvas    a view of the scene while the layer is the current one: a click selects, a drag moves /
'             turns / scales (L3D.mode); G R S, then X Y Z, a number, Enter / Esc; middle drag orbits,
'             with Shift pans, the wheel goes nearer (L3D_mouse, L3D_keys%, L3D_wheel%)
'   frames    the document's frames each show the scene at their time (keys: r3d_key_set)
'   undo      one step a gesture: L3D_begin takes the layer as it was, L3D_land records it
' QA: layer-3d.sh, layer-3d-stage.sh, layer-3d-output.sh; DEV/3d/unit.cpp. Dump: L3D lines.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST L3D_ACT_FIRST = 3860, L3D_ACT_LAST = 3914
CONST L3D_ACT_NEW = 3860      ' Layer > NEW 3D LAYER
CONST L3D_ACT_FILE = 3861     ' ... FROM MODEL...
CONST L3D_ACT_MOVE = 3862     ' what a drag does
CONST L3D_ACT_ROTATE = 3863
CONST L3D_ACT_SCALE = 3864
CONST L3D_ACT_ORBIT = 3865
CONST L3D_ACT_LIGHT = 3866    ' adds a light
CONST L3D_ACT_ADD = 3867      ' 3867 - 3874: a cube, sphere, cylinder, cone, torus, plane, an empty, a model file
CONST L3D_ACT_COPY = 3875     ' the selected thing again
CONST L3D_ACT_DELETE = 3876
CONST L3D_ACT_VIEW = 3877     ' 3877 - 3882: front, side, top, back, isometric for pixels, all of it
CONST L3D_ACT_BOARD = 3883    ' the layer below as a board
CONST L3D_ACT_KEY = 3884      ' a key for the selected thing (none: the camera) at this frame
CONST L3D_ACT_UNKEY = 3885
CONST L3D_ACT_TURNTABLE = 3886 ' the camera once round over the frames
CONST L3D_ACT_SHEET = 3887    ' a picture of 4 / 8 / 16 sides
CONST L3D_ACT_RASTER = 3888   ' what it shows as a plain layer
CONST L3D_ACT_TEXTMODE = 3889 ' ... as a TEXTMODE layer
CONST L3D_ACT_RELOAD = 3890   ' its model files read again
CONST L3D_ACT_GRID = 3891     ' the ground grid

' a node's numbers and the scene's (r3d.h's enums)
CONST L3D_PX = 0, L3D_PY = 1, L3D_PZ = 2, L3D_RX = 3, L3D_RY = 4, L3D_RZ = 5, L3D_SX = 6, L3D_SY = 7, L3D_SZ = 8
CONST L3D_VISIBLE = 9, L3D_PARENT = 10, L3D_KIND = 11, L3D_COLOR = 12, L3D_SHADE = 13, L3D_SPEC = 14, L3D_POINT = 15, L3D_POWER = 16, L3D_PICTURE = 17, L3D_LAYER = 18, L3D_DEPTH = 19, L3D_NF = 20
CONST L3D_YAW = 0, L3D_PITCH = 1, L3D_DIST = 2, L3D_FOV = 3, L3D_ORTHO = 4, L3D_TX = 5, L3D_TY = 6, L3D_TZ = 7, L3D_SEL = 19, L3D_AA = 20, L3D_SF = 21
CONST L3D_NODE_KEYS = "PX PY PZ RX RY RZ SX SY SZ VISIBLE PARENT KIND COLOR SHADE SPEC POINT POWER PICTURE LAYER DEPTH"
CONST L3D_SCENE_KEYS = "YAW PITCH DIST FOV ORTHO TX TY TZ AMBIENT AMBPOWER RES BANDS PALETTE DITHER OUTLINE OUTCOLOR CLEAN EDGES SNAP SEL AA"
CONST L3D_AA_QUICK = 200000 ' more pixels than this: no soft edges while a change is going on
CONST L3D_MODEL = 0, L3D_LIGHT = 1, L3D_EMPTY = 2
CONST L3D_SHAPES = "cube sphere cylinder cone torus plane"
CONST L3D_DO_MOVE = 1, L3D_DO_ROTATE = 2, L3D_DO_SCALE = 3, L3D_DO_ORBIT = 4, L3D_DO_PAN = 5

DECLARE LIBRARY "../native/r3d"
    FUNCTION r3d_parse& (t AS STRING, BYVAL n AS LONG)
    SUB r3d_new ()
    FUNCTION r3d_text& ()
    SUB r3d_take (t AS STRING)
    FUNCTION r3d_count& ()
    FUNCTION r3d_get# (BYVAL i AS LONG, BYVAL f AS LONG)
    SUB r3d_put (BYVAL i AS LONG, BYVAL f AS LONG, BYVAL v AS DOUBLE)
    FUNCTION r3d_name& (BYVAL i AS LONG, BYVAL what AS LONG)
    SUB r3d_rename (BYVAL i AS LONG, t AS STRING, BYVAL n AS LONG, BYVAL what AS LONG)
    FUNCTION r3d_add& (BYVAL kind AS LONG, nm AS STRING, BYVAL nn AS LONG, ms AS STRING, BYVAL mn AS LONG)
    FUNCTION r3d_copy& (BYVAL i AS LONG)
    SUB r3d_del (BYVAL i AS LONG)
    FUNCTION r3d_obj& (t AS STRING, BYVAL n AS LONG, m AS STRING, BYVAL mn AS LONG)
    FUNCTION r3d_glb& (t AS STRING, BYVAL n AS LONG, b AS STRING, BYVAL bn AS LONG)
    FUNCTION r3d_wants& ()
    FUNCTION r3d_want& (BYVAL i AS LONG)
    SUB r3d_give (BYVAL i AS LONG, BYVAL p AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    FUNCTION r3d_keep& ()
    FUNCTION r3d_in# (BYVAL what AS LONG)
    FUNCTION r3d_faces& (BYVAL i AS LONG)
    FUNCTION r3d_has& (id AS STRING, BYVAL n AS LONG)
    FUNCTION r3d_pack& (id AS STRING, BYVAL n AS LONG)
    FUNCTION r3d_unpack& (id AS STRING, BYVAL idn AS LONG, d AS STRING, BYVAL n AS LONG)
    FUNCTION r3d_layer& (BYVAL id AS LONG, BYVAL px AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB r3d_palette (p AS STRING, BYVAL n AS LONG)
    SUB r3d_soft (BYVAL only AS LONG, BYVAL quick AS LONG)
    SUB r3d_render (BYVAL img AS _OFFSET, BYVAL iw AS LONG, BYVAL ih AS LONG, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL fr AS DOUBLE, BYVAL turn AS DOUBLE)
    FUNCTION r3d_pick& (BYVAL x AS LONG, BYVAL y AS LONG)
    FUNCTION r3d_at# (BYVAL X AS DOUBLE, BYVAL Y AS DOUBLE, BYVAL Z AS DOUBLE, BYVAL fr AS DOUBLE, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL what AS LONG)
    FUNCTION r3d_world# (BYVAL i AS LONG, BYVAL fr AS DOUBLE, BYVAL what AS LONG)
    FUNCTION r3d_box# (BYVAL i AS LONG, BYVAL fr AS DOUBLE, BYVAL what AS LONG)
    SUB r3d_drag (BYVAL i AS LONG, BYVAL fr AS DOUBLE, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL axes AS LONG, BYVAL dx AS DOUBLE, BYVAL dy AS DOUBLE, BYVAL snap AS DOUBLE, v0 AS STRING)
    SUB r3d_reparent (BYVAL i AS LONG, BYVAL p AS LONG, BYVAL fr AS DOUBLE)
    SUB r3d_turn (BYVAL i AS LONG, BYVAL fr AS DOUBLE, BYVAL axis AS LONG, BYVAL deg AS DOUBLE, v0 AS STRING)
    FUNCTION r3d_key& (BYVAL i AS LONG, BYVAL k AS LONG, BYVAL what AS LONG)
    SUB r3d_key_set (BYVAL i AS LONG, BYVAL fr AS LONG, BYVAL ease AS LONG)
    SUB r3d_key_del (BYVAL i AS LONG, BYVAL fr AS LONG)
    SUB r3d_go (BYVAL fr AS DOUBLE)
END DECLARE

TYPE L3D_OBJ
    mode    AS INTEGER ' what a drag on the canvas does: L3D_DO_MOVE ... L3D_DO_ORBIT
    op      AS INTEGER ' ... being done now (0 none; also L3D_DO_PAN)
    byKey   AS INTEGER ' ... it began with G / R / S: the pointer moves it with no button down
    btn     AS INTEGER ' ... it ends when this button goes up (1 left, 3 middle)
    axes    AS INTEGER ' ... 1 x, 2 y, 4 z; 0 = as the screen lies
    node    AS INTEGER ' ... on this thing
    x0      AS SINGLE  ' ... from here (canvas px)
    y0      AS SINGLE
    moved   AS INTEGER ' ... the pointer left there
    yaw0    AS DOUBLE  ' ... the camera then
    pitch0  AS DOUBLE
    fx      AS LONG    ' the frame worked in: its cell, its number
    fy      AS LONG
    fw      AS LONG
    fh      AS LONG
    fr      AS INTEGER
    id      AS LONG    ' the layer being changed (historyId): L3D_BEFORE is from before it
    at      AS DOUBLE  ' ... changed last then: recorded when nothing more came
    noGrid  AS INTEGER ' the ground grid is off
    sel     AS INTEGER ' the thing selected, -1 = none (the camera)
    selId   AS LONG    ' ... on this layer
    linkAt  AS DOUBLE  ' the model files were looked at then
    sheet   AS INTEGER ' sides of a sprite sheet: 4, 8, 16
    ease    AS INTEGER ' a new key's way to the next
END TYPE
DIM SHARED L3D AS L3D_OBJ
L3D.mode = L3D_DO_MOVE: L3D.sel = -1: L3D.sheet = 8: L3D.ease = 3
DIM SHARED L3D_SRC AS STRING     ' the scene in the model is this layer text
DIM SHARED L3D_BEFORE AS STRING  ' the layer as it was before the gesture (CLAY_state$)
DIM SHARED L3D_WHAT AS STRING    ' ... what it is called in the history
DIM SHARED L3D_VWAS AS STRING      ' the thing's nine numbers when the drag began
DIM SHARED L3D_TYPED AS STRING     ' a number being typed for it
DIM SHARED L3D_ERR AS STRING
DIM SHARED L3D_CLI AS STRING     ' --model FILE, --3d-set KEY=VALUE, in their order: "M" / "S" + text, zero-ended
DIM SHARED L3D_STAMPS AS STRING  ' the files looked at: path, tab, stamp, a line each
DIM SHARED L3D_HELD AS INTEGER ' the key of L3D_key% that was down a frame ago
