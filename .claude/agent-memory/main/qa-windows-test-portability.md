---
name: qa-windows-test-portability
description: [Windows] QA tests run in Git Bash but DRAW / magick / python are native - FMT:/path args, python \r\n, paths written into files / generated code, os.system quoting, DRAW's native paths read back, ~70 ms per driver call (double clicks, polling), keypad needs Num Lock
metadata:
  type: project
---

[Windows] (thinkpad, Git Bash under the qa-run Scheduled Task, 2026-11-17). Git Bash rewrites an MSYS path
(`/tmp/x`, `/c/...`) into `C:/...` only when a command-line argument STARTS with `/` (or is `NAME=/path`).
Everything else reaches native programs untranslated. Four ways that silently broke Windows QA:

1. **`magick ... "PNG32:/tmp/x.png"`**: the format prefix hides the path, so magick.exe can't open it, the
   fixture is never written, and DRAW shows "0 frames". About 110 tests use `FMT:$path`. Fixed by the shim
   `qa-harness/drivers/windows/bin/magick`, which rewrites `FMT:/path` → `FMT:C:/...` and then runs `magick.exe`.
   The shim dir is first on PATH; convert / compare / identify go through it too.
   It was misdiagnosed for a day as the WindowsApps python3 stub. python3 was fine.
2. **python3 prints `\r\n`**: values from `read` / `$(...)` keep a trailing `\r`, so identical-looking CRC
   lists compare unequal (animbrush-load). Fixed by the shim `drivers/windows/bin/python3`, which pipes
   through `tr -d '\r'` and keeps the exit status.
3. **Paths written INTO a file** (DRAW's `<dump>.drop` drop hook) are never translated. Use the core helper
   `native_path PATH` (cygpath -m on Windows, unchanged elsewhere). The 4 drop tests use it now.
4. **Keypad characters need Num Lock.** qa-io sends scan codes, so KP_* key codes always reach GLFW, but a
   typed keypad digit appears only with Num Lock on (the thinkpad's is off). Since 2026-12-17 a test says
   `num_lock on` ... `num_lock "$QA_NUM_LOCK"` (harness a7e7386; a no-op on Linux / macOS), and KP_Left,
   KP_Prior ... work too, so anim-numpad-keys runs on Windows. The Num Lock key itself must go by **virtual key**
   (wVk 0x90, scan 0x45, extended): as a scan code E0 45 is no key at all (harness 34eaa25).

Found 2026-11-19 (overnight fleet run, all fixed on `qa-night-fixes`):

5. **`os.system(...)` in a test's python** runs through cmd.exe, which takes no single quotes. The
   reference PNGs were never written ("compare: compare:"). Use `subprocess.run([...])` with a list.
6. **A path written into generated code** (the BAS exporter test's `_SAVEIMAGE "$QF_WORK/out.png"`) is
   never translated, the same as rule 3. Use `native_path`.
7. **DRAW reports native paths back** (`SWAT ... C:\...\DRAW\SWATCHES/x.gpl`), so comparing them with
   `$SW_MINE` or `*/SWATCHES/*` fails on the path form alone. Convert once at the read site with
   `cygpath -u` (sw_read).
8. **Timing:** each driver call costs ~70 ms, so a `click` is ~0.5 s. Two `middle_click`s never make a
   DRAW double click (0.4 s), so send `raw_seq move .. sleep 80 down 2 sleep 60 up 2 sleep 70 down 2 sleep 60
   up 2`, as the core `double_click` does. "Read, sleep, read again" can also stretch to a whole animation
   loop, so poll instead. Reading a dump while DRAW rewrites it can find the line missing, so retry
   (sw_dragstate).

9. **Typed text starting with `/`** was turned into a Windows path by the driver: `/5` arrived as
   `C:/Program Files/Git/5`. A path now needs a second slash (2026-12-17).
10. **A poll that starts a process per look** misses a state that lasts 0.3 s (anim-soundtrack). Read the dump
   with a `while read` loop (`st_snd` there).
11. **A drag held against a window edge too long** makes DRAW let go of the snap on purpose
   (`FPANEL_SNAP_HOLD`), so a slow driver reads as "no snap" (dock-float-layers).
12. **Two snapshots compare only at one size**: the same w x h for both `snap_region` calls (a 2-px growth read as
   "sizes differ?" on Windows and macOS).
13. **The runner clone has DRAW.exe only**, not what `make` leaves beside it: `native/ux_link.a` + `.bi` (a path in
   it) were missing, so code-layer-standalone's program did not build. farm-check copies them now (2026-12-18).
14. [macOS] a region snapshot had an alpha channel, and `%[fx:mean]` counts it (black read 63): harness f8474f6.
   ImageMagick prints counts from 1e6 as `1.1422e+06`: `-precision 15` (087661a).
15. **A picture that moves never settles**, so a plain `snap_region` waits its whole 1 s: two snaps of a 0.4 s loop
   came out three loops apart, the same picture ("frozen" palette-cycle-strip, every OS). `QA_SNAP_NOW=1 snap_region`.
16. **An outside program's output** (an editor's log) comes after DRAW has settled: poll for it (textmode-editors).
17. [Windows] **A background loop that imitates DRAW writing a file** must use builtins: each `sleep` / `date` / `cat`
   is ~50 ms, so a file "empty for 60 ms" is empty for 0.3 s (instance-stale-slot, 2026-12-24). And "no compiler"
   needs `USERPROFILE` elsewhere too: daw has one in `%USERPROFILE%\git\qb64pe` (layer-effects).

**How to apply:** when a test passes on Linux and fails on Windows with "0 frames", an empty list, or an
"X, wanted X" that looks identical, suspect these before DRAW. In a new test, wrap any path that goes into a
file with `native_path`. See also [[qa-harness-toolkit]] and [[thinkpad-two-windows-profiles]].
