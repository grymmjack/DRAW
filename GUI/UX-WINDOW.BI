$INCLUDEONCE
' =============================================================================
' GUI/UX-WINDOW.BI - what every modal window made of one UX form shares (UXW_)
' EDIT SAUCE, CUSTOMIZE CONTROLS, KITS, AI ... are a form in a DIALOG_CTX. The owner:
'   UXW_open ctx, html, w, h, "TITLE"    ' the form is the current one after it (0 = it did not load)
'   DO
'       UXW_input ctx                    ' mouse + keys into the form
'       DO WHILE UX_poll%: ...: LOOP     ' its events; ctx.done / ctx.result as in any dialog
'       UXW_show ctx                     ' drawn
'   LOOP UNTIL ctx.done
'   ... UX_get$ ...: UXW_close ctx
' Keys: Enter = a click on #OK (when it is not disabled), in a <textarea> a new line there and
' Ctrl+Enter is OK; Esc closes an open list, else is CANCEL; Tab selects the next field's text.
' status= hints show in the element that shows {HINT} (UXW_foot$).
' No POINTER_hide_for_dialog before it: DIALOG_init hides the pointer itself, and that one waits 150 ms (for OS dialogs).
' =============================================================================

TYPE UXW_OBJ
    frm    AS LONG    ' the form (UX_), 0 = no window is up
    was    AS LONG    ' the form that was current before
    title  AS STRING
    th     AS INTEGER ' the title bar's height, the form's size (dialog px)
    fw     AS INTEGER
    fh     AS INTEGER
    held   AS INTEGER ' mouse buttons held from inside the form
    grab   AS INTEGER ' TRUE: the owner reads the keys itself (a key being picked)
    escq   AS INTEGER ' TRUE: Esc is not CANCEL, it sets esc for that frame and the owner decides
    esc    AS INTEGER
    tabq   AS INTEGER ' TRUE: Tab with no field being typed in sets tab for that frame, the owner's
    tab    AS INTEGER
    key    AS LONG    ' a key the form had no use for, in the frame it came (0 = none)
    from   AS STRING  ' the field Enter was pressed in, "" = none
    scale  AS INTEGER ' set before UXW_open: the window's own scale (0 = the dialogs')
    ok     AS INTEGER ' TRUE in the frame Enter / #OK said OK (the owner checks, then closes)
END TYPE
DIM SHARED UXW AS UXW_OBJ
