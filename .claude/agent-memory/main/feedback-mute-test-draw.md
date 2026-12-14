---
name: feedback-mute-test-draw
description: A test DRAW started with a copy of Rick's own cfg plays his music through the speakers - always mute it
metadata:
  type: feedback
---

Any DRAW Claude starts outside the QA harness (a manual Xvfb repro, a probe build) must be muted:
add `--option MUSIC_ENABLED=FALSE --option SOUNDS_ENABLED=FALSE`.

**Why:** [Linux] 2026-12-13 a repro on a hidden Xvfb display ran with a copy of Rick's
`~/.config/DRAW/DRAW.cfg` (music on). Xvfb hides the window but not the audio - Rick heard the
music and asked to mute it. QA/DRAW.qa.cfg already has sound and music off, so harness runs are fine.

**How to apply:** whenever the launch uses Rick's cfg (or any cfg not QA/DRAW.qa.cfg), add both
options; kill the test DRAW by PID as soon as the repro is done. See [[feedback-test-the-cross-section]].
