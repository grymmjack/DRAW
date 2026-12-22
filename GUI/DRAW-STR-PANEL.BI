''
' DRAW - GUI/DRAW-STR-PANEL.BI
' =============================================================================
' The DRAW STRING panel (PLANS/DRAW-STRING.md phase 2): the current DRAW STRING
' layer's string in a code editor (GUI/STR-EDIT), a dock panel (DP_DRAWSTR, View >
' Panels > DRAW STRING, CFG.DRAW_STRING_PANEL) under the canvas by default, shown while
' a DRAW STRING layer is current.
'   the editor   the layer's SRC: coloured by token group (DSTR_lex -> TOOLS/STR-LANG),
'                the checker's error underlined; every edit draws the layer again at
'                once, one undo step per burst of typing (a pause, Esc, a click away)
'   help         the token under the pointer (else at the caret): what it does, on the
'                line under the editor, and its row lit on the reference card beside it
'                (the card when the panel is wide enough); the checker's error instead
'                when there is one; the byte count (DRAW golf)
'   keys         while the editor has the keyboard DRAW's hotkeys wait (DSP_key% from
'                the main loop, DSP_typing%); Ctrl+Z / Y end the burst and undo / redo
'   step         (phase 3) the transport row over the help line watches the string draw:
'                |< < > IN OUT >| PLAY STOP, the speed (- / +, steps a second, cfg
'                DRAW_STRING_STEP_SPEED), the playhead (click / drag). The first h steps
'                draw solid over the rest ghosted (DSTRX_STEP_ID / _H, TOOLS/DRAW-STR-RUN),
'                a turtle on the canvas at the pen (DSTRX_turtle); > runs an X substring
'                whole (over), IN goes into it, OUT to its end; the step lit in the editor.
'                Keys while the editor has the keyboard: F10 next, Shift+F10 back, F11 in,
'                Shift+F11 out, F5 play / pause, Shift+F5 stop. No undo step; it ends with
'                another layer, the panel hidden, a save, a new document.
'   QA           the dock dump's DSP / DSPE / DSPT lines (DSP_dump$)
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST DSP_ACT_PANEL = 2952 ' View > Panels > DRAW STRING (beside NEW DRAW STRING LAYER 2951; checked free 2026-12-21)
CONST DSP_MIN_W = 160      ' narrowest (its units)
CONST DSP_CARD_W = 200     ' the reference card's width
CONST DSP_CARD_MIN = 400   ' the panel's width from which the card shows
CONST DSP_RH = 10          ' a card row's height
CONST DSP_PAUSE = 1.5      ' seconds without typing that end a burst (one undo step)
CONST DSP_NB = 10          ' the transport row's buttons: 1 |<  2 <  3 >  4 IN  5 OUT  6 >|  7 PLAY  8 STOP  9 -  10 +
CONST DSP_B_START = 1, DSP_B_BACK = 2, DSP_B_NEXT = 3, DSP_B_IN = 4, DSP_B_OUT = 5
CONST DSP_B_END = 6, DSP_B_PLAY = 7, DSP_B_STOP = 8, DSP_B_SLOWER = 9, DSP_B_FASTER = 10

TYPE DSP_OBJ
    x        AS INTEGER ' the rect it was given (its units)
    y        AS INTEGER
    w        AS INTEGER
    h        AS INTEGER
    visible  AS INTEGER
    layerId  AS LONG    ' the DRAW STRING layer it shows (historyId)
    src      AS STRING  ' the string it showed / wrote last: a change from elsewhere (undo, LAYER PROPERTIES) is shown
    edits    AS LONG    ' the editor's edits taken
    before   AS STRING  ' CLAY_state$ before the typing in progress ("" = none): DSP_commit records it
    beforeId AS LONG
    beforeSrc AS STRING ' the string when the typing began (the same at its end: no undo step)
    lastEdit AS DOUBLE  ' TIMER of the last edit
    err      AS STRING  ' the checker's message for the string ("" = it draws)
    errAt    AS LONG    ' ... where (1-based, 0 = no place)
    gotPress AS INTEGER ' the mouse pipeline gave it this frame's left press (DSP_click%)
    held     AS INTEGER ' a press in the editor is selecting
    phase    AS INTEGER ' the caret's blink phase drawn
    cx       AS INTEGER ' the card's rect (cw = 0: none)
    cy       AS INTEGER
    cw       AS INTEGER
    ch       AS INTEGER
    sy       AS INTEGER ' the help line's top
    ty       AS INTEGER ' the transport row's top
    kx       AS INTEGER ' the playhead's track (x, w; kw = 0: no room)
    kw       AS INTEGER
    hot      AS INTEGER ' the transport button under the pointer (0 = none; -1 = the track)
    playing  AS INTEGER ' the step-through plays
    playT    AS DOUBLE  ' TIMER of its last step
    scrub    AS INTEGER ' a press on the track is dragging the playhead
    stepHelp AS STRING  ' the help line while stepping (DSP_step_mark)
    vals     AS STRING  ' the layer's values when last checked: a variable changed elsewhere checks again
END TYPE
DIM SHARED DSP AS DSP_OBJ
DIM SHARED DSP_ED AS SED_OBJ
DIM SHARED DSP_BX(1 TO DSP_NB) AS INTEGER, DSP_BW(1 TO DSP_NB) AS INTEGER ' the transport buttons (x, w; on row ty)
