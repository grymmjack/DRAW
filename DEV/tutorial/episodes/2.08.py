"""EP2.08: mouse pressure in PEN CONTROL: SPEED, TAPER, WHEEL, the PRESSURE tab, the preset MOUSE INK: a bird and grass."""
import math
from PIL import Image
TITLE = '2.08 - Thick and thin lines'
WHITE, BLACK, BLUE, RED, GREEN, DARK, GOLD, NAVY = 31, 0, 2, 22, 11, 10, 21, 1
TOP = (380, 84)
LOW = (380, 1130)
LEARN = ['Pressure with a mouse', 'Fast is thin', 'Pointed ends', 'What a pen adds', 'All of it in one click']
NEXT = ['Snapping and clean angles', 'Steady lines']
COLORS = dict(K='#000000', G='#55ff55', D='#00aa00')
ART = """
................
.......KK.......
.....KKK........
...KKKK.........
..KKKKK....KKK..
.KKKKKKKKKKKK...
KKK.KKKKKKK.....
K.....KKKK......
.......KK.......
................
...G......G.....
..GG..D..GG..D..
..G..DD..G..DD..
.GG..D..GG..DD..
.GGG.DD.GGG.DDD.
................""".split()


def before(d):
    d.picture(Image.new('RGBA', (128, 128), '#ffffff'), 'paper'); d.key('ctrl+shift+n'); d.wait(.5)
    d.menu('view', 'PANELS', 'PEN CONTROL'); d.wait(1); d.fit(); d.click(d.bar(26)); d.click(d.tool('cmd:958')); d.click(d.bar(24, .42)); d.click(d.chip(NAVY))


def film(d):
    p = d.px; S = lambda pts, secs: d.stroke([p(*q) for q in pts], secs); wave = lambda y, a=5: [(8 + i * 1.4, y + a * math.sin(i / 9)) for i in range(80)]
    d.move(p(64, 30))
    d.say('Ink from a pen is never even. From a mouse it always is.', box=TOP, tail=False); S(wave(14), 1.6); d.wait(1)
    d.say('PEN CONTROL has a tab for that: MOUSE. It makes up a *pressure*.', at=d.pen(24, 3, 4), box=LOW); d.click(d.pen(24, 3, 4)); d.wait(1)
    d.say('SPEED: a slow stroke is **heavy** ...', at=d.pen(25, 2, 4), box=LOW); d.click(d.pen(25, 2, 4)); d.wait(.5); S(wave(34, 3), 4.5); d.wait(.4)
    d.say('... and a quick one is *light*.', box=LOW, tail=False); S(wave(50, 3), .45); d.wait(1)
    d.say('TAPER: how long a stroke takes to begin and to end. Now it has *points*.', at=d.pen(32, .35), box=LOW); d.click(d.pen(32, .3)); d.wait(.4); d.click(d.pen(33, .5)); d.wait(.4); S(wave(70, 6), 2.2); d.wait(1.2)
    d.say('WHEEL: turn the mouse wheel __while you draw__. Up is heavier, down is lighter.', at=d.pen(25, 3, 4), box=LOW); d.click(d.pen(25, 3, 4)); d.wait(.4)
    w = wave(98, 6); d.move(p(*w[0])); d._button(1, True); d.wait(.1); d.wheel(False, 6, .03)
    for i in range(6): d.glide([p(*q) for q in w[i * 13:i * 13 + 14]], .5); d.wheel(i % 2 == 0, 9, .02)
    d._button(1, False); d.wait(1.2)
    d.say('A real pen on a tablet does all this with your hand. The tab PRESSURE is made for it: SIZE, OPACITY, and TIP against stray dots.', at=d.pen(24, 0, 4), box=LOW); d.click(d.pen(24, 0, 4)); d.wait(3)

    with d.cut(): d.hush(); d.key('ctrl+z', 5, .3); d.move(p(64, 60))
    d.say('With a mouse, the shortest way is a preset: a right-click on the panel, MOUSE INK.', box=LOW, tail=False); d.pen_preset('Mouse Ink'); d.wait(1.2)
    d.say('Speed, points and a steady line, all at once. A bird:', box=LOW, tail=False); d.click(d.chip(BLACK)); d.wait(.4)
    S([(30, 44), (40, 30), (54, 27), (64, 34), (72, 46), (88, 50), (106, 44)], 2.2)          # beak side, head, back, tail
    S([(30, 44), (36, 60), (52, 70), (72, 66), (90, 56), (106, 44)], 2.2)                    # belly
    S([(30, 44), (18, 43), (31, 38)], .9); S([(52, 48), (66, 60), (82, 52)], 1.2); S([(60, 47), (70, 54), (80, 48)], .9)
    d.click(p(42, 38)); d.wait(.8)
    d.say('And grass: quick strokes, from the ground up.', box=LOW, tail=False)
    for i in range(15):
        x = 8 + i * 8; d.click(d.chip(DARK if i % 2 else GREEN)); S([(x, 120), (x + 1, 104), (x + (7 if i % 3 else -5), 88 + i % 4 * 4)], .4)
    d.wait(1.2)
    d.say('Your own mixture? SAVE PRESET, in the same menu, gives it a name.', at=d.pen(24, 0, 4), box=LOW); x, y = d.pen(24, 0, 4); d.right_click((x, y + 60 * d.k)); d.wait(2); d.key('Escape'); d.wait(.5)
    d.say('MOUSE back to OFF, and every stroke is even again.', at=d.pen(24, 3, 4), box=LOW); d.click(d.pen(24, 3, 4)); d.wait(.4); d.click(d.pen(25, 0, 4)); d.wait(1.6)
    d.say('Slow is thick, quick is thin, and the ends come to a point.', box=TOP, tail=False); d.move(p(118, 70)); d.wait(3)
