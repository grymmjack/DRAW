''
' DRAW - GUI/TEXTMODE-PANEL.BI
' =============================================================================
' The TEXTMODE panel (Rick 2026-12-12: "the crowdedness of the text tool options
' is a problem ... a panel like we have for animation"; design
' https://claude.ai/artifact/UhFwxtzfUvukBG7w5fEAwu - "i like your design it can be
' collapsed or expanded as needed, just make sure it has all the accoutrements of
' the actual other panels too scale, dock, float, close button, horizontal or
' vertical dock, resize when floated, etc."). A dock panel (DP_TEXTMODE, View >
' TEXTMODE, CFG.TEXTMODE_PANEL): it shows while a TEXTMODE layer is current or
' being edited, or the Text tool is set to make one ([TEXTMODE] on).
' Its looks are UX forms (Rick 2026-12-25: "is textmode using our UX?"; mockup
' https://claude.ai/artifact/AXSgKV14amPbEXU9ZDbL9S): TXP_build makes the table of controls (TXP_C) in
' rows (TXP_R), TXP_html_* write a form of them, the form lays them out and its boxes come back into
' TXP_C. Pictures (swatches, characters, bins, curve ...) are empty slots of the form (TXP_S) that
' DRAW draws in. Clicks, tooltips and QA go by TXP_C.
'   PIN      always on top: KIND, FIND, FG / BG + the 16 colors, the F-key set and its 12 characters
'   DRAW     HELP, TDF..., FKEYS..., INSERT, ICE COLOR, 9PX, what is shown; a UNICODE layer's other
'            colors and its characters; PETSCII's background
'   BLOCK    the marked block's commands, PASTE, FRAME, the saved blocks (TOOLS/TEXTMODE-BLOCKS).
'            Marking a block goes here by itself (TXP_watch)
'   FILL     the gradient, saved ramps + gradients (TOOLS/TM-GRAD-RUN, TM-GRAD-BINS), the pattern
'            (TOOLS/TM-GRAD-PAT)
'   PAGE     canvas, font, rows + columns, files, take, layer
'   (i)      what the layer uses, counted (TOOLS/TM-USED-RUN)
' FIND (a one-field form of its own): what is typed leaves only the controls with those words in
' their name, their row's, their section's or their key's, whichever tab they are on.
' The tab shown is CFG.TEXTMODE_PANEL_TAB. A wide panel has PIN at its left and the sections in
' columns; what does not fit scrolls (the wheel). Every button runs an action the Text bar, the
' menus or a key already has. While it shows, the Text bar keeps only its quick controls
' (TEXT_BAR / TMB_render: TXP_slims_bar%).
' Colours: the [PANEL] keys (PANEL_BUTTON_*, PANEL_LABEL_FG, PANEL_VALUE_FG,
' PANEL_DISABLED_FG, PANEL_SECTION_*, PANEL_LIST_BG, PANEL_SCROLLBAR_*).
'
$INCLUDEONCE

CONST TXP_MIN_W = 120  ' narrowest (its units)
CONST TXP_COL_W = 200  ' the width it asks of a column, and a section column's
CONST TXP_SB_W = 4     ' the scroll strip at the right
CONST TXP_MAXC = 640   ' controls laid out at once
CONST TXP_ACT_PANEL = 2824 ' View > TEXTMODE (in TEXTMODE's 2800-2829: GUI/COMMAND.BM -> TM_action; 2824 checked free 2026-12-12)
CONST TXP_TIP_BASE = 7000 ' tooltip ids (an INTEGER: 39200 wrapped negative = no tip; the Text bar's TEXTMODE controls use 6000 +)

' the tabs
CONST TXPT_DRAW = 0, TXPT_BLOCK = 1, TXPT_FILL = 2, TXPT_PAGE = 3, TXPT_INFO = 4, TXP_TABS = 4

' control kinds
CONST TXPK_CHIP = 1   ' a button (lit when isOn)
CONST TXPK_CHECK = 2  ' a check box
CONST TXPK_TEXT = 3   ' a line of information
CONST TXPK_DISC = 4   ' FIND: a section's name - goes to its tab
CONST TXPK_SWATCH = 5 ' a palette colour: left FG, right BG
CONST TXPK_FGBG = 6   ' the FG / BG pair (a click swaps)
CONST TXPK_FKEY = 7   ' F1-F12: the character it types
CONST TXPK_BIN = 8    ' a block bin (arg: its index in TMBK_BLK)
CONST TXPK_GBIN = 9   ' a ramp / gradient / matrix bin, the pattern (op TXPO_RAMP ..., arg: its index)
CONST TXPK_CURVE = 10 ' the user curve: a click / drag sets its points, a right click straightens it
CONST TXPK_SHEET = 11 ' a page of UNICODE characters (TOOLS/TEXTMODE-UNI)
CONST TXPK_USED = 12  ' what the layer uses: the rows of TOOLS/TM-USED
CONST TXPK_DROP = 13  ' a button with a list (arg: TXPD_*)
CONST TXPK_NUM = 14   ' a number box (code = the value's name: TXP_num_*)
CONST TXPK_PIC = 15   ' a button that is a picture (lbl: which)
CONST TXPK_SQUARE = 16 ' a square of the USER dither's pattern (arg: its place)
CONST TXPK_PAINTS = 17 ' the character the tools paint
CONST TXP_SHADE_NUM = 48 ' (the width of the number box beside blocks of color)
CONST TXPK_SHADE = 18  ' ATASCII: a hue or a brightness as its color (arg: TMA_num%'s k * 100 + the value)

