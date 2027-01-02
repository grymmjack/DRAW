$INCLUDEONCE
' =============================================================================
' GUI/LAYER-MARKS.BI - the marks at the right of a layer's row (LMK_)
' =============================================================================
' Left to right, up to the opacity bar: same on every frame / reference, live
' effects (fx), what kind of layer it is, its blend mode, the record dot. All in
' the middle of the row, none over another, so the names begin in one line.
'
' LMK_plan is the one place that knows where they are: the row draws by it, a
' click and a tooltip ask LMK_at%. A kind without a picture in the theme's
' IMAGES/LAYERS (DEFAULT's when the theme has none) shows its letters or the
' mark DRAW draws itself.

CONST LMK_KIND  = 1 ' what kind of layer (a code layer's: its button)
CONST LMK_BLEND = 2
CONST LMK_FX    = 3 ' its live effects
CONST LMK_NOPNT = 4 ' a group: nothing to paint on
CONST LMK_SAME  = 5 ' the same on every frame
CONST LMK_REF   = 6 ' a reference layer
CONST LMK_REC   = 7 ' the record dot
CONST LMK_MAX   = 8

CONST LMK_NAME_MIN = 26 ' a name keeps this much; the marks that only tell go first

' The pictures (LMK_PIC)
CONST LMK_P_TEXT     = 1
CONST LMK_P_TEXTMODE = 2
CONST LMK_P_DRAW     = 3
CONST LMK_P_VECTOR   = 4
CONST LMK_P_RIP      = 5
CONST LMK_P_TELETEXT = 6
CONST LMK_P_3D       = 7
CONST LMK_P_SHADER   = 8
CONST LMK_P_AI       = 9
CONST LMK_P_CLIP     = 10
CONST LMK_P_SYMBOL   = 11
CONST LMK_P_INSTANCE = 12
CONST LMK_P_CODE     = 13 ' (its button has three of its own: TOOLS/CODE-LAYER-RUN)
CONST LMK_P_FX       = 14
CONST LMK_P_SAME     = 15
CONST LMK_P_REF      = 16
CONST LMK_P_FX_OFF   = 17 ' (made from the fx one)
CONST LMK_P_IGS      = 18
CONST LMK_P_MAX      = 18

TYPE LMK_MARK
    what AS INTEGER
    x    AS INTEGER ' from the panel's left edge, not indented
    w    AS INTEGER
END TYPE

DIM SHARED LMK_M(1 TO LMK_MAX) AS LMK_MARK
DIM SHARED LMK_N AS INTEGER
DIM SHARED LMK_LEFT AS INTEGER ' where they begin: the name ends before it
DIM SHARED LMK_PIC(1 TO LMK_P_MAX) AS LONG
DIM SHARED LMK_BPIC(-1 TO 18) AS LONG ' by blend mode, -1 = Pass Through
