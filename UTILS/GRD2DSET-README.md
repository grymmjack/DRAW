# Photoshop and GIMP files to DRAW's Drawer

<!-- films: 5.02 5.04 -->
<a href="https://youtu.be/_UqAoA5U9_g" title="Your brush drawer"><img src="../docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Your brush drawer](https://youtu.be/_UqAoA5U9_g) · <a href="https://youtu.be/Ga1c2iNWcko" title="Gradients for painting"><img src="../docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Gradients for painting](https://youtu.be/Ga1c2iNWcko)
<!-- /films -->

Two Python scripts that write `.dset` files, the Drawer's sets:

| Script | Reads | Writes |
|---|---|---|
| `grd2dset.py` | Photoshop gradients `.grd` (v3 and v5), GIMP / Krita gradients `.ggr` | gradient sets |
| `pat2dset.py` | Photoshop patterns `.pat` | pattern sets (`-m brush` / `-m gradient`: the other kinds) |

Python 3.6 or newer. `--png` also needs [Pillow](https://pillow.readthedocs.io/): `pip install Pillow`.

To load a set in DRAW: right-click the Drawer, **LOAD DRAWER SET (.dset)**. To have it at every
start: `DEFAULT_DSET_GRADIENTS_FILE=` (or `_PATTERNS_`, `_BRUSHES_`) in DRAW.cfg, with the path.

## Gradients: grd2dset.py

```bash
python3 UTILS/grd2dset.py <input.grd|input.ggr> [options]
```

| Option | What it does | Default |
|---|---|---|
| `-o DIR` | where the `.dset` files go | beside the input |
| `-l` | only list the gradients | |
| `--png DIR` | also write each gradient as a PNG | |
| `--width N` | ramp width in pixels | 256 |
| `--height N` | ramp height in pixels | 1 |

```bash
python3 UTILS/grd2dset.py "My Gradients.grd" -l
python3 UTILS/grd2dset.py "My Gradients.grd" --png ./previews
python3 UTILS/grd2dset.py fire.ggr -o ASSETS/DSETS/GRADIENTS
```

- 30 gradients a file. Up to 30: `NAME.dset`; more: `NAME1.dset`, `NAME2.dset` ...
- Each slot has the ramp as a picture and the gradient's own stops (up to 16), so DRAW can edit
  it. Foreground and background stops stay FG and BG: they follow the colors you paint with.
- Colors in RGB, HSB, CMYK, Lab and gray are turned into RGB, midpoints and transparency
  are kept. Book (spot) colors come out black.
- Noise gradients come out as gray placeholders.

## Patterns: pat2dset.py

```bash
python3 UTILS/pat2dset.py <input.pat> [-o DIR] [-m MODE] [-l] [--png DIR] [--max-size N] [--desaturate]
```

Patterns larger than `--max-size` (256 pixels) are left out. `--desaturate` makes them gray.

## Reference

- [The file formats](../DEV/MAKE-DSET-README.md) of a `.dset`, and MAKE-DSET, which makes one from a folder of pictures
- [GRD format](https://www.selapa.net/swatches/gradients/fileformats.php), [PAT format](https://www.selapa.net/swatches/patterns/fileformats.php)
- [Adobe Actions descriptor format](http://www.adobe.com/devnet-apps/photoshop/fileformatashtml/#50577411_pgfId-1059252) (GRD v5 uses it)