' what a click does besides an action
CONST TXPO_NONE = 0
CONST TXPO_TAB = 1    ' arg: TXPT_*
CONST TXPO_MENU = 2   ' arg: TMM_* (TM_menu_do: needs the layer being edited)
CONST TXPO_COLOR = 3  ' arg: the palette index
CONST TXPO_FKEY = 4   ' arg: 1-12
CONST TXPO_FSET = 5   ' arg: -1 / +1
CONST TXPO_INSERT = 6 ' INSERT / OVERTYPE
CONST TXPO_BIN = 7    ' arg: the bin - its block as a stamp (right click: its menu)
CONST TXPO_DROP = 8   ' arg: TXPD_*
CONST TXPO_BINADD = 9 ' + ADD: the marked block / the float into a bin
CONST TXPO_BINFILE = 10 ' + FILE...: a text-art file into a bin
CONST TXPO_BINNEW = 11 ' NEW SET...
CONST TXPO_BINIMP = 12 ' IMPORT SET...: a .tmbk file in among its kind's sets
CONST TXPO_BINEXP = 13 ' EXPORT SET...: the set shown to a .tmbk file
CONST TXPO_RAMP = 14 ' arg: the ramp bin - its ramp used (right click: its menu)
CONST TXPO_GRAD = 15 ' arg: the gradient bin
CONST TXPO_MAT = 16  ' arg: the matrix bin
CONST TXPO_PAT = 17  ' the pattern's picture
CONST TXPO_CURVE = 18
CONST TXPO_SHEET = 19 ' a click: the character under it
CONST TXPO_FRAME = 20 ' arg: the frame DRAW FRAME draws
CONST TXPO_USED = 21  ' arg: TXU_DO_* (TOOLS/TM-USED-RUN)
CONST TXPO_USEDLIST = 22 ' a click: the row kept lit
CONST TXPO_FRAMEIT = 23
CONST TXPO_EDGE = 24  ' arg: the dither's reach in cells, 0 = everywhere
CONST TXPO_SQUARE = 25 ' arg: the square
CONST TXPO_STDPAL = 27 ' the colors the layer's kind starts with
CONST TXPO_BIGTWO = 28 ' arg: big letters in one color (0) or two (1)
CONST TXPO_SHADE = 29 ' arg: as TXPK_SHADE's
CONST TXPO_ADDMAT = 26 ' + MATRIX: the marked block, without one a copy to change

' the lists
CONST TXPD_KIND = 1, TXPD_CANVAS = 2, TXPD_FONT = 3, TXPD_SET = 4, TXPD_PAGE = 5, TXPD_RES = 6, TXPD_BIG = 7

' the forms
CONST TXPF_PIN = 1, TXPF_TABS = 2, TXPF_BODY = 3

' what a row is
CONST TXPR_HEAD = 1   ' a section's name
CONST TXPR_BUTTONS = 2
CONST TXPR_PILLS = 3  ' joined: one of them is on
CONST TXPR_SLOT = 4   ' pictures DRAW draws
CONST TXPR_TEXT = 5
CONST TXPR_CHECKS = 6

TYPE TXP_ROW
    style AS INTEGER ' TXPR_*
    lbl   AS STRING  ' the word at its left ("" none: the whole width; " " none, but lined up with the others)
    n0    AS INTEGER ' its first control
    n     AS INTEGER ' how many
    tabNo AS INTEGER ' (a TXPR_HEAD: whose section)
    cols  AS INTEGER ' a slot: pictures in a row (0: as many as fit)
    cw    AS INTEGER ' ... a picture (cw 0: they share the width)
    ch    AS INTEGER
    gp    AS INTEGER ' ... the room between them
END TYPE
CONST TXP_MAXR = 120
DIM SHARED TXP_R(1 TO TXP_MAXR) AS TXP_ROW
DIM SHARED TXP_RN AS INTEGER

TYPE TXP_SLOT ' a slot of a form: controls n0 ... n0 + n - 1 stand in it, cols a row
    part AS INTEGER ' TXPF_*
    id   AS STRING
    n0   AS INTEGER
    n    AS INTEGER
    cols AS INTEGER
    cw   AS INTEGER
    ch   AS INTEGER
    gp   AS INTEGER
