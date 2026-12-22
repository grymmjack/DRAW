---
name: qb64-proportional-font-monospace
description: _LOADFONT ... "MONOSPACE" on a proportional TTF pads every glyph to the widest one (gaps); _FONTWIDTH is 0 without it - measure with _PRINTWIDTH
metadata:
  type: reference
---

[Linux, observed 2026-12-22; QB64-PE behaviour, likely all OSes] Loading a proportional TTF (Tiny5, Minecraftia) with `_LOADFONT(f, sz, "MONOSPACE")` gives every character the widest glyph's cell, so text shows wide gaps between letters (Rick saw it in the QB64 SOURCE CODE panel). Loaded without MONOSPACE, `_FONTWIDTH(h)` returns **0** - any `k * cellWidth` layout breaks; place text by `_PRINTWIDTH` of what precedes it and cut long text by measuring (`_PRINTWIDTH` uses the `_DEST`'s `_FONT`: set it, measure, restore). Also `_FONTWIDTH` on handle 0 (a font not loaded yet) raises ERR 258 Invalid handle.

**How to apply:** a user-chosen font file for a code / list view → offer MONOSPACED on/off (DRAW: `CODE_VIEW_FONT_MONO`, GUI/CODE-VIEW `CODEV_shown$` / `CODEV_print_row`), and lay text out by measured widths. Related: [[menu-fires-on-press]] (same session).
