#!/usr/bin/env python3
"""ASSETS/PALETTES/$COLOR-32 (256).GPL from QB64-PE's own $COLOR:32 names.

    DEV/palettes/color32.py [QB64PE_FOLDER]      (default ~/git/qb64pe)

Each color carries its CONST's name as QB64-PE spells it, so a name read off the
palette works in a program with $COLOR:32. The order is Rick's SortColorsByHue
(2026-12-26): seven families (grays, browns, reds, oranges / yellows, greens,
blues, purples), dark to light in each. QB64-PE has more names than a DRAW palette
has places (256): what goes is Aqua (the same color as Cyan), then the names that
are not HTML's which lie nearest to a color that stays. They are listed in the
file as comments, with their values. The file is not named with a ':' because
Windows has no such file name; its Name: line has it.
"""
import os, re, sys
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
QB = os.path.expanduser(sys.argv[1] if len(sys.argv) > 1 else "~/git/qb64pe")
MAX = 256
HTML = set("""aliceblue antiquewhite aqua aquamarine azure beige bisque black blanchedalmond blue blueviolet brown
burlywood cadetblue chartreuse chocolate coral cornflowerblue cornsilk crimson cyan darkblue darkcyan darkgoldenrod
darkgray darkgreen darkkhaki darkmagenta darkolivegreen darkorange darkorchid darkred darksalmon darkseagreen
darkslateblue darkslategray darkturquoise darkviolet deeppink deepskyblue dimgray dodgerblue firebrick floralwhite
forestgreen fuchsia gainsboro ghostwhite gold goldenrod gray green greenyellow honeydew hotpink indianred indigo ivory
khaki lavender lavenderblush lawngreen lemonchiffon lightblue lightcoral lightcyan lightgoldenrodyellow lightgray
lightgreen lightpink lightsalmon lightseagreen lightskyblue lightslategray lightsteelblue lightyellow lime limegreen
linen magenta maroon mediumaquamarine mediumblue mediumorchid mediumpurple mediumseagreen mediumslateblue
mediumspringgreen mediumturquoise mediumvioletred midnightblue mintcream mistyrose moccasin navajowhite navy oldlace
olive olivedrab orange orangered orchid palegoldenrod palegreen paleturquoise palevioletred papayawhip peachpuff peru
pink plum powderblue purple red rosybrown royalblue saddlebrown salmon sandybrown seagreen seashell sienna silver
skyblue slateblue slategray snow springgreen steelblue tan teal thistle tomato turquoise violet wheat white whitesmoke
yellow yellowgreen""".split())


def oklab(c):
    r, g, b = [x / 255 / 12.92 if x / 255 <= .04045 else ((x / 255 + .055) / 1.055) ** 2.4 for x in c]
    l = (.4122214708 * r + .5363325363 * g + .0514459929 * b) ** (1 / 3)
    m = (.2119034982 * r + .6806995451 * g + .1073969566 * b) ** (1 / 3)
    s = (.0883024619 * r + .2817188376 * g + .6299787005 * b) ** (1 / 3)
    return (.2104542553 * l + .793617785 * m - .0040720468 * s, 1.9779984951 * l - 2.428592205 * m + .4505937099 * s,
            .0259040371 * l + .7827717662 * m - .808675766 * s)


def far(a, b):
    return sum((x - y) ** 2 for x, y in zip(oklab(a), oklab(b)))


def key(c):  # Rick's SortColorsByHue
    r, g, b = c
    hi, lo = max(c), min(c)
    d = hi - lo
    hue = 0 if d == 0 else 60 * ((g - b) / d % 6 if hi == r else (b - r) / d + 2 if hi == g else (r - g) / d + 4)
    sat = 0 if hi == 0 else 100 * d / hi
    bri = 100 * hi / 255
    if sat < 22: fam = 0
    elif 12 <= hue <= 45 and (bri < 71 or (sat < 58 and bri < 86)) or (hue >= 350 or hue <= 10) and sat < 35 and bri < 80: fam = 1
    elif hue >= 335 or hue < 22: fam = 2
    elif hue < 72: fam = 3
    elif hue < 170: fam = 4
    elif hue < 262: fam = 5
    else: fam = 6
    return fam, .299 * r + .587 * g + .114 * b


colors = []
for line in open(os.path.join(QB, "internal", "support", "color", "color32.bi")):
    m = re.match(r"\s*CONST\s+(\w+)\S*\s*=\s*(\d+)", line, re.I)
    if m:
        v = int(m[2])
        colors.append((m[1], (v >> 16 & 255, v >> 8 & 255, v & 255)))
total, out = len(colors), []
for n, c in [x for x in colors if x[0] == "Aqua"]:
    colors.remove((n, c)); out.append((n, c, "Cyan"))
while len(colors) > MAX:
    d, x, y = min((far(x[1], y[1]), x, y) for x in colors if x[0].lower() not in HTML for y in colors if y != x)
    colors.remove(x); out.append((*x, y[0]))
colors.sort(key=lambda x: key(x[1]))
path = os.path.join(ROOT, "ASSETS", "PALETTES", "$COLOR-32 (%d).GPL" % len(colors))
with open(path, "w", newline="\n") as f:
    f.write("GIMP Palette\nName: $COLOR:32\nColumns: 16\n#\n")
    f.write("# QB64-PE's color names: with $COLOR:32 in a program each name is a constant.\n")
    f.write("# %d of its %d. Not here, each almost the same as the one it is next to:\n" % (len(colors), total))
    for n, c, near in sorted(out):
        f.write("#   %s = &HFF%02X%02X%02X (%s)\n" % (n, *c, near))
    f.write("# Made by DEV/palettes/color32.py\n#\n")
    for n, c in colors:
        f.write("%3d %3d %3d\t%s\n" % (*c, n))
print(os.path.normpath(path), len(colors), "of", total, "- left out:", ", ".join(n for n, c, y in sorted(out)))
