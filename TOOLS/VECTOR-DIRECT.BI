''
' DRAW - TOOLS/VECTOR-DIRECT.BI
' =============================================================================
' Vector layers: Direct Select, the white arrow (VECD_; key A). A click selects a node, or a
' line / curve between two (inside groups too), or the whole object by its fill; drags move
' nodes and handles and bend curves; a selecting box takes the nodes in it, of every object.
' Alt: a click on a node makes a corner, a drag pulls its handles out, a drag of one handle
' leaves the other alone; a click in a pie's slice or a pill's segment picks that piece (Shift:
' one more, or one less). Ctrl held is the other arrow (from the Move tool: this one).
' The objects whose nodes show are the selected ones (VEC_O().sel); the selected nodes are
' in VECD_NS. The drag's state is the black arrow's (VECA). Pure part: TOOLS/VECTOR-NODES.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' Actions (VECM_action's CASE ELSE)
CONST VECD_ACT_TOOL = 3517     ' Tools > DIRECT SELECT (A)
CONST VECD_ACT_CUSP = 3518     ' node types, in VEC_CUSP's order (Shift+C / S / Y / A)
CONST VECD_ACT_AUTO = 3521
CONST VECD_ACT_INSERT = 3522   ' Ins
CONST VECD_ACT_DELETE = 3523   ' Del
CONST VECD_ACT_BREAK = 3524    ' Shift+B
CONST VECD_ACT_JOIN = 3525     ' Shift+J
CONST VECD_ACT_LINE = 3526     ' Shift+L
CONST VECD_ACT_CURVE = 3527    ' Shift+U
CONST VECD_ACT_HANDLES = 3528  ' H: handles shown / hidden (toggle)
CONST VECD_ACT_SHARP = 3529    ' corners, in VEC_CR_SHARP's order
CONST VECD_ACT_INVERT = 3532
CONST VECD_ACT_RADIUS = 3533   ' CORNER RADIUS...
CONST VECD_ACT_CR_NEXT = 3534  ' the next corner type (Shift+K; Alt+click on the corner's handle)
CONST VECD_ACT_LAST = 3534
CONST VECD_OP_MOVE = 1, VECD_OP_CORNER = 2, VECD_OP_SNAP = 3 ' (VECD_do: not a command)

' VECA.mode with this arrow
CONST VECD_DO_NODES = 16, VECD_DO_HANDLE = 17, VECD_DO_BEND = 18, VECD_DO_PULL = 19, VECD_DO_CORNER = 20, VECD_DO_PIECE = 21

TYPE VECD_OBJ
    hideH AS INTEGER ' H: no handles
    obj AS LONG      ' what is dragged: the object's id, its node (a segment: the one it starts at), handle
    node AS LONG
    h AS INTEGER
    t AS DOUBLE      ' where on the segment
    gx AS DOUBLE     ' the place of what is dragged when the button went down
    gy AS DOUBLE
    dx AS DOUBLE     ' the drag so far (VECD_OP_MOVE)
    dy AS DOUBLE
    ct AS INTEGER    ' VECD_OP_CORNER's type (-1 = as it is) and radius (-1 = as it is)
    r AS DOUBLE
    lastCt AS INTEGER ' the corner type and radius used last
    lastR AS DOUBLE
    dbl AS INTEGER   ' the press was a double-click
    whole AS INTEGER ' the press took the whole object
    onSeg AS INTEGER   ' the press was on a segment
    add AS INTEGER   ' a Ctrl press on a segment of a shown object: a click there adds a node
    tool AS INTEGER  ' the tool at the last look
    guides AS INTEGER ' the drag shows alignment guides
    src AS STRING    ' the layer's text the node list was checked against
    noPc AS INTEGER  ' the press is a drag's: no piece picked with it
    pcId AS LONG     ' a smart shape taken apart in the model alone (VSH_split%): the group's id, 0 = none
    pcLay AS LONG    ' its layer, and the layer's text then: the shape is whole again when it is let go,
    pcSrc AS STRING  ' the pieces stay when one of them was changed
END TYPE
DIM SHARED VECD AS VECD_OBJ
' The selected nodes: MKL$(layer id) + MKL$(object id) + MKL$(node) + MKD$(x) + MKD$(y) each
CONST VECD_NSZ = 28
DIM SHARED VECD_NS AS STRING
