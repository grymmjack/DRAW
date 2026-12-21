#!/usr/bin/env python3
"""Write the starter TEXTMODE block sets DRAW seeds into <data>/TEXTMODE-BLOCKS
(TOOLS/TEXTMODE-BLOCKS: TMBK_seed). Run from the repo root:

    python3 DEV/textmode/blocks-starter.py

Format (TOOLS/TEXTMODE-BLOCKS.BI): "TMBK" + int16 version + int16 kind + int16 count,
then per block int32 length + block; a block = int16 w + int16 h + 4 bytes a cell
(character, FG, BG, flags), row-major - what TM_copy_rect$ makes. Little endian
(QB64's MKI$ / MKL$). Flags: 2 = EMPTY (nothing drawn: a stamp leaves the grid there),
4 = SHADE (a shadow: the stamp only recolours what is there).

STARTER = boxes, shades, symbols. UI KIT = the parts of a DOS text interface
(PLANS/QB-HERITAGE.md stage 4): windows in each border style with their shadows, a
dialog, a menu bar and pull-down, buttons, check boxes, option buttons, fields, a list,
scroll bars, a progress bar, a status line - as Microsoft's User Interface Toolbox and
the Crescent libraries drew them.
"""
import os
import struct

ROOT = os.path.join("ASSETS", "PRESETS", "TEXTMODE-BLOCKS")
KIND = {"ASCII": 0, "ANSI": 1, "PETSCII": 2}
E = None  # an EMPTY cell


def block(rows, fg, bg):
    """rows: lists of character codes (None = EMPTY); one FG / BG."""
    h = len(rows)
    w = max(len(r) for r in rows)
    out = struct.pack("<hh", w, h)
    for r in rows:
        for c in range(w):
            ch = r[c] if c < len(r) else None
            if ch is None:
                out += bytes([32, fg, bg, 2])
            else:
                out += bytes([ch & 255, fg, bg, 0])
    return out


def write_set(kind, name, blocks):
    d = os.path.join(ROOT, kind)
    os.makedirs(d, exist_ok=True)
    data = b"TMBK" + struct.pack("<hhh", 1, KIND[kind], len(blocks))
    for b in blocks:
        data += struct.pack("<i", len(b)) + b
    with open(os.path.join(d, name + ".tmbk"), "wb") as f:
        f.write(data)
    print(f"{kind}/{name}.tmbk: {len(blocks)} blocks")


def text(*lines):
    return [[ord(ch) if ch != " " else None for ch in ln] for ln in lines]


# ANSI: CP437, light grey on black (palette 7 / 0)
ansi = [
    block([[218, 196, 191], [179, E, 179], [192, 196, 217]], 7, 0),        # single box
    block([[201, 205, 187], [186, E, 186], [200, 205, 188]], 7, 0),        # double box
    block([[214, 196, 183], [186, E, 186], [211, 196, 189]], 7, 0),        # double sides
    block([[213, 205, 184], [179, E, 179], [212, 205, 190]], 7, 0),        # double top / bottom
    block([[218, 194, 191], [195, 197, 180], [192, 193, 217]], 7, 0),      # single junctions
    block([[201, 203, 187], [204, 206, 185], [200, 202, 188]], 7, 0),      # double junctions
    block([[196] * 8], 7, 0),                                              # single line
    block([[205] * 8], 7, 0),                                              # double line
    block([[176, 177, 178, 219]], 7, 0),                                   # shade up
    block([[219, 178, 177, 176]], 7, 0),                                   # shade down
    block([[220, 223, 221, 222]], 7, 0),                                   # half blocks
    block([[219, 219], [219, 219]], 7, 0),                                 # solid 2x2
    block([[176] * 4, [177] * 4, [178] * 4], 7, 0),                        # shaded rows
    block([[16, 17, 30, 31]], 7, 0),                                       # arrows
    block([[3, 4, 5, 6]], 7, 0),                                           # suits
]

# ASCII: plain characters
ascii_ = [
    block(text("+-+", "| |", "+-+"), 7, 0),
    block(text("+---+", "|   |", "+---+"), 7, 0),
    block(text("###", "# #", "###"), 7, 0),
    block(text("/\\", "\\/"), 7, 0),
    block([[ord(c) for c in ".:-=+*#%@"]], 7, 0),
    block([[ord(c) for c in "@%#*+=-:."]], 7, 0),
    block(text("--------"), 7, 0),
    block(text("========"), 7, 0),
    block(text("<-->"), 7, 0),
    block(text(" o ", "/|\\", "/ \\"), 7, 0),
]

