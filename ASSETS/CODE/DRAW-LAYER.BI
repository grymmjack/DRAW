$INCLUDEONCE
'' DRAW-LAYER.BI - every value DRAW hands a code layer, read from the environment.
''
'' DRAW runs a code layer's program with DRAW_<NAME> environment variables set
'' (and "@OUTPUT@" @DO_CW@ @DO_CH@ on the command line by default). Copy this file
'' beside your .DRAW.BAS and '$INCLUDE:'DRAW-LAYER.BI' at the top, then use DRAW_<NAME>:
''
''     _SAVEIMAGE DRAW_OUTPUT, myImage&, "PNG"
''
'' Generated list - matches Settings > CODE > VARS. Outside DRAW every value is
'' empty / 0, so DRAW_OUTPUT falls back to OUTPUT.PNG and the canvas to 320 x 200.
''
'' The program's own inputs ('$UX:INPUT lines, the LAYER PROPERTIES panel) come as
'' DRAW_<NAME> too: DRAW-LAYER.BM reads them (DRAW_IN$ / DRAW_NUM#, with a default).
''
'' Keyframed inputs (a diamond in LAYER PROPERTIES, the document has frames): DRAW runs
'' the program once per frame - DRAW_FRAME = 1, 2 ..., DRAW_DO_CW x DRAW_DO_CH the frame's
'' size, every input its value at that frame. Draw DRAW_DO_CW x DRAW_DO_CH as always.

DIM SHARED DRAW_OUTPUT    AS STRING         ' Path of the PNG this program must write (read by DRAW's cache)
DIM SHARED DRAW_FRAME     AS INTEGER        ' Frame drawn (0 = the whole canvas; 1.. = one frame, DO_CW x DO_CH its cell)
DIM SHARED DRAW_FRAMES    AS INTEGER        ' Frames in the document (1 = not animated)
DIM SHARED DRAW_S_FQPN    AS STRING         ' Fully qualified path name of the .DRAW.BAS file
DIM SHARED DRAW_S_PN      AS STRING         ' Path only to the .DRAW.BAS file
DIM SHARED DRAW_S_FN      AS STRING         ' Filename only of the .DRAW.BAS file
DIM SHARED DRAW_D_FQPN    AS STRING         ' Fully qualified path name of the DRAW binary
DIM SHARED DRAW_D_PN      AS STRING         ' Path only to the installed DRAW directory
DIM SHARED DRAW_D_FN      AS STRING         ' Filename of the installed DRAW binary
DIM SHARED DRAW_DO_CW     AS LONG           ' Canvas width of the DRAW document
DIM SHARED DRAW_DO_CH     AS LONG           ' Canvas height of the DRAW document
DIM SHARED DRAW_DO_LGN    AS STRING         ' Name of the code layer's parent group (empty = none)
DIM SHARED DRAW_DO_NUMLAY AS LONG           ' Number of layers in the document
DIM SHARED DRAW_DO_C_G    AS _UNSIGNED LONG ' RGBA colour of the grid
DIM SHARED DRAW_DO_C_PG   AS _UNSIGNED LONG ' RGBA colour of the pixel grid
DIM SHARED DRAW_DO_C_CG   AS _UNSIGNED LONG ' RGBA colour of the character grid
DIM SHARED DRAW_DO_C_T1   AS _UNSIGNED LONG ' RGBA colour of transparency checker 1
DIM SHARED DRAW_DO_C_T2   AS _UNSIGNED LONG ' RGBA colour of transparency checker 2
DIM SHARED DRAW_DO_C_APR  AS _UNSIGNED LONG ' RGBA colour of the apron / border
DIM SHARED DRAW_DO_FG     AS _UNSIGNED LONG ' RGBA foreground (paint) colour
DIM SHARED DRAW_DO_BG     AS _UNSIGNED LONG ' RGBA background colour
DIM SHARED DRAW_DO_AA     AS _BYTE ' the AA button: draw with soft edges
DIM SHARED DRAW_DO_HAS_TM AS INTEGER        ' Document has any TEXTMODE layer (0 / 1)
DIM SHARED DRAW_DO_HAS_RI AS INTEGER        ' Reference image showing (0 / 1)
DIM SHARED DRAW_DO_ZOOM   AS SINGLE         ' Zoom level of the canvas
DIM SHARED DRAW_DO_OP_OVR AS SINGLE         ' Overridden opacity for grids and checkers (0.0 - 1.0)
DIM SHARED DRAW_DO_RI_O   AS SINGLE         ' Reference image opacity (0.0 - 1.0)
DIM SHARED DRAW_DO_RI_X   AS SINGLE         ' Reference image X position
DIM SHARED DRAW_DO_RI_Y   AS SINGLE         ' Reference image Y position
DIM SHARED DRAW_DO_RI_S   AS SINGLE         ' Reference image scale
DIM SHARED DRAW_DO_RI_IMG AS STRING         ' Reference image file (fully qualified)
DIM SHARED DRAW_DO_GRD    AS INTEGER        ' Grid on (0 / 1)
DIM SHARED DRAW_DO_GRD_W  AS LONG           ' Grid cell width
DIM SHARED DRAW_DO_GRD_H  AS LONG           ' Grid cell height
DIM SHARED DRAW_DO_GRD_O  AS SINGLE         ' Grid opacity (0.0 - 1.0)
DIM SHARED DRAW_DO_GRD_P  AS INTEGER        ' Pixel grid on (0 / 1)
DIM SHARED DRAW_DO_GRD_C  AS INTEGER        ' Character grid on (0 / 1)
DIM SHARED DRAW_DL_NAME   AS STRING         ' Code layer name
DIM SHARED DRAW_DL_INGRP  AS INTEGER        ' Code layer is inside a group (0 / 1)
DIM SHARED DRAW_DL_VIS    AS INTEGER        ' Code layer visible (0 / 1)
DIM SHARED DRAW_DL_ALOCK  AS INTEGER        ' Code layer alpha lock (0 / 1)
DIM SHARED DRAW_DL_BMODE  AS INTEGER        ' Blend mode (0 = NORMAL)
DIM SHARED DRAW_DL_OPAC   AS SINGLE         ' Code layer opacity (0.0 - 1.0)
DIM SHARED DRAW_DL_ZINDEX AS LONG           ' Code layer z-index (1 = bottom)
DIM SHARED DRAW_DL_XPOS   AS SINGLE         ' Code layer X position (always 0)
DIM SHARED DRAW_DL_YPOS   AS SINGLE         ' Code layer Y position (always 0)
DIM SHARED DRAW_DL_IMG_A  AS STRING         ' Cache image file (alpha)
DIM SHARED DRAW_DL_IMG_P  AS STRING         ' Cache image file (pixels)
DIM SHARED DRAW_DL_CACHED AS INTEGER        ' Code layer has a cache (0 / 1)
DIM SHARED DRAW_DL_CTIME  AS _UNSIGNED LONG ' UNIX time the cache was made
DIM SHARED DRAW_INPUT     AS STRING         ' An effect's picture to work on (PNG, DO_CW x DO_CH; empty for a code layer)
DIM SHARED DRAW_PREVIEW   AS INTEGER        ' An effect's preview run (0 / 1: INPUT may be a crop)

