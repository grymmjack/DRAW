$INCLUDEONCE
' =============================================================================
' TOOLS/CODE-LAYER-RUN.BI - code layers, DRAW's side (CLAY_): the layers' data,
' the compile / run job, the refresh schedule, the menus' glue.
' The pure part (directives, validation, ADD TO SOURCE...) is TOOLS/CODE-LAYER
' (CODEL_). Plan + decisions: PLANS/CODE-LAYER.md.
'
' A code layer is LAYER_TYPE_CODE with an entry here keyed by its historyId&
' (like CLIP_INST): a deleted layer's entry stays so an undo brings it back
' whole; a new document clears them all (CLAY_new_document, from AB_new_document).
' =============================================================================

CONST CLAY_MAX = MAX_LAYERS ' (every layer may be one: vector, 3D, RIP ... - was 64 until 2026-12-24)

' A code layer's state (the button's picture)
CONST CLAY_ST_NOCACHE = 0 ' never rendered: layer-code-nocache
CONST CLAY_ST_OK      = 1 ' its picture is the program's: layer-code-refresh
CONST CLAY_ST_ERROR   = 2 ' the last compile / run failed: layer-code-error

' EMBED SOURCE on the layer's own menu
' What makes its pixels (PLANS/DRAW-STRING.md)
CONST CLAY_KIND_PROGRAM = 0 ' a .DRAW.BAS, compiled and run
CONST CLAY_KIND_DRAW    = 1 ' a DRAW STRING: QB64-PE's DRAW in DRAW's own process (TOOLS/DRAW-STR-RUN) - no file, no job, no trust
CONST CLAY_KIND_VECTOR  = 2 ' vector objects: one line of SVG (TOOLS/VECTOR-RUN)
CONST CLAY_KIND_RIP     = 3 ' a RIPscrip recording (TOOLS/RIP-LAYER)
CONST CLAY_KIND_3D = 5 ' a 3D scene (TOOLS/LAYER-3D)
CONST CLAY_KIND_SHADER = 6 ' a fragment shader, a .frag (TOOLS/SHADER)
CONST CLAY_KIND_TELETEXT = 4 ' a teletext page (TOOLS/TELETEXT-LAYER)
CONST CLAY_KIND_IGS = 7 ' Instant Graphics and Sound (TOOLS/IGS-LAYER)

CONST CLAY_EMB_FOLLOW = 0 ' the rules (the file's '$DRAW:EMBED, else Settings)
CONST CLAY_EMB_ON     = 1
CONST CLAY_EMB_OFF    = 2

' Actions (GUI/COMMAND.BM)
CONST CLAY_ACT_NEW       = 2940 ' Layer > NEW CODE LAYER... (pick a .DRAW.BAS)
CONST CLAY_ACT_EDIT      = 2941 ' EDIT SOURCE
CONST CLAY_ACT_REFRESH   = 2942 ' REFRESH CACHE (recompile + run)
CONST CLAY_ACT_EMBED     = 2943 ' [x] EMBED SOURCE
CONST CLAY_ACT_LOG       = 2944 ' SHOW COMPILE LOG
CONST CLAY_ACT_RASTERIZE = 2945 ' RASTERIZE (a plain image layer)
CONST CLAY_ACT_EFFECT    = 2947 ' Effects > CODE EFFECT... (GUI/CODE-EFFECT; 2946 is LAYER PROPERTIES)

TYPE CLAY_OBJ
    layerId   AS LONG          ' the code layer's historyId (0 = entry free)
    state     AS INTEGER       ' CLAY_ST_*
    embedTgl  AS INTEGER       ' CLAY_EMB_*
    srcHash   AS STRING * 32   ' the source last compiled (the binary's cache key)
    ctime     AS _UNSIGNED LONG ' UNIX time the cache (its pixels) was made (0 = never)
    stamp     AS _INTEGER64    ' the source file's gj_file_stamp at the last refresh (AUTO)
    lastRun   AS DOUBLE        ' TIMER-day seconds of the last refresh (EVERY n)
    queued    AS INTEGER       ' waiting for the job runner
    force     AS INTEGER       ' ... and must recompile
    cells     AS INTEGER       ' its pixels were last made frame by frame (each in its cell): a whole-canvas render clears them
    kind      AS INTEGER       ' CLAY_KIND_*
