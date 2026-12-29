---
name: qa-mac-retina-focus
description: "[macOS] QA on a Retina Mac runs DRAW at DISPLAY_SCALE 1, and a command-line DRAW takes the front from the open one"
metadata:
  type: reference
---

- [macOS] The QA run pins DISPLAY_SCALE 1 (points; 2 physical px each), even when a test's QA-OPTIONS say 2. A test that
  measures window px (selection outline, panel places) needs `# QA-DISPLAY-SCALE: 2`: the Mac then skips it.
  Reproduce on Linux: `QA_PIN_DISPLAY_SCALE=1 QA/draw-qa.sh tests/x.sh`.
- [macOS] `vx_run` (DRAW on the command line) takes the front; the open DRAW lost the next key. `vx_run` gives it back
  since 2026-12-28; a test that starts DRAW by itself must do the same (`driver_window_activate "$DRAW_WID"`).
