---
name: qa-farm-machine-traps
description: What made farm QA runs fail for the machine's sake, not DRAW's (2026-12-23/24, full run on titan / mac / daw) - check these before calling a farm failure a bug
metadata:
  type: project
---

- [Windows] DRAW reads `%APPDATA%` / `%LOCALAPPDATA%`; a test that starts DRAW with only `XDG_*` / `HOME` moved used (and wrote) the account's real settings. daw's has `DEFAULT_LAYER_BG_COLOR=000000FF`, so exports were opaque. Set `APPDATA`, `LOCALAPPDATA`, `DRAW_DATA_DIR` as well; `qa-no-os-tools-in-tests.sh` guards it.
- [Windows] windows.h / MinGW macros break a header with names `near`, `far`, `FAR`, `IN`, `OUT`, `DOUBLE`, `POINT`, and `long` is 32 bits (`1L << 40`). `DEV/check-native-win.py` (run by make) catches them.
- [Windows] A `/tmp/...` path inside a FILE (a generated program) or compared with what DRAW shows needs `native_path`.
- [Linux] titan (i7-3770, software GL): `QA_FARM_ENV='QA_JOBS=2 QA_VIDEO=0'`; 4 workers with video starved it (lost clicks, time-outs). Re-check its failures on gyromite.
- [Linux] titan's compiler is `~/git/QB64pe` (capitals): farm-check passes `QB64PE=`; before, compiler tests passed in 0-1 s because they skipped.
- [macOS] DRAW.qa.cfg there has DISPLAY_SCALE=1 and tests tagged QA-DISPLAY-SCALE 2 are skipped - a clean mac run says nothing about them.
- daw's WSL clock was ~12 min slow: compare `status.json` times with its own `date`, not ours.
- `DEV/farm-check.sh` is read by bash while it runs: edit a copy and `mv` it over.

**Why:** hours went into telling these from bugs. **How to apply:** a farm-only failure is checked here first, then against this list. See [[qa-harness-toolkit]].

[Linux] titan and the full suite (2026-12-30): `-j 4` put its 8 threads at load 22, a test of 130 s took 772 s and ran into the 240-300 s limits - its failures were noise. `farm-check.sh qa` there runs one test at a time (12 h for all). The full suite belongs on the local machine: `-j 8`, about 40 min for half of it, with nothing else going on.
