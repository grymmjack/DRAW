#!/usr/bin/env python3
"""The SYSTEMS icons the EmuMovies set has no picture for, drawn in the same style:
24 x 24, the object, then a 1px dark outline outside its silhouette."""
import sys, os
from PIL import Image, ImageDraw

N = 24
OUT = (16, 16, 22, 255)


def outline(im):
    a = im.getchannel('A')
    o = Image.new('RGBA', im.size, (0, 0, 0, 0))
    for y in range(im.height):
        for x in range(im.width):
            if a.getpixel((x, y)) == 0 and any(
                    0 <= x + dx < im.width and 0 <= y + dy < im.height and a.getpixel((x + dx, y + dy)) > 0
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                o.putpixel((x, y), OUT)
    o.alpha_composite(im)
    return o


def crt(d, case, dark, x0, y0, x1, y1):
    """A monitor case with a black screen; returns the screen box."""
    d.rectangle([x0, y0, x1, y1], fill=case)
    d.line([x0, y1, x1, y1], fill=dark)
    d.line([x1, y0, x1, y1], fill=dark)
    return (x0 + 2, y0 + 2, x1 - 2, y1 - 3)


def ansi():
    im = Image.new('RGBA', (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    case, dark = (214, 202, 170, 255), (160, 148, 120, 255)
    sx0, sy0, sx1, sy1 = crt(d, case, dark, 1, 2, 22, 18)
    d.rectangle([sx0, sy0, sx1, sy1], fill=(0, 0, 0, 255))
    # four rows of the shade blocks (light, medium, dark, full) in ANSI colours
    cols = [(255, 85, 85), (85, 255, 255), (255, 85, 255), (255, 255, 85)]
    for r, c in enumerate(cols):
        y = sy0 + 1 + r * 3
        for b in range(4):
            for xx in range(4):
                for yy in range(2):
                    x = sx0 + 1 + b * 4 + xx
                    on = [((xx + yy * 2) % 4 == 0), ((xx + yy) % 2 == 0), ((xx + yy * 2) % 4 != 0), True][b]
                    if on and x <= sx1 - 1:
                        im.putpixel((x, y + yy), c + (255,))
    d.rectangle([9, 19, 14, 20], fill=dark)      # neck
    d.rectangle([6, 21, 17, 21], fill=case)      # foot
    return outline(im)


def teletext():
    im = Image.new('RGBA', (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    case, dark = (70, 52, 40, 255), (44, 32, 26, 255)   # a wood-effect TV
    d.line([8, 0, 11, 3], fill=(170, 170, 170, 255))  # rabbit ears
    d.line([16, 0, 13, 3], fill=(170, 170, 170, 255))
    sx0, sy0, sx1, sy1 = crt(d, case, dark, 0, 4, 23, 20)
    d.rectangle([sx0, sy0, sx1 - 3, sy1], fill=(0, 0, 0, 255))
    for k in range(3):                                   # the knobs
        im.putpixel((sx1, sy0 + 2 + k * 4), (200, 190, 150, 255))
    # page header (blue band, yellow / white text), then mosaic in the 8 teletext colours
    d.rectangle([sx0, sy0, sx1 - 3, sy0 + 2], fill=(0, 0, 255, 255))
    for x in range(sx0 + 1, sx1 - 3, 2):
        im.putpixel((x, sy0 + 1), (255, 255, 0, 255) if x < sx0 + 8 else (255, 255, 255, 255))
    mos = [(255, 0, 0), (0, 255, 0), (255, 255, 0), (0, 255, 255), (255, 0, 255)]
    pat = ["11.22..33", "11.22..33", "...........", "4444.55.11", "4444.55.11", ".22...33...", ".22...33..."]
    for r, row in enumerate(pat):
        for c, ch in enumerate(row):
            x, y = sx0 + 1 + c, sy0 + 4 + r
            if ch != '.' and x <= sx1 - 4 and y <= sy1:
                im.putpixel((x, y), mos[int(ch) - 1] + (255,))
    d.rectangle([3, 21, 6, 22], fill=dark)               # feet
    d.rectangle([17, 21, 20, 22], fill=dark)
    return outline(im)


def cart(body, dark, label_rows, notch):
    """A fantasy-console cartridge: body, a label of colour stripes, a grip notch."""
    im = Image.new('RGBA', (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle([3, 1, 20, 22], fill=body)
    d.line([20, 1, 20, 22], fill=dark)
    d.line([3, 22, 20, 22], fill=dark)
    d.rectangle([5, 3, 18, 15], fill=(20, 20, 24, 255))  # the label window
    for i, c in enumerate(label_rows):
        d.rectangle([6, 4 + i * 2, 17, 5 + i * 2], fill=c + (255,))
    for x in range(6, 18, 2):                            # grip ridges
        d.line([x, 18, x, 20], fill=notch)
    return outline(im)


def pico8():
    # PICO-8's dark grey cart; its palette on the label
    rows = [(255, 0, 77), (255, 163, 0), (255, 236, 39), (0, 228, 54), (41, 173, 255), (255, 119, 168)]
    return cart((95, 87, 79, 255), (60, 55, 50, 255), rows, (60, 55, 50, 255))


def tic80():
    # TIC-80's Sweetie 16 on the label, a blue-grey cart
    rows = [(177, 62, 83), (239, 125, 87), (255, 205, 117), (167, 240, 112), (56, 183, 100), (65, 166, 246)]
    return cart((51, 60, 87, 255), (26, 28, 44, 255), rows, (26, 28, 44, 255))


if __name__ == '__main__':
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    for name, fn in (('ansi', ansi), ('teletext', teletext), ('pico8', pico8), ('tic80', tic80)):
        fn().save(os.path.join(out, name + '.png'))
    print('ok')
