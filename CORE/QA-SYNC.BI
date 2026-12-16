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
END DECLARE

' (plain variables, not a TYPE: one more TYPE tripped QB64-PE v4.6 into "UDT must
' have fixed size" on an unrelated PUT of an INTEGER member - GUI/DRAWER.BM)
DIM SHARED QASYNC_PATH    AS STRING  ' QA_SYNC= (run only, never saved); "" = off
DIM SHARED QASYNC_OPENED  AS INTEGER ' 1 = open, -1 = could not create it (gave up)
DIM SHARED QASYNC_FRAME   AS LONG    ' main-loop passes
DIM SHARED QASYNC_INPUTS  AS LONG    ' passes that saw input
DIM SHARED QASYNC_STREAK  AS LONG    ' settled passes in a row, up to the last one
DIM SHARED QASYNC_SETTLED AS INTEGER ' this pass: TRUE = settled (QASYNC_note, before render)
