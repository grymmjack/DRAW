---
name: move-preview-mismatch-log
description: DRAW-move-mismatch.log - the Move preview/layer size check, where it writes, and that QA counts it as a crash
metadata:
  type: project
---

Since 2026-12-13 (commit c37234c1) `MOVE_preview_mismatch%` (TOOLS/MOVE.BM), called by
SCREEN.BM where the Move tool's layer is drawn through MOVE.PREVIEW_BUFFER, checks that the
buffer is the layer's size and the layer is canvas + 2 x apron. On a mismatch it rebuilds the
buffer and appends sizes / Move state / undo position / last actions to
`DRAW-move-mismatch.log` in the crash log dir (`CRASH_log_dir$`).

- [Linux] The crash log dir is `~/Desktop/DRAW-log/DRAW-crash-logs/` - QA runs keep the real
  HOME, so a QA run writes there too. Delete what a test run leaves on Rick's Desktop.
- The QA harness treats any new file there as a crash report: a test that hits a mismatch
  FAILS ("new crash report: DRAW-move-mismatch.log"). That is a real bug, not noise - it is how
  bug11-transform-cancel-apron-move exposed TRANSFORM_activate demoting under a live float.
- Rick's original report (1/4-size float after "select layer + V", maybe an undo) was never
  reproduced; the log is there to catch it. If Rick sends one, read it first.

See [[feedback-mute-test-draw]].
