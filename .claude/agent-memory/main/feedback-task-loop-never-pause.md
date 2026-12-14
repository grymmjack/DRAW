---
name: feedback-task-loop-never-pause
description: Rick wants the task loop left running between his reports - never write loop:off / LOOP PAUSED when the list empties; queue verifiable follow-ups instead
metadata:
  type: feedback
---

Rick, 2026-12-07 (TEXTMODE ART round 4, after I wrote "⏸️ LOOP PAUSED ... loop:off" once
the checklist emptied): "unpause the loop, you don't need to pause it keep going".

**Why:** he feeds new reports into the same running session; a paused loop reads as "done,
stopped", and he wants work to keep moving.

**How to apply:** when the last item closes, keep the status `▶️ LOOP RUNNING` and add the
follow-ups noticed along the way (sibling code paths with the same bug, limitations reported
to him, stale-state risks) as new concrete items, then work them. Only `loop:off` when he asks
for a pause. Related: [[feedback-rick-builds-same-checkout]].
