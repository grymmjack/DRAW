''
' DRAW - GUI/TEXTMODE-SAUCE.BI
' =============================================================================
' EDIT SAUCE: a TEXTMODE layer's SAUCE record in a Settings-styled dialog
' (TEXTMODE-SAUCE.BM, TMSD_). Its controls are the Export Layers dialog's
' (EXPL_reg / EXPL_at% / EXPL_check% / EXPL_group% / EXPL_button): one modal
' dialog at a time shares them.
' =============================================================================
$INCLUDEONCE

CONST TMSD_W = 600            ' dialog width
CONST TMSD_F_TITLE = 1        ' text fields
CONST TMSD_F_AUTHOR = 2
CONST TMSD_F_GROUP = 3
CONST TMSD_F_DATE = 4
CONST TMSD_F_FONT = 5
CONST TMSD_F_COMMENT1 = 6     ' the comment lines shown (more are kept, not shown)
CONST TMSD_C_SHOWN = 5
CONST TMSD_F_COUNT = 10

DIM SHARED TMSD_IS_OPEN AS INTEGER     ' TRUE while it is up
DIM SHARED TMSD_LAST_RESULT AS INTEGER ' 1 = the last one was OK'd (QA)
DIM SHARED TMSD_H AS INTEGER           ' its height (from the layout)
DIM SHARED TMSD_TI(1 TO TMSD_F_COUNT) AS INTEGER ' TEXT_INPUT ids
DIM SHARED TMSD_FX(1 TO TMSD_F_COUNT) AS INTEGER ' their boxes (dialog px)
DIM SHARED TMSD_FY(1 TO TMSD_F_COUNT) AS INTEGER
DIM SHARED TMSD_FW(1 TO TMSD_F_COUNT) AS INTEGER
