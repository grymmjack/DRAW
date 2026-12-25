#!/usr/bin/env python3
"""
kaleidotron-presets.py - CONVERT TO presets (.tcp) from kaleidotron's text-art
pixel FX presets (R4-55, Rick 2026-12-08: "do we have any in ~/git/kaleidotron
presets that i've made in the adjustment fx presets that we could use here?").

kaleidotron keeps its presets in <data>/kaleidotron/app.ron, key "pixelfx": a
RON list of FxPreset in a JSON string. The text-art ones are convert_method
7 (ANSI), 8 (PETSCII) and 9 (ASCII). What carries over:

  every kind   the adjustments, exactly (adjust_vals: brightness, contrast, gamma,
               shadows, highlights, posterize, hue, saturation, vibrance,
               [pixelate - no], sharpen, invert) - DRAW's gj_tc_adjust is a port
  ANSI         DITHER = 0.3 x shade_amount, SMOOTH = shade_smooth,
               DETAIL = 0.7 + shade_detail, the shades / halves / iCE,
               COLUMNS / ROWS = shade_fit_cols / rows (with shade_fit_chars, else FIT),
               FONT8 = shade_vga50, the half blocks (shade_half_on / _use: F5-F8
               = HB_UP / DN / LT / RT + USE_UP / DN / LT / RT), SWAP = shade_invert
  ASCII        the character set switches + colour / invert, COLUMNS / ROWS as
               ANSI, ONLY = ascii_chars (as hex, CP437), MAP = the hand-picked
               characters (ascii_mask) where the switches allow them, DETAIL = 0
               (DRAW's matcher by ink alone is kaleidotron's), INVERT turned round:
               kaleidotron puts ink where the picture is dark, DRAW where it is light
  PETSCII      GLYPHS = petscii_purity, AUTOSCREEN / SCREEN, LOWER = petscii_page,
               COLUMNS / ROWS = petscii_cols / rows, PALETTE = petscii_palette
               (kaleidotron's petmate / colodore / pepto / vice -> DRAW's 2 / 0 / 1 / 3)
  not at all   ANSI's palette (DRAW's ANSI layers are EGA), shade_f1-f3 (tone
               levels kaleidotron's matcher uses; DRAW's measures the glyphs), the
               ANSI / PETSCII glyph masks (empty so far), post FX, pixelate, the
               operation order (DRAW's is kaleidotron's default)

DRAW's ANSI matcher is not kaleidotron's, so a preset's look is close, not the
same; the adjustments are identical. ASCII's results are kaleidotron's.

    DEV/textconv/kaleidotron-presets.py                 # -> ASSETS/PRESETS/CONVERT/<KIND>/
    DEV/textconv/kaleidotron-presets.py --out DIR       # e.g. ~/.local/share/DRAW/CONVERT-PRESETS
    DEV/textconv/kaleidotron-presets.py --ron FILE      # another app.ron
    DEV/textconv/kaleidotron-presets.py --no-draw       # only kaleidotron's, not DRAW's own
"""
import argparse
import json
import os
import re
import sys

ADJ_KEYS = ["BRIGHTNESS", "CONTRAST", "GAMMA", "SHADOWS", "HIGHLIGHTS", "POSTERIZE",
            "HUE", "SATURATION", "VIBRANCE", None, "SHARPEN", "INVERT"]  # (None: pixelate)
NEUTRAL = {"BRIGHTNESS": 0, "CONTRAST": 0, "GAMMA": 1, "SHADOWS": 0, "HIGHLIGHTS": 0, "POSTERIZE": 0,
           "HUE": 0, "SATURATION": 0, "VIBRANCE": 0, "SHARPEN": 0, "INVERT": 0}
RANGE = {"BRIGHTNESS": (-1, 1), "CONTRAST": (-1, 1), "GAMMA": (0.1, 3), "SHADOWS": (-2, 2),
         "HIGHLIGHTS": (-2, 2), "POSTERIZE": (0, 16), "HUE": (-1, 1), "SATURATION": (-1, 3),
         "VIBRANCE": (-1, 3), "SHARPEN": (0, 4), "INVERT": (0, 1)}
KIND_OF = {"7": "ANSI", "8": "PETSCII", "9": "ASCII"}