END TYPE
DIM SHARED CLAY(1 TO CLAY_MAX) AS CLAY_OBJ
DIM SHARED CLAY_N AS INTEGER                    ' highest entry in use
DIM SHARED CLAY_PATH(1 TO CLAY_MAX) AS STRING   ' the .DRAW.BAS (absolute)
DIM SHARED CLAY_SRC(1 TO CLAY_MAX) AS STRING    ' its source as last read / loaded from the .draw ("" = not known)
DIM SHARED CLAY_ERR(1 TO CLAY_MAX) AS STRING    ' the last failure's first line
DIM SHARED CLAY_LOG(1 TO CLAY_MAX) AS STRING    ' the last compile's whole output, then the last run's (after CLAY_LOG_RUN_MARK)
DIM SHARED CLAY_VALS(1 TO CLAY_MAX) AS STRING   ' its form's values ('$UX:INPUT, GUI/LAYER-PROPS): NAME=value lines - vars for the program
CONST CLAY_LOG_RUN_MARK = "--- THE PROGRAM'S OUTPUT ---"

' Keyframes (UX-35, PLANS/CODE-LAYER-KEYS.md): a form value can change over the frames.
' Lane i of entry k is CLAY_LN_NAME(k, i) (the value's name, as the form has it) with its
' keys CLAY_LN_KEYS(k, i) in the lanes' 8-byte encoding (TOOLS/CLIP-MATH: CLIP_lk$ - frame
' - 1, value, ease), CLAY_LN_STEP(k, i) the control's step (the value is rounded on it) and
' CLAY_LN_KIND(k, i) a CLAY_LK_*, CLAY_LN_LO / HI its control's min / max. A lane with no keys is gone (CLAY_lane_drop). With a key
' and more than one frame the layer renders once per frame (CLAY_animated%), each frame
' with its own values (CLAY_vals_at$) in its cell; CLAY_VALS keeps the values that do not
' change over time (and, for an animated one, what the form showed last).
CONST CLAY_LN_MAX = 64 ' (a vector layer: six an object, TOOLS/VECTOR-ANIM)
CONST CLAY_LK_NUM   = 0 ' a slider / number: between the keys by their ease
CONST CLAY_LK_CHECK = 1 ' a checkbox (-1 / 0): held from key to key
CONST CLAY_LK_CHOICE = 2 ' a dropdown / radio group: the choice's place (0..) in CLAY_LN_OPTS, held
CONST CLAY_ROWS = CLAY_MAX + 240 ' the code layers' entries, then the live effects' (TOOLS/LAYER-FX: entry e is row CLAY_MAX + e)
DIM SHARED CLAY_LN_N(1 TO CLAY_ROWS) AS INTEGER
DIM SHARED CLAY_LN_NAME(1 TO CLAY_ROWS, 1 TO CLAY_LN_MAX) AS STRING
DIM SHARED CLAY_LN_KEYS(1 TO CLAY_ROWS, 1 TO CLAY_LN_MAX) AS STRING
DIM SHARED CLAY_LN_STEP(1 TO CLAY_ROWS, 1 TO CLAY_LN_MAX) AS SINGLE
DIM SHARED CLAY_LN_KIND(1 TO CLAY_ROWS, 1 TO CLAY_LN_MAX) AS INTEGER
DIM SHARED CLAY_LN_LO(1 TO CLAY_ROWS, 1 TO CLAY_LN_MAX) AS SINGLE ' its control's min / max (lo >= hi: none) - the X-sheet plots and clamps by them
DIM SHARED CLAY_LN_HI(1 TO CLAY_ROWS, 1 TO CLAY_LN_MAX) AS SINGLE
DIM SHARED CLAY_LN_OPTS(1 TO CLAY_ROWS, 1 TO CLAY_LN_MAX) AS STRING ' a choice lane's choices, one a line (UX_choices$)
' On the X-sheet (TOOLS/ANIM-XLANE) a code layer's lanes are ids CLAY_XL_BASE + (k - 1) *
' CLAY_LN_MAX + (i - 1): entry k's lane i - the id alone names it (CLIP_lane_name$ has no
' slot), and it is clear of the clip / layer lanes (1-18) and their sub-lanes (100+ / 200+).
CONST CLAY_XL_BASE = 1000
DIM SHARED CLAY_FRAMES_SEEN AS STRING ' the frame layout the animated code layers last rendered in (CLAY_schedule)

' The values a code layer's program gets (PLANS/CODE-LAYER.md VARS): @NAME@ in
' Settings > CODE's ARGS / ENVIRONMENT, DRAW_<NAME> in its environment
' (ASSETS/CODE/DRAW-LAYER.BI reads them all). CLAY_vars_build fills them.
CONST CLAY_VAR_NAMES = "OUTPUT FRAME FRAMES S_FQPN S_PN S_FN D_FQPN D_PN D_FN DO_CW DO_CH DO_LGN DO_NUMLAY DO_C_G DO_C_PG DO_C_CG DO_C_T1 DO_C_T2 DO_C_APR DO_FG DO_BG DO_AA DO_HAS_TM DO_HAS_RI DO_ZOOM DO_OP_OVR DO_RI_O DO_RI_X DO_RI_Y DO_RI_S DO_RI_IMG DO_GRD DO_GRD_W DO_GRD_H DO_GRD_O DO_GRD_P DO_GRD_C DL_NAME DL_INGRP DL_VIS DL_ALOCK DL_BMODE DL_OPAC DL_ZINDEX DL_XPOS DL_YPOS DL_IMG_A DL_IMG_P DL_CACHED DL_CTIME INPUT PREVIEW"
CONST CLAY_VAR_MAX = 255 ' room for the form's values (BALLDROP has 138) and the Effects SDK's own (INPUT ...); past it they are lost
DIM SHARED CLAY_VNAME(1 TO CLAY_VAR_MAX) AS STRING
DIM SHARED CLAY_VVAL(1 TO CLAY_VAR_MAX) AS STRING
DIM SHARED CLAY_VN AS INTEGER

DECLARE LIBRARY "../native/cpu_count"
    FUNCTION gj_cpu_count& ()
END DECLARE
CONST CLAY_WORKERS_MAX = 8 ' CLAY_render_wait: programs at once at most (half the processor's threads)

DECLARE LIBRARY "../native/fs_remote"
    FUNCTION gj_fs_remote% (p AS STRING)
END DECLARE

' The job runner: one compile / run at a time, async (SHELL _DONTWAIT + a sentinel
' file with the exit code, polled by CLAY_tick from the main loop - like AI/AI-JOB).
' Generic on purpose (PLANS/CODE-LAYER.md "EFFECTS SDK"): a job is a source, the vars
' and a work dir in, a PNG out; only CLAY_job_done knows a code layer gets it.
CONST CLAY_JS_IDLE    = 0
CONST CLAY_JS_COMPILE = 1
CONST CLAY_JS_RUN     = 2
CONST CLAY_JK_LAYER    = 1 ' the PNG becomes a code layer's pixels
CONST CLAY_JK_EFFECT   = 2 ' an effect (GUI/CODE-EFFECT): INPUT png in, the PNG out is kept in CLAY_FX_IMG
CONST CLAY_POLL = 0.15     ' seconds between polls while a job runs (the button turns a quarter each)
TYPE CLAY_JOB_OBJ
    state    AS INTEGER ' CLAY_JOB_*
    kind     AS INTEGER ' CLAY_JK_*
    layerId  AS LONG    ' the code layer (re-resolved at the end: it may be gone)
    startT   AS DOUBLE  ' TIMER at the start of this phase
    lastPoll AS DOUBLE
    spin     AS INTEGER ' the busy button's quarter turns (0-3)
    frame    AS INTEGER ' the frame being rendered (0 = the whole canvas at once): an animated layer's job runs once per frame
    frames   AS INTEGER ' how many frames this job renders (from the current one, round)
    nDone    AS INTEGER ' ... how many are done
END TYPE
DIM SHARED CLAY_JOB AS CLAY_JOB_OBJ
DIM SHARED CLAY_JOB_DIR AS STRING  ' this source's cache dir (<cache>/CODE/<hash>/), with its separator
DIM SHARED CLAY_JOB_SRC AS STRING  ' the file compiled (the .DRAW.BAS, or its embedded copy in the dir)
DIM SHARED CLAY_JOB_BIN AS STRING  ' the compiled program
DIM SHARED CLAY_JOB_OUT AS STRING  ' the PNG the program writes
DIM SHARED CLAY_JOB_CWD AS STRING  ' the program runs here (the source's folder)
DIM SHARED CLAY_JOB_HASH AS STRING
' An effect job (CLAY_fx_start%): what it was started with (CLAY_job_run builds its vars
' again from these - a code layer's vars may have been built in between) and how it ended.
CONST CLAY_FXS_IDLE = 0
CONST CLAY_FXS_BUSY = 1 ' compiling / running
CONST CLAY_FXS_DONE = 2 ' CLAY_FX_IMG is its picture (the caller takes it: frees it, sets it 0)
CONST CLAY_FXS_FAIL = 3 ' CLAY_FX_ERR says why, CLAY_FX_LOG has the output
DIM SHARED CLAY_FX_STATE AS INTEGER
DIM SHARED CLAY_FX_IMG AS LONG
DIM SHARED CLAY_FX_ERR AS STRING
DIM SHARED CLAY_FX_LOG AS STRING
DIM SHARED CLAY_FX_PATH AS STRING   ' the effect's .DRAW.BAS
DIM SHARED CLAY_FX_VALS AS STRING   ' its form's values (NAME=value lines)
DIM SHARED CLAY_FX_IN AS STRING     ' the INPUT png
DIM SHARED CLAY_FX_W AS LONG, CLAY_FX_H AS LONG ' its size (DO_CW x DO_CH)
DIM SHARED CLAY_FX_PREVIEW AS INTEGER ' TRUE: a preview run (PREVIEW = 1: the INPUT may be a crop)
DIM SHARED CLAY_QB64PE_FOUND AS STRING ' CLAY_qb64pe$'s last answer ("" = look again)

