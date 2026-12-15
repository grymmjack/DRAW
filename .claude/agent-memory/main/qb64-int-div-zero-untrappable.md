---
name: qb64-int-div-zero-untrappable
description: QB64-PE integer division by zero (\ 0, MOD 0) is not caught by ON ERROR - it pops QB64's critical-error dialog; code layers / any DRAW code must check the divisor
metadata:
  type: project
---

[Linux, QB64-PE v4.6 main, observed 2026-12-15] `n% = 10 \ zero%` in a `$CONSOLE:ONLY`
code-layer program with `ON ERROR GOTO handler` did NOT reach the handler: QB64 raised a
critical error and tried to show its message box (tinyfd -> "xterm: DISPLAY is not set"
under `env -u DISPLAY`). With a display it would be a dialog on the user's desktop. Untested
on macOS / Windows (expect the same: it is QB64's SIGFPE path).

**Why:** DRAW's rule is that no error may surface as a dialog (CLAUDE.md headless note);
code layers are run by DRAW with the display set.
**How to apply:** check a divisor before `\` / `MOD` in DRAW and in every sample / effect
program; float `/ 0` is safe (infinity). LEARN/11-ERRORS teaches this and uses READ past
DATA (error 4, trappable) instead. Related: [[clay-code-layers]].
