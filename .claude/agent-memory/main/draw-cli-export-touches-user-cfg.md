---
name: draw-cli-export-touches-user-cfg
description: [Linux] A scripted `DRAW.run FILE --export OUT` rewrites the user's own DRAW.cfg (RECENT_FILE_1 = FILE, CRLF kept) - run it with scratch XDG_CONFIG_HOME / XDG_DATA_HOME / XDG_CACHE_HOME
metadata:
  type: feedback
---

[Linux, 2026-12-17] `DRAW.run art.png --export art.lbm` (even under Xvfb, exits by itself)
writes the user's `~/.config/DRAW/DRAW.cfg` on the way out: the opened file becomes
`RECENT_FILE_1` and the rest shift down (a full list loses its last entry). Three scratch
round-trip exports put a scratchpad path at the top of Rick's RECENT FILES; fixed by hand
(the cfg is CRLF - rewrite with `newline=''`, or every line changes).

**Why:** the batch / export paths still run DRAW's normal quit, which saves the config.

**How to apply:** any script or test that runs DRAW outside the QA harness sets
`XDG_CONFIG_HOME=$tmp/config XDG_DATA_HOME=$tmp/data XDG_CACHE_HOME=$tmp/cache` (CORE/PATHS
honours them) - as retro-lab's `bin/retro-roundtrip` does. The QA harness already pins its own
config. Also: `--export .lbm` maps the picture to DRAW's *current* palette, not the PNG's own
(a 16-colour indexed PNG came out 32 colours, half its pixels changed) - pass `--palette x.gpl`.
Also (fixed 2026-12-17, OUTPUT/BATCH): `--export` now takes the text-art formats (.seq .ans ...)
and renders dirty text layers first - before, the PNG of a .seq / .ans document was fully transparent.
Related: [[retro-lab]].