# DRAW's own (tuned on its matchers); the first of each is the defaults
DRAW_PRESETS = {
    "ANSI": {
        "DRAW Default": {},
        "Blocks Only": {"GLYPHS": 0, "LIGHT": 0, "MEDIUM": 0, "DARK": 0, "DITHER": 0},
        "Whole Font": {"GLYPHS": 0.6, "DETAIL": 1.5},
        "80 Columns": {"COLUMNS": 80},
        "80 Columns 8x8": {"COLUMNS": 80, "FONT8": -1},
        "Punchy Colour": {"SATURATION": 0.6, "VIBRANCE": 0.5, "CONTRAST": 0.15, "SHARPEN": 0.5, "ICE": -1},
    },
    "ASCII": {
        "DRAW Default": {},
        "One Ink": {"COLOUR": 0},
        "Every Character": {"UPPER": -1, "BLOCKS": -1, "BOX": -1, "DETAIL": 1.5},
        "80 Columns": {"COLUMNS": 80},
    },
    "PETSCII": {
        "DRAW Default": {},
        "C=64 Screen": {"COLUMNS": 40},
        "Blocks Only": {"GLYPHS": 0},
        "Lower Case": {"LOWER": -1},
    },
}
DEFAULTS = {
    "ANSI": {"COLUMNS": 0, "ROWS": 0, "FONT8": 0, "DITHER": 0.3, "SMOOTH": 0.5, "DETAIL": 1, "GLYPHS": 0,
             "LIGHT": -1, "MEDIUM": -1, "DARK": -1, "HALVES": -1, "ICE": 0, "SWAP": 0,
             "SQUARE": 0, "HB_UP": -1, "HB_DN": -1, "HB_LT": -1, "HB_RT": -1,
             "USE_LIGHT": 0.5, "USE_MEDIUM": 0.5, "USE_DARK": 0.5, "USE_SQUARE": 0.5,
             "USE_UP": 0.5, "USE_DN": 0.5, "USE_LT": 0.5, "USE_RT": 0.5},
    "ASCII": {"COLUMNS": 0, "ROWS": 0, "FONT8": 0, "DITHER": 0, "DETAIL": 1, "COLOUR": -1, "INVERTCH": 0,
              "UPPER": 0, "BLOCKS": 0, "BOX": 0, "CONTROL": 0},
    "PETSCII": {"COLUMNS": 0, "ROWS": 0, "LOWER": 0, "GLYPHS": 1, "AUTOSCREEN": -1, "SCREEN": 0, "PALETTE": 0},
}
K_PAL = {0: 2, 1: 0, 2: 1, 3: 3}  # kaleidotron petmate / colodore / pepto / vice -> DRAW's PALETTE


def clean(nm):
    """A file-safe name, as DRAW's PENPR_clean$."""
    r = "".join(c for c in nm if c not in '/\\:*?<>|;&`$"' and ord(c) >= 32).strip()
    return r[:40].rstrip()


def num(v):
    v = round(float(v), 4)
    if v == int(v):
        return str(int(v))
    return ("%.4f" % v).rstrip("0").rstrip(".")


def text(kind, vals):
    lines = ["KIND=" + kind]
    for k, v in vals.items():
        lines.append("%s=%s" % (k, v if isinstance(v, str) else num(v)))
    return "\n".join(lines) + "\n"


def full(kind, over):
    v = dict(DEFAULTS[kind])
    v.update(NEUTRAL)
    v.update(over)
    return v


def field(chunk, k):
    m = re.search(r"\b" + k + r':(\([^)]*\)|"(?:[^"\\]|\\.)*"|[^,)]+)', chunk)
    return m.group(1) if m else None


def b(chunk, k):
    return -1 if field(chunk, k) == "true" else 0


def f(chunk, k, d=0.0):
    x = field(chunk, k)
    try:
        return float(x)
    except (TypeError, ValueError):
        return d


def tup(chunk, k, n, d):
    x = field(chunk, k)
    try:
        t = [s.strip() for s in x.strip("()").split(",")]
        return t if len(t) == n else [d] * n
    except AttributeError:
        return [d] * n


def clamp(v, lo, hi):
    return max(lo, min(hi, v))


