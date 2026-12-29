---
name: macos-window-corner-clicks
description: "[macOS] a click within ~20 points of a window's bottom-right corner is the system's (resize) and never reaches DRAW"
metadata:
  type: project
---
[macOS 26] A press near the window's bottom-right corner starts a resize: DRAW gets the pointer's move, no button. The walkthrough's STOP (16 px from the corner) could not be clicked there; PAUSE beside it could. `WALK_strip` leaves 24 px free on the Mac (2026-12-29).

**Why:** looked like a lost QA click; the recording itself showed "P 942 509" and no "B 1".
**How to apply:** nothing clickable in the last 24 px of the status bar's right end on the Mac. To see what DRAW received in a QA run there, read the .walk with `QA/fixtures/walk-look.py`. See [[walkthrough-zoom-cursors]].
