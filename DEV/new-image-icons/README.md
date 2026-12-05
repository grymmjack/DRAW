# NEW IMAGE: the SYSTEMS tab's icons

24 x 24 PNGs in `ASSETS/THEMES/DEFAULT/IMAGES/NEW-IMAGE/SYSTEMS/`, picked by a preset's
`ICON=<name>` line (`ASSETS/PRESETS/NEW-IMAGE/SYSTEMS/*.nip`). A theme can override any of
them with its own `IMAGES/NEW-IMAGE/SYSTEMS/<name>.png`.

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

Which picture each preset uses: CGA = ibm-pc; EGA 1-4, VGA, SVGA = ibm-pc-at; Atari 400
and 800 = atari-800; the three Atari ST and three Amiga presets share theirs.