# PETSCII: C64 screen codes, light blue on blue (C64 palette order: 14 / 6)
pet = [
    block([[112, 64, 110], [93, E, 93], [109, 64, 125]], 14, 6),           # box
    block([[85, 64, 73], [93, E, 93], [74, 64, 75]], 14, 6),               # rounded box
    block([[112, 114, 110], [107, 91, 115], [109, 113, 125]], 14, 6),      # junctions
    block([[64] * 8], 14, 6),                                              # line
    block([[160, 160], [160, 160]], 14, 6),                                # solid 2x2
    block([[102, 102, 102], [102, 102, 102]], 14, 6),                      # checker
    block([[97, 98, 225, 226]], 14, 6),                                    # half blocks
    block([[126, 124], [123, 108]], 14, 6),                                # quarter blocks
    block([[65, 83, 90, 88]], 14, 6),                                      # suits
    block([[81, 87]], 14, 6),                                              # circles
    block([[77, 78], [78, 77]], 14, 6),                                    # diagonals
]

write_set("ANSI", "STARTER", ansi)
write_set("ASCII", "STARTER", ascii_)
write_set("PETSCII", "STARTER", pet)


class Page:
    """Cells to draw a UI part on: EMPTY until something is put there."""

    def __init__(self, w, h, shade):
        self.w, self.h, self.shade = w, h, shade
        self.c = [[(32, shade, 0, 2)] * w for _ in range(h)]

    def put(self, x, y, text, fg, bg):
        """text: a str (characters, CP437 as chr()) or a list of codes."""
        for i, ch in enumerate(text):
            self.c[y][x + i] = (ch if isinstance(ch, int) else ord(ch), fg, bg, 0)

    def fill(self, x, y, w, h, fg, bg, ch=32):
        for r in range(h):
            self.put(x, y + r, [ch] * w, fg, bg)

    def frame(self, x, y, w, h, g, fg, bg):
        """g: top left, top right, bottom left, bottom right, across, down."""
        self.fill(x, y, w, h, fg, bg)
        self.put(x, y, [g[0]] + [g[4]] * (w - 2) + [g[1]], fg, bg)
        self.put(x, y + h - 1, [g[2]] + [g[4]] * (w - 2) + [g[3]], fg, bg)
        for r in range(1, h - 1):
            self.put(x, y + r, [g[5]], fg, bg)
            self.put(x + w - 1, y + r, [g[5]], fg, bg)

    def shadow(self, x, y, w, h, sw):
        """A drop shadow of the box, sw columns wide: attributes only."""
        cells = [(c, r) for r in range(y + 1, y + h + 1) for c in range(x + w, x + w + sw)]
        for c, r in cells + [(c, y + h) for c in range(x + sw, x + w)]:
            self.c[r][c] = (32, self.shade, 0, 4)

    def block(self):
        return struct.pack("<hh", self.w, self.h) + bytes(v for row in self.c for cell in row for v in cell)


