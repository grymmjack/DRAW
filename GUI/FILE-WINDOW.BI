$INCLUDEONCE
' =============================================================================
' GUI/FILE-WINDOW.BI - OPEN, SAVE and CHOOSE A FOLDER as a UX window (FLW_)
' Callers use the wrappers in GUI/GJ-DIALOG-SCALE: DRAW_open_file$, DRAW_open_files%,
' DRAW_save_file$, DRAW_choose_folder$. The bars, the types, the name and the
' buttons are a UX form; the places, the files and the preview are drawn here, their pictures at
' window px over the dialog, so they stay sharp. What reads folders, thumbnails and previews is
' QB64_GJ_LIB/FILE_DIALOG (FD_), used as it is: FD_entries / FD_filtered hold the folder,
' FD_STATE where the panes are, FD_CFG the view, the sorting, hidden files, the preview.
' Files are moved, copied and thrown in the trash by native/file_ops.h.
' QA: <dump>.flw (FLW_dump), helpers QA/file-window-lib.sh.
' =============================================================================

DECLARE LIBRARY "../native/file_ops"
    FUNCTION gj_fo_trash% (p AS STRING)
    FUNCTION gj_fo_copy% (a AS STRING, b AS STRING)
    FUNCTION gj_fo_move% (a AS STRING, b AS STRING)
    FUNCTION gj_fo_mkdir% (p AS STRING)
    FUNCTION gj_fo_remove% (p AS STRING)
END DECLARE

CONST FLW_OPEN = 0
CONST FLW_SAVE = 1
CONST FLW_FOLDER = 2
CONST FLW_PANEL = 3     ' the BROWSER panel (GUI/BROWSER-FORM): the same panes in a panel that stays

CONST FLW_PL_MAX = 96     ' places + their headings
CONST FLW_TY_MAX = 64     ' SHOW / SAVE AS buttons
CONST FLW_HIST = 32       ' folders BACK remembers
CONST FLW_RECENT_MAX = 4  ' RECENT FOLDERS
CONST FLW_IZ_MAX = 5     ' icons up to 5 times as big (60 px)
CONST FLW_ROW = 15        ' a row's height, the header's
CONST FLW_SB = 7          ' a scrollbar's width
CONST FLW_MIN_W = 440     ' the window, in its own px
CONST FLW_MIN_H = 280

CONST FLW_H_LIST = 1      ' what a held button drags
CONST FLW_H_PLACES = 2
CONST FLW_H_LEFT = 3
CONST FLW_H_RIGHT = 4
CONST FLW_H_SIZE = 5
CONST FLW_H_SEEK = 6
CONST FLW_H_STACK = 7     ' (the panel in a side column: the line over the preview)

TYPE FLW_OBJ
    isOpen  AS INTEGER
    mode    AS INTEGER ' FLW_OPEN ...
    multi   AS INTEGER ' TRUE: several files may be opened
    fresh   AS STRING  ' OPEN with a NAME too: what a new name makes ("A NEW PROGRAM"), "" = files that are there only
    cur     AS STRING  ' the folder it shows
    result  AS STRING
    count   AS LONG    ' files taken (FD_multiResults)
    ok      AS INTEGER ' 0 = the button waits, 1 = go, 2 = go, over a file that is there
    say     AS STRING  ' the line over the buttons
    note    AS STRING  ' ... said once, till the next click or key
    full    AS STRING  ' the file SAVE writes, "" = no name yet
    ty      AS INTEGER ' the type (SAVE) / filter (OPEN) in use
    tyN     AS INTEGER
    find    AS STRING
    nm      AS STRING  ' NAME as read last
    typing  AS INTEGER ' TRUE: a path is being typed
    backN   AS INTEGER
    fwdN    AS INTEGER
    plN     AS INTEGER
    plTop   AS LONG    ' the places' scroll, its most, the one under the pointer
    plMax   AS LONG
    plHover AS INTEGER
    lineAt  AS INTEGER ' the line between two panes under the pointer, or dragged (FLW_H_LEFT / _RIGHT / _STACK), lit
    fnt     AS LONG
    fs      AS SINGLE  ' window px a dialog px
    dirty   AS INTEGER ' TRUE: draw the panes again
    held    AS INTEGER ' FLW_H_*
    gx      AS INTEGER ' where the drag began, what it changes then
    gy      AS INTEGER
    g0      AS LONG
    g1      AS LONG
    old2    AS INTEGER
    old4    AS INTEGER
    old5    AS INTEGER
    pics    AS INTEGER ' TRUE: the overlay has a picture
    ovl     AS LONG    ' the pictures, window px; the three panes, dialog px
    plImg   AS LONG
    liImg   AS LONG
    pvImg   AS LONG
    curW    AS STRING  ' the pointer's shape
    info    AS STRING  ' what the file is made of ("5 LAYERS|8 FRAMES")
    infoOf  AS STRING
    crH     AS STRING  ' the HTML last put in the bars
    tyH     AS STRING
    soH     AS STRING
    focus   AS STRING  ' a field that gets the keyboard once it is there
    sig     AS STRING  ' what the line was worked out from
    selN    AS LONG    ' how many are selected
    other   AS LONG    ' files of this folder the type shown leaves out
    qa      AS STRING
    ox      AS INTEGER ' the overlay's left, dialog px (its top is the panes')
    ' ----- the panel only -----
    hitRow  AS LONG    ' the row pressed this frame, -1 = none
    later   AS LONG    ' 1 + a row pressed while several were selected: it alone is, once the button is up
    menuRow AS LONG    ' the right-click menu waits: its row (-1 = the folder) ...
    menuIn  AS INTEGER ' ... and how many frames till it comes (the row shows as selected first)
END TYPE

TYPE FLW_PLACE_OBJ
    label AS STRING
    path  AS STRING
    icon  AS INTEGER ' FD_ICON_*
    head  AS INTEGER ' TRUE: a heading
    own   AS INTEGER ' TRUE: the user's folder, its name as it is written
END TYPE

DIM SHARED FLW AS FLW_OBJ
DIM SHARED FLW_PL(1 TO FLW_PL_MAX) AS FLW_PLACE_OBJ
DIM SHARED FLW_TY_LB(1 TO FLW_TY_MAX) AS STRING ' a button's words, its endings (".png|.gif", "" = every file)
DIM SHARED FLW_TY_EXT(1 TO FLW_TY_MAX) AS STRING
DIM SHARED FLW_BACK(1 TO FLW_HIST) AS STRING, FLW_FWD(1 TO FLW_HIST) AS STRING
DIM SHARED FLW_CR(0 TO 99) AS STRING     ' the path's parts: where a click on each goes
DIM SHARED FLW_ORD(0) AS STRING          ' what each file is sorted by
DIM SHARED FLW_FRESH AS STRING           ' the next OPEN takes a new name (FLW.fresh); its answer may be a file that is not there yet
DIM SHARED FLW_ANSWER AS STRING          ' the first file taken (the panel has FLW again by the time it is read)
DIM SHARED FLW_RECENT(1 TO FLW_RECENT_MAX) AS STRING ' cfg RECENT_FOLDER_<n>
