''
' DRAW - TOOLS/VECTOR-FILL.BI
' =============================================================================
' The Fill tool on a vector layer with a gradient or a pattern (VFL_). What it lays is what it
' lays on pixels: the bin picked in the Drawer, or the custom brush as tiles; with neither it is
' VECS_fill_press (TOOLS/VECTOR-STYLE), a colour.
'   a click   the bin over the object as the bin runs: a gradient from edge to edge of its box, a
'             pattern lined up with the picture's top left, so neighbours join
'   a drag    a gradient along it (Shift level, Ctrl+Shift the angle snap), a pattern moved by it
'   right     the gradient the other way round, the pattern's FG and BG swapped
'   what      the fill or the stroke, whichever is under the pointer; BOTH / FILL / STROKE in Tool
'             Options hold it to one (TOOLS/VECTOR-SIDE); Shift+click: the stroke
' After it the handles stay up under this tool: a gradient's are the Gradient tool's (TOOLS/
' VECTOR-GRAD), a pattern's a frame of tiles - its corner moves it, the ends of its sides stretch
' it, the far corner sizes it (Shift: whole times), the round one turns it (Ctrl / Shift: in
' steps). Another bin then swaps the paint and keeps the place. Enter, Esc or a click on nothing
' ends it; a selected object that has one shows its handles again. Every change is one undo step.
' QA: vector-fill-paint.sh.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST VFL_SOLID = 0, VFL_GRAD = 1, VFL_PAT = 2 ' the style: what a press lays
CONST VFL_BRUSH = 3 ' (VFL_style_set: a pattern of the custom brush)
CONST VFL_DO_NONE = 0, VFL_DO_NEW = 1, VFL_DO_GRAD = 2, VFL_DO_PAT = 3, VFL_DO_DONE = 4
CONST VFL_H_MOVE = 1, VFL_H_W = 2, VFL_H_H = 3, VFL_H_SIZE = 4, VFL_H_TURN = 5 ' a pattern's handles

TYPE VFL_OBJ
    obj AS LONG        ' the object whose handles show (its id, 0 = none)
    layer AS LONG      ' ... and its layer's history id
    what AS INTEGER    ' ... its fill 0 / stroke 1
    both AS INTEGER    ' ... TRUE: the other one gets the same (BOTH in Tool Options)
    style AS INTEGER   ' ... VFL_GRAD / VFL_PAT
    over AS LONG       ' the object the handles were put away for: they stay away
    mode AS INTEGER    ' VFL_DO_*
    rev AS INTEGER     ' the right button
    again AS INTEGER   ' the press is on the object that is being edited: its paint stays, only its place changes
    moved AS INTEGER
    px AS DOUBLE       ' the press, on the canvas
    py AS DOUBLE
    rx AS INTEGER      ' ... on the screen
    ry AS INTEGER
    k AS INTEGER       ' the dragged handle
    hov AS INTEGER     ' the one under the pointer
    i0 AS DOUBLE       ' the frame: the tile it starts at, and how many it has
    j0 AS DOUBLE
    nx AS INTEGER
    ny AS INTEGER
END TYPE
DIM SHARED VFL AS VFL_OBJ
DIM SHARED FILL_ADJ_VFL AS VFL_OBJ ' the vector fill's box while this one is worked on (FILL_ADJ_box_in)
DIM SHARED VFL_KEEP AS VEC_OBJ ' the object as it was at the press
DIM SHARED VFL_SEEN AS STRING   ' the bin its paint is from (VFL_sig$)
DIM SHARED VFL_TXT AS STRING  ' the pattern being laid
