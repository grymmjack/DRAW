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
