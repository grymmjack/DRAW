---
name: macos-cursor-resets-on-move
description: "[macOS 26] any QB64-PE program's custom cursor (_MOUSECURSOR / _MOUSESHOW) turns back into the arrow on the next mouse move; DRAW works round it in native/mac_cursor.h"
metadata:
  type: project
---

[macOS 26.6.2] found 2026-12-20 by dialog-arrow-cursor.sh on the Mac, confirmed by Rick with a real mouse
("yes it turns into a regular arrow"). A 20-line QB64-PE program with one `_MOUSECURSOR` does it too, and DRAW
built on 4.8.0 as well as 4.8.1 - so not DRAW and not a 4.8.1 regression.

**Cause:** GLFW (QB64-PE's 3.5.1) sets the NSCursor when it changes and from its view's `-cursorUpdate:`; macOS
puts the arrow back on a move and sends no cursorUpdate. After a cursor change that reset comes AFTER the
next mouseMoved has been handled.

**Workaround:** `native/mac_cursor.h`, `gj_mac_cursor_keep&(_WINDOWHANDLE)` from LOOP_start ($IF MAC): GLFW's view
`-mouseMoved:` calls `-cursorUpdate:` afterwards, and once more 0.03 s later if the pointer is still there. The
resize cursor at the window's edge stays. Rick tried it with a real mouse 2026-12-20: "it works". It hooks the VIEW, not the window's sendEvent: (PRESSURE_DEVICE owns
that one - two hooks there could call each other for ever).

**Upstream:** not reported yet to QB64-PE or GLFW (no GLFW issue found 2026-12-20) - Rick's call. Drop the
workaround when fixed there.

**Reading the Mac's cursor in a test:** `QA/fixtures/mac-cursor.js` (NSCursor.currentSystemCursor through
osascript, no privacy prompt). See [[qb64pe-mouseshow-bare-keeps-shape]], [[hw-cursor-os-plane]].
