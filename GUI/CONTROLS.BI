''
' DRAW - GUI/CONTROLS.BI
' =============================================================================
' CUSTOMIZE CONTROLS: state of the window (GUI/CONTROLS.BM). It reads and edits
' the live input registry (INPUT_BINDS) through CFG/BINDINGS; BINDINGS_HOLD keeps
' DRAW.bindings as it is until OK.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE
OPTION _EXPLICIT
OPTION _EXPLICITARRAY
'$DYNAMIC

' Menu / command action id for opening the dialog. 2360 — verified free across all
' *.BI/*.BM (gotcha #17: 2300 collided with ANS_ACT_EXPORT in OUTPUT/FILE-ANS.BI).
CONST ACTION_CUSTOMIZE_CONTROLS = 2360

CONST CTLW_W = 760, CTLW_H = 440 ' the window (dialog px; less on a small one)
CONST CTLW_BYKEY = -1            ' CTLW.grab: BY KEY waits for a key

TYPE CTLW_OBJ
    find    AS STRING
    findKey AS LONG    ' BY KEY: only what has this key (0 = by text)
    findMods AS INTEGER
    cat     AS INTEGER ' the category picked, 0 = all
    only    AS INTEGER ' ONLY CHANGED
    grab    AS INTEGER ' the bind that waits for its key (CTLW_BYKEY, 0 = none)
    btns    AS LONG    ' mouse buttons down since it waits (bit b)
    skip    AS INTEGER ' the press that was the answer is no click
    clash   AS INTEGER ' the bind whose new key is taken, 0 = none
    other   AS INTEGER ' ... by this one
    newKey  AS LONG
    newMods AS INTEGER
    nameAt  AS INTEGER ' the name clicked last, when (a double-click)
    nameT   AS DOUBLE
    shown   AS INTEGER ' rows shown, all, changed
    total   AS INTEGER
    nch     AS INTEGER
    rev     AS LONG    ' + 1 each time the rows are made
    qa      AS STRING
END TYPE
DIM SHARED CTLW AS CTLW_OBJ
