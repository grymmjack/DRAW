---
name: one-local-qa-run-per-checkout
description: Never run two QA runs at once - same checkout or another one (shared instance registry, qa-harness results) - every DRAW writes the same QA/.dock-dump.txt, so each test reads the other DRAW's dock state (and the second run's DRAW got killed mid-test)
metadata:
  type: feedback
---

[Linux, 2026-11-20] A single anim-lightbox run started beside a 22-test dock batch (both in ~/git/DRAW,
each on its own Xvfb) wrecked both: DOCK_DUMP=QA/.dock-dump.txt is relative to the DRAW root, so both
DRAWs wrote one file - dock-native-pen read "pen hidden" while its own screen showed the pen docked
(looked like a frozen-screen bug), anim-lightbox read "current 0 / panes 0", and the pen test's DRAW
then "died" mid-test.

[Linux, 2026-12-08] **Other checkouts collide too.** A suite from ~/git/DRAW-kwcompat (another session)
overlapping one from ~/git/DRAW gave 75 bogus failures: `runtime error 52 in INSTANCE.BM:162` (the
multi-instance registry lives in the user's data dir, shared by every checkout), crashes, empty dumps.
Both runs also share qa-harness's `results/` (screenshots, `draw-qa-workspaces`). Before starting a
run, check `ps -eo pid,etime,args | grep draw-qa` (or `./DEV/qa-dash.sh --once`) and wait for any other
run, whichever checkout it is from; if one starts during yours, rerun the tests that overlapped it.

**Why:** separate Xvfb displays isolate the windows, not the files under QA/ (dump, QA cfg copies,
workspaces dir).

**How to apply:** chain local runs in one background script (or wait on the runner's PID) - one at a
time per checkout. A second run in parallel needs a separate worktree. If a result looks impossible
(dump disagrees with the screenshot), first check nothing else was running. Related:
[[wait-for-qa-run-by-pid]], [[feedback-tests-in-background]].

[Linux, 2026-12-09] **An isolated second run works** (verified beside a 704-test suite): a separate
worktree (`~/git/DRAW-rerun`, own QA/.dock-dump.txt + inputs.log) AND `TMPDIR=<own dir>` (the
harness's console log is `${TMPDIR:-/tmp}/draw-qa-console.log`) AND `QA_RESULTS_DIR=<own dir>`
(screenshots, workspaces, and the per-launch `draw-cache` that holds the instance registry).
Still shared: DRAW's crash-log folder (~/Desktop/DRAW-log/DRAW-crash-logs) - a crash in one run
fails the other's "no runtime errors trapped" check, so match a crash report's time / command line.

