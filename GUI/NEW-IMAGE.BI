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
    palName   AS STRING * 260   ' the palette to switch to (NEWIMG_palette_key$: its file, no .GPL); blank = keep the current one, *RANDOM* = a new pick each time
    opts      AS STRING * 6000  ' the setup options SET (NEW-IMAGE-OPTS: KEY=VALUE lines); one not here keeps the live value
    sysKeys   AS STRING * 1000  ' the system's keys (SYSTEM=, RULES=, CELL= ...: CORE/SYSRULES SYSR_is_key%), a key blob; blank = no system
END TYPE

CONST NEWIMG_MAX_SIDE = 4096
CONST NEWIMG_GRID_MAX = 512
CONST NEWIMG_DIRNAME = "NEW-IMAGE-PRESETS"
CONST NEWIMG_EXT = ".nip"
CONST NEWIMG_DEFAULT_NAME = "DEFAULT"
CONST NEWIMG_TILE_COUNT = 13
CONST NEWIMG_SPRITE_TILES = 4 ' the first tiles (16 / 32 / 64 / 128 squares): pixel-art sprites (NEWIMG_sprite_setup)
CONST NEWIMG_ICON_DIR = "IMAGES/NEW-IMAGE/" ' the dialog's own icons (black / white), theme then DEFAULT
CONST NEWIMG_LIST_PRESETS = 1               ' the open list (NEWIMG_dialog%): saved presets
CONST NEWIMG_LIST_PALETTES = 2              ' ... or the palettes
CONST NEWIMG_RANDOM = "*RANDOM*"            ' PALETTE / FONT: a new pick each time an image is made
CONST NEWIMG_LIST_OPT = 3                   ' ... or a NIO_LIST option's items (NIO_list_items%)
CONST NEWIMG_LIST_CHIPS = 4                 ' ... or the chosen palette's chips for a colour (R4-99: NEWIMG_chips_*)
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
CONST NEWIMG_TAB_H = 14  ' the tab strip, at the top of the pane (tabs 13 tall: the capitals in the middle)
CONST NEWIMG_LT_W = 116  ' a SYSTEMS / USER tile: two columns from NEWIMG_LX + 12, 6 apart
CONST NEWIMG_LT_H = 13
CONST NEWIMG_LT_Y0 = 45  ' the first row (NEWIMG_LY + NEWIMG_TAB_H + 8); a row every NEWIMG_LT_H + 2, as many as the pane holds
CONST NEWIMG_LT_ICON_SZ = 32 ' a list with icons (ICON=, SYSTEMS): each picture centred in a 32 x 32 slot, the size under it,
CONST NEWIMG_LT_IW = 56   ' the name a tooltip (Rick 2026-12-06: "the images are pretty obvious"); NEWIMG_LT_ICOLS tiles a row,
CONST NEWIMG_LT_IH = 60   ' a row every NEWIMG_LT_IH + 2 (rows shown: as many as the pane holds, NEWIMG_lt_shown%)
CONST NEWIMG_LT_CAP_H = 10 ' the caption band over a picture tile's picture (SHORT=)
CONST NEWIMG_LT_ICOLS = 4
CONST NEWIMG_LT_IGAP = 4  ' between them
CONST NEWIMG_SYS_ICON_DIR = "IMAGES/NEW-IMAGE/SYSTEMS/" ' ICON=<name>: <theme>/IMAGES/NEW-IMAGE/SYSTEMS/<name>.png, else DEFAULT's
DIM SHARED NEWIMG_TAB AS INTEGER        ' the tab shown (kept between opens, this run)
DIM SHARED NEWIMG_LT_KIND AS INTEGER    ' the tab NEWIMG_LT_* were built for
DIM SHARED NEWIMG_LT_N AS INTEGER       ' its tiles
DIM SHARED NEWIMG_LT_SCROLL AS INTEGER  ' the first row shown
DIM SHARED NEWIMG_LT_LIT AS INTEGER     ' the SYSTEMS / QB tile last loaded (0 = none)
DIM SHARED NEWIMG_LT_BUF AS LONG        ' the tiles are drawn here, then their pane's rows copied over (a peeking row is cut at the pane's edge)
REDIM SHARED NEWIMG_LT_NAME(0 TO 0) AS STRING ' shown name (SYSTEMS: NAME=, USER: the preset's name)
REDIM SHARED NEWIMG_LT_FILE(0 TO 0) AS STRING ' its .nip
REDIM SHARED NEWIMG_LT_NOTE(0 TO 0) AS STRING ' NOTE= (the hint)
REDIM SHARED NEWIMG_LT_W(0 TO 0) AS INTEGER   ' its size, for the lit tile and the hint
REDIM SHARED NEWIMG_LT_H(0 TO 0) AS INTEGER
REDIM SHARED NEWIMG_LT_ICON(0 TO 0) AS LONG    ' its ICON= image (0 = none)
REDIM SHARED NEWIMG_LT_ICONF(0 TO 0) AS STRING ' ... and that name (Theme Edit)
REDIM SHARED NEWIMG_LT_SIZETXT(0 TO 0) AS STRING  ' TILE= (the text under a picture: 80 X 25 cells), "" = its W X H
REDIM SHARED NEWIMG_LT_SHORT(0 TO 0) AS STRING    ' SHORT= (the caption over a picture, one line - Rick 2026-12-07), "" = NAME
DIM SHARED NEWIMG_LT_ICONS AS INTEGER          ' TRUE: some tile has an icon - the taller tiles

