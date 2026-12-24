''
' DRAW - TOOLS/VECTOR-MENU.BI
' =============================================================================
' Vector layers: the VECT menu, the right-click menu on objects and the options (VECM_).
' An option has a global default (Settings > VECTOR, DRAW.cfg VECTOR_*) and may have the
' document's own value over it: anti-aliasing, the drawing mode, the style of new objects.
' They are kept in the .draw ("drVe" chunk; an older DRAW skips it).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST VECM_ACT_MERGE = 3505, VECM_ACT_OBJECT = 3506         ' VECT > DRAWING MODE
CONST VECM_ACT_SCOPE0 = 3507, VECM_ACT_SCOPE2 = 3509        ' VECT > SELECTION SCOPE: this layer, all vector layers, vector + pixel
CONST VECM_ACT_STYLE_SET = 3510, VECM_ACT_STYLE_GLOBAL = 3511, VECM_ACT_STYLE_RESET = 3512 ' VECT > STYLE: the default style
CONST VECM_ACT_CUT = 3513    ' VECT > STROKE CUT EDGES (toggle)
CONST VECM_ACT_SNAP = 3514   ' VECT > SNAP TO PIXELS (toggle)
CONST VECM_ACT_SNAP_SEL = 3631 ' VECT > SNAP SELECTION TO PIXELS (once, what is selected)
CONST VECM_ACT_AA_GLOBAL = 3515 ' VECT > ANTI-ALIAS: AS IN SETTINGS (the document's own value off)
CONST VECM_ACT_SETTINGS = 3516 ' VECT > SETTINGS...

CONST VECM_MERGE = 0, VECM_OBJECT = 1

TYPE VECM_OBJ
    aa AS INTEGER    ' the document's: -1 as in Settings, 0 off, 1 on
    mode AS INTEGER  ' -1 as in Settings, VECM_MERGE, VECM_OBJECT
    drew AS INTEGER  ' how the vector layers are drawn now (0 / 1; 2 = not known: a document just made or read)
    rbtn AS INTEGER  ' the right button went down on the canvas
    rx AS INTEGER    ' ... there (viewport px)
    ry AS INTEGER
    px AS DOUBLE     ' ... and there (canvas): where its PASTE goes
    py AS DOUBLE
    put AS INTEGER   ' TRUE while a row of the right-click menu runs
END TYPE
DIM SHARED VECM AS VECM_OBJ
DIM SHARED VECM_CSS AS STRING     ' the document's default style (CSS; "" = as in Settings)
DIM SHARED VECM_MENU_NEXT AS INTEGER ' set before DOCK_menu_open: the next menu is the objects'
VECM.aa = -1: VECM.mode = -1: VECM.drew = 2
