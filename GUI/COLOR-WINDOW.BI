$INCLUDEONCE
' =============================================================================
' GUI/COLOR-WINDOW.BI - choose a color, as a UX window (CLW_). Callers use DRAW_pick_color&
' (GUI/GJ-DIALOG-SCALE). The square and the hue strip, RGB + HSL or HSV sliders with number
' boxes, LEVELS, the hex code, the palette, the colors used last, FG to BG. The pictures are
' canvases of the form drawn here in dialog px. The COLOR MIXER panel (GUI/COLOR-MIXER) has a
' CLW of its own and uses the same parts. Right-click = its Scale (the Color Mixer's).
' QA: <dump>.clw (CLW_dump), test color-window.sh.
' =============================================================================

CONST CLW_W = 420        ' the window, in its own px
CONST CLW_SV_W = 132     ' the square
CONST CLW_SV_H = 124
CONST CLW_HUE_W = 16
CONST CLW_TR_W = 160     ' a slider's track
CONST CLW_TR_H = 12
CONST CLW_CHIPS_W = 330  ' the rows of colors
CONST CLW_MINE_W = 288   ' MY COLORS, SAVE beside it
CONST CLW_ROW_H = 14

TYPE CLW_OBJ
    h    AS SINGLE  ' 0 - 360, kept while the color is gray
    s    AS SINGLE  ' 0 - 1
    v    AS SINGLE
    snap AS INTEGER ' LEVELS, 0 = all
    hsv  AS INTEGER ' TRUE: the lower sliders are HSV, else HSL (kept between windows)
    svW  AS INTEGER ' the sizes of the pictures: the window's (CLW_sizes) or the COLOR MIXER panel's
    svH  AS INTEGER
    hueW AS INTEGER
    trW  AS INTEGER
    chW  AS INTEGER
    chH  AS INTEGER
    swW  AS INTEGER
    swH  AS INTEGER
    old  AS _UNSIGNED LONG
    col  AS _UNSIGNED LONG ' the color now
    bad  AS STRING  ' what is wrong with the box typed in
    note AS STRING  ' said once
    drawn AS STRING ' what the pictures show
    palW AS INTEGER ' a palette chip, how many in a row, the rows' height
    palH AS INTEGER
    palN AS INTEGER
    palT AS INTEGER
    svHue AS SINGLE ' the square was made for this hue / LEVELS
    svSnap AS INTEGER
    svImg AS LONG
    lastT AS DOUBLE ' the last chip clicked, for a double-click
    lastC AS STRING
    take AS INTEGER ' TRUE: a chip was double-clicked
    putMine AS INTEGER ' TRUE: SAVE was pressed, the next click on MY COLORS says where
    qa   AS STRING
END TYPE
DIM SHARED CLW AS CLW_OBJ
' MY COLORS: 16 places, one set for all of DRAW (CFG.MY_COLORS), true colors whatever the theme's
CONST MYC_N = 16
DIM SHARED MYC(0 TO MYC_N - 1) AS _UNSIGNED LONG
DIM SHARED MYC_FROM AS STRING    ' the CFG.MY_COLORS that MYC was read from
DIM SHARED MYC_READY AS INTEGER
DIM SHARED CLW_TXT(0 TO 6) AS STRING ' R G B, the lower three, HEX: what their boxes say
