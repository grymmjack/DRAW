# QA: DRAW's tests

The tests start DRAW, press its keys and buttons, and compare pictures of the screen. The harness
is [qa-harness](https://github.com/grymmjack/qa-harness), checked out at `~/git/qa-harness` (or
where `QA_HARNESS` says): its README has the tools it needs on each system and the whole list of
options. `draw-qa.sh` here only passes everything on to it.

**It tests `DRAW.run`: build first** (`make`), or name another binary in `DRAW_BIN`.

```bash
cd QA
./draw-qa.sh                       # every test (more than 1000)
./draw-qa.sh tests/smoke.sh        # one
./draw-qa.sh -j 6 tests/snap-*.sh  # six at a time
./draw-qa.sh --changed             # those your uncommitted changes touch (--changed BASE: since BASE)
./draw-qa.sh --changed-plan        # the same list with reasons, nothing runs
./draw-qa.sh --rerun-passed ...    # also the ones that passed before
./draw-qa.sh --onscreen ...        # watch it, on your own screen
./draw-qa.sh --help
```

[Linux] runs are offscreen (Xvfb). **[macOS] [Windows] there is no offscreen: a run takes the mouse
and the screen of that machine.** Start those with `DEV/farm-check.sh`.

Watch and look back: `DEV/qa-dash.sh` (live), `DEV/qa-stats.sh` (every run so far),
`DEV/qa/qa-doctor.sh` (is the harness itself in order).

## What is here

| Path | |
|---|---|
| `tests/` | one file a feature |
| `*-lib.sh` | helpers for tests of one part of DRAW (menus, docks, file window ...); a test includes them itself |
| `fixtures/` | files the tests open |
| `unit/` | QB64-PE programs that test a module without DRAW's window; the compile line is at the top of each |
| `cli-smoke.sh`, `keymap-presets.sh` | run by themselves, not through `draw-qa.sh` |
| `known-failures.txt` | tests that fail for a known reason, one a line |
| `DRAW.qa.cfg` | the settings every test starts with, made from `DRAW.cfg.default` for each run: your own are never used or changed |
| `results/`, `screenshots/`, `snapshots/` | what a run leaves; not in git |

## Writing a test

Every test gets a DRAW of its own, freshly started. `tests/my-feature.sh`:

```bash
#!/bin/bash
# QA-OPTIONS: SELECTION_BAR=TRUE
snap_region 100 100 200 150 before; A="$SNAP_RESULT"
drag 120 120 250 200
snap_region 100 100 200 150 after; B="$SNAP_RESULT"
assert_regions_differ "$A" "$B" "the brush drew a stroke"
assert_no_crash
```

Coordinates are DRAW's own pixels (before the display scale). Take them from the code that draws
the thing, or from the state DRAW writes with `DOCK_DUMP` (see `dock-lib.sh`), not from a
screenshot.

| Helper | |
|---|---|
| `click X Y [btn]`, `right_click`, `double_click`, `drag X1 Y1 X2 Y2 [btn]` | the mouse |
| `scroll_up X Y`, `scroll_down X Y` | the wheel |
| `key ctrl+z ...`, `type_text "..."` | the keyboard |
| `wait_for SECS "why"` | waits until DRAW has settled, at most SECS (the full time when the reason names a clock: tooltip, play, timer ...) |
| `wait_real SECS` | always the full time |
| `snap_region X Y W H label` | a picture of that part of the window, its file name in `$SNAP_RESULT` |
| `assert_regions_differ A B "..."`, `assert_regions_same A B "..."` | compare two of them |
| `assert_no_crash`, `assert_window_title "..."`, `screenshot label` | |
| `pass`, `fail`, `skip`, `info`, `warn` | your own checks |

Lines at the top of a test:

| Line | |
|---|---|
| `# QA-OPTIONS: KEY=VALUE ...` | DRAW.cfg settings for this test |
| `# QA-OS: linux macos`, `# QA-OS: !windows` | where it runs |
| `# QA-LAUNCH: self` | the test starts DRAW itself, with its own arguments |
| `# QA-TIMEOUT: 200` | seconds it may take |
| `# QA-SYNC: off` | waits take their full time |
| `# QA-DISPLAY-SCALE: 2` | needs that display scale |

**Many unrelated tests fail with "regions are identical"?** The clicks or the pictures are off, not
DRAW. Run `tests/harness-calibration.sh`. With `--developer`, `inputs.log` says whether DRAW got
the input.
