''
' DRAW - OUTPUT/THUMBS.BI
' =============================================================================
' Small pictures of files (PLANS/VECTOR-LAYERS.md, THUMBNAILS): the one place that says how a
' file DRAW can open - and a PDF / EPS - becomes a thumbnail. The Image Browser and the file
' dialogs ask it through FILE_DIALOG's host hooks (FD_HOST_* in GUI/BROWSER.BM), the desktop
' through   DRAW --thumbnail IN OUT.png --size 256   (no window is opened).
'
'   THM_reads% / THM_picture&   the formats QB64-PE's _LOADIMAGE does not know
'   THM_cache_get& / _put       made thumbnails on disk: path + time + size of the file
'   THM_outside&                a PDF / EPS of another program: pdftoppm or Ghostscript,
'                               when installed, one at a time beside DRAW's frames
'
$INCLUDEONCE

CONST THM_SHRINK = 1        ' smooth: shrink it by area average, the whole picture (TRUE = its top square: text art)
CONST THM_OUT_PX = 512      ' how big the outside programs draw a page
CONST THM_OUT_SECS = 20     ' ... and how long they may take
CONST THM_KEEP = 4000       ' thumbnails on disk; past it the oldest quarter goes
CONST THM_WORTH_SECS = 0.006 ' a thumbnail made faster than this is not worth a file

TYPE THM_JOB_OBJ
    busy AS INTEGER
    t0 AS DOUBLE
END TYPE
DIM SHARED THM_JOB AS THM_JOB_OBJ
DIM SHARED THM_JOB_KEY AS STRING   ' what the outside program is drawing (its files' name)
DIM SHARED THM_PRUNED AS INTEGER   ' the disk cache was looked through this run
DIM SHARED THM_CLI AS INTEGER      ' --thumbnail: no window, and it waits for an outside program
DIM SHARED THM_CLI_IN AS STRING, THM_CLI_OUT AS STRING, THM_CLI_SIZE AS INTEGER
REDIM SHARED THM_O(0) AS VEC_OBJ, THM_ND(0) AS VEC_NODE ' the open vector layer's model while a file's is read

THM_parse_args
