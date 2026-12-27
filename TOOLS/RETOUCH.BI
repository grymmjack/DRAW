$INCLUDEONCE
' =============================================================================
' TOOLS/RETOUCH.BI - the retouch tools (RTCH_): CLONE, HEAL, DODGE, BURN, SHARPEN, BLUR, PIXELATE,
' SCRAMBLE. One tool (TOOL_RETOUCH) with a brush of its own; CFG.RETOUCH_TOOL says which of the
' eight is in hand. The pixel work is native/retouch.h (rtc_).
'   - Left button: the effect. Right button: its opposite (DODGE - BURN, SHARPEN - BLUR).
'   - CLONE: Alt+click (or SOURCE: SET and a click) says where to copy from; the copy can be flipped,
'     turned, scaled (rtc_clone_*); RELATIVE / ABSOLUTE / STAMP; MAKE BRUSH. HEAL: what stands out under the brush shows red,
'     a click (or a drag over several) takes it out and fills the place from what is round it.
'     MODE OUTLINE (CFG.RETOUCH_OUTLINE): a line round a thing instead of a brush, drawn or by its
'     corners; closed, all inside goes (RTCH_loop_*).
'   - What a dab would do shows inside the ring before the press (RETOUCH_PREVIEW).
'   - Picture layers only. A selection and an animation's frame hold it in; opacity lock kept.
' Options: the Tool Options bar (RTCH_bar_*, called by GUI/SEL-BAR for ids from SBC_RT0 on).
' QA: RTCH dump line, retouch-tools.sh. Unit test: DEV/retouch/unit.cpp.
' =============================================================================

