''
' DRAW - GUI/L3D-PROPS.BI
' =============================================================================
' The 3D panel (L3P_): what the LAYER PROPERTIES panel (GUI/LAYER-PROPS) shows on a 3D layer
' (TOOLS/LAYER-3D): the things in the scene, the selected one's numbers, the camera, the light, what
' makes it pixel art, keys, output (ASSETS/UI/layer-3d.html). An input named for a scene's or a
' thing's number (L3D_SCENE_KEYS, L3D_NODE_KEYS) shows and sets it.
' QA: layer-3d.sh (LPPV / LPPB lines).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST L3P_ID = -4 ' LPP.layerId while the panel is this
CONST L3P_FILE = "ASSETS/UI/layer-3d.html"
CONST L3P_SCENE = "YAW PITCH DIST FOV ORTHO AMBIENT AMBPOWER RES BANDS PALETTE DITHER OUTLINE OUTCOLOR CLEAN EDGES SNAP AA" ' (the ones with an input)
CONST L3P_NODE = "PX PY PZ RX RY RZ SX SY SZ VISIBLE PARENT COLOR SHADE SPEC POINT POWER PICTURE LAYER DEPTH"
