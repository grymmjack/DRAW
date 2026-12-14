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

CONST CLAY_MAX = 64

' A code layer's state (the button's picture)
CONST CLAY_ST_NOCACHE = 0 ' never rendered: layer-code-nocache
CONST CLAY_ST_OK      = 1 ' its picture is the program's: layer-code-refresh
CONST CLAY_ST_ERROR   = 2 ' the last compile / run failed: layer-code-error

' EMBED SOURCE on the layer's own menu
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
CONST CLAY_ACT_BUTTON    = 2946 ' the layer row's code button (refresh the clicked layer)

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
END TYPE
DIM SHARED CLAY(1 TO CLAY_MAX) AS CLAY_OBJ
DIM SHARED CLAY_N AS INTEGER                    ' highest entry in use
DIM SHARED CLAY_PATH(1 TO CLAY_MAX) AS STRING   ' the .DRAW.BAS (absolute)
DIM SHARED CLAY_SRC(1 TO CLAY_MAX) AS STRING    ' its source as last read / loaded from the .draw ("" = not known)
DIM SHARED CLAY_ERR(1 TO CLAY_MAX) AS STRING    ' the last failure's first line
DIM SHARED CLAY_LOG(1 TO CLAY_MAX) AS STRING    ' the last compile's whole output

' The values a code layer's program gets (PLANS/CODE-LAYER.md VARS): @NAME@ in
' Settings > CODE's ARGS / ENVIRONMENT, DRAW_<NAME> in its environment
' (ASSETS/CODE/DRAW-LAYER.BI reads them all). CLAY_vars_build fills them.
CONST CLAY_VAR_NAMES = "OUTPUT S_FQPN S_PN S_FN D_FQPN D_PN D_FN DO_CW DO_CH DO_LGN DO_NUMLAY DO_C_G DO_C_PG DO_C_CG DO_C_T1 DO_C_T2 DO_C_APR DO_HAS_TM DO_HAS_RI DO_ZOOM DO_OP_OVR DO_RI_O DO_RI_X DO_RI_Y DO_RI_S DO_RI_IMG DO_GRD DO_GRD_W DO_GRD_H DO_GRD_O DO_GRD_P DO_GRD_C DL_NAME DL_INGRP DL_VIS DL_ALOCK DL_BMODE DL_OPAC DL_ZINDEX DL_XPOS DL_YPOS DL_IMG_A DL_IMG_P DL_CACHED DL_CTIME"
CONST CLAY_VAR_MAX = 64 ' room for the Effects SDK's own (INPUT, form values...)
DIM SHARED CLAY_VNAME(1 TO CLAY_VAR_MAX) AS STRING
DIM SHARED CLAY_VVAL(1 TO CLAY_VAR_MAX) AS STRING
DIM SHARED CLAY_VN AS INTEGER

DECLARE LIBRARY "../native/fs_remote"
    FUNCTION gj_fs_remote% (p AS STRING)
END DECLARE
