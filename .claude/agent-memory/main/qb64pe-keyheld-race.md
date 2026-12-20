---
name: qb64pe-keyheld-race
description: "[macOS] DRAW SIGSEGV in func__keydown: QB64-PE's keyheld_buffer std::vector has no lock (GLFW key callback vs program thread)"
metadata:
  type: project
---
[macOS] 2026-12-17, QA apron-multilayer-ops on the mac: DRAW died, EXC_BAD_ACCESS at 0x0 in
`func__keydown(int)+20` <- `SUB_INPUT_DETECT_EVENTS` (report `~/Library/Logs/DiagnosticReports/DRAW.run-2026-12-17-040200.ips`).
QB64-PE (a0d628515, 2026-12-09) `internal/c/libqb/src/keyboard.cpp`: `keyheld_buffer` is a plain
`std::vector<uint32_t>`; `keyheld_add` / `keyheld_remove` (key callbacks, focus release-all near line 2494)
push / pop it while `keyheld()` (every `_KEYDOWN`) scans it from the BASIC program's thread - no mutex.
A reallocation mid-scan reads freed memory. DRAW scans it ~400-800 times a frame (one or two `_KEYDOWN`
per binding in INPUT_detect_events), so it hits the window more than most programs.

**Why:** an upstream QB64-PE thread-safety bug, not DRAW's or the harness's; first seen once in
~100 Mac test runs. **How to apply:** a crash in func__keydown / keyheld on any OS = this race. The
fix is a mutex (or a double-buffered copy) in keyboard.cpp - upstream, Rick files / decides (as with
#789: give a740g a chance). A DRAW-side mitigation would be one `_KEYDOWN` per distinct key code per
frame (a cache in INPUT_detect_events) - fewer scans, same race. Related: [[mac-qaio-stale-shift]].
