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
