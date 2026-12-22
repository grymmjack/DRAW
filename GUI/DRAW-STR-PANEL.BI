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
'   strokes      (phase 3) a click on a stroke on the canvas (a paint tool - it cannot paint
'                this layer) selects its command in the editor (DSP_canvas_press); the
'                command under the pointer, else the selection, else the caret's, has
'                its strokes outlined on the canvas (DSP_outline_render, theme STRED_STROKE)
'   record       (phase 4) RECORD (the REC button) on: a stroke on the canvas with a painting
'                tool is added to the string - a B move to it, then its corners as U D L R
'                E F G H (a run merged) or M+x,y (TOOLS/DRAW-STR DSTR_rec_encode$); Shift
'                snaps each part to the 8 directions; live, one undo step per stroke
'   end points   (phase 4) a press on a stroke's end point (a literal U D L R E F G H or M at
'                the string's level) drags it: the command's number is written again as
'                it goes (a length along its direction / M's x,y / M+'s offsets turned back
'                through TA and S), the layer draws live, one undo step at the release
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
CONST DSP_ACT_REC = 2953   ' the panel's RECORD toggle (checked free 2026-12-22)
CONST DSP_ACT_LABELS = 2959 ' the panel's LABELS toggle: each command's text on the canvas by its stroke
CONST DSP_LBL_MAX = 512     ' labels drawn at most (the rest would only cover each other)
CONST DSP_NB = 12          ' the transport row's buttons: 1 |<  2 <  3 >  4 IN  5 OUT  6 >|  7 PLAY  8 STOP  9 -  10 +  11 REC  12 LABELS
CONST DSP_B_START = 1, DSP_B_BACK = 2, DSP_B_NEXT = 3, DSP_B_IN = 4, DSP_B_OUT = 5
CONST DSP_B_END = 6, DSP_B_PLAY = 7, DSP_B_STOP = 8, DSP_B_SLOWER = 9, DSP_B_FASTER = 10, DSP_B_REC = 11, DSP_B_LABELS = 12
CONST DSP_REC_MAX = 4000   ' points one recorded stroke keeps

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
    fix      AS LONG    ' a VARPTR$ missing its = (DSTR_FIX): F8 / a click on the help line writes it (DSP_fix)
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
    pick     AS LONG    ' the step a click on the canvas picked last (0 = none; QA)
    olA      AS LONG    ' the source range whose strokes are outlined on the canvas (0 = none)
    olB      AS LONG
    drag     AS LONG    ' the step whose end point is being dragged (0 = none)
    dragBefore AS STRING ' the layer's state when the drag began (one undo step at its end)
    dragOX   AS SINGLE  ' the end point minus the pointer at the press (no jump)
    dragOY   AS SINGLE
    dragN    AS LONG    ' changes the drag made (0 at its end: no undo step)
    rec      AS INTEGER ' RECORD on: a stroke on the canvas (a painting tool) is added to the string
    recOn    AS INTEGER ' a stroke is being recorded (the button held)
    recBase  AS STRING  ' the string before the stroke (+ a space)
    recLead  AS STRING  ' what goes before the stroke: TA0 S4 when needed, the B move to it
    recBefore AS STRING ' the layer's state before the stroke (its undo step)
    labels   AS INTEGER ' LABELS on: each drawing command's text on the canvas, by its stroke (for screenshots, tutorials)
    lblN     AS INTEGER ' labels drawn last time (the QA dump)
    lblFirst AS STRING  ' ... the first one's text, its screen rect (the QA dump)
END TYPE
DIM SHARED DSP AS DSP_OBJ
DIM SHARED DSP_ED AS SED_OBJ
DIM SHARED DSP_TE(1 TO 2, 1 TO 4) AS LONG ' Theme Edit: the strokes' (1) / first label's (2) box x y w h on the canvas (w 0 = none) - DSP_theme_seen
DIM SHARED DSP_RX(1 TO DSP_REC_MAX) AS LONG, DSP_RY(1 TO DSP_REC_MAX) AS LONG, DSP_RN AS LONG ' the stroke being recorded (canvas px)
DIM SHARED DSP_BX(1 TO DSP_NB) AS INTEGER, DSP_BW(1 TO DSP_NB) AS INTEGER ' the transport buttons (x, w; on row ty)
