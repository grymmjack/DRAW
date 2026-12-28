''
' DRAW - OUTPUT/EXPORT-LAYERS.BI
' =============================================================================
' Export Layers (File > EXPORT LAYERS...): every layer as its own file, named
' after the layer - plus, as chosen, magnified copies, a sprite sheet, data
' files (JSON / CSV / BAS) and a QB64 program that puts the picture back
' together. The engine (EXPLX_) takes an EXPL_SPEC and writes files; the dialog
' (GUI/EXPORT-LAYERS, EXPL_) only fills the spec. Plan: PLANS/EXPORT-LAYERS.md.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

TYPE EXPL_SPEC
    which      AS INTEGER        ' EXPL_WHICH_*: all layers / visible ones / ones renamed from "Layer N"
    trim       AS INTEGER        ' TRUE: each file = the layer's opaque box (POS_X / POS_Y = where it sat); FALSE: the whole canvas
    skipEmpty  AS INTEGER        ' TRUE: a layer with no opaque pixel writes nothing
    renderBlend AS INTEGER       ' TRUE: each layer as seen - its opacity (and its groups') and blend mode applied against what's below it; FALSE: its raw pixels
    fileType   AS INTEGER        ' EXPL_FT_*
    other      AS STRING * 8     ' EXPL_FT_OTHER: the extension (no dot): bmp jpg tga hdr ico qoi
    srcOn      AS INTEGER        ' TRUE: also a QB64 program (.bas) that rebuilds the picture
    srcMode    AS INTEGER        ' EXPL_SRC_*: how that program holds the images
    nameMode   AS INTEGER        ' EXPL_NAME_*: the layer's own name, or the template nameTpl
    nameTpl    AS STRING * 260   ' file name template (no extension): @DOC_NAME@ @GROUP@ @LAYER@ @WIDTH@ @HEIGHT@ @POS_X@ @POS_Y@ @MAG_PERC@ @INDEX@
    mag50      AS INTEGER        ' magnifications to write (any number): 50 %
    mag100     AS INTEGER        ' 100 % (as is)
    mag200     AS INTEGER
    mag300     AS INTEGER
    magCustOn  AS INTEGER        ' TRUE: also magCust %
    magCust    AS INTEGER        ' 25-1000
    sheet      AS INTEGER        ' EXPL_SHEET_*: OFF = separate files; else one sheet per magnification instead
    pow2       AS INTEGER        ' TRUE: the sheet's width and height round up to a power of 2
    jsonOn     AS INTEGER        ' TRUE: @DOC_NAME@.json (TexturePacker "hash" layout)
    basDataOn  AS INTEGER        ' TRUE: @DOC_NAME@-data.bas (DATA lines + a reader)
    basUdtOn   AS INTEGER        ' TRUE: @DOC_NAME@-sprites.bas (a TYPE, the rects, a draw SUB)
    csvOn      AS INTEGER        ' TRUE: @DOC_NAME@.csv, one line per file from csvTpl
    csvTpl     AS STRING * 260   ' CSV line template (the name vars + @FILE@ @SHEET_X@ @SHEET_Y@)
    dest       AS STRING * 1024  ' the folder to write into; @GROUP@ in it = each layer's group (EXPLX_dest_rest$)
    groupDirs  AS INTEGER        ' TRUE: a layer in a group goes in a folder named after it (nested groups nest)
END TYPE

CONST EXPL_WHICH_ALL = 0
CONST EXPL_WHICH_VISIBLE = 1
CONST EXPL_WHICH_NAMED = 2

CONST EXPL_FT_PNG = 0
CONST EXPL_FT_GIF = 1
CONST EXPL_FT_DRAW = 2
CONST EXPL_FT_OTHER = 3
CONST EXPL_OTHER_LIST = "bmp jpg tga hdr ico qoi ppm pgm pbm pam" ' OTHER's choices, in order

