''
' DRAW - GUI/BUTTON-LIST.BI
' =============================================================================
' Button lists: what the toolbox, the edit bar, the advanced bar and the PANELS /
' I/O bars (GUI/CMDBARS) show, in
' order (plan: PLANS/_/TOOLBAR-EDITOR-PLAN.md). Each panel is an ordered list
' of entries:
'   BL_TOOL  a toolbox tool (id = TB_*)        BL_DIV  a divider (bars: a new row)
'   BL_CMD   any command (id = its action id)  BL_GAP  an empty cell
' The default lists come from today's fixed tables (EDITBAR_init / ADVBAR_init
' / TOOLBAR_DEF_ORDER), so nothing looks different until a list is changed.
' Command icons come from the bars' tables, looked up by action id (BL_cmd_icon&).
' In workspace files an entry is a name: the panel names (move, undo, preview,
' ...), cmd:<action id> for any other command, | for a divider, - for a gap.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST BL_TOOLBOX = 1
CONST BL_EDITBAR = 2
CONST BL_ADVBAR  = 3
CONST BL_PANELSBAR = 4 ' the PANELS bar (GUI/CMDBARS)
CONST BL_IOBAR   = 5 ' the I/O bar (GUI/CMDBARS)
CONST BL_PANELS  = 5

CONST BL_TOOL = 1
CONST BL_CMD  = 2
CONST BL_DIV  = 3
CONST BL_GAP  = 4

CONST BL_MAX = 96 ' entries per panel

TYPE BL_ENTRY_OBJ
    kind AS INTEGER ' BL_TOOL / BL_CMD / BL_DIV / BL_GAP
    id   AS INTEGER ' TB_* (tool) or action id (command)
    ' where it was drawn this frame (0 size = not drawn: scrolled away / a divider)
    x    AS INTEGER
    y    AS INTEGER
    w    AS INTEGER
    h    AS INTEGER
END TYPE

DIM SHARED BL(1 TO BL_PANELS, 0 TO BL_MAX - 1) AS BL_ENTRY_OBJ
DIM SHARED BL_N(1 TO BL_PANELS) AS INTEGER
DIM SHARED BL_READY(1 TO BL_PANELS) AS INTEGER ' the list has been built (else BL_ensure builds the default)
' A bar docked in a top / bottom row (GUI/DOCK rows) flows sideways: BL_HROWS
' icon rows, filled top to bottom, then the next column; a divider ends the
' column. 0 = the usual flow (left to right, then down). DOCK_apply_rect sets it.
DIM SHARED BL_HROWS(1 TO BL_PANELS) AS INTEGER
' How a panel shows its dividers and gaps (Customize Toolbars; workspace DIVIDER_SIZE=,
' SHOW_DIVIDERS=, SHOW_GAPS= beside COLUMNS=; Rick 2026-11-23). Read through BL_div_size% /
' BL_div_px%: BL_DIVSZ holds the size + 1, so 0 (the start value) is the default - the
' theme's ICON_BAR_DIVIDER_MARGIN on a bar, none in the toolbox.
CONST BL_DIV_MAX = 16 ' the largest divider (px of the panel's own units)
DIM SHARED BL_DIVSZ(1 TO BL_PANELS) AS INTEGER
DIM SHARED BL_SHOWDIV(1 TO BL_PANELS) AS INTEGER ' a line across each divider's space (the start: on the bars, not in the toolbox; BL_style_reset)
BL_SHOWDIV(BL_EDITBAR) = TRUE: BL_SHOWDIV(BL_ADVBAR) = TRUE: BL_SHOWDIV(BL_PANELSBAR) = TRUE: BL_SHOWDIV(BL_IOBAR) = TRUE
DIM SHARED BL_SHOWGAP(1 TO BL_PANELS) AS INTEGER ' a dotted outline for each gap's cell

' Text tiles: a command without an icon shows up to 3 letters of its name
' (Tiny5) in an outline the color of the bar icons. Cached per action.
CONST BL_TILE_MAX = 2048 ' above the number of commands (~800): a full cache draws nothing (the list of CUSTOMIZE TOOLBARS had holes at 96)
DIM SHARED BL_TILE_ACT(0 TO BL_TILE_MAX - 1) AS INTEGER
DIM SHARED BL_TILE_IMG(0 TO BL_TILE_MAX - 1) AS LONG
DIM SHARED BL_TILE_DIM(0 TO BL_TILE_MAX - 1) AS LONG
DIM SHARED BL_TILE_FG(0 TO BL_TILE_MAX - 1) AS _UNSIGNED LONG ' the color it is drawn in
DIM SHARED BL_TILE_N AS INTEGER

' Command art from the theme (BL_cmd_file_icon&): a command with no bar icon
' looks for IMAGES/COMMANDS/<name>.png (16x16: bars, lists, toolbox fallback)
' and IMAGES/COMMANDS/TOOLBOX/<name>.png (11x11, the toolbox's own size), in
' the theme and then DEFAULT. <name> = BL_cmd_slug$ (the command's name,
' lower case, - between words) or cmd-<action id>. The tile is the fallback.
' Cached per (action, kind), misses too, so the disk is read once. Every
' command looked up takes a slot per size, art or not (~630 commands x 2 sizes
' as of 2026-11-18); a full cache returns 0 = the text tile even when the PNG
' exists, so keep this well above 2 x the command count.
CONST BL_FICON_MAX = 2048
DIM SHARED BL_FICON_ACT(0 TO BL_FICON_MAX - 1) AS INTEGER
DIM SHARED BL_FICON_KIND(0 TO BL_FICON_MAX - 1) AS INTEGER ' 0 = 16px, 1 = toolbox 11px
DIM SHARED BL_FICON_IMG(0 TO BL_FICON_MAX - 1) AS LONG    ' 0 = no file
DIM SHARED BL_FICON_DIM(0 TO BL_FICON_MAX - 1) AS LONG
DIM SHARED BL_FICON_N AS INTEGER
