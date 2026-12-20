---
name: qb64pe-mouseshow-bare-keeps-shape
description: Since QB64-PE 4.8.1 a bare _MOUSESHOW keeps the last cursor shape (up to 4.8.0 it set the arrow); always write _MOUSESHOW "DEFAULT" for the arrow
metadata:
  type: project
---

Up to QB64-PE 4.8.0 a bare `_MOUSESHOW` also set the arrow. Since 4.8.1 (#844) it only makes the
cursor visible, in whatever shape was set last - a `_MOUSECURSOR` image included. The release note
reads as if it were the other way round; `sub__mouseshow` in `internal/c/libqb/src/mouse.cpp` is clear.

[Linux, 2026-12-18] seen in DRAW: PALETTE > COLOR PICKER over the canvas kept the Brush's cursor for the
whole dialog. Same cause on every OS, not looked at on macOS / Windows. 4.8.1 also swapped the two
diagonal resize shapes back to the right ones (DRAW uses its own art, not affected).

**Why:** a dialog that runs its own loop relied on the bare call for its arrow.
**How to apply:** write `_MOUSESHOW "DEFAULT"` - same result on every version. `dialog-arrow-cursor.sh`
fails on a bare call in DRAW's sources and reads the real X cursor (`QA/fixtures/x-cursor.py`, XFixes).
Related: [[hw-cursor-os-plane]], [[reference-remote-mac-windows-testing]]
