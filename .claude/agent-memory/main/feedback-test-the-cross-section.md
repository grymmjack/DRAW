---
name: feedback-test-the-cross-section
description: Rick wants QA scoped to what changed (new feature, the bug, its seams) and work done in parallel - not long suite runs blocking the loop
metadata:
  type: feedback
---

Rick, 2026-12-07 (TEXTMODE ART round 4, while I sat waiting on a 4-test QA run that included
the long `textmode-art.sh` for a .draw font-table change): "why are you waiting so much - can
you do things in parallel?" and "you don't need to test every thing ever just the things that
changed, etc. ? the cross section of new feature, a bug you are investigating, and seams?"

**Why:** blocking on broad regression runs stalls the loop; most of a big suite exercises code
the change never touched.

**How to apply:** pick tests by the cross-section - the new test for the change, the bug's repro,
and the seams it touches (e.g. a .draw format change: round-trip + save tests, not the whole
TEXTMODE editing suite). Run QA / builds in the background and keep working meanwhile (next
item's code, docs, PR body, commits). Builds can't overlap a QA run on `DRAW.run`, so edit and
commit while QA runs and build between runs. Related: [[feedback-task-loop-never-pause]],
[[feedback-rick-builds-same-checkout]].
