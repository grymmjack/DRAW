---
name: retro-machine-formats
description: the SYSTEMS export formats (native/retro_sys / _tiles / _micros), how they were checked in emulators, dither traps
metadata:
  type: project
---

Every machine of the EXPORT dialog's SYSTEMS tab has a format since 2026-12-27 (branch suite-fixes); the list of
what an emulator confirmed and what is only written + read back is in PLANS/EXPORT-DIALOG.md.

- [Linux] `DEV/retro/emu-shot.sh CORE FILE OUT.png [FRAMES]` = one picture from a RetroDECK core. flatpak takes
  DISPLAY from its launcher, so it is set before `flatpak run`; without `--nodevice=dri` RetroArch goes to KMS.
  VICE's C=128 needs its 64K video memory option for DRAW's 80 column program.
- Dither with a palette of only grays: take the color out of the picture first (`rfm_gray`), or no two grays ever
  mix. Bayer: the partner color is searched further and further on the other side, one step is not enough.
- A cell is "one color" by the DITHERED pixels, never by the plain ones: that turned dither off in flat cells.
- A QA test that writes several formats gives each its own name: `.bb1` and `.chr` both put a `.pal` beside
  themselves and the second is refused, rightly.
- `DEV/retro/samples.sh [REGEX]` makes `SAMPLES/SYSTEMS/` (one picture in every format; `DRAW_BIN=` another build);
  each file's `retro` command is in that folder's README. A new format = a line there and in the README.
- [Linux] Checking an export on a machine: `retro-loadvideo SYSTEM FILE OUT.mp4` in ~/git/retro-lab compares the
  screen with the file. `retro-shot` runs one after another only (two at once took each other's display: the
  TIC-80 shot showed the Apple); BBC (b2) clashes on a port too. Flatpak emulators (TIC-80) cannot see /tmp:
  give `RETRO_ROOT` a folder under ~/.cache.
- Checking a reader: decode every file of retro-lab's `samples/` (5786) and look at a contact sheet, not only at
  the count: 24 `.pnt` "read" were noise. An extension is never enough; test a length or a fixed byte too.