' Trust (PLANS/CODE-LAYER.md DECISIONS 2): a document opened with code layers whose
' sources this machine has not trusted asks once [RUN] [NOT NOW]. The trusted
' list is <data>/CODE-LAYERS/TRUSTED.txt (one source MD5 a line): what was run
' with RUN, added as a layer, or saved in a trusted document.
DIM SHARED CLAY_DOC_TRUST AS INTEGER   ' TRUE: this document's code layers may run
DIM SHARED CLAY_LOADED_PENDING AS INTEGER ' a .draw with code layers just loaded: frames until CLAY_load_check
DIM SHARED CLAY_TRUST_LIST AS STRING   ' LF + hash + LF ... (loaded once)
DIM SHARED CLAY_TRUST_READ AS INTEGER
DIM SHARED CLAY_FINISHING AS INTEGER ' CLAY_finish_all is waiting: no scheduled refreshes
DIM SHARED CLAY_SIZE_W AS LONG, CLAY_SIZE_H AS LONG ' the canvas size the code layers last saw (0 = not yet)
DIM SHARED CLAY_RENDERS AS LONG ' successful renders so far (the QA dump's CLAYJ; a Canvas Recording step: CREC_sig$)
DIM SHARED CLAY_RENDER_NAME AS STRING ' the layer the last render was for (the recording's step name)
CLAY_DOC_TRUST = -1

' The layer row's code button (GUI/LAYERS.BM): CLAY_ST_* x 4 quarter turns (the
' busy button turns a quarter every CLAY_POLL). Loaded with the panel's icons.
DIM SHARED CLAY_ICON(0 TO 2, 0 TO 3) AS LONG

DIM SHARED CLAY_EDIT_LINE AS LONG ' @S_LINE@: the line the editor opens a file at (EDIT SVG SOURCE: the selected object's)
