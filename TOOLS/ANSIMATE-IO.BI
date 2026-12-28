''
' DRAW - TOOLS/ANSIMATE-IO.BI
' =============================================================================
' ANIM > EXPORT > ANSIMATION... (ANIM_ACT_EXPORT_ANSI, PLANS/ANSIMATION.md part
' 2): the document's frames - each one the visible TEXTMODE layers stacked
' (part 1's composite) inside that frame's cell - handed to the encoder
' (TOOLS/ANSIMATE, pure) and written as .ans (+ SAUCE), .cast or .bas. The
' dialog: GUI/ANSIMATION (ANSMD_).
' =============================================================================
$INCLUDEONCE

DIM SHARED ANSMX_NOTE AS STRING  ' which layers the frames are made of (TM_EXPORT_NOTE)
DIM SHARED ANSMX_INFO AS STRING  ' the last export's summary (status line, log)

' ANIM > IMPORT ANSIMATION... (ANSMI_ACT_IMPORT): an animated .ans read as a
' new document of TEXTMODE frames - the stream cut by the decoder
' (ANSM_decode%: at its pauses, or every tick at a baud), a sheet of frames on
' one TEXTMODE layer, the X-sheet holds from the timing. Dialog: GUI/ANSIMATION
' (ANSID_).
CONST ANSMI_ACT_IMPORT = 2910
CONST ANSMI_SHEET_MAX = 4096 ' the sheet's width / height in px (as File > New Animation)
TYPE ANSMI_OBJ
    path    AS STRING
    content AS STRING  ' the stream, SAUCE cut off
    ice     AS INTEGER ' SAUCE iCE (no SAUCE: on)
    cellH   AS INTEGER ' 16, or 8 for an 8x8 SAUCE font
    sCols   AS INTEGER ' SAUCE's width / height (0 = none)
    sRows   AS INTEGER
    hasPads AS INTEGER ' the stream has ESC[s / ESC[u (pauses to cut at)
    ' the last decode
    fc      AS INTEGER ' frame size in characters
    fr      AS INTEGER
    n       AS LONG    ' frames
    cap     AS LONG    ' frames a sheet holds
    secs    AS DOUBLE  ' play time
    joined  AS INTEGER ' more pauses than frames fit: the shortest were joined
END TYPE
DIM SHARED ANSMI AS ANSMI_OBJ
DIM SHARED ANSMI_COLORS AS STRING ' the next sheet of ready cells: its colours (ANSMI_colors_of)

' ANIM > TRANSITION TO FRAMES (TEXTMODE)... (TRFX_ACT, PLANS/QB-HERITAGE.md stage 4):
' the current TEXTMODE layer is a window, the visible TEXTMODE layers under it on
' its grid the screen; the window opening (and / or closing) over it - EXPLODE,
' WIPE, DISSOLVE, SLIDE, FADE (TOOLS/TEXTMODE-FX) - as a new document of frames.
' Dialog: GUI/ANSIMATION (TRFD_). The choice lasts the session.
CONST TRFX_ACT = 2950
DIM SHARED TRFX_STYLE AS STRING ' EXPLODE / WIPE / DISSOLVE / SLIDE / FADE
DIM SHARED TRFX_DIR AS STRING   ' its direction (TMFX_dir_name$)
DIM SHARED TRFX_STEPS AS INTEGER
DIM SHARED TRFX_WAY AS STRING   ' OPEN / CLOSE / BOTH (open, hold, close)
DIM SHARED TRFX_FPS AS INTEGER
DIM SHARED TRFX_HOLD AS INTEGER ' ticks the screen alone and the open window hold
DIM SHARED TRFX_NOTE AS STRING  ' what the frames are made of (the dialog's summary)
DIM SHARED ANSMI_ONE_PAGE AS INTEGER ' TRUE: ANSMI_offer% does not ask, one page (REVERT)
DIM SHARED ANSMI_OPENED AS INTEGER ' the document is an ansimation's frames (ANSMI_offer%)
