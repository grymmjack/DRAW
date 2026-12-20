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

**Upstream:** a GLFW bug - plain GLFW master (92dcf4c) does it without QB64-PE. Reported to QB64-PE 2026-12-20 as
QB64pe#852, offering a patch. The patch (tested on the Mac in plain GLFW and in QB64-PE 4.8.1) is commit 803d81cd,
branch `cocoa-cursor-reset` of github.com/grymmjack/glfw - Rick keeps the fork. Drop the workaround when fixed.

**Never send AI-written code or text to GLFW:** its lead wants a no-AI policy (glfw#2845), and PRs are collaborators
only for now. Rick may report it there in their own words.
**How to apply:** before recommending a PR to any outside project, check its AI stance and whether PRs are open
(`gh api repos/OWNER/REPO --jq .pull_request_creation_policy`) first.

**Reading the Mac's cursor in a test:** `QA/fixtures/mac-cursor.js` (NSCursor.currentSystemCursor through
osascript, no privacy prompt). See [[qb64pe-mouseshow-bare-keeps-shape]], [[hw-cursor-os-plane]].
