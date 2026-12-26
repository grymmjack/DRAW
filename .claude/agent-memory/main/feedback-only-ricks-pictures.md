---
name: feedback-only-ricks-pictures
description: New Image SYSTEMS (and similar art slots) use only Rick's hand-drawn pictures; a missing one shows as text, never a Claude-made stand-in
metadata:
  type: feedback
---

Rick, 2026-12-07: "do not use that crappy one you made, only use mine, any that are missing just
show as text - then i will make them." The New Image SYSTEMS tiles now carry only his pictures
(`ASSETS/THEMES/DEFAULT/IMAGES/NEW-IMAGE/SYSTEMS/`, names with capitals and spaces, e.g.
`IBM PC-AT`). A preset with no picture of his has no `ICON=` line, and its tile shows its name.
The generated set from `DEV/new-image-icons/` is retired, except `pico-8` and `tic-80`: Rick had
those restored the same day ("those were fine").

**Why:** he draws these himself and doesn't want generated placeholders standing in for his art.

**How to apply:** never generate, reuse or point a preset at a non-Rick picture. When he saves a
new one, scope the change exactly as he says. "replace the pc-at" then meant the EGA tiles only:
he corrected it to "leave the ibm pc one, just the at ones for ega", then CGA = his `IBM PC`.
Check where an ICON is shared before repointing it, and ask if the scope is unclear. See
[[feedback-rick-builds-same-checkout]] for finding his pictures in `DRAW Systems Icons.draw`.

**Exception (Rick, 2026-12-25):** "can you try creating the systems images that we need - use ANSI 32
palette. Adhere to similar designs", then "keep them all" after seeing the sheet. The 23 missing SYSTEMS
pictures are Claude's, made as proposals first (`DEV/new-image-icons/systems-proposals/`). The rule stands
for everything else: draw only when he asks, show proposals, install only what he keeps, never touch his.
