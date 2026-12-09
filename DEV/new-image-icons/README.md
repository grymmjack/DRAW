# NEW IMAGE: the SYSTEMS tab's icons

PNGs up to 32 x 32 in `ASSETS/THEMES/DEFAULT/IMAGES/NEW-IMAGE/SYSTEMS/` (centred in a 32 x 32
slot), picked by a preset's `ICON=<name>` line (`ASSETS/PRESETS/NEW-IMAGE/SYSTEMS/*.nip`). A
theme can override any of them with its own `IMAGES/NEW-IMAGE/SYSTEMS/<name>.png`.

2026-12-06: Rick drew 15 of them by hand (`Amiga`, `Apple ][e`, `Apple Mac`, `Atari 800`,
`Atari 2600`, `Atari ST`, `BBC Micro`, `C=64`, `Gameboy`, `IBM PC`, `NES`, `SNES`, `Teletext`,
`VIC=20`, `ZX Spectrum`, later `SEGA Genesis`); they replaced the generated ones and the presets' `ICON=` lines name
them. `place.sh` below writes the OLD names - never re-run it now.

How the first set was made (2026-12-04) - a starting point to redraw by hand, so do not
re-run this over icons that have been touched up:

- 21 are pixelated from Rick's copy of the EmuMovies "Emulation Icons - Computers,
  Consoles, Handhelds" set (256 px `.ico` photos, by kdurham68): the largest frame of each
  `.ico`, trimmed, then `pixelate.sh <src.png> <out.png> 24 10` (Kuwahara to flatten the
  photo, box-filter down to 22 px, more saturation, hard alpha, 10 colours, a 1 px dark
  outline).
- ansi, teletext, pico-8 and tic-80 have no picture in that set and are drawn by
  `extra_icons.py <outdir>` in the same style.
- `place.sh <icondir> <assetdir> <presetdir>` copies them to their names and writes the
  `ICON=` lines.

Retired (Rick, 2026-12-07): DRAW ships only Rick's own hand-drawn pictures, so none of this
set is used any more except `pico-8` and `tic-80` (Rick asked to keep those); a preset without one of his shows its name. Kept for the record - see
`ASSETS/THEMES/DEFAULT/IMAGES/NEW-IMAGE/SYSTEMS/README.md` for what each preset shows now.