def window(w, h, g, title, fg, bg, sw, shade, tfg=None):
    p = Page(w + sw, h + 1, shade)
    p.frame(0, 0, w, h, g, fg, bg)
    if title:
        t = f" {title} "
        p.put((w - len(t)) // 2, 0, t, fg if tfg is None else tfg, bg)
    p.shadow(0, 0, w, h, sw)
    return p


SINGLE = [218, 191, 192, 217, 196, 179]
DOUBLE = [201, 187, 200, 188, 205, 186]
DBL_TOP = [213, 184, 212, 190, 205, 179]
DBL_SIDES = [214, 183, 211, 189, 196, 186]
PLAIN = [ord(c) for c in "++++-|"]


def ansi_kit():
    """White on blue windows, black on grey dialogs, dark grey (8) shadows 2 cells wide."""
    k = [window(28, 8, g, "Window", 15, 1, 2, 8, 14).block() for g in (SINGLE, DOUBLE, DBL_TOP, DBL_SIDES)]
    k.append(window(28, 8, [219] * 6, "Window", 7, 1, 2, 8, 1).block())
    p = window(28, 8, PLAIN, "Window", 15, 1, 2, 8, 14)
    k.append(p.block())

    p = window(34, 9, SINGLE, "Message", 0, 7, 2, 8)  # a dialog, its buttons in their own shadow
    p.put(3, 2, "Save the changes first?", 0, 7)
    p.put(1, 5, [196] * 32, 0, 7)
    p.put(0, 5, [195], 0, 7)
    p.put(33, 5, [180], 0, 7)
    p.put(3, 6, "< Yes >", 15, 7)
    p.put(13, 6, "< No >", 0, 7)
    p.put(22, 6, "< Cancel >", 0, 7)
    k.append(p.block())

    p = Page(80, 1, 8)  # the menu bar, its hot keys bright
    p.fill(0, 0, 80, 1, 0, 7)
    x = 2
    for m in ("File", "Edit", "View", "Search", "Run", "Options"):
        p.put(x, 0, m, 0, 7)
        p.put(x, 0, m[0], 15, 7)
        x += len(m) + 2
    p.put(74, 0, "Help", 0, 7)
    p.put(74, 0, "H", 15, 7)
    k.append(p.block())

    p = window(20, 9, SINGLE, "", 0, 7, 2, 8)  # a pull-down: a chosen row, a rule, a greyed one
    for r, m in enumerate(("New", "Open...", "Save", "Save As...", None, "Print...", "Exit")):
        if m is None:
            p.put(0, r + 1, [195] + [196] * 18 + [180], 0, 7)
            continue
        fg, bg = (15, 0) if r == 1 else (0, 7)
        p.fill(1, r + 1, 18, 1, fg, bg)
        p.put(2, r + 1, m, 8 if m == "Print..." else fg, bg)
        if m != "Print...":
            p.put(2, r + 1, m[0], 15, bg)
    k.append(p.block())

    for t, fg, bg in (("  OK  ", 15, 2), ("Cancel", 0, 7)):  # buttons with a half block shadow
        p = Page(len(t) + 5, 2, 8)
        p.put(0, 0, f"  {t}  ", fg, bg)
        p.put(len(t) + 4, 0, [220], 0, 7)
        p.put(1, 1, [223] * (len(t) + 4), 0, 7)
        p.put(0, 1, [32], 0, 7)
        k.append(p.block())
    k += [block([[ord(c) for c in t]], fg, 7) for t, fg in (("< OK >", 15), ("< Cancel >", 0), ("[X] Check box", 0), ("[ ] Check box", 0))]
    k += [block([[40, 7, 41] + [ord(c) for c in " Option"]], 0, 7), block([[ord(c) for c in "( ) Option"]], 0, 7)]

    p = Page(28, 1, 8)  # a label and its field
    p.put(0, 0, "Name:", 0, 7)
    p.put(5, 0, " ", 0, 7)
    p.fill(6, 0, 22, 1, 15, 1)
    p.put(6, 0, "Text", 15, 1)
    k.append(p.block())

    p = Page(22, 7, 8)  # a list with its scroll bar
    p.frame(0, 0, 22, 7, SINGLE, 0, 7)
    for r in range(5):
        fg, bg = (15, 0) if r == 1 else (0, 7)
        p.fill(1, r + 1, 20, 1, fg, bg)
        p.put(2, r + 1, f"Item {r + 1}", fg, bg)
        p.put(21, r + 1, [(24, 219, 176, 176, 25)[r]], 0, 7)
    k.append(p.block())

    p = Page(1, 8, 8)
    for r, ch in enumerate((24, 176, 176, 219, 176, 176, 176, 25)):
        p.put(0, r, [ch], 0, 7)
    k.append(p.block())
    k.append(block([[27] + [176] * 5 + [219] + [176] * 11 + [26]], 0, 7))
    k.append(block([[219] * 12 + [176] * 8 + [ord(c) for c in "  60%"]], 0, 7))

    p = Page(80, 1, 8)  # the status line
    p.fill(0, 0, 80, 1, 0, 3)
    p.put(1, 0, "F1=Help", 0, 3)
    p.put(10, 0, [179], 0, 3)
    p.put(12, 0, "Enter=Run   Esc=Cancel", 0, 3)
    p.put(70, 0, "00001:001", 0, 3)
    k.append(p.block())
    return k


def ascii_kit():
    k = [window(28, 8, PLAIN, "Window", 7, 0, 2, 8).block()]
    p = window(34, 8, [ord(c) for c in "++++=|"], "Message", 7, 0, 2, 8)
    p.put(3, 2, "Save the changes first?", 7, 0)
    p.put(3, 5, "< Yes >   < No >   < Cancel >", 7, 0)
    k.append(p.block())
    p = window(20, 8, PLAIN, "", 7, 0, 2, 8)
    for r, m in enumerate(("New", "> Open...", "Save", "", "Exit", "")):
        p.put(1 if m[:1] == ">" else 3, r + 1, m, 7, 0)
    p.put(1, 4, "-" * 18, 7, 0)
    k.append(p.block())
    k.append(block([[ord(c) for c in "  File  Edit  View  Search  Run  Options".ljust(76) + "Help"]], 0, 7))
    k += [block([[ord(c) for c in t]], 7, 0) for t in ("< OK >", "< Cancel >", "[ OK ]", "[X] Check box", "[ ] Check box", "(*) Option", "( ) Option", "Name: [______________]",
                                                     "<----#------------>", "[############--------]  60%")]
    k.append(block([[ord(c)] for c in "^..#...v"], 7, 0))
    k.append(block([[ord(c) for c in " F1=Help | Enter=Run | Esc=Cancel".ljust(80)]], 0, 7))
    return k


def sc(t):
    """Screen codes (unshifted set) of an upper case text."""
    return [ord(c) - 64 if "@" <= c <= "Z" else ord(c) for c in t]


def pet_kit():
    """C=64, 40 columns: light blue on blue windows, dark grey (11) shadows 1 cell wide."""
    box, rnd = [112, 110, 109, 125, 64, 93], [85, 73, 74, 75, 64, 93]
    k = []
    for g, fg in ((box, 14), (rnd, 14), ([160] * 6, 14)):
        p = Page(23, 9, 11)
        p.frame(0, 0, 22, 8, g, fg, 6)
        p.put(7, 0, sc(" WINDOW ") if g[0] != 160 else [c | 128 for c in sc(" WINDOW ")], 1 if g[0] != 160 else fg, 6)
        p.shadow(0, 0, 22, 8, 1)
        k.append(p.block())
    p = Page(27, 8, 11)
    p.frame(0, 0, 26, 7, rnd, 1, 6)
    p.put(2, 2, sc("SAVE THE CHANGES?"), 1, 6)
    p.put(3, 4, [c | 128 for c in sc(" YES ")], 1, 6)
    p.put(11, 4, [c | 128 for c in sc(" NO ")], 14, 6)
    p.shadow(0, 0, 26, 7, 1)
    k.append(p.block())
    k.append(block([[c | 128 for c in sc(" FILE  EDIT  VIEW  RUN".ljust(35) + "HELP ")]], 14, 6))
    p = Page(15, 7, 11)
    p.frame(0, 0, 14, 6, box, 14, 6)
    for r, m in enumerate(("NEW", "LOAD...", "SAVE", "QUIT")):
        t = sc(f" {m}".ljust(12))
        p.put(1, r + 1, [c | 128 for c in t] if r == 1 else t, 1 if r == 1 else 14, 6)
    p.shadow(0, 0, 14, 6, 1)
    k.append(p.block())
    k += [block([[c | 128 for c in sc(t)]], fg, 6) for t, fg in ((" OK ", 1), (" CANCEL ", 14))]
    k += [block([[a] + sc(t)], 14, 6) for a, t in ((81, " OPTION"), (87, " OPTION"), (86, " CHECK BOX"), (79, " CHECK BOX"))]
    k.append(block([sc("NAME ") + [100] * 16], 14, 6))
    k.append(block([[30], [102], [160], [102], [102], [102], [22 | 128]], 14, 6))
    k.append(block([[60] + [102] * 4 + [160] + [102] * 9 + [62]], 14, 6))
    k.append(block([[160] * 12 + [102] * 8 + sc(" 60%")], 14, 6))
    return k


write_set("ANSI", "UI KIT", ansi_kit())
write_set("ASCII", "UI KIT", ascii_kit())
write_set("PETSCII", "UI KIT", pet_kit())
