''
' DRAW - GUI/TEXTMODE-FKEYS.BI
' =============================================================================
' FKEYS (the Text bar's [FKEYS...], action TM_ACT_FKEYS): the twelve F-key
' character sets in a Settings-styled dialog (TEXTMODE-FKEYS.BM, TMFK_), as
' Icy Draw's "F-Key Character Set": < SET n / 12 >, the set's F1-F12, the
' characters to put on them, RESET. Its controls are the Export Layers dialog's
' (EXPL_reg / EXPL_at% / EXPL_button): one modal dialog at a time shares them.
' =============================================================================
$INCLUDEONCE

CONST TMFK_W = 620          ' dialog width
CONST TMFK_GCOLS = 32       ' the character grid: 32 x 8
CONST TMFK_GROWS = 8

DIM SHARED TMFK_IS_OPEN AS INTEGER     ' TRUE while it is up
DIM SHARED TMFK_LAST_RESULT AS INTEGER ' 1 = the last one was OK'd (QA)
DIM SHARED TMFK_H AS INTEGER           ' its height (from the layout)
DIM SHARED TMFK_SET AS INTEGER         ' the set shown (0-11)
DIM SHARED TMFK_SEL AS INTEGER         ' the key picked (1-12)
DIM SHARED TMFK_WORK(0 TO 11, 1 TO 12) AS INTEGER ' the sets being edited
DIM SHARED TMFK_GX AS INTEGER          ' the grid's box (dialog px) and a cell's size
DIM SHARED TMFK_GY AS INTEGER
DIM SHARED TMFK_CW AS INTEGER
DIM SHARED TMFK_CH AS INTEGER
