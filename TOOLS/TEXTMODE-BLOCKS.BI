''
' DRAW - TOOLS/TEXTMODE-BLOCKS.BI
' =============================================================================
' TEXTMODE blocks in bins (BLK, Rick 2026-12-12: "can we support having TEXTMODE
' snippets/blocks in our bins? ... TEXTMODE panel BLOCKS section, matching kind
' only, automatic"). A block is the cells TM_copy_rect$ makes (MKI$ w + MKI$ h +
' 4 bytes a cell); a set is a file of them; the TEXTMODE panel's BLOCKS section
' shows the set of the edited layer's kind - its own folder per kind, so an ANSI
' block never lands on a PETSCII page. A bin clicked = the block as a stamp
' (TM_stamp_block); + ADD keeps the marked block / the float; + FILE... a text-art
' file. GUI: GUI/TEXTMODE-PANEL (TXPK_BIN, TXPO_BIN*).
'
' Files: <data>/TEXTMODE-BLOCKS/<ASCII|ANSI|PETSCII>/<set>.tmbk
'   "TMBK" + MKI$(version) + MKI$(kind) + MKI$(count) + per block MKL$(len) + block
' Starter sets: ASSETS/PRESETS/TEXTMODE-BLOCKS/<KIND>/*.tmbk, copied in once per name
' (as the CONVERT presets: a deleted one stays deleted). The set last shown per
' kind: .last-set in its folder.
'
$INCLUDEONCE

CONST TMBK_DIRNAME = "TEXTMODE-BLOCKS"
CONST TMBK_EXAMPLES_DIR = "ASSETS/PRESETS/TEXTMODE-BLOCKS/"
CONST TMBK_SEEDED = ".examples-copied"
CONST TMBK_LAST = ".last-set"
CONST TMBK_EXT = ".tmbk"
CONST TMBK_MAGIC = "TMBK"
CONST TMBK_VERSION = 1
CONST TMBK_MAX = 96      ' blocks in a set
CONST TMBK_MY = "MY BLOCKS" ' the set + ADD makes when none is shown
CONST TMBK_BIN_W = 46    ' a bin (the panel's units)
CONST TMBK_BIN_H = 30

' the bin menu (DOCK_menu_open with TMBK_MENU_NEXT; values to TMBK_menu_do)
CONST TMBK_M_STAMP = 1
CONST TMBK_M_LEFT = 2
CONST TMBK_M_RIGHT = 3
CONST TMBK_M_DELETE = 4
CONST TMBK_M_UNDO = 5
CONST TMBK_M_PATTERN = 6 ' the TEXTMODE pattern (TOOLS/TM-GRAD-PAT)

TYPE TMBK_OBJ
    kind     AS INTEGER ' the kind of the set loaded (-1: none)
    setName  AS STRING  ' its name (its file without .tmbk; "" none)
    n        AS INTEGER ' blocks in it
    thumbKey AS STRING  ' what the thumbnails were drawn with (font, palette, 9px)
    menuBin  AS INTEGER ' the bin the menu is for
    undoBlk  AS STRING  ' the block last deleted, its place (UNDO DELETE)
    undoAt   AS INTEGER
    undoSet  AS STRING
END TYPE
DIM SHARED TMBK AS TMBK_OBJ
DIM SHARED TMBK_BLK(1 TO TMBK_MAX) AS STRING
DIM SHARED TMBK_IMG(1 TO TMBK_MAX) AS LONG
DIM SHARED TMBK_MENU_NEXT AS INTEGER ' the next DOCK_menu_open is the bin menu
TMBK.kind = -1
