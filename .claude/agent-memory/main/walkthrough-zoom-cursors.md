---
name: walkthrough-zoom-cursors
description: Walkthrough recordings - how zoom blocks and DRAW's own cursors are kept, and what trips a test of them
metadata:
  type: project
---

Zooms and cursors came on branch `walkthrough` (2026-12-28, Rick's seven picks in PLANS/WALKTHROUGH-RECORDING.md).

- The cursor in a recording is DRAW's own only in recordings made since then (J / I lines); an older `.walk` shows the plain arrow. **The brush's cursor art IS an arrowhead**, so a screenshot with an arrow proves nothing: check with the fill tool's bucket (`CUR` 13 = id 3 * 4 + 1 in the dump).
- Automatic zooms are made anew after every change; an index into the items is stale after it. Zooms made by hand come first.
- In a test, read the item again (`zi 0`) after looking at another one, or the times are those of the wrong zoom.
- The player's end-of-video beep is silent under the QA harness and counted in the dump instead.

**How to apply:** when touching TOOLS/WALK-ZOOM or the player, run walkthrough-zoom, -edit, -timeline, -play, -record, -video.
