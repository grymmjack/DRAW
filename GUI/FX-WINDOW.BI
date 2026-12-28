$INCLUDEONCE
' =============================================================================
' GUI/FX-WINDOW.BI - the effect window (FXW_): one window for all built-in effects of the
' IMAGE and EFFECTS menus (UX wave 2, Rick 2026-12-24).
'
' An effect gives three things:
'   its line       a CASE in FXW_def: number, control file, undo step's name, kind (FXW_K_*),
'                  flags
'   its controls   ASSETS/UI/effects/<name>.html: one <label> + <input> a line (range, angle,
'                  checkbox, radio, list, color, point) - FXW_parse. The names are the ones
'                  Actions record (TOOLS/ACTIONS)
'   its picture    a CASE in FXW_render& (the engines stay in GUI/IMAGE-ADJ)
' The window does the rest: the preview (before | after with the yellow line, zoom, pan,
' BEFORE), MIX + BLEND, the presets, OK / RESET / CANCEL, the last values
' (<data>/EFFECTS/WINDOWS/<form id>/.last, kept over a restart; *.uxp = presets), Actions
' and REDO LAST EFFECT (FXW_repeat: the same values again, no window).
'
' A colour whose value is "FG" or "BG" follows the paint colour; one picked in the window is
' "#RRGGBB" and leaves FG / BG alone.
' =============================================================================

