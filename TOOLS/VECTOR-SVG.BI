''
' DRAW - TOOLS/VECTOR-SVG.BI
' =============================================================================
' SVG in and out of vector layers (VSV_; PLANS/VECTOR-LAYERS.md, SVG files + source):
'   an .svg opened as a document (DRW_load), saved from the visible vector layers (File >
'   EXPORT SVG..., --export x.svg), COPY AS SVG, SVG text pasted on a layer that is no vector
'   layer (a new one), EDIT SVG SOURCE in Settings > CODE's editor - kept in step both ways
'   while the file is there - and the SVG the QB64 SOURCE CODE panel lists on a vector layer
'   (GUI/CODE-VIEW).
'   PDF and EPS of the whole document (VSV_print%): vector layers as shapes, the rest pictures.
'   EXPORT QB64 PROJECT's part (OUTPUT/FILE-QB64): a vector layer as a SUB - its SVG in strings
'   for _LOADIMAGE, Pixel-Perfect as LINE statements - or a PNG (VSV_qb64_mode%).
' QA: vector-svg.sh, vector-pdf.sh, vector-qb64.sh.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST VSV_ACT_EXPORT = 3597 ' File > EXPORT SVG...
CONST VSV_ACT_COPY = 3598   ' COPY AS SVG
CONST VSV_ACT_EDIT = 3599   ' EDIT SVG SOURCE
CONST VSV_ACT_DRAW = 3600   ' KEEP DRAW DATA IN SVG FILES (CFG.VECTOR_SVG_DRAW)
CONST VSV_ACT_PDF = 3601    ' File > EXPORT PDF... (TOOLS/VECTOR-PDF writes it)
CONST VSV_ACT_EPS = 3602    ' File > EXPORT EPS...
DIM SHARED VSV_QB_SRC(1 TO CLAY_MAX) AS STRING ' the text (+ anti-aliasing) VSV_QB_MODE is of, by code layer
DIM SHARED VSV_QB_MODE(1 TO CLAY_MAX) AS INTEGER
CONST VSV_LAYER_END = "<!--layer-->" ' ends a layer's group in a file with DRAW's data
CONST VSV_MAX = 8           ' sources open in the editor at a time
CONST VSV_POLL = 0.5        ' seconds between looks at their files

DIM SHARED VSV_ERR AS STRING, VSV_INFO AS STRING ' what the last file action did / why not
DIM SHARED VSV_N AS INTEGER ' the sources open: the layer (historyId), its file, the file's stamp and the layer's text when they were last the same
DIM SHARED VSV_LID(1 TO VSV_MAX) AS LONG, VSV_FILE(1 TO VSV_MAX) AS STRING, VSV_STAMP(1 TO VSV_MAX) AS _INTEGER64, VSV_VALS(1 TO VSV_MAX) AS STRING
