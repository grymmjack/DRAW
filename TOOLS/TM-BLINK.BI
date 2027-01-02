''
' DRAW - TOOLS/TM-BLINK.BI
' =============================================================================
' Blinking text on the canvas (TOOLS/TM-BLINK.BM). What blinks: TOOLS/TEXTMODE.BI, TM_BLINK_A.
' A layer's own pixels never change: while the characters are away, the renderer gets another
' picture of it (TMBL_pic&, asked by LL_own_src&), and so does the GIF writer.
'
$INCLUDEONCE

CONST TMBL_MS = 267 ' each phase, as VGA blinks (16 of its 70 frames there, 16 away, is 229; most terminals 250-300)
CONST TMBL_CS = 27  ' the same in a GIF's 1/100 s

TYPE TMBL_OBJ
    away AS INTEGER ' this moment the blinking characters are away
    draw AS INTEGER ' RENDER_layers runs, with them away: LL_own_src& gives the other picture
    flat AS INTEGER ' so does LL_own_flat& (the GIF writer's second frame)
END TYPE
DIM SHARED TMBL AS TMBL_OBJ
DIM SHARED TMBL_IMG(1 TO TM_POOL) AS LONG ' the slot's layer without them
DIM SHARED TMBL_IGEN(1 TO TM_POOL) AS LONG ' made at this TM_GEN
DIM SHARED TMBL_HAS(1 TO TM_POOL) AS INTEGER ' some of its cells blink
DIM SHARED TMBL_HGEN(1 TO TM_POOL) AS LONG ' looked at this TM_GEN
