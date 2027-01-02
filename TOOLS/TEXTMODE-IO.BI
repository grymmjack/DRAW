''
' DRAW - TOOLS/TEXTMODE-IO.BI
' =============================================================================
' TEXTMODE layers in and out of files (PLANS/TEXTMODE-ART.md "Files"):
'   import - .ans .asc .nfo .diz .bin .xb .xbin .tnd, parsed by the ANSI
'            importer (ANS_parse_raw% -> ANS_CELLS), laid into a new TEXTMODE
'            layer (editable cells, not pixels) with the file's whole SAUCE
'            record kept on the layer (TM_SAUCE: TITLE, AUTHOR, GROUP, DATE,
'            DATATYPE, FILETYPE, TINFO1-4, TFLAGS, FONT, COMMENTS + COMMENT1..n)
'   export - .ans (16 colours, iCE as blink = bright BG), .asc (plain text),
'            .bin (Binary Text: character + attribute pairs), each with the
'            layer's SAUCE (TM_sauce_build$: its fields, the grid's size, iCE /
'            8 or 9 px / aspect flags, the font)
'   PETSCII - .seq in (printed as a C=64 prints it: colour codes, RVS, CR,
'            cursor keys, CLR / HOME, character set) and out (no SAUCE); and a
'            QB64 .bas that redraws any TEXTMODE grid (palette, used glyphs,
'            cells as DATA)
' =============================================================================
$INCLUDEONCE

' The last export's layer note (TM_export_file%): "" = the one layer, else
' "3 TEXTMODE LAYERS AS SEEN" (+ "; 2 OTHER LAYERS LEFT OUT") - for the status line
DIM SHARED TM_EXPORT_NOTE AS STRING
DIM SHARED TM_IO_BLINK AS INTEGER ' TM_io_cell's cell blinks
DIM SHARED TM_IO_ICE AS INTEGER ' the file's blink bit is a bright background (TM_io_begin)
DIM SHARED TM_EXPORT_NLAYERS AS INTEGER ' (how many TEXTMODE layers it wrote; QA)

CONST TM_CANVAS_MAX_PX = 16384 ' the tallest / widest canvas a TEXTMODE grid sizes it to
CONST TM_SEQ_COLS = 40, TM_SEQ_BG = 6, TM_SEQ_FG = 14 ' a .seq's C=64 screen: 40 columns, light blue on blue
