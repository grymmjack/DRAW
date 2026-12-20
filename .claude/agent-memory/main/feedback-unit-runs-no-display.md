---
name: feedback-unit-runs-no-display
description: Every program Claude builds (unit tests, repros, qbx64 / QB64-PE probes) runs headless (DISPLAY unset or Xvfb) with a global error trap - never on Rick's desktop
metadata:
  type: feedback
---

[Linux] Two incidents.

**2026-12-06.** A QB64-PE console unit test (`QA/unit/textmode-unit.run`) hit "Subscript out of
range". QB64-PE showed its "Unhandled Error ... Continue?" prompt as a `kdialog --attach` on Rick's
**live KDE desktop**, and the run hung waiting for an answer. I had to kill the kdialog and the binary
by PID.

**2026-12-08, again.** I ran these straight on Rick's session:
- the QA/unit `*-unit.bas` builds (`-o scratch/ut/x`, launched as `./x`)
- a tiny qbx64-compiled probe

The qbx64 runtime opens a graphics window even for a program that only uses PRINT. Rick: "you are
opening windows on my computer - do not do this, use a headless ... xdotool/ydotool and xvfb", and
"catch your own errors/exceptions in a global way".

**2026-12-14, a third time.** A 6-line type-probe (`p.bas`, written to check a STRING field in a
TYPE) had no `$CONSOLE:ONLY` and I ran it as `./p.run` with DISPLAY set: it opened an "Untitled"
QB64 window showing "Press any key to continue" on Rick's screen. Then my `ps | grep "probe/p.run"`
missed it (it was launched as `./p.run`), so I reported it gone while it was still up. The UX tests
that ran right before were safe only because they all start with `$CONSOLE:ONLY`.

**Why:** tests never touch his desktop ([[headless-weston-testing]]). Console-looking binaries still
reach for the display: QB64-PE for its error dialog, qbx64 for its window.

**How to apply, for EVERY binary I build or run, whatever it is (unit test, repro, probe, compiler
output):**
- Launch it headless: `env -u DISPLAY -u WAYLAND_DISPLAY timeout 20 ./x </dev/null` for console
  programs, or `xvfb-run -a` / a private Xvfb / headless weston for anything graphical. Drive input
  with xdotool on that display only.
- Programs I write get a **global error trap** at the top: `ON ERROR GOTO onErr` with a handler that
  prints ERR / _ERRORLINE / _ERRORMESSAGE$ and does `SYSTEM 1`, so no error can ever become a dialog.
  Use `DRAW_HEADLESS=1` for DRAW itself.
- The `env -u DISPLAY -u WAYLAND_DISPLAY` prefix goes on **every** run, even one I think is
  `$CONSOLE:ONLY`: a probe without the metacommand then fails instead of opening a window.
- Afterwards, check for leftovers: `ps -eo pid,args | grep -E "[k]dialog|\.run|scratchpad"`. Kill by PID,
  never with `pkill -f`, which matches its own shell.
- Check the stubs before running a unit test: textmode-unit stubs `TEXT_LAYER_POOL_SIZE = 4`, so only
  slots 1-4 exist.