END TYPE
DIM SHARED TXP_S(1 TO TXP_MAXR) AS TXP_SLOT
DIM SHARED TXP_SN AS INTEGER

TYPE TXP_FORM
    f     AS LONG   ' the UX form (0 none)
    gen   AS LONG   ' the theme it was made for
    k     AS STRING ' its HTML: another one makes it again
    x     AS INTEGER ' where it is (the panel's units), its size
    y     AS INTEGER
    w     AS INTEGER
    h     AS INTEGER
    over  AS INTEGER ' the pointer is on it
END TYPE
DIM SHARED TXP_F(1 TO 3) AS TXP_FORM
DIM SHARED TXP_CB(1 TO TXP_MAXC, 0 TO 3) AS INTEGER ' the boxes its form gave control i (in the form; x -1: none)
DIM SHARED TXP_SB(1 TO TXP_MAXR, 0 TO 3) AS INTEGER ' ... and slot j

TYPE TXP_CTL
    kind AS INTEGER ' TXPK_*
    x    AS INTEGER ' its box (its units, after the scroll)
    y    AS INTEGER
    w    AS INTEGER
    h    AS INTEGER
    vis  AS INTEGER ' inside the view (not scrolled out)
    part AS INTEGER ' TXPF_*
    tabNo AS INTEGER ' TXPT_* it is on
    act  AS INTEGER ' CMD_execute_action id, 0 = none
    op   AS INTEGER ' TXPO_*
    arg  AS INTEGER
    isOn AS INTEGER
    rw   AS INTEGER ' its row (TXP_R)
    dis  AS INTEGER ' greyed: a click does nothing
    lbl  AS STRING  ' stored case; drawn upper-cased (UI text) except TXPK_TEXT's user data
    code AS STRING  ' QA's name for it ("NINE", "TAB:FILL", "FKEY3" ...)
    tip  AS STRING
END TYPE

TYPE TXP_OBJ
    x        AS INTEGER ' the rect it was given (its units)
    y        AS INTEGER
    w        AS INTEGER
    h        AS INTEGER
    visible  AS INTEGER
    hover    AS INTEGER ' the control under the pointer (0 none)
    scroll   AS INTEGER ' units scrolled
    contentH AS INTEGER ' its sections' height
    viewX    AS INTEGER ' the scrolled area
    viewY    AS INTEGER
    viewW    AS INTEGER
    secY     AS INTEGER ' while its form is written: where the section being written starts
    viewH    AS INTEGER
    cols     AS INTEGER ' section columns last laid out
    sbDrag   AS INTEGER ' the scroll strip held
    cvDrag   AS INTEGER ' the user curve being drawn
    cvK      AS INTEGER ' ...the point and height set last (-1: the press)
    cvV      AS INTEGER
    sheet    AS LONG    ' the F-key glyphs (TMFK_sheet&), its font, glyph size
    sheetFi  AS INTEGER
    sheetGW  AS INTEGER
    sheetGH  AS INTEGER
    find     AS STRING  ' FIND's words, upper case ("" = everything shows)
    ff       AS LONG    ' ...its form (UX_), 0 = none; ffGen = the theme it was made for
    ffGen    AS LONG
    ffX      AS INTEGER ' ...where it is
    ffY      AS INTEGER
    ffW      AS INTEGER
    ffH      AS INTEGER
    ffHeld   AS INTEGER ' ...the mouse was pressed on it
    ffOver   AS INTEGER
    ffBusy   AS INTEGER ' ...frames it is still looked at
    numHeld  AS INTEGER ' the mouse was pressed on a number box
    endKey    AS LONG    ' the Enter / Esc that ended a field, until it is up (TXP_key_held%)
    numBusy  AS INTEGER ' ...frames the form is still looked at
    frameNo  AS INTEGER ' the frame DRAW FRAME draws
    selWas   AS INTEGER ' TMSEL.state last frame: a block just marked shows the BLOCK tab
    img      AS LONG    ' the scrolled area is drawn on it first
    mx       AS INTEGER ' the pointer, last seen (its units)
    my       AS INTEGER
    wide     AS INTEGER ' PIN at the left, the rest beside it
    seen     AS STRING  ' what it shows, last frame (TXP_watch): a change redraws it
END TYPE
DIM SHARED TXP AS TXP_OBJ
DIM SHARED TXP_C(1 TO TXP_MAXC) AS TXP_CTL
DIM SHARED TXP_N AS INTEGER
DIM SHARED TXP_TAB AS INTEGER ' the tab shown (CFG.TEXTMODE_PANEL_TAB)
DIM SHARED TXP_TAB_READ AS STRING ' ...the cfg as last read
DIM SHARED TXP_TABNO AS INTEGER ' (the tab TXP_build is at)
TXP.sheetFi = -2: TXP.frameNo = 1
