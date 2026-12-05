''
' DRAW - GUI/NEW-IMAGE.BI
' =============================================================================
' File > New: the NEW IMAGE dialog (PLANS/NEW-IMAGE-DIALOG.md). Size tiles,
' canvas size / background / palette / pixel shape / frames / layers, the grid,
' and named presets
' (<data>/NEW-IMAGE-PRESETS/<NAME>.nip). DRW_new_document (TOOLS/DRW.BM) makes
' the document from a NEWIMG_SPEC.
'
$INCLUDEONCE
OPTION _EXPLICIT
OPTION _EXPLICITARRAY
'$DYNAMIC

' Everything a new document is made from
TYPE NEWIMG_SPEC
    w         AS INTEGER        ' frame (canvas) width, 1-4096
    h         AS INTEGER        ' frame (canvas) height, 1-4096
    bg        AS _UNSIGNED LONG ' Background layer fill (alpha 0 = transparent)
    nFrames   AS INTEGER        ' 1 = a plain canvas; more = a sprite sheet of w x h cells
    nLayers   AS INTEGER        ' 1-CFG.NUM_LAYERS
    gridMode  AS INTEGER        ' GRID_MODE_*
    gridW     AS INTEGER        ' grid cell width
    gridH     AS INTEGER        ' grid cell height
    gridSnap  AS INTEGER        ' TRUE / FALSE
    gridAlign AS INTEGER        ' GRID_ALIGN_*
    gridOffX  AS INTEGER        ' grid origin, canvas px
    gridOffY  AS INTEGER
    gridShow  AS INTEGER        ' TRUE: the grid is shown after New (snap is gridSnap)
    pxW       AS INTEGER        ' pixel shape: 1 = 1x1, 2 = 2x1 (wide pixels: a 2x1 brush on a 2x1 snapped grid)
    palName   AS STRING * 260   ' the palette to switch to (NEWIMG_palette_key$: its file, no .GPL); blank = keep the current one
END TYPE

CONST NEWIMG_MAX_SIDE = 4096
CONST NEWIMG_GRID_MAX = 512
CONST NEWIMG_DIRNAME = "NEW-IMAGE-PRESETS"
CONST NEWIMG_EXT = ".nip"
CONST NEWIMG_DEFAULT_NAME = "DEFAULT"
CONST NEWIMG_TILE_COUNT = 13
CONST NEWIMG_ICON_DIR = "IMAGES/NEW-IMAGE/" ' the dialog's own icons (black / white), theme then DEFAULT
CONST NEWIMG_LIST_PRESETS = 1               ' the open list (NEWIMG_dialog%): saved presets
CONST NEWIMG_LIST_PALETTES = 2              ' ... or the palettes
CONST NEWIMG_SYS_DIR = "ASSETS/PRESETS/NEW-IMAGE/SYSTEMS/" ' the SYSTEMS tab's presets (shipped, never written): .nip + NAME= / NOTE=, in file-name order
CONST NEWIMG_QB_DIR = "ASSETS/PRESETS/NEW-IMAGE/QB/"       ' the QB tab's: one per QBasic / QB64 SCREEN mode, the same kind of file

' The left pane's tabs (Rick 2026-12-04): COMMON = the size tiles, SYSTEMS = the
' shipped presets for old computers and consoles, QB = the QBasic / QB64 SCREEN
' modes, USER = the saved presets
CONST NEWIMG_TAB_COMMON = 0
CONST NEWIMG_TAB_SYSTEMS = 1
CONST NEWIMG_TAB_QB = 2
CONST NEWIMG_TAB_USER = 3
CONST NEWIMG_TAB_COUNT = 4
CONST NEWIMG_TAB_H = 15  ' the tab strip, at the top of the pane
CONST NEWIMG_LT_W = 116  ' a SYSTEMS / USER tile: two columns from NEWIMG_LX + 12, 6 apart
CONST NEWIMG_LT_H = 13
CONST NEWIMG_LT_Y0 = 45  ' the first row (NEWIMG_LY + NEWIMG_TAB_H + 8); a row every NEWIMG_LT_H + 2
CONST NEWIMG_LT_ROWS = 19 ' rows shown (the wheel scrolls the rest)
CONST NEWIMG_LT_ICON_SZ = 24 ' a list with icons (ICON=, SYSTEMS): 24 x 24 icons, taller tiles (name + size),
CONST NEWIMG_LT_IH = 26   ' a row every NEWIMG_LT_IH + 2,
CONST NEWIMG_LT_IROWS = 10 ' this many shown
CONST NEWIMG_SYS_ICON_DIR = "IMAGES/NEW-IMAGE/SYSTEMS/" ' ICON=<name>: <theme>/IMAGES/NEW-IMAGE/SYSTEMS/<name>.png, else DEFAULT's
DIM SHARED NEWIMG_TAB AS INTEGER        ' the tab shown (kept between opens, this run)
DIM SHARED NEWIMG_LT_KIND AS INTEGER    ' the tab NEWIMG_LT_* were built for
DIM SHARED NEWIMG_LT_N AS INTEGER       ' its tiles
DIM SHARED NEWIMG_LT_SCROLL AS INTEGER  ' the first row shown
DIM SHARED NEWIMG_LT_LIT AS INTEGER     ' the SYSTEMS / QB tile last loaded (0 = none)
REDIM SHARED NEWIMG_LT_NAME(0 TO 0) AS STRING ' shown name (SYSTEMS: NAME=, USER: the preset's name)
REDIM SHARED NEWIMG_LT_FILE(0 TO 0) AS STRING ' its .nip
REDIM SHARED NEWIMG_LT_NOTE(0 TO 0) AS STRING ' NOTE= (the hint)
REDIM SHARED NEWIMG_LT_W(0 TO 0) AS INTEGER   ' its size, for the lit tile and the hint
REDIM SHARED NEWIMG_LT_H(0 TO 0) AS INTEGER
REDIM SHARED NEWIMG_LT_ICON(0 TO 0) AS LONG    ' its ICON= image (0 = none)
REDIM SHARED NEWIMG_LT_ICONF(0 TO 0) AS STRING ' ... and that name (Theme Edit)
DIM SHARED NEWIMG_LT_ICONS AS INTEGER          ' TRUE: some tile has an icon - the taller tiles

