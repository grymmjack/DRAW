#!/usr/bin/env python3
"""Write the starter TEXTMODE block sets DRAW seeds into <data>/TEXTMODE-BLOCKS
(TOOLS/TEXTMODE-BLOCKS: TMBK_seed). Run from the repo root:

    python3 DEV/textmode/blocks-starter.py

Format (TOOLS/TEXTMODE-BLOCKS.BI): "TMBK" + int16 version + int16 kind + int16 count,
then per block int32 length + block; a block = int16 w + int16 h + 4 bytes a cell
(character, FG, BG, flags), row-major - what TM_copy_rect$ makes. Little endian
(QB64's MKI$ / MKL$). Flags: 2 = EMPTY (nothing drawn: a stamp leaves the grid there).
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
