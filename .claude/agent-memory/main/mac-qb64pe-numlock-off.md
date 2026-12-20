---
name: mac-qb64pe-numlock-off
description: [macOS] QB64-PE emulates Num Lock, OFF at start - keypad digits arrive as arrows until the keypad Clear key; _NUMLOCK ON does nothing on macOS
metadata:
  type: reference
---

[macOS, QB64-PE main a0d628515 (GLFW), probed 2026-12-17 with a standalone _KEYHIT / INKEY$ logger]
GLFW cocoa reports no Num Lock, so libqb `glut-emu.cpp` keeps `keyboardNumLockState` (default
**false**), flipped only by a GLFW_KEY_NUM_LOCK release = the keypad's **Clear** key (mac key code 0x47).
With it off, keypad 4 gives `_KEYHIT` 19200 and INKEY$ CHR$(0)+"K" (Left), not "4". `_NUMLOCK ON`
logs "Toggling lock key state is not supported on this platform" and changes nothing
(`KeyboardToggleLockKeyState` has no macOS branch).

- Real Mac users: keypad digits type arrows in DRAW's number fields until they press Clear. Upstream
  matter (a Mac keypad types digits natively) - an issue for QB64-PE is Rick's call; not filed yet.
- QA: qa-io `key Num_Lock` (or `Clear`) turns the emulated lock on for that DRAW process
  (anim-lightbox-bar does it around its KP_4).
- DRAW's frame keys don't care: NUMPAD_dev reads the keypad's own key code from the device queue.

Related: [[qa-harness-toolkit]]

Upstream: filed QB64-Phoenix-Edition/QB64pe#846 (2026-12-17, Rick's OK) - repro confirmed on the mac (macOS 26.6.2 arm64, a0d6285): _NUMLOCK 0 at start and 0 after _NUMLOCK ON. Drop the Clear workaround in anim-lightbox-bar.sh once it is fixed.