' The size tiles: the first four are squares drawn growing, the rest a 3 x 3 grid
DIM SHARED NEWIMG_TILE_W(1 TO NEWIMG_TILE_COUNT) AS INTEGER
DIM SHARED NEWIMG_TILE_H(1 TO NEWIMG_TILE_COUNT) AS INTEGER

' Layout (dialog px). Left: the tiles pane. Right: the CANVAS panel over the PRESET panel.
CONST NEWIMG_W = 448
CONST NEWIMG_H = 360
CONST NEWIMG_LX = 6
CONST NEWIMG_LY = 22
CONST NEWIMG_LW = 262
CONST NEWIMG_RX = 274
CONST NEWIMG_RW = 168
CONST NEWIMG_RH = 282
CONST NEWIMG_PY = 310
CONST NEWIMG_FLDX = 354 ' value fields' left edge (NEWIMG_RX + 80)
CONST NEWIMG_Y0 = 42    ' CANVAS rows: WIDTH; HEIGHT, BG COLOR, PALETTE, PIXEL, # FRAMES, # LAYERS every 15 (NEWIMG_LY + 20)
CONST NEWIMG_GY = 152   ' GRID header (+ SHOW); TYPE +13, WIDTH +30, HEIGHT +45, SNAP +59 (NEWIMG_LY + 130)
CONST NEWIMG_OY = 232   ' GRID OFFSET header; X +14, Y +29 (NEWIMG_LY + 210)
' The checkboxes (SW_CHECKBOX_SIZE + 1 square, as Settings'): grid SHOW on the
' GRID header line (its label to the right), SNAP on the SNAP row
CONST NEWIMG_SHOW_Y = 150 ' NEWIMG_GY - 2
CONST NEWIMG_SNAP_Y = 212 ' NEWIMG_GY + 60
' The PRESET row (NEWIMG_PY + 20, 13 high): the name field with the list arrow
' in its right end (one box, as Settings' drop-downs), SAVE, DELETE
CONST NEWIMG_PS_Y = 330
CONST NEWIMG_PS_NAMEW = 66   ' the name field (TEXT_INPUT) from NEWIMG_RX + 8
CONST NEWIMG_PS_ARROWX = 347 ' NEWIMG_RX + 8 + NEWIMG_PS_NAMEW - 1: the arrow end shares the field's right border
CONST NEWIMG_PS_ARROWW = 12
CONST NEWIMG_PS_SAVEX = 364  ' NEWIMG_RX + 90
CONST NEWIMG_PS_SAVEW = 30
CONST NEWIMG_PS_DELX = 398   ' NEWIMG_RX + 124
CONST NEWIMG_PS_DELW = 36

' The text fields: 1 WIDTH, 2 HEIGHT, 3 # FRAMES, 4 # LAYERS, 5 GRID WIDTH,
' 6 GRID HEIGHT, 7 OFFSET X, 8 OFFSET Y (numbers), 9 the PRESET name
CONST NEWIMG_F_W = 1
CONST NEWIMG_F_H = 2
CONST NEWIMG_F_FRAMES = 3
CONST NEWIMG_F_LAYERS = 4
CONST NEWIMG_F_GW = 5
CONST NEWIMG_F_GH = 6
CONST NEWIMG_F_OX = 7
CONST NEWIMG_F_OY = 8
CONST NEWIMG_F_NAME = 9
CONST NEWIMG_F_COUNT = 9
DIM SHARED NEWIMG_FX(1 TO NEWIMG_F_COUNT) AS INTEGER
DIM SHARED NEWIMG_FY(1 TO NEWIMG_F_COUNT) AS INTEGER
DIM SHARED NEWIMG_FW(1 TO NEWIMG_F_COUNT) AS INTEGER
DIM SHARED NEWIMG_TI(1 TO NEWIMG_F_COUNT) AS INTEGER ' TEXT_INPUT ids (0 = none)

' The last dialog's state, for the QA dump (DOCK_DUMP lines NEWIMG / NEWIMGP)
DIM SHARED NEWIMG_LAST AS NEWIMG_SPEC
DIM SHARED NEWIMG_LAST_RESULT AS INTEGER ' 1 = OK, 0 = cancelled, -1 = never opened
DIM SHARED NEWIMG_OPEN AS INTEGER        ' the dialog is up
DIM SHARED NEWIMG_PRESET_NAME AS STRING  ' the PRESET field (live while open)

NEWIMG_LAST_RESULT = -1
NEWIMG_tiles_init
