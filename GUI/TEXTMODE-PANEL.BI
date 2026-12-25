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
'   TOP      TEXTMODE + ASCII / ANSI / PETSCII, what is edited, + LAYER, SETTINGS...
'   GRID     CANVAS 80X25 / 80X50 / 40X25 / CUSTOM..., FONT, 9PX, CHAR GRID / SNAP /
'            CHAR MAP, + ROW / - ROW / + COL / - COL
'   COLORS   FG / BG + SWAP / PICK UP, the layer's palette (left FG, right BG),
'            FG / BG previous / next, ICE COLOR (ANSI), BG FREE / ONE / ECM + SCREEN...
'            (PETSCII)
'   KEYS     the F-key set < n / 12 >, F1-F12 (a click types it), FKEYS..., INSERT,
'            THEDRAW FONTS...
'   BLOCK    the right-click menu's block commands as buttons
'   GRADIENT GRADIENT (a drag lays it) / ACROSS, shape, repeat, reverse, curve, rule,
'            edge, colors, mode, the ramp / gradient / matrix bins (TOOLS/TM-GRAD-RUN,
'            TM-GRAD-BINS)
'   PATTERN  a block tiled over a region: + MARKED, TILE, anchor, stagger, mirror,
'            see-through cells, offset (TOOLS/TM-GRAD-PAT)
'   TAKE     REC TAKE, what is recorded, EXPORT TAKE... / TO FRAMES... / DELETE
'   USED     the characters / colors / pairs the layer uses, counted; a row's cells lit on the canvas,
'            BRUSH / SELECT / REPLACE WITH... / EXPORT LIST... (TOOLS/TM-USED-RUN)
'   FILE     IMPORT... / EXPORT... / EXPORT SELECTION... / EDITOR..., SAUCE +
'            EDIT SAUCE..., CONVERT TO ANSI / ASCII / PETSCII (a picture layer)
' FIND, always above them (a one-field UX form; Rick 2026-12-25): what is typed leaves only the
' controls with those words in their name, their group's, their section's or their key's,
' whichever section they are in and open or not (TXP_found%).
' Each section under TOP opens / closes on its header (CFG.TEXTMODE_PANEL_OPEN,
' saved). The sections flow into columns when the panel is wide (a top / bottom
' dock row, a wide float); what does not fit scrolls (the wheel). Every button
' runs an action the Text bar, the menus or a key already has: the panel adds no
' TEXTMODE behaviour of its own. While it shows, the Text bar keeps only its quick
' controls (TEXT_BAR / TMB_render: TXP_slims_bar%).
' Colours: the [PANEL] keys (PANEL_BUTTON_*, PANEL_LABEL_FG, PANEL_VALUE_FG,
' PANEL_DISABLED_FG, PANEL_SECTION_*, PANEL_LIST_BG, PANEL_SCROLLBAR_*).
'
$INCLUDEONCE

CONST TXP_MIN_W = 120  ' narrowest (its units)
CONST TXP_COL_W = 200  ' the width it asks of a column, and a section column's
CONST TXP_SB_W = 4     ' the scroll strip at the right
CONST TXP_MAXC = 320   ' controls laid out at once
CONST TXP_ACT_PANEL = 2824 ' View > TEXTMODE (in TEXTMODE's 2800-2829: GUI/COMMAND.BM -> TM_action; 2824 checked free 2026-12-12)
CONST TXP_TIP_BASE = 7000 ' tooltip ids (an INTEGER: 39200 wrapped negative = no tip; the Text bar's TEXTMODE controls use 6000 +)

' sections
CONST TXP_SEC_TOP = 0
CONST TXP_SEC_GRID = 1
CONST TXP_SEC_COLOURS = 2
CONST TXP_SEC_KEYS = 3
CONST TXP_SEC_BLOCK = 4
CONST TXP_SEC_BLOCKS = 5 ' the block bins (TOOLS/TEXTMODE-BLOCKS)
CONST TXP_SEC_GRADIENT = 6 ' gradients (TOOLS/TM-GRAD-RUN)
CONST TXP_SEC_PATTERN = 7 ' patterns (TOOLS/TM-GRAD-PAT)
CONST TXP_SEC_TAKE = 8
CONST TXP_SEC_FILE = 9
CONST TXP_SEC_USED = 10 ' what characters and colors the layer uses (TOOLS/TM-USED-RUN)
CONST TXP_SECS = 10

