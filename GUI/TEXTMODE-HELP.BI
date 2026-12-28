$INCLUDEONCE

' =============================================================================
' TEXTMODE HELP (TMH_): the TEXTMODE keys on one sheet - TYPING, COLORS, MARK, BLOCK,
' STAMP, PLACE, PAGE (Rick 2026-12-25). It stays open while you draw, until it is closed.
' A dock panel (DP_TMHELP): floats at first, moves, resizes, docks, has its own Scale.
'   - its sections go side by side and below each other, in as many columns as the
'     size asks for, whenever all of them fit; with no room for all: a tab each
'     (what is longer than the window goes in two columns if it is wide, else it scrolls)
'   - until the user moves or sizes it, it opens over the canvas, as large as the longest
'     tab needs at the Scale it has (TMH_auto, TMH_place; Rick 2026-12-28)
'   - the keys are read from the bindings (TM_key_name$): one changed in CUSTOMIZE
'     CONTROLS shows here changed
' One UX form holds every section below each other, as wide as one column; its image
' is cut into the sections and each is put in its column (TMH_layout, TMH_render).
' =============================================================================

CONST TMH_ACT_PANEL = 2836 ' TEXTMODE panel > DRAW > HELP, View > PANELS > TEXTMODE HELP
CONST TMH_N = 7            ' the sections (about as high as each other: no tab scrolls, even at 3x)
CONST TMH_COL_W = 190      ' the narrowest column (units): a key and what it does
CONST TMH_GAP = 10         ' between columns
CONST TMH_MIN_W = 180
CONST TMH_ROWS = 40        ' the most rows a section has
CONST TMH_WIDE = 250       ' from this width the keys have a wider column
CONST TMH_SB_W = 5         ' the scroll strip

TYPE TMH_OBJ
    visible     AS INTEGER
    unplaced    AS INTEGER ' no place of its own yet: TMH_place as it opens
    x           AS INTEGER ' its box (units: GUI/PANEL-SURFACE)
    y           AS INTEGER
    w           AS INTEGER
    h           AS INTEGER
    f           AS LONG    ' the form of the sections, 0 = none
    gen         AS LONG    ' the theme it was made for (UXD_theme_changed%)
    tf          AS LONG    ' the tabs' form
    tgen        AS LONG
    key         AS STRING  ' what the form was made of
    colW        AS INTEGER ' the width it is laid out for
    fullH       AS LONG    ' its height
    cols        AS INTEGER ' columns shown; 0 = tabs
    tabNo       AS INTEGER ' the tab shown, 1 .. TMH_N
    tabHover    AS INTEGER
    viewY       AS INTEGER ' the sections' part of the window
    viewH       AS INTEGER
    contentH    AS LONG
    scroll      AS LONG
    kw          AS INTEGER ' the keys' column in the form
    cutY        AS LONG    ' the tab in two columns: the second starts there (0 = one)
    noteH       AS INTEGER ' the note at the top: its height (0 = no room for it)
    noteW       AS INTEGER ' ... measured for this width
    noteM       AS INTEGER ' ... what it needs
    fitFor      AS STRING  ' what TMH_auto placed it for
    sec         AS INTEGER ' the section TMH_row$ is making
END TYPE
DIM SHARED TMH AS TMH_OBJ
DIM SHARED TMH_SY(1 TO TMH_N) AS LONG    ' where section i is in the form
DIM SHARED TMH_SH(1 TO TMH_N) AS LONG    ' ... and how high it is
DIM SHARED TMH_SC(1 TO TMH_N) AS INTEGER ' the column it goes in, 1 ...
DIM SHARED TMH_RN(1 TO TMH_N) AS INTEGER            ' its rows
DIM SHARED TMH_RY(1 TO TMH_N, 1 TO TMH_ROWS) AS LONG     ' where row r is in the form
DIM SHARED TMH_RS(1 TO TMH_N, 1 TO TMH_ROWS) AS INTEGER  ' ... it is a heading
DIM SHARED TMH_TB(1 TO TMH_N, 0 TO 3) AS INTEGER ' its tab: x y w h (units, on the panel)
