''
' DRAW - GUI/EXPORT-LAYERS.BI
' =============================================================================
' File > EXPORT LAYERS... (EXPL_): the dialog that fills an EXPL_SPEC for the
' engine (OUTPUT/EXPORT-LAYERS, EXPLX_): the options at the left, the files it
' will write at the right (untick one to leave it out of this export).
' Included after OUTPUT/EXPORT-LAYERS.BI (it uses EXPL_SPEC).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST EXPL_ACT_OPEN = 2780     ' File > EXPORT LAYERS... (2780-2789 are Export Layers')
CONST EXPL_W = 760             ' the window (dialog px)
CONST EXPL_WIN_H = 474
CONST EXPL_X0 = 14             ' left / right margin
CONST EXPL_ROW = 22            ' row pitch (Settings' SW_ROW_H)
CONST EXPL_BOX = 18            ' a box's height (Settings' SW_SPINNER_H): it covers EXPL_BOX + 1 rows
CONST EXPL_HEAD = 14           ' a section header's height
CONST EXPL_VROW = 16           ' the template VARS row's pitch
CONST EXPL_GAP = 4             ' between sections
CONST EXPL_PAD = 10            ' a button's text: empty columns either side of the letters
CONST EXPL_LROW = 15           ' an open list's row pitch
CONST EXPL_MAXC = 192          ' controls a frame registers (CONVERT TO's ~125)

CONST EXPL_VARS = "@DOC_NAME@ @GROUP@ @LAYER@ @WIDTH@ @HEIGHT@ @POS_X@ @POS_Y@ @MAG_PERC@ @INDEX@"
CONST EXPL_FLAGS = " TRIM SKIP_EMPTY RENDER_BLEND SOURCE MAG_50 MAG_100 MAG_200 MAG_300 MAG_CUSTOM SHEET_POW2 JSON BAS_DATA BAS_UDT CSV GROUP_FOLDERS " ' the .elp keys that are on / off
CONST EXPL_CSV_VARS = "@FILE@ @SHEET_X@ @SHEET_Y@"
CONST EXPL_NOT_DOCS = "TYPE <> 'DRAW' OR SHEET <> 'OFF'" ' form expression: the files are not whole .draw documents

DIM SHARED EXPL_IS_OPEN AS INTEGER             ' TRUE while the dialog is up
DIM SHARED EXPL_LAST_RESULT AS INTEGER      ' 1 = the last dialog exported, 0 = cancelled (QA)
DIM SHARED EXPL_PRESET_NAME AS STRING       ' the name in the PRESET field
DIM SHARED EXPL_DIRTY AS INTEGER             ' the list of files is due
DIM SHARED EXPL_FN AS INTEGER                ' files listed, how many are written, their paths under the destination, sizes
DIM SHARED EXPL_ON AS INTEGER
REDIM SHARED EXPL_FILE(0 TO 0) AS STRING
REDIM SHARED EXPL_FSIZE(0 TO 0) AS STRING

' The controls drawn this frame (hit tests next frame, the QA dump)
DIM SHARED EXPL_CN AS INTEGER
DIM SHARED EXPL_CNM(1 TO EXPL_MAXC) AS STRING
DIM SHARED EXPL_CX(1 TO EXPL_MAXC) AS INTEGER
DIM SHARED EXPL_CY(1 TO EXPL_MAXC) AS INTEGER
DIM SHARED EXPL_CW(1 TO EXPL_MAXC) AS INTEGER
DIM SHARED EXPL_CH(1 TO EXPL_MAXC) AS INTEGER
DIM SHARED EXPL_CDIS(1 TO EXPL_MAXC) AS INTEGER