CONST EXPL_SRC_EMBED = 0   ' $EMBED + _EMBEDDED$ - one .bas, the images built in
CONST EXPL_SRC_DATA = 1    ' the pixels in DATA lines (run-length) - no image files needed
CONST EXPL_SRC_SIDECAR = 2 ' _LOADIMAGE the exported files from beside the .bas

CONST EXPL_NAME_LAYER = 0
CONST EXPL_NAME_CUSTOM = 1

CONST EXPL_SHEET_OFF = 0
CONST EXPL_SHEET_H = 1
CONST EXPL_SHEET_V = 2
CONST EXPL_SHEET_PACKED = 3

CONST EXPL_DIRNAME = "EXPORT-LAYERS-PRESETS" ' <data>/EXPORT-LAYERS-PRESETS/*.elp
CONST EXPL_EXT = ".elp"
CONST EXPL_LAST_NAME = ".last"               ' the last export's spec (opens next time)
CONST EXPL_RECENT_FILE = ".recent"           ' the last 9 destinations, one a line
CONST EXPL_RECENT_MAX = 9
CONST EXPL_DEFAULT_CSV = "@LAYER@,@FILE@,@POS_X@,@POS_Y@,@WIDTH@,@HEIGHT@"
CONST EXPL_DEFAULT_TPL = "@DOC_NAME@-@LAYER@"
CONST EXPL_MAX_ITEMS = 1024                  ' files one export can describe (layers x magnifications)

' One file the export writes (or one sheet rect): EXPLX_plan fills these
TYPE EXPL_ITEM
    layer      AS INTEGER        ' LAYERS() slot
    nm         AS STRING * 260   ' the layer's name as shown
    grp        AS STRING * 260   ' the nearest group's name ("" = top level)
    grpPath    AS STRING * 520   ' every group above it, outermost first, joined by "/" (folder-safe)
    bx         AS INTEGER        ' its box on the canvas (100 %)
    by         AS INTEGER
    bw         AS INTEGER
    bh         AS INTEGER
    mag        AS INTEGER        ' magnification %
    keyStr     AS STRING * 520   ' its name (no extension; with the group folders when they're on), unique in its magnification - the data files' frame name
    file       AS STRING * 1024  ' the file it writes (full path), "" in a sheet
    rel        AS STRING * 520   ' that file relative to the destination (forward slashes)
    sx         AS INTEGER        ' its place in the sheet (scaled px)
    sy         AS INTEGER
    blank      AS INTEGER        ' TRUE: the layer has no pixels
    idx        AS INTEGER        ' 1-based index among the layers exported (bottom first)
END TYPE

DIM SHARED EXPL_ITEMS(1 TO EXPL_MAX_ITEMS) AS EXPL_ITEM
DIM SHARED EXPL_SKIP AS STRING               ' files left out of this export: LF + path under the destination + LF ... ("" = none)
DIM SHARED EXPL_N AS INTEGER                 ' items planned
DIM SHARED EXPL_NO_GROUP AS INTEGER          ' layers left out: @GROUP@ in the destination, and they are in no group
DIM SHARED EXPL_LAST AS EXPL_SPEC            ' the spec of the last dialog / export (the dialog opens on it)
DIM SHARED EXPL_REPORT AS STRING             ' what the last export wrote (status flash / CLI line)
DIM SHARED EXPL_WRITTEN AS INTEGER           ' files the last export wrote
DIM SHARED EXPL_SHEET_FILE(1 TO 6) AS STRING ' the sheet written per magnification (EXPLX_mags order)
DIM SHARED EXPL_SHEET_W(1 TO 6) AS INTEGER
DIM SHARED EXPL_SHEET_H(1 TO 6) AS INTEGER
DIM SHARED EXPL_SEEN(1 TO MAX_LAYERS) AS LONG ' each layer as seen, while one plan / export runs (EXPLX_seen_clear frees them)
