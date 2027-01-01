''
' DRAW - GUI/STYLE-MAP.BI
' =============================================================================
' STYLE MAP: the whole of DRAW as a picture that fills the window. A click on a part of it
' (or in the list under it) picks what to style: THIS PART, its GROUP or EVERYTHING, then
' its colors, its buttons and marks, the pictures on its buttons, or the LOOK of another theme.
' What is not on the screen - menus, windows - is shown as a SAMPLE, whose pieces are clicked too.
' What it writes is CFG.THEME_COLORS (CFG/THEME-COLORS has the rules), the theme, and CFG.THEME_LOOKS,
' the user's own looks. All live; CANCEL puts back what was there when it opened.
'
$INCLUDEONCE

CONST SMAP_ACT_OPEN = 1004 ' EDIT > STYLE MAP
CONST SMAP_SIDE_W   = 268
CONST SMAP_UNDO_MAX = 80
CONST SMAP_RECTS    = 60

TYPE SMAP_OBJ
    isOpen AS INTEGER
    part   AS INTEGER ' THC_P_*
    lev    AS INTEGER ' 0 = the part, 1 = its group, 2 = EVERYTHING
    view   AS INTEGER ' 0 = DRAW, 1 = the sample
    sel    AS INTEGER ' the slot the pointer picked (its row is lit), 0 = none
    show   AS INTEGER ' ... it was picked just now: its row is to be scrolled into view
    pick   AS INTEGER ' the slot the pipette is out for, 0 = it is not
    hov    AS INTEGER ' the part under the pointer
    before AS INTEGER ' HOLD: BEFORE is held
    side   AS STRING  ' what the column at the right was made for
    looks  AS STRING  ' ... its looks
    say    AS STRING  ' a line at the foot, until the pointer is on something with a hint
    clip   AS STRING  ' COPY LOOK
    small  AS LONG    ' DRAW's picture as it is shown
    ovl    AS LONG    ' ... with the outlines
    ovlKey AS STRING
    ax     AS LONG ' where it is shown: window px
    ay     AS LONG
    aw     AS LONG
    ah     AS LONG
    vx     AS LONG ' the part of DRAW's window in it
    vy     AS LONG
    vw     AS LONG
    vh     AS LONG
    ox     AS LONG ' its place in the area
    oy     AS LONG
    zoom   AS SINGLE
    smp    AS LONG    ' the sample's form
    smpKey AS STRING
    sk     AS INTEGER ' ... drawn this many times as large
    rn     AS INTEGER ' SMAP_RX: how many
    undoN  AS INTEGER
    undoK  AS STRING
    undoT  AS DOUBLE
    gen    AS LONG   ' THC.gen the sample's pictures are of
    thmWas AS STRING ' as it was opened
    colWas AS STRING
    lkWas  AS STRING
    late   AS INTEGER ' the button pictures are to be made again when the hand rests
    ink    AS STRING ' this window's text and its mark for what is chosen, as it opened: the form keeps its first colors when another theme is picked
    mark   AS STRING
    qa     AS STRING
END TYPE
DIM SHARED SMAP AS SMAP_OBJ
DIM SHARED SMAP_CTX AS DIALOG_CTX
DIM SHARED SMAP_UNDO(1 TO SMAP_UNDO_MAX) AS STRING ' theme CHR$(0) colors CHR$(0) looks
DIM SHARED SMAP_RP(1 TO SMAP_RECTS) AS INTEGER ' the parts on the screen, back to front, window px
DIM SHARED SMAP_RX(1 TO SMAP_RECTS) AS LONG
DIM SHARED SMAP_RY(1 TO SMAP_RECTS) AS LONG
DIM SHARED SMAP_RW(1 TO SMAP_RECTS) AS LONG
DIM SHARED SMAP_RH(1 TO SMAP_RECTS) AS LONG
