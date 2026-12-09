''
' DRAW - GUI/EXPORT-LAYERS.BI
' =============================================================================
' File > EXPORT LAYERS... (EXPL_): the dialog that fills an EXPL_SPEC for the
' engine (OUTPUT/EXPORT-LAYERS, EXPLX_). Laid out as Rick's mock-up in
' PLANS/EXPORT-LAYERS.md: PRESET, LAYERS TO EXPORT, FILE TYPE, SOURCE CODE,
' FILE NAMING, MAGNIFICATION, SPRITE SHEET, DATA FILES, DESTINATION.
' Included after OUTPUT/EXPORT-LAYERS.BI (it uses EXPL_SPEC).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST EXPL_ACT_OPEN = 2780     ' File > EXPORT LAYERS... (2780-2789 are Export Layers')
CONST EXPL_W = 720             ' dialog width
CONST EXPL_X0 = 14             ' left / right margin
CONST EXPL_ROW = 22            ' row pitch (Settings' SW_ROW_H)
CONST EXPL_BOX = 18            ' a box's height (Settings' SW_SPINNER_H): it covers EXPL_BOX + 1 rows
CONST EXPL_HEAD = 14           ' a section header's height
CONST EXPL_VROW = 16           ' the template VARS row's pitch
CONST EXPL_GAP = 4             ' between sections
CONST EXPL_PAD = 10            ' a button's text: empty columns either side of the letters
CONST EXPL_LROW = 15           ' an open list's row pitch
CONST EXPL_MAXC = 192          ' controls a frame registers (CONVERT TO's ~125)

CONST EXPL_F_NAME = 1          ' text fields: the preset's name
CONST EXPL_F_TPL = 2           ' the CUSTOM file name template
CONST EXPL_F_MAG = 3           ' the CUSTOM magnification %
CONST EXPL_F_CSV = 4           ' the CSV line template
CONST EXPL_F_DEST = 5          ' the destination folder
CONST EXPL_F_COUNT = 5

CONST EXPL_LIST_PRESETS = 1    ' the open list: saved presets
CONST EXPL_LIST_OTHER = 2      ' ... OTHER's file types
CONST EXPL_LIST_DEST = 3       ' ... the last 9 destinations

CONST EXPL_VARS = "@DOC_NAME@ @GROUP@ @LAYER@ @WIDTH@ @HEIGHT@ @POS_X@ @POS_Y@ @MAG_PERC@ @INDEX@"
CONST EXPL_CSV_VARS = "@FILE@ @SHEET_X@ @SHEET_Y@"

DIM SHARED EXPL_IS_OPEN AS INTEGER             ' TRUE while the dialog is up
DIM SHARED EXPL_H AS INTEGER                ' its height (from the layout)
DIM SHARED EXPL_LAST_RESULT AS INTEGER      ' 1 = the last dialog exported, 0 = cancelled (QA)
DIM SHARED EXPL_PRESET_NAME AS STRING       ' the name in the PRESET field
DIM SHARED EXPL_TI(1 TO EXPL_F_COUNT) AS INTEGER ' TEXT_INPUT ids
DIM SHARED EXPL_FX(1 TO EXPL_F_COUNT) AS INTEGER ' their boxes (dialog px)
DIM SHARED EXPL_FY(1 TO EXPL_F_COUNT) AS INTEGER
DIM SHARED EXPL_FW(1 TO EXPL_F_COUNT) AS INTEGER

' The controls drawn this frame (hit tests next frame, the QA dump)
DIM SHARED EXPL_CN AS INTEGER
DIM SHARED EXPL_CNM(1 TO EXPL_MAXC) AS STRING
DIM SHARED EXPL_CX(1 TO EXPL_MAXC) AS INTEGER
DIM SHARED EXPL_CY(1 TO EXPL_MAXC) AS INTEGER
DIM SHARED EXPL_CW(1 TO EXPL_MAXC) AS INTEGER
DIM SHARED EXPL_CH(1 TO EXPL_MAXC) AS INTEGER
DIM SHARED EXPL_CDIS(1 TO EXPL_MAXC) AS INTEGER
