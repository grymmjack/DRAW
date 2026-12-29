''
' DRAW - TOOLS/SHADER.BI
' =============================================================================
' Fragment shaders (SHD_), PLANS/SHADER-LAYERS.md: the runner every shader goes through, the inputs a
' source declares, and shader layers - a code layer (TOOLS/CODE-LAYER-RUN) of kind CLAY_KIND_SHADER
' whose source is a .frag. Live effects (TOOLS/LAYER-FX) use the same runner and inputs.
'   runner    native/shader_pass.h: a job of pictures and passes, run in SUB _GL, read back. QB64-PE
'             holds the whole program up for SUB _GL every frame it is in the display order, so it is
'             in it only while a job waits (SHD_run%). No card, no driver: SHD_run% is FALSE and says why
'   inputs    a uniform with //$INPUT after it is a control: 'uniform float SIZE; //$INPUT min=1 max=64
'             value=8 label="SIZE" title="HOW BIG"'. int, bool (a checkbox), int with
'             choices="A,B" (a list), vec3 / vec4 (a color), vec2 (a point on the canvas, 0 - 1), sampler2D
'             (another layer). The form is made from them (SHD_form_file$): values, presets, keys and
'             undo are a code layer's
'   given     uResolution uTime uFrame uMouse uLayer (what is under a shader layer; the layer an effect
'             is on) uCanvas (all under it) uPalette uPaletteSize; ShaderToy's names too
'   time      TIME in the form, plus the frame's; with LIVE it runs
' QA: shader-layer.sh. Dump: SHD lines.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST SHD_ACT_FIRST = 3920, SHD_ACT_LAST = 3939
CONST SHD_ACT_NEW = 3920     ' Layer > NEW SHADER LAYER
CONST SHD_ACT_FILE = 3921    ' ... FROM FILE...
CONST SHD_ACT_LIVE = 3922    ' LIVE on / off
CONST SHD_ACT_FOLDER = 3923  ' the user's shader folder

CONST SHD_MAX = 200
CONST SHD_IN_MAX = 32
CONST SHD_FLOAT = 1, SHD_INT = 2, SHD_BOOL = 3, SHD_LIST = 4, SHD_RGB = 5, SHD_RGBA_IN = 6, SHD_POINT_IN = 7, SHD_LAYER_IN = 8
CONST SHD_FIRST = "PLASMA" ' what a new shader layer shows

DECLARE LIBRARY "../native/shader_pass"
    SUB shp_drain ()
    SUB shp_begin ()
    SUB shp_chain (BYVAL px AS _OFFSET, BYVAL stride AS LONG, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB shp_pass (s AS STRING, BYVAL n AS LONG, BYVAL mix AS SINGLE)
    SUB shp_soft (BYVAL soft AS LONG, BYVAL pal AS LONG)
    SUB shp_num (n AS STRING, BYVAL nn AS LONG, BYVAL kind AS LONG, BYVAL a AS SINGLE, BYVAL b AS SINGLE, BYVAL c AS SINGLE, BYVAL d AS SINGLE)
    SUB shp_image (n AS STRING, BYVAL nn AS LONG, BYVAL px AS _OFFSET, BYVAL stride AS LONG, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB shp_colors (n AS STRING, BYVAL nn AS LONG, c AS STRING, BYVAL count AS LONG)
    SUB shp_go ()
    FUNCTION shp_state& ()
    SUB shp_drop ()
    FUNCTION shp_error$ ()
    FUNCTION shp_error_line& ()
    SUB shp_out (BYVAL i AS LONG, BYVAL px AS _OFFSET, BYVAL stride AS LONG, BYVAL x AS LONG, BYVAL y AS LONG)
    SUB shp_mix (BYVAL dst AS _OFFSET, BYVAL stride AS LONG, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL src AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL m AS SINGLE)
    FUNCTION shp_hash# (BYVAL px AS _OFFSET, BYVAL n AS DOUBLE)
END DECLARE

DIM SHARED SHD_ERR AS STRING     ' why the last run failed
DIM SHARED SHD_ERR_LINE AS LONG  ' ... the source's line (0: none)
DIM SHARED SHD_RUNS AS LONG      ' jobs run (the dump's)
DIM SHARED SHD_CLOCK0 AS DOUBLE  ' LIVE's time began

' the shaders there are (SHD_scan): ASSETS/SHADERS/<GROUP>/*.frag, then the user's
DIM SHARED SHD_N AS INTEGER
DIM SHARED SHD_PATH(1 TO SHD_MAX) AS STRING, SHD_NAME(1 TO SHD_MAX) AS STRING, SHD_GROUP(1 TO SHD_MAX) AS STRING

' the inputs of the source read last (SHD_inputs)
DIM SHARED SHD_INN AS INTEGER, SHD_IN_SRC AS STRING
DIM SHARED SHD_IN_NAME(1 TO SHD_IN_MAX) AS STRING, SHD_IN_KIND(1 TO SHD_IN_MAX) AS INTEGER, SHD_IN_ATTR(1 TO SHD_IN_MAX) AS STRING

DIM SHARED SHD_CLI AS STRING ' --shader / --shader-set
DIM SHARED SHD_CLI_LATE AS STRING ' the ones after --model / --rip / --vector-svg: for that layer
DIM SHARED SHD_DRAG AS INTEGER, SHD_DRAG_BEFORE AS STRING ' the point being dragged on the canvas
