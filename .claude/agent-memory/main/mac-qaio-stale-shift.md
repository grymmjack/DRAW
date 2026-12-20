---
name: mac-qaio-stale-shift
description: "[macOS] qa-io combos left Shift in the HID state; every later scroll went sideways (wheel 'did nothing' in DRAW) - fixed harness 9d9505c"
metadata:
  type: project
---
[macOS] (2026-12-17) The qa-harness macOS driver's `qa-io` built each modifier FlagsChanged from
`CGEventSourceFlagsState(HIDSystemState)`, which lags the events just posted. `key ctrl+shift+n`
releases Shift then Ctrl with no pause: the Ctrl-up read Shift as still down and re-asserted it, so
the HID state kept Shift. Scroll events (built from `g_src`, no explicit flags) inherited it and
macOS turned them horizontal - DRAW saw `_MOUSEWHEEL(1)` = ±1, `_MOUSEWHEEL` = 0, so every plain
wheel "did nothing" on the Mac after a Shift combo (layer-bar, tool-options-paint, mypaint-settings,
mouse-pressure WHEEL). DRAW's own MODIFIERS.shift stayed FALSE, which hid it.

Found with DRAW's developer `[WHEEL] v=/h=` lines (inputs.log, `--developer`) and a standalone
probe (`~/wheelprobe` on the mac: plain = vertical; after `qa-io key ctrl+shift+n` = sideways).
Fix (harness 9d9505c): `cur_flags()` takes the modifier bits from `st_flags` (what qa-io holds),
other bits from the system; scroll events get `CGEventSetFlags(e, cur_flags())`.

**How to apply:** a Mac-only input fault that appears after earlier steps (not alone) - suspect
stale modifier state in the driver before DRAW. Probe with a tiny QB64 program driven by the same
qa-io commands, with and without the preceding combo. Rebuild qa-io on the mac with the clang line
in drivers/macos/setup.sh (backup `~/.qa-runner/bin/qa-io.bak-20261217`). Related: [[qa-harness-toolkit]].

**Same day, two more Mac driver faults (harness 32aebf5):**
- `click` nudged the pointer 1 px with the button down (an SDL2 + XTEST workaround). On the Mac
  that could be one canvas px: a Move-tool click became a 1 px move of a group's layers (3 undo
  steps), so layer-groups' later undo counts hit other steps. `DRIVER_CLICK_NUDGE=0` in the macOS
  driver; X11 keeps the nudge. Found by logging the dump's `HIST current count` after every
  `wait_for` (override wait_for in a test copy) on both OSes and diffing.
- `type` set each key event's own Unicode string; after a dead key (Option+U/E/N/I/` on the US
  layout = DRAW's Alt+U, Alt+N ...) such events never reached the app again - all later typed
  text lost (textmode-art-edit, textmode-rebind). The string is now set only on key-code-0 events.
  Found with a QB64 `_KEYHIT` logger (`~/keyprobe` on the mac). Note for real Mac users: the char
  typed right after DRAW's Alt+U arrives as ¨ (k=&H400000A8) + the char - a dead key, not DRAW's.
