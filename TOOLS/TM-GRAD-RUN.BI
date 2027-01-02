''
' DRAW - TOOLS/TM-GRAD-RUN.BI - TEXTMODE gradients + patterns on a layer
' =============================================================================
' The glue around the pure core TOOLS/TM-GRAD (TGR_; design PLANS/TEXTMODE-
' GRADIENTS.md, Rick's doc "DRAW text mode gradients and patterns"):
'   - the settings (TGRXS, CFG.TEXTMODE_GRADIENT as KEY=VALUE words; the ramps
'     per kind CFG.TEXTMODE_GRADIENT_RAMPS) and actions 3420-3469 (TGRX_action:
'     the TEXTMODE panel's GRADIENT section, the command palette)
'   - the core set up from a TEXTMODE layer (TGRX_setup%): its kind's ramp, the
'     glyphs' coverage measured from its font, the stops (DRAW's FG > BG, or the
'     Drawer's gradient) as its palette indices, the step table legal for it (no
'     iCE: no bright BG; PETSCII ONE / ECM: the screen's BGs)
'   - the gesture: GRADIENT armed (the panel, Alt+G, G on a marked block), a drag
'     on the grid lays it from where the press was to the pointer, live; the
'     region is the marked block, else the whole grid; a click without a drag
'     lays it across the region; Esc ends. One undo step (the editing's own).
$INCLUDEONCE

CONST TGRX_ACT_ARM = 3420     ' GRADIENT: arm / disarm the drag (Alt+G)
CONST TGRX_ACT_SHAPE = 3421   ' 3421-3424: LINEAR / RADIAL / CONICAL / DIAMOND (+ TGR_*)
CONST TGRX_ACT_REPEAT = 3425  ' 3425-3427: CLAMP / REPEAT / MIRROR
CONST TGRX_ACT_REVERSE = 3428
CONST TGRX_ACT_CURVE = 3429   ' 3429-3434: NONE / GAMMA / EASE IN / EASE OUT / IN-OUT / USER (+ TGR_CURVE_*)
CONST TGRX_ACT_GAMMA_DN = 3435
CONST TGRX_ACT_GAMMA_UP = 3436
CONST TGRX_ACT_RULE = 3437    ' 3437-3441: NONE / STAGGER / BAYER 2 / BAYER 4 / USER (+ TGR_RULE_*)
CONST TGRX_ACT_EDGE_DN = 3442
CONST TGRX_ACT_EDGE_UP = 3443
CONST TGRX_ACT_COLORS = 3444  ' 3444-3445: FG > BG / DRAWER (+ TGRX_COL_*)
CONST TGRX_ACT_MEASURE = 3446 ' MEASURED coverage on / off
CONST TGRX_ACT_MODE = 3447    ' 3447-3449: FILL / RECOLOR / SHADE (+ TGRX_MODE_*)
CONST TGRX_ACT_APPLY = 3450   ' lay it across the region now (no drag)
CONST TGRX_ACT_SAVED = 3451   ' COLORS: SAVED (the stops a kept gradient brought: TGRXS.stops)
CONST TGRX_ACT_ADD_RAMP = 3452 ' + RAMP: the marked block's row into the ramp bins (TOOLS/TM-GRAD-BINS)
CONST TGRX_ACT_ADD_GRAD = 3453 ' + GRADIENT: the gradient as set into the gradient bins
' (3454-3469: the pattern - TOOLS/TM-GRAD-PAT.BI)
CONST TGRX_ACT_AMT_DN = 3470  ' SHADE's steps at the gradient's end
CONST TGRX_ACT_AMT_UP = 3471
CONST TGRX_ACT_ADD_MAT = 3472 ' + MATRIX: the marked block's ink as thresholds (TOOLS/TM-GRAD-BINS)
CONST TGRX_ACT_LAST = 3489

CONST TGRX_COL_FGBG = 0   ' stops: DRAW's FG at p0, BG at p1
CONST TGRX_COL_DRAWER = 1 ' stops: the Drawer's selected gradient
CONST TGRX_COL_SAVED = 2  ' stops: TGRXS.stops (a kept gradient's own colours)

CONST TGRX_CURVE_STRAIGHT = "0;13;25;38;50;63;75;88;100"

CONST TGRX_MODE_FILL = 0
CONST TGRX_MODE_RECOLOR = 1
CONST TGRX_MODE_SHADE = 2

TYPE TGRX_SET
    shape   AS INTEGER ' TGR_LINEAR ...
    rep     AS INTEGER
    reverse AS INTEGER
    curve   AS INTEGER
    gamma   AS SINGLE
    rule    AS INTEGER
    edgeW   AS INTEGER
    colors  AS INTEGER ' TGRX_COL_*
    measure AS INTEGER ' coverage measured from the font (else even)
    mode    AS INTEGER ' TGRX_MODE_*
    stops   AS STRING  ' pos (0-1000):RRGGBB;... (TGRX_COL_SAVED)
    amount  AS INTEGER ' SHADE: steps at t = 1 (-8 ... 8, minus toward empty)
    matrix  AS STRING  ' RULE USER: WXH:hex digits, row by row
    curvePt AS STRING  ' CURVE USER: 9 heights 0-100 at t = 0, 1/8 ... 1, joined by ;
END TYPE
DIM SHARED TGRXS AS TGRX_SET

TYPE TGRX_OBJ
    armed  AS INTEGER ' GRADIENT ON: the Text tool's drag lays one, what the drawing tools lay gets one
    drag   AS INTEGER ' a drag going on
    moved  AS INTEGER ' it left the press point
    slot   AS INTEGER ' the layer it lays on (text slot)
    c1     AS INTEGER ' the region (cells)
    r1     AS INTEGER
    c2     AS INTEGER
    r2     AS INTEGER
    x0     AS LONG    ' the drag, layer pixels
    y0     AS LONG
    x1     AS LONG
    y1     AS LONG
    mask   AS LONG    ' the layer's legal BGs, its inverse-glyph set, full block and safe BG (TGRX_setup%: RECOLOR)
    cs     AS INTEGER
    fullCh AS INTEGER
    defBg  AS INTEGER
    fill   AS INTEGER ' the drag is the Fill tool's (GRADIENT style): over TGRX_MASK, one main undo step
    steps  AS INTEGER ' the step table's size last laid (QA)
    laid   AS LONG    ' gradients laid (QA)
    px     AS LONG    ' where the button went down on the canvas (a shape's direction: TGRX_stroke%)
    py     AS LONG
    seenRd AS STRING  ' CFG.TEXTMODE_GRADIENT as TGRXS last read it
END TYPE
DIM SHARED TGRX AS TGRX_OBJ
DIM SHARED TGRX_BEFORE AS STRING ' the slot's cells when the drag began (each move lays it over them again)
DIM SHARED TGRX_MASK AS STRING   ' "" = the whole region, else a byte a cell of the grid (1 = laid on): the fill's flood
DIM SHARED TGRX_UNDO AS STRING   ' the Fill tool's drag: the layer's content before (TM_content$) for its main undo step
