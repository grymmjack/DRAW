---
name: never-search-whole-disk
description: Never run find / (or any search reaching /media, /mnt, ~ as a whole); look in the repo first, then ask Rick
metadata:
  type: feedback
---

[Linux] Never search from `/`, `/media`, `/mnt` or all of `$HOME`. On 2026-12-25 a `find / -iname 'apple2.gpl'`
ground on Rick's slow 10 TB USB drive for over 21 minutes; the palettes were in `ASSETS/PALETTES` all along.

**Why:** it hammers a slow external drive (noise, wear, everything else waits). Rick: "just ask me? lol. and
anyway it's in the ASSETS dir".

**How to apply:** `git ls-files | grep -i NAME` first, then the one folder it belongs in (`~/.local/share/DRAW`,
`~/.config/DRAW`, a named checkout) with `find DIR -xdev -maxdepth N` under `timeout 20`. Not there: ask Rick.
See [[qa-farm-machine-traps]].
