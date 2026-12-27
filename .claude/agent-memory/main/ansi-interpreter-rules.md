---
name: ansi-interpreter-rules
description: How DRAW reads ANSI files (wrap rule, clear on open, ansimation detection) and how it was checked against kaleidotron (2026-12-27)
metadata:
  type: project
---

Two interpreters, one set of rules: `INPUT/ANS-PARSE.BM` (the page) and `native/ansi_play.h` (the modem preview, any byte). Rules follow kaleidotron's `decode/ansi.rs`.

- A full row wraps before any byte but CR / LF, **a colour code too**: "80 characters, ESC[0m, CR LF" = a blank row. DRAW used to skip that ("spurious double advance"). Checked on 960 local .ans files: 46 with a SAUCE row count come out different, all 46 nearer with this rule.
- Except when EVERY full row with a colour after it has its line end then too and none runs on (`apl_lines`: files made by today's tools, DRAW's test fixtures; always for UTF-8): then the line end is the row's own. 0 of the 960 are such.
- `ESC[2J` counts on opening (the last screen is the page), unless nothing would be left.
- One difference left from kaleidotron: a cursor-forward past column 80 keeps the rest (DRAW) / starts at column 0 (kaleidotron); 2 files.
- `apl_moves`: 4 of the 960 count as ansimations (a clear in the middle, 160 cells redrawn late, 60 cursor saves in a row).

**How to apply:** change both together, then compare again: compile kaleidotron's `ansi.rs` with rustc through `#[path]` modules and hash the frames (a byte step), same font bits for both. Related: [[modem-preview]]