' The size tiles: the first four are squares drawn growing, the rest a 3 x 3 grid
DIM SHARED NEWIMG_TILE_W(1 TO NEWIMG_TILE_COUNT) AS INTEGER
DIM SHARED NEWIMG_TILE_H(1 TO NEWIMG_TILE_COUNT) AS INTEGER

' Layout (dialog px), round 5 (Rick 2026-12-05: "try to fit in one screen"):
' left the tiles pane; right three option columns (NEW-IMAGE-OPTS's control
' table lays them out); along the bottom the PRESET bar, the hint and OK. The
' dialog is NEWIMG_DW x NEWIMG_DH: as wide as its widest row needs and as tall
' as its tallest column (NEWIMG_fit_size; R4-31), within the window - past it
' the columns scroll.
CONST NEWIMG_H = 404       ' the least height
CONST NEWIMG_SB_LANE = 14  ' right of the last column: the columns' scroll bar + the margin
CONST NEWIMG_LX = 6
CONST NEWIMG_LY = 22
CONST NEWIMG_LW = 262
CONST NEWIMG_COL_X0 = 274  ' the first option column
CONST NEWIMG_COL_W = 204  ' a column's least width (NEWIMG_CW: this time's)
CONST NEWIMG_COL_GAP = 6
CONST NEWIMG_COL_FLDX = 72 ' a row's controls, from the column's left edge (its label at 14)
CONST NEWIMG_ROW_H = 15
CONST NEWIMG_BAR_H = 26    ' the PRESET bar along the bottom
CONST NEWIMG_LIST_RH = 13  ' an open list's row (odd: the capitals in the middle)
DIM SHARED NEWIMG_DH AS INTEGER ' the dialog's height this time (NEWIMG_H, less in a short window)
DIM SHARED NEWIMG_DW AS INTEGER ' ... its width (the columns + NEWIMG_SB_LANE)
DIM SHARED NEWIMG_CW AS INTEGER ' ... a column's width (each as wide as the widest row needs)
NEWIMG_CW = NEWIMG_COL_W: NEWIMG_DW = NEWIMG_COL_X0 + 3 * NEWIMG_COL_W + 2 * NEWIMG_COL_GAP + NEWIMG_SB_LANE: NEWIMG_DH = NEWIMG_H
DIM SHARED NEWIMG_HINT_X AS INTEGER ' the hint line's left edge in the PRESET bar
DIM SHARED NEWIMG_HINT_R AS INTEGER ' ... and its right (the SHOW ON STARTUP box is past it)

' The text fields: 1 WIDTH, 2 HEIGHT, 3 # FRAMES, 4 # LAYERS, 5 GRID WIDTH,
' 6 GRID HEIGHT, 7 OFFSET X, 8 OFFSET Y (numbers), 9 the PRESET name, 10 the
' shared one an option's number box is typed in (moved over the box clicked;
' NIC_EDIT says which)
CONST NEWIMG_F_W = 1
CONST NEWIMG_F_H = 2
CONST NEWIMG_F_FRAMES = 3
CONST NEWIMG_F_LAYERS = 4
CONST NEWIMG_F_GW = 5
CONST NEWIMG_F_GH = 6
CONST NEWIMG_F_OX = 7
CONST NEWIMG_F_OY = 8
CONST NEWIMG_F_NAME = 9
CONST NEWIMG_F_OPT = 10
CONST NEWIMG_F_COUNT = 10
DIM SHARED NEWIMG_FX(1 TO NEWIMG_F_COUNT) AS INTEGER
DIM SHARED NEWIMG_FY(1 TO NEWIMG_F_COUNT) AS INTEGER
DIM SHARED NEWIMG_FW(1 TO NEWIMG_F_COUNT) AS INTEGER
DIM SHARED NEWIMG_TI(1 TO NEWIMG_F_COUNT) AS INTEGER ' TEXT_INPUT ids (0 = none)

' The last dialog's state, for the QA dump (DOCK_DUMP lines NEWIMG / NEWIMGP)
DIM SHARED NEWIMG_LAST AS NEWIMG_SPEC
DIM SHARED NEWIMG_LAST_RESULT AS INTEGER ' 1 = OK, 0 = cancelled, -1 = never opened
DIM SHARED NEWIMG_OPEN AS INTEGER        ' the dialog is up
DIM SHARED NEWIMG_PRESET_NAME AS STRING  ' the PRESET field (live while open)
DIM SHARED NEWIMG_SRC_FILE AS STRING     ' the SYSTEMS / QB tile loaded ("" = none): SAVE can write over it (R4-98)
DIM SHARED NEWIMG_SRC_NAME AS STRING     ' ... the PRESET name it gave (another name = a USER preset)
DIM SHARED NEWIMG_SRC_SPEC AS NEWIMG_SPEC ' ... the spec as it loaded (a canvas key its file lacks is written only when changed)
CONST NEWIMG_CANVAS_KEYS = 15            ' NEWIMG_canvas_key$: the canvas keys of a .nip file
' A colour of the picture (the layer BG, FG / PAINT_BG, the text outline / shadow) is picked
' from the chosen palette's chips (R4-99, Rick 2026-12-09); MORE... is the full picker
DIM SHARED NEWIMG_CHIP_KEY AS STRING     ' the colour being picked: "BG" (the layer) or an option's key
DIM SHARED NEWIMG_CHIP_ANCHOR AS STRING  ' the control the chips opened from (an NIC name)
DIM SHARED NEWIMG_CHIP_WANT AS INTEGER   ' NEWIMG_opt_click asks the dialog loop to open them
DIM SHARED NEWIMG_CHIP_N AS INTEGER
DIM SHARED NEWIMG_CHIP_PAL AS STRING     ' the palette's name (shown beside MORE...)
REDIM SHARED NEWIMG_CHIP_C(0) AS _UNSIGNED LONG
CONST NEWIMG_CHIP_SZ = 10                ' a chip, dialog px
CONST NEWIMG_CHIP_FOOT = 17              ' the MORE... row under the chips
DIM SHARED NEWIMG_SHARE_LAST AS STRING   ' the folder EXPORT... / IMPORT... used last (this session)

NEWIMG_LAST_RESULT = -1
NEWIMG_tiles_init