CONST FXW_W = 540             ' the window at its smallest (dialog px); dragged bigger: FX_WINDOW_W / _H
CONST FXW_H = 330             ' ... an effect's flags w= h= view= (the preview's width) may ask for more
CONST FXW_N_FX = 42           ' effects here (FXW_index%)
CONST FXW_P_MAX = 20          ' an effect's values, MIX and BLEND among them
CONST FXW_PR_MAX = 60         ' presets listed
CONST FXW_WHOLE_MAX = 307200  ' a canvas up to this many pixels (640 x 480) previews whole; a bigger one the part in view
CONST FXW_QUICK = 0.06        ' seconds: a preview this quick follows the slider; a slower one waits until the value rests ...
CONST FXW_REST = 0.12         ' ... this long
CONST FXW_Z_N = 10            ' zoom steps (FXW_zoom!)
CONST FXW_Z_ONE = 3           ' the one that is 1:1

CONST FXW_K_ADJUST = 0        ' colours only: the layer's transparency stays (IMAGE_ADJ_apply_to_layer)
CONST FXW_K_SPATIAL = 1       ' may spread past the shape (IMAGE_ADJ_apply_spatial)
CONST FXW_K_EDGE = 2          ' drawn round the shape, or the selection's (IMAGE_ADJ_apply_spatial_edge)

CONST FXW_K_EDGE_IN = 3       ' ... inside it: colours only, unless the selection is the shape
CONST FXW_K_INOUT = 4         ' INSIDE / OUTSIDE THE SHAPE chosen in the window (IMAGE_ADJ_apply_inout)

CONST FXW_K_ALL = 5            ' every visible layer as one picture (REMAP TO PALETTE): no selection, no MIX, a way of its own onto the layers

CONST FXW_T_RANGE = 1
CONST FXW_T_ANGLE = 2
CONST FXW_T_CHECK = 3
CONST FXW_T_RADIO = 4
CONST FXW_T_COLOR = 5
CONST FXW_T_BLEND = 6
CONST FXW_T_LIST = 7          ' a dropdown: the number of the choice, from min on
CONST FXW_T_POINT = 8         ' x,y on the canvas, set by a click on the preview; empty = where the effect puts it

CONST FXW_T_PALETTE = 9       ' a palette of DRAW's list, by its key (NEWIMG_palette_key$); "" = the one in use (GUI/FX-REMAP)
CONST FXW_T_PAIRS = 10        ' color pairs "RRGGBB>RRGGBB,..." (GUI/FX-REMAP)
CONST FXW_T_GRAD = 11         ' a gradient as its 256 colors (FXW_grad_now$); it opens with the drawer's

CONST FXW_STRIP_W = 170       ' a gradient's strip
CONST FXW_STRIP_H = 16

CONST FXW_H_FORM = 1          ' what a held button is on: the form
CONST FXW_H_SPLIT = 2         ' ... the preview's yellow line
CONST FXW_H_PAN = 3           ' ... its picture
CONST FXW_H_PAIR = 5          ' ... REMAP TO PALETTE's rows and palette (GUI/FX-REMAP)
CONST FXW_H_DIAL = 10         ' ... + n: the dial of value n

TYPE FXW_OBJ
    act      AS INTEGER ' the effect's action id
    idx      AS INTEGER ' ... its number here (FXW_index%)
    file     AS STRING  ' ... control file
    lbl      AS STRING  ' ... undo step's name
    kind     AS INTEGER ' ... FXW_K_*
    w        AS INTEGER ' ... its window
    h        AS INTEGER
    vw       AS INTEGER ' ... the preview's width
    place    AS INTEGER ' ... flags (FXW_def)
    ownN     AS INTEGER ' ... of its values, how many are its own (MIX and BLEND come after)
    pad      AS LONG
    pick     AS STRING
    oldMix   AS STRING
    sIn      AS STRING
    sOut     AS STRING
    id       AS STRING  ' its form id: the presets' folder
    title    AS STRING
    frm      AS LONG    ' the form (0 = none)
    n        AS INTEGER ' values
    prCur    AS STRING  ' the preset the values are ("" = none): *DEFAULT, *LAST or a name
    prN      AS INTEGER
    mixOpen  AS INTEGER ' MIX AND BLEND unfolded
    ' --- the preview ---
    bx       AS INTEGER ' its box in the form
    by       AS INTEGER
    bw       AS INTEGER
    bh       AS INTEGER
    img      AS LONG    ' what the box shows (bw x bh)
    half     AS LONG    ' ... the side after the yellow line, before it is cut
    whole    AS INTEGER ' the picture is the whole canvas (else the part in view and some round it)
    ox       AS LONG    ' the canvas's corner in the picture being worked on (FXW_blur_round&)
    oy       AS LONG
    rx       AS LONG    ' the picture's place on the canvas
    ry       AS LONG
    rw       AS LONG
    rh       AS LONG
    z        AS INTEGER ' the zoom step
    px       AS SINGLE  ' the canvas point in the box's middle
    py       AS SINGLE
    split    AS SINGLE  ' the yellow line, 0..1 across the box
    before   AS INTEGER ' BEFORE is held
    dirty    AS INTEGER ' the values changed since the last picture
    changeT  AS DOUBLE  ' ... when
    secs     AS DOUBLE  ' how long the last picture took
    drawn    AS LONG    ' counts pictures made (QA)
    paint    AS INTEGER ' the box must be drawn again
    ' --- the mouse ---
    held     AS INTEGER ' FXW_H_*
    oldB     AS INTEGER
    pickB    AS INTEGER ' let go without moving, the press on the picture sets the pick value
    gx       AS INTEGER ' a pan's start
    gy       AS INTEGER
    gpx      AS SINGLE
    gpy      AS SINGLE
    qaWas    AS STRING
END TYPE
DIM SHARED FXW AS FXW_OBJ
DIM SHARED FXW_NM(1 TO FXW_P_MAX) AS STRING  ' a value's name
DIM SHARED FXW_LB(1 TO FXW_P_MAX) AS STRING  ' ... label
DIM SHARED FXW_TY(1 TO FXW_P_MAX) AS INTEGER ' ... FXW_T_*
DIM SHARED FXW_LO(1 TO FXW_P_MAX) AS LONG
DIM SHARED FXW_HI(1 TO FXW_P_MAX) AS LONG
DIM SHARED FXW_SP(1 TO FXW_P_MAX) AS INTEGER ' ... steps a whole number: 1, 10 = tenths (step="0.1")
DIM SHARED FXW_DF(1 TO FXW_P_MAX) AS STRING  ' ... default
DIM SHARED FXW_V(1 TO FXW_P_MAX) AS STRING   ' ... value now
DIM SHARED FXW_XT(1 TO FXW_P_MAX) AS STRING  ' ... unit, or a radio's choices (A|B|C)
DIM SHARED FXW_IF(1 TO FXW_P_MAX) AS STRING  ' ... show-if
DIM SHARED FXW_ST(1 TO FXW_P_MAX) AS STRING  ' ... status line
DIM SHARED FXW_PR(1 TO FXW_PR_MAX) AS STRING ' the presets' names
DIM SHARED FXW_PRV(1 TO FXW_PR_MAX) AS STRING ' ... values
DIM SHARED FXW_USED(1 TO FXW_N_FX) AS STRING ' the values each effect was last applied with
