"""The castle of 7.07 and 7.08: 96 x 64, a night sky with a wall and two towers, and a flag of four frames."""
import math, random
from PIL import Image, ImageDraw
W, H = 96, 64


def castle():
    im = Image.new('RGBA', (W, H), '#141432'); g = ImageDraw.Draw(im); r = random.Random(5)
    for y in range(20, 40): g.line([0, y, W, y], fill=(20 + y - 20, 20 + (y - 20) // 2, 50 + (y - 20)))
    g.ellipse([44, 4, 56, 16], fill='#ffffcc'); g.ellipse([47, 6, 49, 8], fill='#ddddaa'); g.ellipse([50, 10, 53, 13], fill='#ddddaa')
    def wall(x1, y1, x2, y2, c, dark):
        g.rectangle([x1, y1, x2, y2], fill=c)
        for y in range(y1 + 3, y2, 4):
            for x in range(x1 + (y // 4 % 2) * 4, x2, 8): g.line([x, y, min(x2, x + 2 + r.randrange(3)), y], fill=dark)
        for x in range(x1, x2 - 1, 6): g.rectangle([x, y1 - 3, x + 2, y1 - 1], fill=c)
    wall(22, 34, 74, 60, '#55556e', '#44445a'); wall(4, 24, 22, 60, '#66667f', '#50506a'); wall(74, 24, 92, 60, '#66667f', '#50506a')
    g.rectangle([42, 46, 54, 60], fill='#1e1428'); g.pieslice([42, 40, 54, 52], 180, 360, fill='#1e1428')
    for x in (44, 48, 52): g.line([x, 43, x, 60], fill='#3c3c50')
    for x in (12, 82): g.rectangle([x, 32, x + 2, 38], fill='#1e1428')
    g.rectangle([0, 60, W, H], fill='#1e321e'); g.line([0, 60, W, 60], fill='#326432'); return im


def flag(f, x=83, y=8):
    im = Image.new('RGBA', (W, H)); g = ImageDraw.Draw(im); g.line([x, y, x, y + 13], fill='#aaaaaa')
    for i in range(1, 10):
        o = round(1.3 * math.sin(i * .9 - f * math.pi / 2)); h = 3 - i // 4
        g.line([x + i, y + 3 - h + o, x + i, y + 3 + h + o], fill='#ff5555' if (i - f) % 4 else '#aa0000')
    return im