DRAW_OUTPUT    = ENVIRON$("DRAW_OUTPUT")
DRAW_FRAME     = VAL(ENVIRON$("DRAW_FRAME"))
DRAW_FRAMES    = VAL(ENVIRON$("DRAW_FRAMES"))
DRAW_S_FQPN    = ENVIRON$("DRAW_S_FQPN")
DRAW_S_PN      = ENVIRON$("DRAW_S_PN")
DRAW_S_FN      = ENVIRON$("DRAW_S_FN")
DRAW_D_FQPN    = ENVIRON$("DRAW_D_FQPN")
DRAW_D_PN      = ENVIRON$("DRAW_D_PN")
DRAW_D_FN      = ENVIRON$("DRAW_D_FN")
DRAW_DO_CW     = VAL(ENVIRON$("DRAW_DO_CW"))
DRAW_DO_CH     = VAL(ENVIRON$("DRAW_DO_CH"))
DRAW_DO_LGN    = ENVIRON$("DRAW_DO_LGN")
DRAW_DO_NUMLAY = VAL(ENVIRON$("DRAW_DO_NUMLAY"))
DRAW_DO_C_G    = VAL(ENVIRON$("DRAW_DO_C_G"))
DRAW_DO_C_PG   = VAL(ENVIRON$("DRAW_DO_C_PG"))
DRAW_DO_C_CG   = VAL(ENVIRON$("DRAW_DO_C_CG"))
DRAW_DO_C_T1   = VAL(ENVIRON$("DRAW_DO_C_T1"))
DRAW_DO_C_T2   = VAL(ENVIRON$("DRAW_DO_C_T2"))
DRAW_DO_C_APR  = VAL(ENVIRON$("DRAW_DO_C_APR"))
DRAW_DO_FG     = VAL(ENVIRON$("DRAW_DO_FG"))
DRAW_DO_BG     = VAL(ENVIRON$("DRAW_DO_BG"))
DRAW_DO_AA     = VAL(ENVIRON$("DRAW_DO_AA"))
DRAW_DO_HAS_TM = VAL(ENVIRON$("DRAW_DO_HAS_TM"))
DRAW_DO_HAS_RI = VAL(ENVIRON$("DRAW_DO_HAS_RI"))
DRAW_DO_ZOOM   = VAL(ENVIRON$("DRAW_DO_ZOOM"))
DRAW_DO_OP_OVR = VAL(ENVIRON$("DRAW_DO_OP_OVR"))
DRAW_DO_RI_O   = VAL(ENVIRON$("DRAW_DO_RI_O"))
DRAW_DO_RI_X   = VAL(ENVIRON$("DRAW_DO_RI_X"))
DRAW_DO_RI_Y   = VAL(ENVIRON$("DRAW_DO_RI_Y"))
DRAW_DO_RI_S   = VAL(ENVIRON$("DRAW_DO_RI_S"))
DRAW_DO_RI_IMG = ENVIRON$("DRAW_DO_RI_IMG")
DRAW_DO_GRD    = VAL(ENVIRON$("DRAW_DO_GRD"))
DRAW_DO_GRD_W  = VAL(ENVIRON$("DRAW_DO_GRD_W"))
DRAW_DO_GRD_H  = VAL(ENVIRON$("DRAW_DO_GRD_H"))
DRAW_DO_GRD_O  = VAL(ENVIRON$("DRAW_DO_GRD_O"))
DRAW_DO_GRD_P  = VAL(ENVIRON$("DRAW_DO_GRD_P"))
DRAW_DO_GRD_C  = VAL(ENVIRON$("DRAW_DO_GRD_C"))
DRAW_DL_NAME   = ENVIRON$("DRAW_DL_NAME")
DRAW_DL_INGRP  = VAL(ENVIRON$("DRAW_DL_INGRP"))
DRAW_DL_VIS    = VAL(ENVIRON$("DRAW_DL_VIS"))
DRAW_DL_ALOCK  = VAL(ENVIRON$("DRAW_DL_ALOCK"))
DRAW_DL_BMODE  = VAL(ENVIRON$("DRAW_DL_BMODE"))
DRAW_DL_OPAC   = VAL(ENVIRON$("DRAW_DL_OPAC"))
DRAW_DL_ZINDEX = VAL(ENVIRON$("DRAW_DL_ZINDEX"))
DRAW_DL_XPOS   = VAL(ENVIRON$("DRAW_DL_XPOS"))
DRAW_DL_YPOS   = VAL(ENVIRON$("DRAW_DL_YPOS"))
DRAW_DL_IMG_A  = ENVIRON$("DRAW_DL_IMG_A")
DRAW_DL_IMG_P  = ENVIRON$("DRAW_DL_IMG_P")
DRAW_DL_CACHED = VAL(ENVIRON$("DRAW_DL_CACHED"))
DRAW_DL_CTIME  = VAL(ENVIRON$("DRAW_DL_CTIME"))
DRAW_INPUT     = ENVIRON$("DRAW_INPUT")
DRAW_PREVIEW   = VAL(ENVIRON$("DRAW_PREVIEW"))

IF LEN(DRAW_OUTPUT) = 0 THEN DRAW_OUTPUT = COMMAND$(1) ' run by an older DRAW / by hand
IF LEN(DRAW_OUTPUT) = 0 THEN DRAW_OUTPUT = "OUTPUT.PNG"
IF DRAW_DO_CW < 1 THEN DRAW_DO_CW = VAL(COMMAND$(2))
IF DRAW_DO_CH < 1 THEN DRAW_DO_CH = VAL(COMMAND$(3))
IF DRAW_DO_CW < 1 THEN DRAW_DO_CW = 320
IF DRAW_DO_CH < 1 THEN DRAW_DO_CH = 200
IF DRAW_FRAMES < 1 THEN DRAW_FRAMES = 1
