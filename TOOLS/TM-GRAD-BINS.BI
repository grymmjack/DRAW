''
' DRAW - TOOLS/TM-GRAD-BINS.BI
' =============================================================================
' TEXTMODE ramps and gradients in bins (`TGRB_`, PLANS/TEXTMODE-GRADIENTS.md): two
' lists the TEXTMODE panel's GRADIENT section shows as bins, beside the block bins
' (TOOLS/TEXTMODE-BLOCKS). A ramp = glyphs from empty to full, one list a kind; a
' gradient = the whole setup (shape, repeat, curve, rule, its colours as RGB, the
' ramp it was kept with), one list for every kind.
'
' Files: <data>/TEXTMODE-GRADIENTS/<ASCII|ANSI|PETSCII>.ramps   NAME|hex glyphs
'        <data>/TEXTMODE-GRADIENTS/GRADIENTS.txt                NAME|KEY=VALUE,...
'        <data>/TEXTMODE-GRADIENTS/MATRICES.txt                 NAME|WXH:hex thresholds
' (one a line; a missing file is written with the starters, so a deleted one stays
' deleted). KEY=VALUE as CFG.TEXTMODE_GRADIENT, + KIND= and RAMP= (hex).
'
$INCLUDEONCE

CONST TGRB_DIRNAME = "TEXTMODE-GRADIENTS"
CONST TGRB_RAMPS = 1 ' the lists
CONST TGRB_GRADS = 2
CONST TGRB_MATS = 3 ' threshold matrices (RULE USER)
CONST TGRB_PAT = 4  ' the pattern (one picture, TOOLS/TM-GRAD-PAT; no list of its own)
CONST TGRB_MAX = 32  ' entries in a list
CONST TGRB_RAMP_H = 14 ' a ramp's bin (TMBK_BIN_W wide)
CONST TGRB_MENU = 2  ' DOCK_UI.menuTmbk / TMBK_MENU_NEXT: these bins' menu (TRUE = a block bin's)

CONST TGRB_M_USE = 1
CONST TGRB_M_RENAME = 2
CONST TGRB_M_LEFT = 3
CONST TGRB_M_RIGHT = 4
CONST TGRB_M_DELETE = 5
CONST TGRB_M_UNDO = 6

TYPE TGRB_OBJ
    kind     AS INTEGER ' the kind whose ramps are loaded (-1: none)
    gotG     AS INTEGER ' the gradients are loaded
    look     AS STRING  ' what the pictures were drawn with
    menuList AS INTEGER ' the bin the menu is for
    menuBin  AS INTEGER
    undoList AS INTEGER ' the entry last deleted
    undoKind AS INTEGER
    undoNm   AS STRING
    undoDat  AS STRING
    undoAt   AS INTEGER
END TYPE
DIM SHARED TGRB AS TGRB_OBJ
DIM SHARED TGRB_N(1 TO 4) AS INTEGER
DIM SHARED TGRB_NM(1 TO 4, 1 TO TGRB_MAX) AS STRING
DIM SHARED TGRB_DAT(1 TO 4, 1 TO TGRB_MAX) AS STRING ' hex glyphs / KEY=VALUE,...
DIM SHARED TGRB_IMG(1 TO 4, 1 TO TGRB_MAX) AS LONG
TGRB.kind = -1
