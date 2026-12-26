$INCLUDEONCE
' =============================================================================
' GUI/BOX-WINDOW.BI - the small shared boxes as UX windows (BOXW_)
' A question, a message, a value or a name, a longer text. Callers use the wrappers in
' GUI/GJ-DIALOG-SCALE: DRAW_message_box_ex%, DRAW_alert, DRAW_error, DRAW_confirm%, DRAW_ask$,
' DRAW_input_box$, DRAW_input_box_multiline$, DRAW_delete%, DRAW_unsaved_ok%.
' Button words: "SAVE|!DON'T SAVE|CANCEL" - the first is green, "!" makes one red (it throws
' something away), the others are gray. Enter is the first, Esc the last, a button's first
' letter presses it (Y / N press the first / second when no button starts with them).
' Before the first frame (a config question while DRAW starts) the library's box is used.
' =============================================================================

CONST BOXW_MAX = 4 ' buttons, COPY THE TEXT with them

TYPE BOXW_OBJ
    busy AS INTEGER ' a box is being opened (a box from inside that frame is the library's)
    okText AS STRING ' the next value box's OK says this ("RENAME"); gone when it closes
    qa   AS STRING  ' what the QA dump said last
END TYPE
DIM SHARED BOXW AS BOXW_OBJ
