"""EP11.14: a made-up desktop is captured with Ctrl+Shift+P, and gets a box, an arrow, numbers, a word, a marked line and a hidden name in the ANNOTATE workspace; crop, Ctrl+S, Ctrl+Enter."""
import os
from PIL import Image, ImageDraw, ImageFont
GRAB = True  # (DRAW hides while it takes the screen: the film shows what is behind it)
TITLE = '11.14 - Capture and mark up the screen'
TOP = (380, 100)
LEARN = ['Take the screen', 'A part of it', 'Box, arrow, numbers', 'Mark a line', 'Hide what is private', 'Save and go back']
NEXT = ['Workspaces', 'Copy, cut and paste', 'Write on your picture']
COLORS = dict(k='#1e1e28', w='#e6e6f0', r='#eb3c3c', b='#5a8ce6', g='#50b45a', y='#ffd250', m='#8c8c96')
ART = """
................
kkkkkkkkkkkkkkkk
kbbbbbbbbbbbbrrk
kkkkkkkkkkkkkkkk
kwwwwwwwwwwwwwwk
kwyyyyyyyyywwwwk
kwwwwwwwwwwwwwwk
kwmmmmmwwwwwwwwk
kwwwwwwwwwwrrwwk
kwwwwwwwwwwrrwwk
kwwrrrrrrwrrrwwk
kwwrggggrrrrrrwk
kwwrggggrwrrrwwk
kwwrrrrrrwwrrwwk
kwwwwwwwwwwwwwwk
kkkkkkkkkkkkkkkk""".split()
FONT = 'PLAIN/Atkinson Hyperlegible Bold.ttf'
WX, WY = 780, 330  # where the window of the other program stands


def desktop():
    """A computer that nobody has: a sunset, a bar, one window with a form."""
    from film import ROOT
    font = lambda n, s: ImageFont.truetype(os.path.join(ROOT, 'ASSETS/FONTS', n), s); F = lambda s: font(FONT, s)
    im = Image.new('RGB', (2560, 1440)); d = ImageDraw.Draw(im)
    for y in range(1440): t = y / 1440; d.line([(0, y), (2560, y)], fill=(int(60 + 170 * t), int(50 + 90 * t), int(110 + 10 * t)))
    d.ellipse((1750, 760, 2150, 1160), fill='#ffd98c'); d.ellipse((-400, 1000, 1500, 2200), fill='#3c3260'); d.ellipse((900, 1080, 3100, 2300), fill='#2c2450')
    d.rectangle((0, 1376, 2560, 1440), fill='#1c1830'); d.rounded_rectangle((16, 1388, 136, 1428), 8, fill='#5a4a9c'); d.text((36, 1392), 'MENU', font=F(26), fill='white'); d.text((2440, 1392), '14:05', font=F(26), fill='white')
    x, y = WX, WY; d.rounded_rectangle((x + 10, y + 14, x + 810, y + 574), 12, fill='#1a1530'); d.rounded_rectangle((x, y, x + 800, y + 560), 12, fill='#f2f0f8'); d.rounded_rectangle((x, y, x + 800, y + 54), 12, fill='#5a4a9c'); d.rectangle((x, y + 30, x + 800, y + 54), fill='#5a4a9c')
    d.text((x + 24, y + 11), 'Photo Club - New member', font=F(28), fill='white')
    def line(n, name, value): d.text((x + 40, y + 90 + n * 64), name, font=F(26), fill='#50486c'); d.rounded_rectangle((x + 210, y + 80 + n * 64, x + 740, y + 128 + n * 64), 6, fill='white', outline='#b4aad2', width=2); d.text((x + 226, y + 88 + n * 64), value, font=F(26), fill='#1e1a32')
    line(0, 'Name', 'Robin Example'); line(1, 'E-mail', 'robin@example.com'); line(2, 'Camera', 'An old one, with film')
    d.text((x + 40, y + 300), 'The meetings are on Tuesday, at seven.', font=F(26), fill='#1e1a32'); d.text((x + 40, y + 344), 'Bring three pictures.', font=F(26), fill='#1e1a32')
    for a, c, t in ((40, '#8c82aa', 'Cancel'), (560, '#3c965a', 'Join')): d.rounded_rectangle((x + a, y + 460, x + a + 200, y + 520), 10, fill=c); w = d.textlength(t, font=F(30)); d.text((x + a + 100 - w / 2, y + 471), t, font=F(30), fill='white')
    return im


