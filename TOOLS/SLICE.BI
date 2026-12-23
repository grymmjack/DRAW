$INCLUDEONCE
' =============================================================================
' TOOLS/SLICE.BI - slices (SLC_; PLANS/VECTOR-LAYERS.md, Toolbox): named boxes of the canvas,
' each exported as its own picture. The Slice tool (TOOL_SLICE, any layer): drag on empty canvas
' makes one, a click picks one (Shift: more), a drag moves, its handles resize; Delete, arrows,
' double-click = rename, right-click = the menu. TOOLS > SLICES makes them from the frames, the
' grid or the selection. File > EXPORT SLICES..., --export-slices DIR: <name>.png (...) of all that is
' visible, in its own format (SLC_FORMATS) and at its own scale. Edges land on whole pixels, on the grid while it snaps.
' FOLDERS: a slice's FOLDER (SLC_FD) is made under the export folder; "{group}" in it = the layer
' group it shows (SLC_group$), so {group}/IMAGES sorts one sheet into a folder a group. The document
' keeps its own export folder too (SLC_DIR, written relative to the .draw): EXPORT then asks nothing.
' DIVIDE cuts the selected slices into columns / rows / a grid, by a number or by a size (SLC_divide).
' They belong to the document: the .draw's "drSl" chunk, undo HISTORY_KIND_SLICES.
' Their numbers: the SLICES panel (GUI/SLICE-PROPS).
' QA: SLICE / SLICEB dump lines, slice-tool.sh, slice-props.sh.
' =============================================================================

CONST SLC_MAX = 1024
CONST SLC_FORMATS = "PNG JPG GIF BMP TGA QOI"
CONST SLC_MAG_MAX = 16
CONST SLC_ACT_FIRST = 3700
CONST SLC_ACT_TOOL = 3700
CONST SLC_ACT_FRAMES = 3701 ' a slice for every frame
CONST SLC_ACT_GRID = 3702 '   ... cell of the grid
CONST SLC_ACT_SEL = 3703 '    ... round the selection
CONST SLC_ACT_RENAME = 3704
CONST SLC_ACT_DELETE = 3705
CONST SLC_ACT_CLEAR = 3706
CONST SLC_ACT_EXPORT = 3707
CONST SLC_ACT_EXPORT_SEL = 3708
CONST SLC_ACT_ALL = 3709 '    select them all
CONST SLC_ACT_DIR = 3710 '    the document's export folder
CONST SLC_ACT_DIR_NONE = 3711
CONST SLC_ACT_COLS = 3712 '   divide
CONST SLC_ACT_ROWS = 3713
CONST SLC_ACT_CELLS = 3714
CONST SLC_ACT_BY_GROUP = 3715
CONST SLC_ACT_LAST = 3719

CONST SLC_DO_NONE = 0
CONST SLC_DO_NEW = 1
CONST SLC_DO_MOVE = 2
CONST SLC_DO_SIZE = 3
CONST SLC_DO_DONE = 4

TYPE SLC_ITEM
    x   AS LONG
    y   AS LONG
    w   AS LONG
    h   AS LONG
    sel AS INTEGER
    fmt AS INTEGER ' its file: which of SLC_FORMATS
    mag AS INTEGER ' ... and how many times its size
END TYPE

TYPE SLC_OBJ
    mode   AS INTEGER
    px     AS LONG    ' the press, on an edge
    py     AS LONG
    fx     AS DOUBLE  ' ... exactly
    fy     AS DOUBLE
    hx     AS INTEGER ' the sides dragged: -1 left / top, 1 right / bottom, 0 none
    hy     AS INTEGER
    k      AS LONG    ' the slice pressed
    hov    AS LONG
    moved  AS INTEGER
    lastT  AS DOUBLE
    lastK  AS LONG
    rbtn   AS INTEGER
    menuOn AS INTEGER
END TYPE

DIM SHARED SLC AS SLC_OBJ
DIM SHARED SLC_N AS LONG
DIM SHARED SLC_I(1 TO SLC_MAX) AS SLC_ITEM
DIM SHARED SLC_W(1 TO SLC_MAX) AS SLC_ITEM ' as they were at the press
DIM SHARED SLC_NM(1 TO SLC_MAX) AS STRING
DIM SHARED SLC_FD(1 TO SLC_MAX) AS STRING ' its folder under the export folder
DIM SHARED SLC_DIR AS STRING ' the document's export folder ("" = ask)
DIM SHARED SLC_BEFORE AS STRING
DIM SHARED SLC_MENU_NEXT AS INTEGER
