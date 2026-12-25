''
' DRAW - GUI/TEXTMODE-FKEYS.BI
' =============================================================================
' F-KEY CHARACTER SETS (the Text bar's [FKEYS...], action TM_ACT_FKEYS): the twelve
' sets F1-F12 type, as Icy Draw's "F-Key Character Set" (TEXTMODE-FKEYS.BM, TMFK_).
' =============================================================================
$INCLUDEONCE

CONST TMFK_GCOLS = 32       ' the character grid: 32 x 8
CONST TMFK_GROWS = 8

DIM SHARED TMFK_IS_OPEN AS INTEGER     ' TRUE while it is up
DIM SHARED TMFK_LAST_RESULT AS INTEGER ' 1 = the last one was OK'd (QA)
DIM SHARED TMFK_SET AS INTEGER         ' the set shown (0-11)
DIM SHARED TMFK_SEL AS INTEGER         ' the key picked (1-12)
DIM SHARED TMFK_WORK(0 TO 11, 1 TO 12) AS INTEGER ' the sets being edited
DIM SHARED TMFK_KEPT AS INTEGER       ' the picked key before CODE was typed (back when what was typed is refused)
DIM SHARED TMFK_CW AS INTEGER          ' the size of a cell of the grid (form px)
DIM SHARED TMFK_CH AS INTEGER
