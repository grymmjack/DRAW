---
name: qa-runs-outside-vscode-workspace
description: Run long QA suites from the DRAW-rerun worktree, not ~/git/DRAW - a run rewrites QA/.dock-dump.txt ~20x a second inside the open VS Code workspace (suspected VS Code hangs)
metadata:
  type: feedback
---

[Linux] 2026-12-11: Rick's VS Code went "The window is not responding" three times in one evening, each
time while a QA suite ran from `~/git/DRAW` (the folder VS Code has open). Measured: one test rewrites
`QA/.dock-dump.txt` ~21 times a second (peak 43), plus `QA/DRAW.qa.cfg` per launch and the 35 MB
`DRAW-qa.run` copy per run - all gitignored, all still watched. A 2.5 h suite = ~150k change events.
Not proven to be the cause (Rick had also just updated VS Code), but it is the one heavy thing that
coincided every time.

**Why:** a hung editor is Rick's whole working session; a reboot also wiped the session scratchpad.

**How to apply:** long or broad QA runs go through the DRAW-rerun worktree (`~/git/DRAW-rerun`, not
in any VS Code workspace - check `~/.config/Code/User/workspaceStorage/*/workspace.json`); copy new
untracked tests there first. One suite at a time, `nice`. A single short test from `~/git/DRAW` is
fine. Related: [[one-local-qa-run-per-checkout]].
