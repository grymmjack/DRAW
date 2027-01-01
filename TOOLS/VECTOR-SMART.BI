''
' DRAW - TOOLS/VECTOR-SMART.BI
' =============================================================================
' Smart Shapes on a vector layer (VSM_; PLANS/VECTOR-LAYERS.md, Smart Shapes): the tools'
' shapes as objects that keep their numbers (TOOLS/VECTOR-SHAPES), changed with the arrow
' keys (Direct Select), in the panel (SHAPE) or the Tool Options bar. The solid dice and the 3D text are a group
' of faces with the numbers on the group; its faces are made again when one changes.
' QA: vector-smart.sh.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST VSM_NO_OWN = -9999 ' (VSM_own#: this number has no start value)
CONST VSM_ACT_NUMS = 3595 ' VECT > SHAPE NUMBERS: shows them in the panel

' A die turned and in its place: corners, edges (VSM_dice%)
DIM SHARED VSM_VX(0 TO 31) AS SINGLE, VSM_VY(0 TO 31) AS SINGLE, VSM_VZ(0 TO 31) AS SINGLE, VSM_VN AS INTEGER
DIM SHARED VSM_EA(0 TO 59) AS INTEGER, VSM_EB(0 TO 59) AS INTEGER, VSM_EN AS INTEGER
