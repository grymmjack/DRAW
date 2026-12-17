---
name: mac-farm-rectangle-and-alerts
description: [macOS] farm mac runs Rectangle (owns Ctrl+Option keys - moved DRAW's window mid-test) and crash / privacy alerts stay over the canvas across runs; the harness pauses Rectangle and closes the alerts now
metadata:
  type: project
---

Two things on the farm mac (`mac`, macOS 26) failed tests that DRAW and the tests had right
(found 2026-12-17):

- **Rectangle** (window manager, running on the mac) owns Ctrl+Option + arrows / Return /
  Delete / C D E F G T U I J K. Its Ctrl+Option+C ("Center") moved DRAW's window 50 pt in
  apron-multilayer-ops: the harness caches the window origin at launch, so every click after
  it landed 50 pt off (the layer-panel Ctrl+click hit nothing, three checks failed) - and
  keymap-krita's Ctrl+Option+J never reached DRAW. qa-harness 661f029: the runner calls
  `driver_run_begin` / `driver_run_end`; the macOS driver quits `QA_MAC_PAUSE_APPS`
  (default `Rectangle`) for the run and opens it again after (`~/.qa-runner/paused-apps`
  hands them back if a run was killed). Both tests 46/0 after.
- **Alerts left up**: a DRAW crash report ("DRAW.run quit unexpectedly", Reopen / Ignore /
  Report) from one run stayed over the canvas for the whole next run. They are all
  `UserNotificationCenter` windows (layer 8; `qa-io windows` lists them). qa-harness 452c400:
  `driver_foreign_windows` / `driver_close_window` close them before each test with a REAL
  click on Ignore / Don't Allow / Cancel / OK (a TCC privacy prompt ignores AX clicks).
- Do not run `osascript` against System Events over plain ssh: it raises a TCC prompt
  ("sshd-keygen-wrapper wants access to control System Events") on the mac's screen. Run it
  through `drivers/macos/qa-run`, which has the Automation grant.

**How to apply:** a mac failure where clicks "do nothing" mid-test - compare
`driver_window_bounds_by_title` with the cached `WIN_ABS_X/Y` before suspecting DRAW. A new
mac-only key failure on a Ctrl+Option combo - check for another key-grabbing app and add it
to `QA_MAC_PAUSE_APPS`. DRAW itself does not trap SIGSEGV (the sigtrap in
[[farm-no-gui-popups-trap-crashes]] was a repro program's); see [[qb64pe-keyheld-race]].