' control kinds
CONST TXPK_CHIP = 1   ' a button (a toggle when isOn is shown)
CONST TXPK_LABEL = 2  ' a word before a group ("CANVAS")
CONST TXPK_TEXT = 3   ' a line of information, the full width
CONST TXPK_DISC = 4   ' a section's header: opens / closes it
CONST TXPK_SWATCH = 5 ' a palette colour: left FG, right BG
CONST TXPK_FGBG = 6   ' the FG / BG pair (a click swaps)
CONST TXPK_FKEY = 7   ' F1-F12: the character it types
CONST TXPK_BIN = 8    ' a block bin (arg: its index in TMBK_BLK)
CONST TXPK_GBIN = 9   ' a ramp / gradient / matrix bin, the pattern (op TXPO_RAMP ..., arg: its index)
CONST TXPK_SHEET = 11 ' a page of UNICODE characters (TOOLS/TEXTMODE-UNI)
CONST TXPK_CURVE = 10 ' the user curve: a click / drag sets its points, a right click straightens it
CONST TXPK_USED = 12  ' what the layer uses: the rows of TOOLS/TM-USED

' what a click does besides an action
CONST TXPO_NONE = 0
CONST TXPO_SEC = 1    ' arg: the section
CONST TXPO_MENU = 2   ' arg: TMM_* (TM_menu_do: needs the layer being edited)
CONST TXPO_COLOR = 3  ' arg: the palette index
CONST TXPO_FKEY = 4   ' arg: 1-12
CONST TXPO_FSET = 5   ' arg: -1 / +1
CONST TXPO_INSERT = 6 ' INSERT / OVERTYPE
CONST TXPO_BIN = 7    ' arg: the bin - its block as a stamp (right click: its menu)
CONST TXPO_BINSET = 8 ' arg: -1 / +1 - the previous / next block set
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
CONST TXPO_PAGE = 20  ' the page's name: the menu of pages
CONST TXPO_USED = 21  ' arg: TXU_DO_* (TOOLS/TM-USED-RUN)
CONST TXPO_USEDLIST = 22 ' a click: the row kept lit

TYPE TXP_CTL
    kind AS INTEGER ' TXPK_*
    x    AS INTEGER ' its box (its units, after the scroll)
    y    AS INTEGER
    w    AS INTEGER
    h    AS INTEGER
    vis  AS INTEGER ' inside the view (not scrolled out)
    sec  AS INTEGER
    act  AS INTEGER ' CMD_execute_action id, 0 = none
    op   AS INTEGER ' TXPO_*
    arg  AS INTEGER
    isOn AS INTEGER
    dis  AS INTEGER ' greyed: a click does nothing
    brk  AS INTEGER ' it starts a line
    lbl  AS STRING  ' stored case; drawn upper-cased (UI text) except TXPK_TEXT's user data
    code AS STRING  ' QA's name for it ("KIND1", "SEC:GRID", "FKEY3" ...)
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
    viewY    AS INTEGER ' the scrolled area's top, height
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
    ffY      AS INTEGER ' ...where it is, its height (TXP.x + 2, TXP.w - 4 wide)
    ffH      AS INTEGER
    ffHeld   AS INTEGER ' ...the mouse was pressed on it
    ffOver   AS INTEGER
    ffBusy   AS INTEGER ' ...frames it is still looked at
    seen     AS STRING  ' what it shows, last frame (TXP_watch): a change redraws it
END TYPE
DIM SHARED TXP AS TXP_OBJ
DIM SHARED TXP_C(1 TO TXP_MAXC) AS TXP_CTL
DIM SHARED TXP_N AS INTEGER
DIM SHARED TXP_OPEN(0 TO TXP_SECS) AS INTEGER ' a section open (TOP always)
DIM SHARED TXP_OPEN_READ AS STRING ' CFG.TEXTMODE_PANEL_OPEN as TXP_OPEN last read it
' the flow pen of the section being laid out (TXP_add%)
DIM SHARED TXP_FX0 AS INTEGER, TXP_FW AS INTEGER, TXP_PX AS INTEGER, TXP_PY AS INTEGER, TXP_LH AS INTEGER, TXP_SEC AS INTEGER
TXP.sheetFi = -2
