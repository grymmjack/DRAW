''
' DRAW - TOOLS/TM-USED-RUN.BI
' =============================================================================
' USED, the TEXTMODE panel's section (TXP_SEC_USED, GUI/TEXTMODE-PANEL): the list of TOOLS/TM-USED,
' a row's cells lit on the canvas (the rest dark), MAKE IT THE BRUSH / FG, SELECT ITS CELLS,
' REPLACE WITH..., EXPORT LIST... Pointing at a row lights it; a click keeps it lit (TXU.pin).
' Pointing at the art only marks its row: the art never goes dark under the hand that paints it.
' =============================================================================
$INCLUDEONCE

CONST TXU_ACT_SHOW = 3852, TXU_ACT_EXPORT = 3853 ' the section opened, EXPORT LIST...
CONST TXU_ROWS = 10 ' rows the list shows at most

' what its buttons do (TXPO_USED's arg)
CONST TXU_DO_LAYER = 1, TXU_DO_BLOCK = 2, TXU_DO_TAB = 3 ' 3 - 5
CONST TXU_DO_MOST = 6, TXU_DO_CODE = 7, TXU_DO_BRUSH = 8, TXU_DO_SELECT = 9, TXU_DO_REPLACE = 10, TXU_DO_EXPORT = 11

TYPE TXU_OBJ
    s     AS INTEGER ' the slot counted, 0 = none
    c1    AS INTEGER ' ...its cells
    r1    AS INTEGER
    c2    AS INTEGER
    r2    AS INTEGER
    block AS INTEGER ' COUNT IN: MARKED BLOCK (while there is one)
    inBlk AS INTEGER ' ...it is the block that is counted
    tabNo AS INTEGER ' TXU_CHARS ...
    byCode AS INTEGER ' SORT: BY CODE
    pin   AS LONG    ' the row kept lit, pointed at in the list, pointed at on the canvas: its k, -1 = none
    hot   AS LONG
    art   AS LONG
    top   AS LONG    ' the first row shown, 0 = the first there is
    sb    AS INTEGER ' its scroll strip held
    menuX AS INTEGER ' where the last click was (window px: REPLACE WITH's menu)
    menuY AS INTEGER
    sig   AS STRING  ' what was counted besides the cells
    gen   AS LONG    ' counted so many times
    parts AS INTEGER ' EXPORT LIST's ticks (TXU_file$), its CSV
    csv   AS INTEGER
END TYPE
DIM SHARED TXU AS TXU_OBJ
DIM SHARED TXU_WAS AS STRING ' the cells as counted
TXU.pin = -1: TXU.hot = -1: TXU.art = -1: TXU.parts = 15
