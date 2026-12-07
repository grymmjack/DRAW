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
' =============================================================================
$INCLUDEONCE

CONST TM_CANVAS_MAX_PX = 16384 ' the tallest / widest canvas a TEXTMODE grid sizes it to
