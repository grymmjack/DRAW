---
name: cfg-key-dock-prefix
description: A DRAW.cfg key starting DOCK_ never reaches CONFIG_apply_key%'s SELECT - it is taken as part of the dock arrangement
metadata:
  type: project
---

`CONFIG_apply_key%` (CFG/CONFIG.BM) sends **every key starting `DOCK_`** (except `DOCK_DUMP`) to the dock
arrangement snapshot (`CFG_DOCK_SPEC`, via `DOCK_snap_set$`) and exits before its big `SELECT CASE`.
A new setting named `DOCK_SOMETHING` therefore loads from neither the cfg nor `--option`, and nothing
warns: `--options-list` still shows it (that list reads `DRAW.cfg.default`).

Shipped for an hour on 2026-12-22: the dock handle dwell was `DOCK_HANDLE_DWELL`, became
`PANEL_HANDLE_DWELL` (the old name is still read, mapped before the prefix check).

**Why:** the arrangement keys are `DOCK_CUSTOM`, `DOCK_LEFT_n`, `DOCK_RIGHT_n`, `DOCK_FLOAT_name`...,
handled by prefix.
**How to apply:** name dock-related settings `PANEL_*` (or anything but `DOCK_`). If a test's QA-OPTIONS
value seems ignored, check the key is not swallowed by a prefix branch above the SELECT.
Related: [[qa-harness-toolkit]].
