---
name: farm-daw-windows-qa
description: [Windows] daw is a second Windows QA host (via WSL); the QA monitor must be at 100% scaling (dpi.exe); elevated windows need an /RL HIGHEST task; QA speed is Git Bash process overhead, not hardware (daw no faster than thinkpad)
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
- **Why Windows QA was 2.5-3x slower than Linux (2026-12-17): Git Bash process overhead, not the
  hardware.** Windows has no fork(): MSYS2 fakes it by starting a new Windows process and copying the
  shell's memory into it, so even a `$(...)` costs a full process start (fork ~65 ms, qa-io.exe ~90 ms,
  magick ~85 ms, `sleep` ~45 ms; Defender also scans each start). Linux forks in < 1 ms, so the same
  harness never showed it there. DAW stages on 4 bench tests, s a test: 41.6 start -> 21.8 one
  `qa-io serve` coprocess for the run (driver `_io`, ID-tagged replies) -> 19.9 `sleep` = `read -t` on
  a FIFO + cheap front check -> 18.8 key holds counted in DRAW frames (`syncfile`) -> 18.5 launch sleeps
  cut -> 16.9 pxdiff in qa-io + Linux key counts (qa-harness 02a3862). ~80% was process starts, ~20%
  fixed sleeps. aeadcc0 then removed the per-test bookkeeping processes (headers via mapfile,
  `printf %()T`, glob crash counts, `_v` no-subshell variants, `${x##*/}` for basename, cygpath ->
  `_winpath_v`): daw 14.7 s a test, thinkpad 14.8 (unchanged from 14.75) - both hosts now level, Linux
  12.75 for the same 4 tests. Left: fixed sleeps ~37%, qa-io round trips 25-29%.
- **Hardware does not matter for QA speed:** with the same harness both hosts gained the same ~3x over
  the thinkpad's old times (thinkpad 3.01x, daw 2.82x), and on the same 4 bench tests the thinkpad
  (i9-10885H, 14.75 s a test) beat daw (i9-11900K / RTX 3070, 16.9). A test mostly waits on DRAW's own
  frames (30-60 fps) and the screen settling; a faster CPU / GPU does not change that. What is left
  vs Linux (12.75 s) is real waiting (DRAW frames, a DWM compositor frame before a capture, key holds).
  So spread suites across hosts for throughput; do not expect a faster box to run a test faster.
  Measure with `QA_PROFILE=1` + `bin/qa-profile` and `QA_IO_TIMES=C:/...tsv` (per qa-io command).
- **[Windows] A CRLF checkout + `mapfile` = a CR in the value (2026-12-17).** Git for Windows with
  `autocrlf=true` (daw; the thinkpad has `input`) checked the QA tests out with CRLF. Git Bash's grep / sed
  drop the CR, `mapfile` / `read` keep it, so after harness aeadcc0 the LAST `# QA-OPTIONS:` value of every
  test on daw ended in one: `DOCK_DUMP=...txt\r` (error 64 / no dump), `LAYER_THUMBNAILS=SMALL\r` (ignored).
  Fixed: harness 5c18e43 strips it (unit test; 38e934b did not work in Git Bash: there `$'\r'` inside a quoted
  `"${x%$'\r'}"` is EMPTY - put the CR in a variable, and run `tests/unit.sh` in Git Bash, not only on Linux), DRAW `.gitattributes` `*.sh text eol=lf` 20445ffa. Sign to
  look for: a test behaves as if one option was never set -> `cat -A` the "Per-test DRAW options" log line.
- **[Windows] snapshots were 32 bit:** `%[fx:mean]` counts alpha, so colour shares read wrong; qa-io now
  captures 24 bit (harness d4d42ec), tests that measure colour use `-alpha off`.
- **Exact pixel counts (harness 53ab858)** exposed tests that had passed on ImageMagick AE's low counts
  (panels inside the region, a tolerance too tight): the same failure on every host = fix the test.
- The new parse check (test defined as a function body, no `bash -n`) is stricter: a heredoc that
  runs to end of file fails. It found `gui-colormixer-more.sh` reading with `<< "$(grep)"` (not `<<<`)
  - the rest of the test was heredoc text, so it had passed with none of its MORE checks run.
- **Defender stays ON (Rick's decision, 2026-12-17)** with folder exclusions only: `C:\qa-runner`
  and `C:\Users\grymm\git\DRAW-fstest`. Do not suggest turning it off or excluding bash.exe: the
  exclusions changed nothing measurable, and since the qa-io server few processes start per test.
  (Tamper Protection blocks scripting it anyway.)

Related: [[reference-remote-mac-windows-testing]], [[farm-build-recipes-per-host]], [[thinkpad-two-windows-profiles]].

- 2026-12-17: DAW's clock ran 11 min 20 s slow - its Windows Time service (w32time) is stopped. `tar` warns
  "time stamp ... in the future", and times in its logs are off by that much. Left as is (Rick's machine).
- `DEV/farm-check.sh qa` said "started" though the sync had failed (a test file copied there by hand blocked
  the checkout); it checks the remote's own "started" now, and the runner clones are checked out with -f.
