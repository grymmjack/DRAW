---
name: qb64pe-hidden-window-batch-run
description: "What QB64-PE (GLFW) does when $SCREENHIDE stays on to the end - DRAW's command-line runs without a window (CLI_no_window%)"
metadata:
  type: reference
---
[read in QB64-PE's source; seen on Linux, 2026-12-29] With `$SCREENHIDE` and no `_SCREENSHOW` the window
thread never starts: `_DISPLAY` returns at once, images / `_MEM` / `_LOADIMAGE` / `_SAVEIMAGE` work,
`_SCREENICON`, `_SCREENX`, `_SCREENY` raise errors, `_DESKTOPWIDTH` waits (about a second), `SUB _GL`
never runs. So only GL work needs the window: `SHD_run%` does `_SCREENSHOW: _DISPLAY` then.
A message box before the first frame does `_SCREENSHOW` too: `DRAW_mb_batch%` answers it first.
Test `cli-no-window.sh`; `DRAW_WINDOW=1` = the old way. macOS / Windows: not checked by hand yet.