def wallpaper(d, im):
    """The picture as the screen's background, behind DRAW."""
    s = d.x.screen(); pm = s.root.create_pixmap(im.width, im.height, s.root_depth); gc = pm.create_gc(); raw = im.convert('RGBX').tobytes('raw', 'BGRX'); row = im.width * 4
    for y in range(0, im.height, 20): pm.put_image(gc, 0, y, im.width, min(20, im.height - y), 2, s.root_depth, 0, raw[y * row:(y + 20) * row])
    s.root.change_attributes(background_pixmap=pm); s.root.clear_area(); d.x.sync(); d.kept = pm


def before(d):
    wallpaper(d, desktop()); d.layers('128', *d.episode('11.01')['farm']()); d.fit(); d.move((1500, 1350)); d.wait(.4)


def film(d):
    p = lambda x, y: d.px(x + 30, y + 30)  # (a place in that window)
    at = lambda x, y: (WX + x, WY + y); box = (1300, 1192)  # (under the picture)
    d.say('Somebody asks you: which button is it? *Show* them. `Ctrl+Shift+P`: DRAW steps aside ...', box=TOP, tail=False); d.wait(.6); d.key('ctrl+shift+p'); d.wait(3)
    d.say('... and here is the screen, standing still. *Drag* a box round what you want, and `Enter`.', box=(120, 160), tail=False); d.stroke([at(-30, -30), at(840, 600)], 1.6); d.wait(1); d.key('Return'); d.wait(3)
    d.say('A new picture, and another workspace: ==ANNOTATE==, a few large tools. Your own drawing waits for you.', box=box, tail=False); d.wait(1.6)
    d.say('`R`, a red *box* round the button. `]` makes its line thicker.', box=box, tail=False); d.key('r'); d.wait(.3); d.key(']', 3, .12); d.stroke([p(545, 446), p(775, 534)], .9); d.wait(1)
    d.say('`A`, an *arrow* to it.', box=box, tail=False); d.key('a'); d.stroke([p(400, 420), p(522, 474)], .9); d.wait(1)
    d.say('`N`: one, two, three. Each *click* is the next number.', box=box, tail=False); d.key('n')
    for a in ((186, 104), (186, 168), (186, 232)): d.click(p(*a)); d.wait(.5)
    d.say('`T`, a word or two. Large, SIZE is on the bar.', box=box, tail=False); d.key('t'); d.wait(.6); s = d.text_bar('size'); d.click(s); d.wait(.9); d.click((s[0], s[1] + round((19 * 12 + 16) * 3))); d.wait(.5); d.click(p(300, 396)); d.wait(.6); d.type('Here!', 140); d.wait(.6); d.key('Escape'); d.wait(1)
    d.say('`H`, the *highlighter*, over what must not be missed.', box=box, tail=False); d.key('h'); d.wait(.4); d.key(']', 20, .06); d.stroke([p(44, 316), p(520, 316)], 1.2); d.wait(1)
    d.say('A name that is nobody\'s business? `X`, and drag over it. It is pixels at once.', box=box, tail=False); d.key('x'); d.stroke([p(216, 82), p(520, 126)], 1); d.wait(.8); d.stroke([p(216, 146), p(520, 190)], 1); d.wait(1)
    d.say('Less around it? *Select* what stays, and `C` crops it.', box=box, tail=False); d.click(d.tool('marquee')); d.wait(.4); d.stroke([p(-6, -6), p(806, 566)], 1.2); d.wait(1); d.key('c'); d.wait(1.6)
    d.say('`Ctrl+S` saves it, without a question, in your pictures. `Ctrl+C` copies it, for a mail or a chat.', box=box, tail=False); d.key('ctrl+c'); d.wait(.8); d.key('ctrl+s'); d.wait(2)
    d.say('Or both in one: `Ctrl+Enter`. Saved, copied, and you are *back* in your drawing.', box=box, tail=False); d.key('ctrl+Return'); d.wait(3)
    d.say('Make `DRAW --capture` a shortcut of your computer\'s, and it works from everywhere.', box=TOP, tail=False); d.wait(2.4)