DECLARE LIBRARY "../native/retouch"
    SUB rtc_set (BYVAL id AS LONG, BYVAL v AS LONG)
    SUB rtc_tip_round (BYVAL r AS LONG, BYVAL feather AS LONG)
    SUB rtc_tip_image (BYVAL img AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL mx AS LONG, BYVAL my AS LONG, BYVAL fliph AS LONG, BYVAL flipv AS LONG)
    FUNCTION rtc_tip_w& ()
    FUNCTION rtc_tip_h& ()
    FUNCTION rtc_tip_x& ()
    FUNCTION rtc_tip_y& ()
    SUB rtc_pal_clear ()
    SUB rtc_pal_add (BYVAL c AS _UNSIGNED LONG)
    SUB rtc_read (BYVAL img AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB rtc_begin (BYVAL px AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL ox AS LONG, BYVAL oy AS LONG, BYVAL mask AS _OFFSET, BYVAL mw AS LONG, BYVAL mh AS LONG, BYVAL lock AS LONG)
    FUNCTION rtc_layer& (BYVAL px AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB rtc_dab (BYVAL tool AS LONG, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL strength AS DOUBLE, BYVAL cx AS LONG, BYVAL cy AS LONG)
    SUB rtc_line (BYVAL tool AS LONG, BYVAL x1 AS LONG, BYVAL y1 AS LONG, BYVAL x2 AS LONG, BYVAL y2 AS LONG, BYVAL strength AS DOUBLE, BYVAL cx AS LONG, BYVAL cy AS LONG)
    SUB rtc_end ()
    SUB rtc_preview (BYVAL px AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL ox AS LONG, BYVAL oy AS LONG, BYVAL mask AS _OFFSET, BYVAL mw AS LONG, BYVAL mh AS LONG, BYVAL lock AS LONG, BYVAL dst AS _OFFSET, BYVAL tool AS LONG, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL strength AS DOUBLE, BYVAL cx AS LONG, BYVAL cy AS LONG)
    FUNCTION rtc_spot& (BYVAL px AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL ox AS LONG, BYVAL oy AS LONG, BYVAL mask AS _OFFSET, BYVAL mw AS LONG, BYVAL mh AS LONG, BYVAL dst AS _OFFSET, BYVAL col AS _UNSIGNED LONG, BYVAL x AS LONG, BYVAL y AS LONG)
    SUB rtc_mark (BYVAL x AS LONG, BYVAL y AS LONG)
    SUB rtc_mark_line (BYVAL x1 AS LONG, BYVAL y1 AS LONG, BYVAL x2 AS LONG, BYVAL y2 AS LONG)
    SUB rtc_mark_sel ()
    FUNCTION rtc_marks& (BYVAL dst AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL col AS _UNSIGNED LONG)
    FUNCTION rtc_heal& ()
    SUB rtc_again ()
    SUB rtc_clone_turn (BYVAL k AS LONG)
    FUNCTION rtc_clone_m& (BYVAL i AS LONG)
    SUB rtc_clone_scale (BYVAL pct AS LONG, BYVAL smooth AS LONG)
    SUB rtc_clone_at (BYVAL x AS LONG, BYVAL y AS LONG)
    FUNCTION rtc_clone_x& (BYVAL x AS LONG, BYVAL y AS LONG, BYVAL cx AS LONG)
    FUNCTION rtc_clone_y& (BYVAL x AS LONG, BYVAL y AS LONG, BYVAL cy AS LONG)
    FUNCTION rtc_clone_brush& (BYVAL px AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL ox AS LONG, BYVAL oy AS LONG, BYVAL dst AS _OFFSET, BYVAL sx AS LONG, BYVAL sy AS LONG)
    FUNCTION rtc_loop_n& ()
    SUB rtc_loop_cut (BYVAL n AS LONG)
    SUB rtc_loop_add (BYVAL x AS LONG, BYVAL y AS LONG)
    FUNCTION rtc_loop_x& (BYVAL i AS LONG)
    FUNCTION rtc_loop_y& (BYVAL i AS LONG)
    FUNCTION rtc_loop_round& ()
    SUB rtc_loop_show (BYVAL dst AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL col AS _UNSIGNED LONG, BYVAL mask AS _OFFSET, BYVAL more AS LONG, BYVAL px AS LONG, BYVAL py AS LONG)
    SUB rtc_loop_mark ()
END DECLARE

CONST RTCH_ACT_FIRST = 4020
CONST RTCH_ACT_TOOL0 = 4020 ' CLONE HEAL DODGE BURN SHARPEN BLUR PIXELATE SCRAMBLE (4020-4027)
CONST RTCH_ACT_PALETTE = 4028 ' switches
CONST RTCH_ACT_KEEP = 4029
CONST RTCH_ACT_PREVIEW = 4030
CONST RTCH_ACT_HEAL_SEL = 4031 ' takes out all that is selected
CONST RTCH_ACT_SRC = 4031 '      CLONE's source: + 1 flip H, 2 flip V, 3 clockwise, 4 counterclockwise, 5 restore, 6 make brush (4032-4037)
CONST RTCH_ACT_LAST = 4039

CONST RTCH_CLONE = 0 ' CFG.RETOUCH_TOOL, and native/retouch.h's order
CONST RTCH_HEAL = 1
CONST RTCH_DODGE = 2
CONST RTCH_BURN = 3
CONST RTCH_SHARPEN = 4
CONST RTCH_BLUR = 5
CONST RTCH_PIXELATE = 6
CONST RTCH_SCRAMBLE = 7

' the bar's controls, two letters each: id = SBC_RT0 + its place here (L. = a label)
CONST SBC_RT0 = 320
CONST RTCH_BAR_KEYS = "LS S0 S1 S2 RA FE BS LA A0 A1 LR R0 R1 LT T0 T1 FI LG G0 G1 G2 G3 LK K0 K1 BL AM SQ RE ST LU U0 U1 LC C0 C1 PV HS S3 OK OX LX XS X1 X2 X3 X4 XC XM X5 X6 A2 "

TYPE RTCH_OBJ
    doing   AS INTEGER ' 0 nothing, 1 a stroke, 2 the button is held, no more, 3 a piece of the outline
    tool    AS INTEGER ' the stroke's (the right button: the opposite)
    btn     AS INTEGER
    slot    AS INTEGER ' its layer, and that layer's id
    id      AS LONG
    lx      AS INTEGER ' the last dab
    ly      AS INTEGER
    hx      AS INTEGER ' where the ring was drawn last, and whether Alt was held
    hy      AS INTEGER
    halt    AS INTEGER
    has     AS INTEGER ' there is a last one (Shift + press: a line from it)
    t       AS DOUBLE ' when (KEEPS GOING goes on while the brush stands still)
    img     AS LONG '   the layer before the stroke
    mask    AS LONG '   where it may paint (0 = everywhere)
    red     AS LONG '   HEAL: what goes, over the picture while dragging
    src     AS INTEGER ' CLONE: a source is set, at
    sx      AS INTEGER
    sy      AS INTEGER
    tied    AS INTEGER ' ... and tied to the brush (MOVES ALONG), this far from it
    cx      AS INTEGER
    cy      AS INTEGER
    ax      AS INTEGER ' ... and there the copy's middle is
    ay      AS INTEGER
    pick    AS INTEGER ' SOURCE: SET: the next click says where
    scale   AS INTEGER ' its size in % (0 = 100)
    pimg    AS LONG '   the preview, drawn at canvas px, py
    px      AS INTEGER
    py      AS INTEGER
    spots   AS LONG '   HEAL: px that would go here
    healed  AS LONG '   ... and how many went the last time
    strokes AS LONG
    rx      AS INTEGER ' the outline: where this press was, viewport px
    ry      AS INTEGER
    far     AS INTEGER ' ... and it became a drag
    lt      AS DOUBLE ' when the last corner was set (a double-click closes it)
END TYPE
DIM SHARED RTCH AS RTCH_OBJ
DIM SHARED RTCH_TIPKEY AS STRING, RTCH_PALKEY AS STRING, RTCH_FLATKEY AS STRING, RTCH_PKEY AS STRING ' what is ready was made from
DIM SHARED RTCH_LOOP AS STRING ' the outline's pieces: how many points it had before each (MKL$), "" = none
