---
name: qa-test-gestures-that-lie
description: QA gestures that look right but do something else - `key ctrl` then `click` is no Ctrl+click, canvas_focus on a group child selects the group, a dialog eats the keys after it; find them with a history probe + the failure video
metadata:
  type: project
---

Found 2026-12-16 taking apart layer-groups.sh, which failed on Linux, Windows and macOS
("Redo group-from-selection should restore group in panel") since 12-08. DRAW was right;
the test had been passing by accident and frame sync's faster pace exposed it.

- **`key ctrl` then `click` is not a Ctrl+click**: `key` presses and lets go. Use
  `ctrl_click` / `shift_click` / `with_mods MODS click` (core/input.sh). Here only one layer
  got grouped, so every row the file assumed afterwards was one off.
- **`canvas_focus` (Move tool + a canvas click) after picking a group's child selects the
  GROUP**: a Move click on a child is a linked move of the whole group, and `MOVE_reset`
  ends it with `LAYERS_select` of the group header (TOOLS/MOVE.BM, `GROUP_ORIGIN`). Focus
  the canvas first, then pick the layer.
- **Painting on a group opens the CANNOT DRAW ON A GROUP alert** (QA cfg
  GROUP_DRAW_NOTIFY=TRUE), and the alert eats the next keys - Ctrl+Z / H then never reach
  DRAW and every later undo count in the test is off.
- **Count undo steps against what DRAW really recorded**: actions that silently did nothing
  (an ungroup on the wrong row) hid the test's miscount for months.

How it was found (reuse this):
1. `--developer` run, then `grep action= inputs.log` - a Ctrl+Z with no `[FIRE] ... Undo`
   means the key went somewhere else.
2. A throwaway probe build (`make BASENAME=DRAW-x`, revert the source right after) that
   appends each undo / redo record (idx, cur, cnt, kind, seq, layer id) to a file in
   HISTORY_undo / HISTORY_redo - the real stack, no guessing.
3. The failure video (`results/videos/<test>.mkv`, Linux) - `ffmpeg -ss T -i ... -frames:v 1`
   at the times in `<test>.timeline.tsv` showed the alert.
4. A bisect over DRAW builds pointed at unrelated TEXTMODE commits: timing, not code -
   treat a bisect of a UI test with suspicion when the candidates cannot touch the feature.

Crash reports: DRAW writes them to `DRAW_CRASH_DIR` when set (e4ee3a45); the harness gives
each run / -j worker its own `<results>/crash-logs` (qa-harness 96836b7). Before that the
shared `<Desktop>/DRAW-log/DRAW-crash-logs` made a crash of another run (the bisect builds)
fail drag-drop-settings with "new crash report". See [[qa-driving-draw-reliably]],
[[qa-harness-toolkit]].
