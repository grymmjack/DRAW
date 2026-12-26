''
' QA-SYNC.BI - the QA frame-sync record (native/qa_sync.h)
'
' A QA run passes --option QA_SYNC=<file>. Each main-loop pass then writes one
' record: frames run, frames that saw input, settled frames in a row. The QA
' harness waits on it ("DRAW has settled") instead of sleeping a fixed time.
' A settled frame: no key / mouse / wheel input, no button held or released, no
' modifier change, and nothing marked to redraw (scene, GUI, status).
' Unset (every normal run): nothing is opened or written.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DECLARE LIBRARY "../native/qa_sync"
    FUNCTION gj_qa_sync_open& (p AS STRING)
    SUB gj_qa_sync_write (BYVAL frame AS LONG, BYVAL inputs AS LONG, BYVAL streak AS LONG, BYVAL flags AS LONG)
    FUNCTION gj_qa_dump_put& (p AS STRING, body AS STRING, BYVAL n AS LONG)
    FUNCTION gj_qa_dump_swap& (p AS STRING)
    FUNCTION gj_qa_hash~& (BYVAL p AS _OFFSET, BYVAL n AS LONG)
END DECLARE

' A fatal signal ends DRAW with 128 + N and a backtrace on stderr, no OS crash box
' (native/crash_exit.h): QA runs (QA_SYNC, DRAW_CRASH_EXIT=1) and DRAW_HEADLESS only.
DECLARE LIBRARY "../native/crash_exit"
    SUB gj_crash_exit_install
END DECLARE

' (plain variables, not a TYPE: one more TYPE tripped QB64-PE v4.6 into "UDT must
' have fixed size" on an unrelated PUT of an INTEGER member - GUI/DRAWER.BM)
DIM SHARED QASYNC_PATH    AS STRING  ' QA_SYNC= (run only, never saved); "" = off
DIM SHARED QASYNC_OPENED  AS INTEGER ' 1 = open, -1 = could not create it (gave up)
DIM SHARED QASYNC_FRAME   AS LONG    ' main-loop passes
DIM SHARED QASYNC_INPUTS  AS LONG    ' passes that saw input
DIM SHARED QASYNC_STREAK  AS LONG    ' settled passes in a row, up to the last one
DIM SHARED QASYNC_SETTLED AS INTEGER ' this pass: TRUE = settled (QASYNC_note, before render)
' A modal dialog runs its own loop: the main loop's record stops, and every QA wait
' inside a dialog ran to its cap (new-image-dialog: 124 of 151). Its frames write
' the record too (QASYNC_dialog_frame, from DIALOG_blit): input = the mouse moved /
' a button / the wheel (QASYNC_dialog_mouse, from DIALOG_poll_mouse) or the picture
' on screen changed (a key's effect, a preview still coming); settled = neither.
DIM SHARED QASYNC_DLG_IN   AS INTEGER        ' this dialog frame: mouse input seen
DIM SHARED QASYNC_DLG_RUN  AS INTEGER        ' dialog frames since the main loop's last record
DIM SHARED QASYNC_DLG_HASH AS _UNSIGNED LONG ' screen 0 at the last dialog frame
DIM SHARED QASYNC_DLG_MX   AS INTEGER        ' the pointer then (dialog px)
DIM SHARED QASYNC_DLG_MY   AS INTEGER
