---
name: qa-own-data-folder
description: QA runs use a copy of DRAW's data folder; effect windows start without last used values; what to suspect when an effect test "changes nothing"
metadata:
  type: project
---
Since 2026-12-27 (qa-harness DRAW adapter `adapter_pre_launch`) every run, serial farm runs too, has
`XDG_DATA_HOME=$RESULTS_DIR/data`, a copy of the machine's DRAW data folder, and `.last` files under
`EFFECTS/` go before each test.
**Why:** [macOS] the farm's runs wrote into the Mac's real `~/.local/share/DRAW`; CRYSTALLIZE opened with
CELL SIZE 200 from an earlier suite ("regions are identical").
**How to apply:** a test binary outside the checkout (`DRAW_BIN=/tmp/...` in a serial run) writes its
`QA/.dock-dump.txt` beside itself: serial runs need `DRAW.run` in the checkout. The hosts get the new
harness at their next `farm-check.sh qa` start. See [[qa-harness-toolkit]].
