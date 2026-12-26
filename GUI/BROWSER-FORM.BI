$INCLUDEONCE
' =============================================================================
' GUI/BROWSER-FORM.BI - what is in the BROWSER panel (BRF_)
' The bars are a UX form, the places, files and preview the file window's own panes
' (GUI/FILE-WINDOW in the mode FLW_PANEL), so both look and work alike. GUI/BROWSER keeps the
' frame: title, moving, sizing, docking, files dragged out of it, what happens to an opened file.
' FLW, FD_STATE and the lists are one set shared with the modal window: BROWSER_suspend_for_modal
' puts the panel's away (BRF_close), BROWSER_resume_after_modal brings them back (BRF_open).
' Everything that calls FLW_* for the panel stands between BRF_in and BRF_out (its form and
' window state are the current ones there).
' QA: <dump>.brf, the same lines as <dump>.flw.
' =============================================================================

CONST BRF_PANES_MIN = 56 ' lower than this and a bar goes

TYPE BRF_OBJ
    frm     AS LONG
    gen     AS LONG    ' the theme it was made with
    fnt     AS LONG
    fntKey  AS STRING
    stack   AS INTEGER ' made with the preview under the places (docked in a side column)
    lay     AS INTEGER ' TRUE: lay it out again (another size, another pane width)
    busy    AS INTEGER ' frames the form is still kept going after the last event
    over    AS INTEGER ' TRUE: the pointer is on it
    wantPl  AS LONG    ' the widths / the height the user gave the panes, 0 = the default
    wantPv  AS LONG
    wantPvH AS LONG
    clickT  AS DOUBLE  ' the last press on a row
    clickN  AS LONG    ' ... in main loop passes (ANIM_LOOP_TICK)
    clickX  AS INTEGER
    clickY  AS INTEGER
    pvbX    AS INTEGER ' the PREVIEW tick box's middle (QA dump BROWSERL)
    pvbY    AS INTEGER
    closeHv AS INTEGER ' TRUE: the pointer is on the close cross
    ' ----- put away while a modal window has the lists -----
    cur     AS STRING
    find    AS STRING
    sel     AS STRING  ' the names, CHR$(1) after each
    scroll  AS LONG
    plTop   AS LONG
    backN   AS INTEGER
    fwdN    AS INTEGER
    ' ----- the state swapped out by BRF_in -----
    keepCur AS LONG
END TYPE

DIM SHARED BRF AS BRF_OBJ
DIM SHARED BRF_W AS UXW_OBJ, BRF_KEEP_W AS UXW_OBJ
DIM SHARED BRF_KEEP_EV AS UX_EVENT_OBJ
DIM SHARED BRF_CTX AS DIALOG_CTX
DIM SHARED BRF_BACK(1 TO FLW_HIST) AS STRING, BRF_FWD(1 TO FLW_HIST) AS STRING
