''
' DRAW - TOOLS/RIP-SELECT.BI
' =============================================================================
' RIP SELECT (RIPS_): the things of a RIP layer's recording picked, moved, sized, changed, copied and
' taken out. native/rip_edit.h finds them and rewrites their commands where they are (pure; tested in
' DEV/vector/unit.cpp); this is the tool, its selection and the undo steps.
'   click    regions and buttons first, then what was drawn last. Shift adds, Alt = the one below,
'            a drag from nothing = a box. A drag moves, the handles size a region or button.
'            Twice on one: its SENDS / TEXT field in the RIP panel takes the keyboard.
'   keys     arrows (KEYBOARD), Del, Ctrl+A, Esc, duplicate, the ALIGN / DISTRIBUTE commands of
'            layers (RIPS_cmd_filter%; the sums are VECG_plan's)
'   the RIP Button and RIP Region tools pick by a click, and what they drew
'   undo     every change is a step of its own, "RIP: ..." (ONE UNDO is about "RIP ..." steps, drawing)
'   selection RIPS_SEL(), by the thing's number: kept while the layer has as many things as before
' QA: rip-select.sh. Dump: RIPE things picked mode, RIPEB number kind x0 y0 x1 y1 picked name.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DECLARE LIBRARY "../native/rip_edit"
    FUNCTION rip_ed_read& (t AS STRING, BYVAL l AS LONG, BYVAL w AS LONG, BYVAL h AS LONG)
    FUNCTION rip_ed_n& (BYVAL i AS LONG, BYVAL what AS LONG)
    FUNCTION rip_ed_str_len& (BYVAL i AS LONG, BYVAL what AS LONG)
    SUB rip_ed_str (BYVAL i AS LONG, BYVAL what AS LONG, d AS STRING)
    FUNCTION rip_ed_at& (BYVAL x AS LONG, BYVAL y AS LONG, BYVAL below AS LONG)
    FUNCTION rip_ed_of& (BYVAL n AS LONG)
    SUB rip_ed_pick (BYVAL i AS LONG, BYVAL sel AS LONG, BYVAL dx AS LONG, BYVAL dy AS LONG)
    FUNCTION rip_ed_fit& (BYVAL dx AS LONG, BYVAL dy AS LONG, BYVAL which AS LONG)
    FUNCTION rip_ed_do& (BYVAL what AS LONG)
    FUNCTION rip_ed_box& (BYVAL i AS LONG, BYVAL x0 AS LONG, BYVAL y0 AS LONG, BYVAL x1 AS LONG, BYVAL y1 AS LONG)
    FUNCTION rip_ed_set& (BYVAL i AS LONG, BYVAL what AS LONG, v AS STRING, BYVAL l AS LONG)
    SUB rip_ed_out (d AS STRING)
    FUNCTION rip_ed_leaks& ()
END DECLARE

CONST RIPS_REGION = 1, RIPS_BUTTON = 2, RIPS_TEXT = 3 ' rip_ed_n(i, 0)
CONST RIPS_IS = 0, RIPS_X0 = 1, RIPS_Y0 = 2, RIPS_X1 = 3, RIPS_Y1 = 4, RIPS_LOOK = 5, RIPS_FLASH = 6, RIPS_WIPE = 7, RIPS_KEY = 8
CONST RIPS_S_SENDS = 0, RIPS_S_LABEL = 1, RIPS_S_TEXT = 6, RIPS_S_NAME = 9 ' rip_ed_str, rip_ed_set
CONST RIPS_V_LOOK = 3, RIPS_V_FLASH = 4, RIPS_V_WIPE = 5, RIPS_V_KEY = 8 ' rip_ed_set
CONST RIPS_DO_NONE = 0, RIPS_DO_MOVE = 1, RIPS_DO_SIZE = 2, RIPS_DO_BAND = 3, RIPS_DO_DONE = 4

TYPE RIPS_OBJ
    layerId AS LONG    ' what was read is this layer's ...
    gen     AS LONG    ' ... as it was drawn then (RIPL.gen)
    n       AS LONG    ' its things
    last    AS LONG    ' the next reading picks so many of the last ones (new things)
    mode    AS INTEGER ' RIPS_DO_*
    moved   AS INTEGER ' the drag is one (a click is not)
    px      AS LONG    ' where the press was ...
    py      AS LONG
    qx      AS LONG    ' ... where the pointer is
    qy      AS LONG
    dx      AS LONG    ' how far the drag has them
    dy      AS LONG
    hx      AS INTEGER ' the handle dragged: -1 left / top, 0 middle, 1 right / bottom
    hy      AS INTEGER
    thing   AS LONG    ' the thing pressed
    lastT   AS DOUBLE  ' the click before: when, on what
    lastK   AS LONG
    focus   AS INTEGER ' the panel's field for what was clicked twice takes the keyboard
END TYPE
DIM SHARED RIPS AS RIPS_OBJ
REDIM SHARED RIPS_SEL(0 TO 63) AS INTEGER ' thing i (from 0) is picked
DIM SHARED RIPS_OUT AS STRING             ' the recording a drag would make
