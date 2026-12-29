# MAKE-DSET: a Drawer set from a folder of pictures

A command-line program, `UTILS/MAKE-DSET.BAS`, that writes `.dset` files (sets for DRAW's
Drawer) from a folder of `.png`, `.bmp` or `.jpg` files. For Photoshop and GIMP gradients and
patterns see [UTILS/GRD2DSET-README.md](../UTILS/GRD2DSET-README.md).

```bash
qb64pe -w -x -o UTILS/MAKE-DSET.run UTILS/MAKE-DSET.BAS

UTILS/MAKE-DSET.run [-b|-p|-g] [-d] <folder>
UTILS/MAKE-DSET.run -d <input.dset> [output.dset]
```

| Flag | What it does |
|---|---|
| `-b` | a brush set (the default) |
| `-p` | a pattern set |
| `-g` | a gradient set |
| `-d` | gray instead of color, transparency kept. On a `.dset`: writes `<input>-desaturated.dset` |

The pictures are taken in name order, 30 a file, and the file is named after the folder and put
in it: `sprites.dset`, or `sprites1.dset`, `sprites2.dset` ... for more than 30. A picture that
does not load leaves its slot empty.

To load a set: right-click the Drawer, **LOAD DRAWER SET (.dset)**. To have it at every start,
in DRAW.cfg (a path from DRAW's folder, or a full one):

```ini
DEFAULT_DSET_BRUSHES_FILE=ASSETS/DSETS/BRUSHES/my-brushes.dset
DEFAULT_DSET_PATTERNS_FILE=
DEFAULT_DSET_GRADIENTS_FILE=
```

## The .dset format

Everything little-endian, the pictures inside the file.

**Header, 10 bytes**

| Field | Type | Value |
|---|---|---|
| Magic | `STRING * 4` | `"DST1"` |
| Version | `INTEGER` | `1`, or `2` with gradient records |
| Mode | `INTEGER` | `1` brush, `2` pattern, `3` gradient |
| Selected slot | `INTEGER` | from 1 |

**30 slots**, each:

| Field | Type | |
|---|---|---|
| hasImage | `INTEGER` | -1, or 0 for an empty slot (then nothing more) |
| width, height | `INTEGER` x 2 | |
| pixels | `_UNSIGNED LONG` x w x h | BGRA bytes, row by row, not compressed |

**After the slots** DRAW may write more. A reader that stops here still gets the 30 pictures:

- Version 2: a gradient record a slot (stops, FG / BG, name, dither): `DRAWER_put_grad_record` in
  `GUI/DRAWER.BM`.
- `DSX1`: the slots past 30 (the Drawer has 96).
- `DSP1`: which pixels of a pattern are FG and BG ink.
- `DSA1`: the cels of AnimBrushes (`TOOLS/ANIM-BRUSH.BI`).

MAKE-DSET writes version 1. Its `-d` refuses version 2 sets (gradients saved by DRAW), and of the
others it copies only the 30 slots.
