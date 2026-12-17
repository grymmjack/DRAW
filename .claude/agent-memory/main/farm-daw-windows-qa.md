---
name: farm-daw-windows-qa
description: [Windows] daw is a second Windows QA host (via WSL); the QA monitor must be at 100% scaling (dpi.exe); elevated windows need an /RL HIGHEST task; daw runs tests at the thinkpad's speed
metadata:
  type: project
---

[Windows, daw = Win11 Pro + WSL, i9-11900K / RTX 3070; set up 2026-12-17]

- `DEV/farm-check.sh qa daw REF REGEX` (REF comes BEFORE the regex) runs Windows QA there: ssh lands in
  WSL (user gj), the script goes to Git Bash (`/mnt/c/Program Files/Git/bin/bash.exe -s`), which runs
  qa-harness `drivers/windows/qa-run` -> Scheduled Task as the console user `DAW\grymm`. Checkout
  `C:\qa-runner\DRAW`, exe copied from the WSL build `/mnt/c/Users/grymm/git/DRAW-fstest/DRAW.exe`;
  the dashboard reads results over `/mnt/c/qa-runner/DRAW/QA/.farm-results` (plain sh probe).
- **The QA monitor must run at 100% display scaling**: QB64-PE (a0d628515) opens a `$RESIZE:ON`
  window at image size x the monitor scale (an 800x600 window was 1200x900 at 150%), so DRAW came up
  1.5x too big and the geometry check refused to run. thinkpad is at 96 DPI (100%) - that is why it
  never failed. `qa-run --wait /c/qa-runner/bin/dpi.exe [PERCENT]` (qa-harness `drivers/windows/dpi.cs`,
  undocumented DisplayConfig types -3 get / -4 set) prints / sets it live; it persists. Rick OK'd 100% on daw.
- Rick's UniGetUI auto-updates can leave dialogs on daw's desktop (firewall prompt, an installer,
  UAC) - the runner aborts on a foreign window. An elevated window ignores qa-io clicks (UIPI): run the
  click from a one-off task `schtasks /Create ... /RU DAW\grymm /IT /RL HIGHEST`. UAC (consent.exe,
  secure desktop - captures fail with "The handle is invalid") cannot be clicked: ask Rick, then
  taskkill. qa-io `scale` keeps reporting the old system DPI until sign-out; nothing uses it.
- **Why Windows QA was 2.5-3x slower than Linux (2026-12-17):** not the hardware - Git Bash starts
  processes slowly (fork ~65 ms, qa-io.exe ~90 ms, magick ~85 ms, `sleep` ~45 ms) and the harness
  started thousands a test. Fixed in qa-harness 02a3862: one `qa-io serve` coprocess for the run
  (driver `_io`, ID-tagged replies), region capture / pxdiff / sync / winclient inside qa-io, frame-
  counted key + click holds (`syncfile`), `sleep` = `read -t` on a FIFO, core without `$(...)` in hot
  paths, DRAW adapter config in one bash pass. 4 bench tests 41.6 -> 16.9 s a test (Linux ~12.5).
  Measure with `QA_PROFILE=1` + `bin/qa-profile` and `QA_IO_TIMES=C:/...tsv` (per qa-io command).
  Next: per-test fixed costs (~1.2 s: _write_status date, crash-log ls|wc, pgrep, uname, cygpath).
- Defender (Tamper Protection on) cannot be switched off by script; excluding C:\qa-runner changed
  nothing measurable. Excluded anyway (Rick asked to turn Defender off: by hand only).

Related: [[reference-remote-mac-windows-testing]], [[farm-build-recipes-per-host]], [[thinkpad-two-windows-profiles]].
