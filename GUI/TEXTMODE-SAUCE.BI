''
' DRAW - GUI/TEXTMODE-SAUCE.BI
' =============================================================================
' EDIT SAUCE: a TEXTMODE layer's SAUCE record in a window (TEXTMODE-SAUCE.BM,
' TMSD_): one UX form (GUI/UX-WINDOW). The comments are one text box, cut into
' the record's lines of 64; at the right the record as a viewer shows it. A
' wrong date or more than 255 lines says so, and OK waits.
' =============================================================================
$INCLUDEONCE

CONST TMSD_W = 600                     ' width TMSD_header draws its line for (GUI/ANSIMATION)
CONST TMSD_FORM_W = 640, TMSD_FORM_H = 400

DIM SHARED TMSD_IS_OPEN AS INTEGER     ' TRUE while it is up
DIM SHARED TMSD_LAST_RESULT AS INTEGER ' 1 = the last one was OK'd (QA)
DIM SHARED TMSD_AUTO AS STRING         ' the font AUTO stands for
