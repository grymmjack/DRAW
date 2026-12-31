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
' Keys: Enter in a text field takes what is typed and the caret goes (UXW_enter%); Enter with no
' caret anywhere, or in the window's ONLY field (UX_fields& = 1, not a search box: FIND, Q) = a click on #OK; in a <textarea> Enter is a new line. Ctrl+Enter is always OK; Esc closes an open list, else is CANCEL; Tab selects the next field's text.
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
    from   AS STRING  ' the field Enter was pressed in, "" = none (ok is not set with it, but for Ctrl+Enter)
    keysq  AS INTEGER ' TRUE: every key that types something is the owner's while no field has the keyboard
    listq  AS INTEGER ' TRUE: Up / Down / PgUp / PgDn are the owner's (a list), also while a text field has the keyboard
    scale  AS INTEGER ' set before UXW_open: the window's own scale (0 = the dialogs')
    part   AS INTEGER ' set before UXW_open: the part of DRAW it is (THC_P_*), 0 = by its title (THC_window_part%)
    fit    AS INTEGER ' TRUE until it is drawn the first time: then it grows by what does not fit
    over   AS INTEGER ' form px that did not fit even so (then it has a scrollbar)
    ok     AS INTEGER ' TRUE in the frame Enter / #OK said OK (the owner checks, then closes)
END TYPE
DIM SHARED UXW AS UXW_OBJ
DIM SHARED UXW_TALL AS STRING ' QA: UXWT px-it-grew-by px-that-did-not-fit TITLE, a line for each window opened
DIM SHARED UXW_ENTER_DOWN AS INTEGER ' not 0: the Enter that did something is still held, its repeats do nothing (1 = let go in this frame)
DIM SHARED UXW_ENTER_T AS DOUBLE ' after a value box closed: -1, then TIMER at the first frame of the window under it (DIALOG_blit_over). Until 0.25 s later Enter is the tail of a double one, not OK there
DIM SHARED UXW_MORE AS INTEGER ' TRUE round a UXW_enter% call: the window has a second form with fields

''
' A list of rows an owner draws itself, in the element #el of its form: which one is picked, the
' scrolling, its bar. Each frame UXW_list_feed (before the form gets the mouse), after UXW_draw
' UXW_list_back, then the owner's words in the rows UXW_list_y% says.
TYPE UXW_LIST_OBJ
    el   AS STRING
    n    AS LONG    ' rows; the owner sets it (UXW_list_n)
    sel  AS LONG    ' the picked one, 0-based, -1 = none
    top  AS LONG    ' the first one shown
    rowH AS INTEGER ' 0 = UXW_LIST_ROW
    x    AS INTEGER ' its box in dialog px, and how many rows are in it
    y    AS INTEGER
    w    AS INTEGER
    h    AS INTEGER
    rows AS INTEGER
    hov  AS LONG    ' the row under the mouse, -1 = none
    hit  AS LONG    ' the row clicked in this frame, -1 = none
    dbl  AS INTEGER ' TRUE: it was the second click on it
    held AS INTEGER ' the bar is being dragged
    offY AS INTEGER
    last AS LONG    ' the click before, for dbl
    t    AS DOUBLE
END TYPE
''
' A window dragged bigger or smaller by its right / bottom edge or corner: UXW_sizing% each frame
' after DIALOG_poll_mouse, UXW_grip after the form is drawn.
TYPE UXW_SIZE_OBJ
    minW AS INTEGER
    minH AS INTEGER
    drag AS INTEGER ' 1 the right edge, 2 the bottom, 3 the corner; 0 = not held
    gx   AS INTEGER ' how far in from the edge it is held
    gy   AS INTEGER
    cur  AS STRING  ' the pointer's shape now
END TYPE

CONST UXW_LIST_ROW = 13
CONST UXW_LIST_SB = 8 ' its bar
