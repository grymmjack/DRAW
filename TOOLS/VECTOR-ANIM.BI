''
' DRAW - TOOLS/VECTOR-ANIM.BI
' =============================================================================
' Vector layers on a sheet with frames (VANM_). An object belongs to the frame its middle
' lies in - its cel -, or to VEC_OBJ.fr when it was moved partly out of that frame in the
' lightbox. Frame operations move, copy and delete the objects of a frame with it; each
' cell shows only its own objects, cut at its edges.
' An object (a group) with keys is shown on every frame, moved by its lanes: X, Y (pixels
' from where it is drawn), SCALE X, SCALE Y (%), ROTATE (degrees), OPACITY (%), about its
' own middle. The lanes are the layer's CLAY_LN_* ones, named "id:X"; the picture of each
' frame is drawn from the vectors.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST VANM_ACT_POS = 3620, VANM_ACT_SCALE = 3621, VANM_ACT_ROT = 3622, VANM_ACT_OP = 3623 ' VECT > ANIMATE: a key here
CONST VANM_ACT_ALL = 3624
CONST VANM_ACT_UNKEY = 3625
CONST VANM_ACT_CELS = 3626     ' keyed objects become objects of their own in every frame
CONST VANM_ACT_NEXT = 3627     ' the selection copied into the next frame

CONST VANM_LX = 1, VANM_LY = 2, VANM_LSX = 3, VANM_LSY = 4, VANM_LROT = 5, VANM_LOP = 6, VANM_LANES = 6

DIM SHARED VANM_IN AS INTEGER             ' VANM_picture& is at work (VECX_picture& calls it, it calls that)
DIM SHARED VANM_KEEP AS INTEGER           ' a frame operation set the frames itself (VANM_sync leaves them)
REDIM SHARED VANM_H(1 TO 1) AS INTEGER    ' VANM_homes: the frame of each object
REDIM SHARED VANM_O(1 TO 1) AS VEC_OBJ    ' the model while a frame's own is in its place
REDIM SHARED VANM_RUN(1 TO 1) AS VEC_OBJ  ' one object while its moved one is
DIM SHARED VANM_PID AS LONG, VANM_PN AS LONG ' the layer as last read / written: its objects' ids, frames, middles
REDIM SHARED VANM_PI(1 TO 1) AS LONG, VANM_PH(1 TO 1) AS INTEGER, VANM_PX(1 TO 1) AS DOUBLE, VANM_PY(1 TO 1) AS DOUBLE
DIM SHARED VANM_CLIP AS STRING            ' COPY FRAMES: the objects (VANM_copy)
DIM SHARED VANM_F AS INTEGER              ' a drag of a keyed object: the frame,
DIM SHARED VANM_L0 AS STRING              ' the lanes before it
DIM SHARED VANM_V0(1 TO 2) AS SINGLE      ' and the X / Y it had there
