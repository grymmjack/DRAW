''
' DRAW - TOOLS/TM-USED.BI
' =============================================================================
' USED: the characters and colors a TEXTMODE layer uses (Rick 2026-12-25; mockup
' https://claude.ai/artifact/NNfAG6SJR9EaFsfBkCLwYE). Here the counting and the text / CSV list;
' the panel's section, its light on the canvas, SELECT and REPLACE are in TOOLS/TM-USED-RUN.
'   CHARACTERS  a row a character: 0 - 255, a UNICODE layer's 256 * page + n. A cell that shows none
'               (space, 0, 255, empty, a shadow) is BLANK, code 32. A wide one counts once.
'   COLORS      FG = cells with ink of that color, BG = cells with it behind; not a clear BG
'   PAIRS       FG on BG, cells with ink
' Cells count as they show (TM_look_cell$: PETSCII's one screen color, ECM).
' =============================================================================
$INCLUDEONCE

CONST TXU_CHARS = 0, TXU_COLORS = 1, TXU_PAIRS = 2
CONST TXU_F_NAMES = 8 ' TXU_file$'s parts: 1 characters, 2 colors, 4 pairs, 8 names

TYPE TXU_ROW
    k AS LONG ' character code / palette index / FG * 257 + BG + 1 (BG -1: clear)
    n AS LONG ' cells
    f AS LONG ' COLORS: as text, behind
    b AS LONG
END TYPE
DIM SHARED TXU_R(1 TO 1) AS TXU_ROW  ' the rows of TXU_list
DIM SHARED TXU_N AS LONG
DIM SHARED TXU_CC(0 TO 8191) AS LONG ' TXU_count's sums
DIM SHARED TXU_CF(0 TO 255) AS LONG, TXU_CB(0 TO 255) AS LONG
DIM SHARED TXU_CP(0 TO 65791) AS LONG
DIM SHARED TXU_CELLS AS LONG, TXU_INK AS LONG, TXU_NCH AS LONG, TXU_NCO AS LONG ' cells, those with ink; characters, colors
DIM SHARED TXU_NAMES AS STRING ' ASSETS/FONTS/UNIFONT/unicode-names.txt