def from_kaleidotron(ron_path):
    s = open(ron_path, encoding="utf-8").read()
    i = s.find('"pixelfx"')
    if i < 0:
        sys.exit("no pixelfx presets in " + ron_path)
    val, _ = json.JSONDecoder().raw_decode(s[s.find(":", i) + 1:].lstrip())
    out = []
    for chunk in re.split(r'(?=\(name:")', val):
        if not chunk.startswith("(name:"):
            continue
        kind = KIND_OF.get(field(chunk, "convert_method"))
        if not kind:
            continue
        name = clean(json.loads(field(chunk, "name")))
        adj = [float(x) for x in field(chunk, "adjust_vals").strip("()").split(",")]
        over = {}
        for k, v in zip(ADJ_KEYS, adj):
            if k:
                lo, hi = RANGE[k]
                over[k] = clamp(v, lo, hi)
        fit = field(chunk, "shade_fit_chars") == "true"
        if kind == "ANSI":
            over.update({
                "COLUMNS": int(f(chunk, "shade_fit_cols", 80)) if fit else 0,
                "FONT8": b(chunk, "shade_vga50"),
                "DITHER": clamp(0.3 * f(chunk, "shade_amount", 1), 0, 1),
                "SMOOTH": clamp(f(chunk, "shade_smooth", 0.5), 0, 3),
                "DETAIL": clamp(0.7 + f(chunk, "shade_detail", 0.3), 0, 5),
                "LIGHT": b(chunk, "shade_f1_on"), "MEDIUM": b(chunk, "shade_f2_on"),
                "DARK": b(chunk, "shade_f3_on"), "HALVES": b(chunk, "shade_half"),
                "ICE": b(chunk, "shade_ice"), "SWAP": b(chunk, "shade_invert"),
                "ROWS": int(f(chunk, "shade_fit_rows", 25)) if fit else 0,
            })
            on = tup(chunk, "shade_half_on", 4, "true")
            use = tup(chunk, "shade_half_use", 4, "0.5")
            for i, k in enumerate(["UP", "DN", "LT", "RT"]):
                over["HB_" + k] = -1 if on[i] == "true" else 0
                over["USE_" + k] = clamp(float(use[i]), 0, 1)
        elif kind == "ASCII":
            over.update({
                "COLUMNS": int(f(chunk, "shade_fit_cols", 80)) if fit else 0,
                "FONT8": b(chunk, "shade_vga50"),
                "COLOUR": b(chunk, "ascii_color"), "INVERTCH": b(chunk, "ascii_invert"),
                "DETAIL": 0, "INVERT": 1 - over["INVERT"],
                "UPPER": b(chunk, "ascii_high"), "BLOCKS": b(chunk, "ascii_blocks"),
                "BOX": b(chunk, "ascii_box"), "CONTROL": b(chunk, "ascii_control"),
                "ROWS": int(f(chunk, "shade_fit_rows", 25)) if fit else 0,
            })
            only = json.loads(field(chunk, "ascii_chars") or '""')
            if only:
                over["ONLY"] = "".join("%02X" % c for c in only.encode("cp437", "ignore"))
            mask = re.search(r"\bascii_mask:\[([^\]]+)\]", chunk)
            if mask and not only:
                on = [x.strip() == "true" for x in mask.group(1).split(",")]
                sets = [(32, 126, True), (127, 255, over["UPPER"]), (179, 218, over["BOX"]), (1, 31, over["CONTROL"]),
                        (176, 178, over["BLOCKS"]), (219, 223, over["BLOCKS"]), (254, 254, over["BLOCKS"])]
                on = [i == 32 or (on[i] and any(lo <= i <= hi and s for lo, hi, s in sets)) for i in range(256)]
                over["MAP"] = "".join("%X" % sum(8 >> k for k in range(4) if on[i + k]) for i in range(0, 256, 4))
                over.update({"UPPER": 0, "BLOCKS": 0, "BOX": 0, "CONTROL": 0})  # (the grid says it all)
        else:
            over.update({
                "COLUMNS": int(f(chunk, "petscii_cols", 40)),
                "LOWER": -1 if f(chunk, "petscii_page") >= 1 else 0,
                "GLYPHS": clamp(f(chunk, "petscii_purity", 1), 0, 1),
                "AUTOSCREEN": b(chunk, "petscii_bg_auto"),
                "SCREEN": int(f(chunk, "petscii_bg")) & 15,
                "ROWS": int(f(chunk, "petscii_rows", 25)),
                "PALETTE": K_PAL.get(int(f(chunk, "petscii_palette")), 0),
            })
        out.append((kind, name, full(kind, over)))
    return out


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--ron", default=os.path.expanduser("~/.local/share/kaleidotron/app.ron"))
    ap.add_argument("--out", default=os.path.join(here, "..", "..", "ASSETS", "PRESETS", "CONVERT"))
    ap.add_argument("--no-draw", action="store_true", help="skip DRAW's own presets")
    a = ap.parse_args()
    todo = []
    if not a.no_draw:
        for kind, ps in DRAW_PRESETS.items():
            for name, over in ps.items():
                todo.append((kind, name, full(kind, over)))
    if os.path.exists(a.ron):
        todo += from_kaleidotron(a.ron)
    else:
        print("(no %s: DRAW's own presets only)" % a.ron)
    n = {}
    for kind, name, vals in todo:
        d = os.path.join(a.out, kind)
        os.makedirs(d, exist_ok=True)
        with open(os.path.join(d, name + ".tcp"), "w", encoding="utf-8", newline="\n") as fh:
            fh.write(text(kind, vals))
        n[kind] = n.get(kind, 0) + 1
    print("wrote %s into %s" % (", ".join("%d %s" % (v, k) for k, v in sorted(n.items())), os.path.normpath(a.out)))


if __name__ == "__main__":
    main()
