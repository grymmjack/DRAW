"""cards.py - the first and the last screen of an episode, as frames for DRAW. [any OS]

card(FILE.png, kind, title, items, art): 639 x 360, four px of the video a dot. Kind 'learn': WHAT YOU
WILL LEARN, 1. 2. 3. ...; 'next': WHAT'S NEXT, a dash each. The lines come one after the other, and the
episode's own sprite (heading = words of your own instead of these; art = its rows, colors = its letters) is drawn a part further with each of them.
The file is a PNG with DRAW's own frame data in it: DRAW opens it as frames that play once and keeps its
palette. Save one as a .draw, change it there, and an episode can show that instead: d.show(FILE, seconds).
Needs pillow (uv run --with pillow).
"""
import os, struct
from PIL import Image, ImageDraw, ImageFont
from PIL.PngImagePlugin import PngInfo
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
W, H = 639, 360  # (DRAW's window there is 2556 wide: whole dots of 3 px)
BACK, DOT, INK, SOFT, GOLD, LILAC = '#1b1b22', '#23232c', '#ffffff', '#9a9aa8', '#ffec8b', '#8d8dec'
STRIP = '000000 0000a8 5555ff 55ffff 00a8a8 005500 00a800 55ff55 c0ffc0 ffffff a8a8a8 555555 783c00 a85400 ffa800 ff5555 a80000 a800a8 ff55ff ffc0ff ffff55'.split()
font = lambda px: ImageFont.truetype(os.path.join(ROOT, 'ASSETS/FONTS/RETRO/unscii-8.ttf'), px)


def put(d, x, y, t, c, f):
    """8 px text, word by word: Pillow draws text with a space in it a row lower and cuts the tails of p, y and the comma off."""
    for w in t.split(' '):
        if w: d.text((x, y), w, c, f)
        x += 8 * len(w) + 8


def wrap(text, n):
    out, l = [], ''
    for w in text.split():
        if l and len(l) + 1 + len(w) > n: out.append(l); l = w
        else: l = (l + ' ' + w).strip()
    return out + [l]


