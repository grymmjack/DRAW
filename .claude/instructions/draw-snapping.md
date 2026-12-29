# Snapping (`TOOLS/SNAP-FIND`, `TOOLS/SNAP` `SNP_`, actions 4000-4009)

Plan: `PLANS/SNAPPING-AND-BRUSH-PAINT.md`.

- Pure part `TOOLS/SNAP-FIND` (`SNP_add` / `SNP_near#` / `SNP_near_box#`, unit `QA/unit/snap-unit.bas`), glue `TOOLS/SNAP`.
- **Ask `SNP_grid%` / `SNP_px%` / `SNP_smart%` / `SNP_char%`, never the raw switch** (ALL SNAPPING turns them all).
  `SNP_angle%` / `SNP_turn%` for the angle keys.
- Objects: `SNP_build` makes the lists while no button is down. A drag asks `SNP_pull_point%` / `SNP_pull_box%`. On
  release `SNP_mouse` holds B1 one frame longer (`SNP.take`), so the tool lands on the marked point.
- Edit bar section: `SNP_bar_add`.

Dump `SNAP`. QA `snap-objects.sh`, `snap-bar.sh`.
