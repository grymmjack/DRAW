''
' DRAW - TOOLS/TM-GRAD.BI - TEXTMODE gradients + patterns, the pure core
' =============================================================================
' Rick's design doc "DRAW text mode gradients and patterns"
' (https://claude.ai/artifact/6g9DB44gCoKkScWJDyZY8k; record + decisions:
' PLANS/TEXTMODE-GRADIENTS.md). A text mode gradient maps a value t (0..1) per
' cell to one step of a character ramp - space, light shade, medium, dark, full
' block - with no dither by default: the texture is only the ramp's glyphs, as an
' ANSI artist shades by hand.
'   ramp       the glyphs, light to full, each with a coverage (0..1: evenly spaced,
'              or measured from the font by the caller)
'   stops      position (0..1) + a palette index. Between stop A and stop B the
'              segment runs BG = A, FG = B through the ramp (space on A ... full B)
'   step table the whole gradient as an ordered list of (char, FG, BG) cells, each
'              with its t position - built once (TGR_build), then indexed per cell.
'              Explicit steps (TGR_steps_clear / TGR_step_add) set it directly.
'   legality   TGR_legalize: every step a legal cell for the layer (no iCE: no
'              bright BG; PETSCII ONE / ECM: only the screen's BGs) - once, at build
'   shape      LINEAR / RADIAL / CONICAL / DIAMOND from p0 to p1 (layer pixels, so
'              8 x 16 cells come out round), REPEAT clamp / repeat / mirror, REVERSE,
'              a CURVE (gamma, ease in / out / in-out, user points)
'   rules      whether a cell bumps up one step, from the fraction between two
'              steps: NONE (round), STAGGER, BAYER 2 / 4, USER matrix; EDGE ONLY
'              keeps them to within w cells of a band edge
'   shade      TGR_shade_ch%: a glyph moved along a ramp (lighten / darken art)
'   tiles      TGR_tile: which cell of a w x h block lands on a grid cell (anchor,
'              offset, brick / half-drop stagger, mirrored odd tiles)
' Pure: no DRAW global (QA/unit/tm-grad-unit.bas runs it headless). The glue is
' TOOLS/TM-GRAD-RUN (TGRX_).
$INCLUDEONCE

CONST TGR_MAX_RAMP = 32
CONST TGR_MAX_STOPS = 16
CONST TGR_MAX_STEPS = 600  ' (16 - 1) x (32 - 1) + 1 = 466, explicit steps up to here
CONST TGR_MAX_CURVE = 16   ' user curve points
CONST TGR_MAX_MAT = 16     ' user matrix: up to 16 x 16 thresholds

' shapes
CONST TGR_LINEAR = 0
CONST TGR_RADIAL = 1
CONST TGR_CONICAL = 2
CONST TGR_DIAMOND = 3
CONST TGR_SHAPES = 3
' repeat
CONST TGR_CLAMP = 0
CONST TGR_REPEAT = 1
CONST TGR_MIRROR = 2
' curves
CONST TGR_CURVE_NONE = 0
CONST TGR_CURVE_GAMMA = 1
CONST TGR_CURVE_IN = 2
CONST TGR_CURVE_OUT = 3
CONST TGR_CURVE_INOUT = 4
CONST TGR_CURVE_USER = 5
CONST TGR_CURVES = 5
' ordering rules
CONST TGR_RULE_NONE = 0
CONST TGR_RULE_STAGGER = 1
CONST TGR_RULE_BAYER2 = 2
CONST TGR_RULE_BAYER4 = 3
CONST TGR_RULE_USER = 4
CONST TGR_RULES = 4
' character sets (inverse glyphs for the legality swap)
CONST TGR_CS_CP437 = 0
CONST TGR_CS_PETSCII = 1
CONST TGR_CS_NONE = 2    ' no inverse glyphs (PETSCII ECM: only codes 0-63)
' pattern stagger
CONST TGR_STAG_NONE = 0
CONST TGR_STAG_BRICK = 1    ' odd tile rows shifted right by half a tile
CONST TGR_STAG_HALFDROP = 2 ' odd tile columns shifted down by half a tile

TYPE TGR_STEP
    ch  AS INTEGER
    fg  AS INTEGER
    bg  AS INTEGER
    pos AS SINGLE  ' its t (0..1), non-decreasing along the table
END TYPE

TYPE TGR_OBJ
    rampN   AS INTEGER ' glyphs in the ramp
    stopN   AS INTEGER ' colour stops
    stepN   AS INTEGER ' steps in the table (TGR_build / TGR_step_add)
    shape   AS INTEGER ' TGR_LINEAR ...
    rep     AS INTEGER ' TGR_CLAMP ...
    reverse AS INTEGER
    curve   AS INTEGER ' TGR_CURVE_*
    gamma   AS SINGLE  ' TGR_CURVE_GAMMA's power
    curveN  AS INTEGER ' user curve points (TGR_CURVE_USER)
    rule    AS INTEGER ' TGR_RULE_*
    edgeW   AS INTEGER ' > 0: the rule only within edgeW cells of a band edge
    matW    AS INTEGER ' user matrix size
    matH    AS INTEGER
    x0      AS SINGLE  ' the drag: p0 -> p1 in layer pixels
    y0      AS SINGLE
    x1      AS SINGLE
    y1      AS SINGLE
    cw      AS INTEGER ' a cell's pixels (aspect)
    chh     AS INTEGER
    fixed   AS INTEGER ' 1 / 0: the step table was laid explicitly (not built from stops)
END TYPE
DIM SHARED TGR AS TGR_OBJ
DIM SHARED TGR_RAMP(0 TO TGR_MAX_RAMP - 1) AS INTEGER ' the glyphs
DIM SHARED TGR_COV(0 TO TGR_MAX_RAMP - 1) AS SINGLE   ' their coverage (TGR_ramp_cover; -1 = even)
DIM SHARED TGR_SPOS(0 TO TGR_MAX_STOPS - 1) AS SINGLE ' stop positions
DIM SHARED TGR_SCOL(0 TO TGR_MAX_STOPS - 1) AS INTEGER ' stop palette indices
DIM SHARED TGR_SMID(0 TO TGR_MAX_STOPS - 1) AS SINGLE ' where the way to the next stop is half done (0..1, .5 = its middle)
DIM SHARED TGR_ST(0 TO TGR_MAX_STEPS - 1) AS TGR_STEP
DIM SHARED TGR_CX(0 TO TGR_MAX_CURVE - 1) AS SINGLE   ' user curve: in, out (0..1, x rising)
DIM SHARED TGR_CY(0 TO TGR_MAX_CURVE - 1) AS SINGLE
DIM SHARED TGR_MAT(0 TO TGR_MAX_MAT * TGR_MAX_MAT - 1) AS SINGLE ' user matrix thresholds (0..1), row-major
TGR_reset