def card(path, kind, title, items, art, colors, first=2.2, each=.75, last=3.5, heading=''):
    learn = kind == 'learn'; number, name = title.split(' - ', 1) if ' - ' in title else ('', title)
    base = Image.new('RGB', (W, H), BACK); d = ImageDraw.Draw(base); d.fontmode = '1'
    for y in range(4, H, 8):
        for x in range(4, W, 8): d.point((x, y), DOT)
    for i, c in enumerate(STRIP): d.rectangle((i * W // len(STRIP), H - 12, (i + 1) * W // len(STRIP) - 1, H - 1), '#' + c)
    d.text((40, 30 if len(name) <= 35 else 24), 'DRAW TUTORIALS' + (f'   EPISODE {int(number) if number.isdigit() else number}' if number else ''), SOFT, font(8))  # (2.01: the second playlist's first)
    big = 24 if len(name) <= 23 else 16
    rows = [name] if len(name) <= 35 else wrap(name, 35)  # (a long one on two lines)
    for j, r in enumerate(rows): d.text((40, 48 if len(rows) == 1 else 42 + j * 20), r, INK, font(big))
    d.rectangle((40, 84, W - 41, 85), LILAC)
    d.text((40, 106), heading or ('What you will learn' if learn else "What's next"), LILAC, font(16))
    px = [(x, y, colors[c]) for want in colors for y, row in enumerate(art) for x, c in enumerate(row) if c == want]
    k = 9; ax, ay = W - 48 - 16 * k, 146
    d.rectangle((ax - 10, ay - 10, ax + 16 * k + 9, ay + 16 * k + 9), LILAC)  # (its canvas)
    for y in range(18):
        for x in range(18): d.rectangle((ax - 9 + x * 9, ay - 9 + y * 9, min(ax + 16 * k + 8, ax - 1 + x * 9), min(ay + 16 * k + 8, ay - 1 + y * 9)), '#66666e' if (x + y) % 2 else '#5a5a62')

    def picture(n, hop=0):
        im = base.copy(); d = ImageDraw.Draw(im); d.fontmode = '1'; y = 140
        for i, t in enumerate(items):
            rows = wrap(t, 21)
            if i < n:
                d.text((40, y), f'{i + 1}.' if learn else '-', GOLD, font(16))
                for j, r in enumerate(rows): d.text((88 if learn else 72, y + j * 20), r, INK, font(16))
            y += len(rows) * 20 + 12
        if n: d.rectangle((ax + 2 * k, ay + 15 * k, ax + 14 * k - 1, ay + 15 * k + 5), '#48484f')
        for x, yy, c in px[:len(px) * n // len(items)]:
            d.rectangle((ax + x * k, ay + yy * k - hop, ax + x * k + k - 1, ay + yy * k + k - 1 - hop), c)
        assert y < H - 14, f'{path}: too much text'
        return im

    pics = [(picture(0), first)] + [(picture(i), each if i < len(items) else last) for i in range(1, len(items) + 1)]
    if not learn:  # (it hops, glad that it is done)
        pics[-1] = (pics[-1][0], 1)
        for _ in range(2): pics += [(picture(len(items), h), .1) for h in (5, 9, 11, 9, 5)] + [(picture(len(items)), .5)]
        pics[-1] = (pics[-1][0], last)
    # the frames as a sheet, and DRAW's own frame data (TOOLS/ANIM.BM, ANIM_serialize$: 20 frames a second, once)
    sheet = Image.new('RGB', (4 * W, (len(pics) + 3) // 4 * H), BACK)
    for i, (p, _) in enumerate(pics): sheet.paste(p, (i % 4 * W, i // 4 * H))
    info = PngInfo(); info.add(b'drAn', struct.pack('<10h', 1, W, H, 0, 0, len(pics), 1, 20, 3, len(pics)) + struct.pack(f'<{len(pics)}h', *(round(s * 20) for _, s in pics)))
    sheet.save(path, pnginfo=info)
    return sum(s for _, s in pics)


WORDS = 'CLS DIM AS FOR TO NEXT IF THEN ELSE LINE PAINT COS SIN VAL MOD STEP COMMAND$ ENVIRON$ MID$ _RGB32 _RGBA32 _NEWIMAGE _DEST _SAVEIMAGE SYSTEM ON ERROR GOTO _UNSIGNED LONG CIRCLE'.split()


def code(path, name, rows, new=(), top=1, each=.45, last=4, bad=(), app='YOUR EDITOR'):
    """A program in an editor, as frames: the rows of new (their numbers from 0) come one after the other. bad = rows with a mistake in them."""
    import re
    f = font(8)
    def picture(shown):
        im = Image.new('RGB', (W, H), '#14141c'); d = ImageDraw.Draw(im); d.fontmode = '1'
        d.rectangle((0, 0, W, 17), '#30303c'); put(d, 10, 5, name, INK, f); put(d, W - 10 - 8 * len(app), 5, app, SOFT, f)
        y = 28; n = top
        for i, r in enumerate(rows):
            if i in new and i not in shown: continue
            assert len(r) <= 73, f'{len(r)} letters: {r}'
            if i in new: d.rectangle((36, y - 2, W - 8, y + 9), '#2c2c4c'); d.rectangle((36, y - 2, 37, y + 9), GOLD)
            d.text((6, y), f'{n:3}', '#5c5c6c', f); x = 44
            for t in ([r] if r.lstrip()[:1] in ("'", '#') and r.strip() else re.findall(r'"[^"]*"?|\'.*|[A-Za-z_][\w$]*[&~%!#]*|[\d.]+|\s+|.', r)):
                c = '#ffb464' if t.lstrip().startswith("'$") else '#78a078' if t.lstrip()[:1] in ("'", '#') and len(t) > 1 else '#ff9696' if t[0] == '"' else '#78c8ff' if t.upper() in WORDS else '#c8a0ff' if t[0].isdigit() else INK
                put(d, x, y, t, c, f); x += 8 * len(t)
            if i in bad: [d.line((k, y + 9 + (k // 2) % 2, k + 1, y + 9 + (k // 2) % 2), '#ff5050') for k in range(44, x, 2)]
            y += 12; n += 1
        assert y < H, f'{name}: too many rows'
        return im
    new = list(new); pics = [(picture(()), 1.2)] + [(picture(new[:i + 1]), each) for i in range(len(new))]; pics[-1] = (pics[-1][0], last)
    sheet = Image.new('RGB', (4 * W, (len(pics) + 3) // 4 * H), BACK)
    for i, (p, _) in enumerate(pics): sheet.paste(p, (i % 4 * W, i // 4 * H))
    info = PngInfo(); info.add(b'drAn', struct.pack('<10h', 1, W, H, 0, 0, len(pics), 1, 20, 3, len(pics)) + struct.pack(f'<{len(pics)}h', *(round(s * 20) for _, s in pics)))
    os.makedirs(os.path.dirname(path), exist_ok=True); sheet.save(path, pnginfo=info); return sum(s for _, s in pics)


def window(path, title, im, scale, words=()):
    """What a program of one's own draws, in a window of its own: im (its picture), scale times as big."""
    im = im.convert('RGB').resize((im.width * scale, im.height * scale), 0); p = Image.new('RGB', (W, H), '#14141c'); d = ImageDraw.Draw(p); d.fontmode = '1'; f = font(8)
    x, y = (W - im.width) // 2, (H - im.height) // 2 + 4
    d.rectangle((x - 3, y - 16, x + im.width + 2, y + im.height + 2), '#50506e'); put(d, x + 4, y - 11, title, INK, f); d.text((x + im.width - 10, y - 11), 'x', INK, f); p.paste(im, (x, y))
    os.makedirs(os.path.dirname(path), exist_ok=True); p.save(path)
