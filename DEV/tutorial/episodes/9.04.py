"""EP9.04: a DRAW string layer: a house typed letter by letter, a mistake, stepping, an end pulled, a tree recorded, a flower and a sun from presets."""
import re
from PIL import Image, ImageDraw
TITLE = '9.04 - Draw with letters, the DRAW string'
TOP = (380, 84)
LEFT = (380, 150)
LEARN = ['Right, down, left, up', 'Watch it in steps', 'Pull instead of type', 'Record your strokes', 'Numbers as sliders']
NEXT = ['A picture that draws itself', 'Write your own code layer']
COLORS = dict(S='#64b4f0', G='#3c8c3c', H='#aa2828', Y='#ffd23c', T='#1e641e', W='#ffffff')
ART = """
SSSSSSSSSSSSSSSS
SYSYSSSSSSSSSSSS
SSYSSSSSWWSSSSSS
SYSYSSSWSSWSSSSS
SSSSSSWSSSSWSSSS
SSSSSWSSSSSSWSSS
SSSSWSSSSSSSSWSS
SSSWSSSSSSSSSSWS
SSSWWWWWWWWWWWWS
SSSWSSSSSSSSSSWS
SSSWSSSSSSSSSSWS
SSSWSSSWWWWSSSWS
SSSWSSSWSSWSSSWS
SSSWSSSWSSWSSSWS
SSSWWWWWWWWWWWWS
GGGGGGGGGGGGGGGG""".split()


def day():
    im = Image.new('RGBA', (128, 86)); g = ImageDraw.Draw(im)
    for y in range(86): g.line([0, y, 127, y], fill=(70 + y // 2, 150 + y // 3, 235) if y < 70 else (60, 140 - (y - 70) * 2, 60))
    return im


def before(d): d.layers(('DAY', day())); d.wait(.6); d.move((2000, 1150))


def film(d):
    o = d.props
    def mid(key, n=None, fx=.5, fy=.5): l = next(x for x in d._lines(key) if n is None or x[1] == str(n)); i = 1 if n is None else 2; return d._mid(tuple(map(int, l[i:i + 4])), fx, fy)
    but = lambda n: mid('DSPB', n)
    text = lambda: ' '.join(d._lines('DSPT')[0][1:])
    def seek(n):
        d.move((o('X')[0] - 130, 1240))
        for _ in range(12):
            a = list(map(int, d._lines('LPP')[0][2:6])); y = o(n)[1] / d.k
            if a[1] + 80 < y < a[1] + a[3] - 14: return
            d.wheel(y < a[1] + 80, 1); d.wait(.25)
    ed = lambda fx=.3, fy=.1: mid('DSPE', None, fx, fy)
    def end(): x, y = (float(v) for v in ' '.join(d._lines('CLAY')[0]).split('(DRAW@')[1].split(')')[0].split(',')); return round(x) - 10, round(y) + 20  # (the path's end: the door's left foot is 10 right of the start)
    d.say('LAYER > NEW LAYER OF KIND > ==NEW DRAW STRING LAYER==.', box=TOP, tail=False); d.menu('layer', 'NEW LAYER OF KIND', 'NEW DRAW STRING LAYER'); d.wait(1.5); d.hush()
    with d.cut():
        d.key('ctrl+0'); d.wait(.5)
        for _ in range(6):
            if int(d.state('VIEW')[0]) < 300: d.key('ctrl+='); d.wait(.4)
    d.say('A star. And under it the *letters* it is made of.', at=ed(), box=TOP); d.wait(1.4)
    d.say('Click into them, `Ctrl+A`, `Delete`. Now type `R26`: 26 to the ==right==.', at=ed(), box=TOP); d.click(mid('DSPE', None, .9, .9)); d.key('ctrl+a'); d.wait(.4); d.key('Delete'); d.wait(.8); d.type('R26', 250); d.wait(1)
    d.say('==D== is down, ==L== left, ==U== up: a square.', at=ed(), box=TOP); d.type(' D20', 250); d.wait(.6); d.type(' L26', 250); d.wait(.6); d.type(' U20', 250); d.wait(1)
    d.say('The slanted ones are ==E== ==F== ==G== ==H==. `E13 F13` is a roof.', at=ed(), box=TOP); d.type(' E13', 250); d.wait(.7); d.type(' F13', 250); d.wait(1.2)
    d.say('A ==B== in front: go there, but do *not* draw. And then the door.', at=ed(), box=TOP); d.type(' BL10 BD20', 160); d.wait(.8); d.type(' U10 L6 D10', 160); d.wait(1.2)
    d.say('`Ctrl+Home`, and a ==C== is the color: a number of the palette.', at=ed(), box=TOP); d.key('ctrl+Home'); d.wait(.4); d.type('C20 ', 200); d.wait(1.4); d.key('ctrl+End'); d.wait(.3)
    d.say('A letter it does not know gets a red line, and under it you read why. `BackSpace`.', at=ed(.3, 1.05), box=TOP); d.type(' Q5', 200); d.wait(2.2); d.key('BackSpace', 3); d.wait(.6)
    d.say('Now watch it. The start button: nothing is drawn yet. `F10` is one step, and the small *arrow* is the pen.', at=but(1), box=TOP); d.click(but(1)); d.wait(1); d.click(mid('DSPE', None, .9, .9)); d.key('F10', 7, .7); d.wait(.5)
    d.say('`F5` plays the rest. ==STOP==: the whole picture again.', at=but(7), box=TOP); d.key('F5'); d.wait(2.6); d.click(but(8)); d.wait(.6)
    d.say('A path to the door: `L20`. Then `Esc`, and pull the *end* of the line on the canvas. Look at the number.', at=ed(), box=TOP); d.click(mid('DSPE', None, .9, .9)); d.key('ctrl+End'); d.type(' L20', 200); d.wait(.8); d.key('Escape'); d.wait(.5)
    e = end(); d.stroke([d.px(*e), d.px(e[0] - 24, e[1])], 1.8); d.wait(1.4)
    d.say('==REC==: from now on you paint, and DRAW writes the letters. A tree.', at=but(11), box=TOP); d.click(but(11)); d.wait(.4); d.key('Escape'); d.wait(.3); d.key('b')
    d.stroke([d.px(108, 82), d.px(108, 62)], .9); d.wait(.7); d.stroke([d.px(108, 62), d.px(96, 62), d.px(108, 38), d.px(120, 62), d.px(108, 62)], 2.6); d.wait(1); d.click(but(11)); d.wait(.6)
    d.say('A second layer, so the house stays. PRESET: the wheel goes through what is there.', at=d.head('PRESET'), box=TOP); d.menu('layer', 'NEW LAYER OF KIND', 'NEW DRAW STRING LAYER'); d.wait(1.2); d.move(d.head('PRESET')); d.wheel(False, 20, .3); d.wait(1)
    d.say('==VAR - SUNBURST==: 24 rays. `V`, the Move tool, takes it up into the sky.', at=d.px(52, 62), box=(1500, 200)); d.key('v'); d.wait(.4); d.stroke([d.px(52, 62), d.px(16, 14)], 1.4); d.wait(1)
    d.say('RAY is a *number with a name*: how long all 24 of them are. Try the wheel on it.', at=d.head('PRESET'), box=TOP); seek('V_RAY'); d.wait(.4); d.move(o('V_RAY')); d.wheel(False, 12, .16); d.wait(.6); d.wheel(True, 6, .16); d.wait(1)
    with d.cut(): d.click(d.chip(26)); d.wait(.4)
    d.say('One more: ==VAR - ROSETTE==. PETAL is one petal, in letters, drawn eight times round.', at=d.head('PRESET'), box=TOP); d.menu('layer', 'NEW LAYER OF KIND', 'NEW DRAW STRING LAYER'); d.wait(1.2); d.move(d.head('PRESET')); d.wheel(False, 19, .12); d.wait(1); d.stroke([d.px(52, 62), d.px(26, 60)], 1.2); d.wait(.8)
    d.say('Write a smaller petal, and *all eight* change.', at=d.px(26, 60), box=TOP); seek('V_PETAL'); d.wait(.3); d.click(o('V_PETAL')); d.key('ctrl+a'); d.type('E4 R5 F4 G4 L5 H4', 110); d.wait(.6); d.key('Return'); d.wait(.6); d.click(d.layer('')); d.wait(1.2)
    d.say('Not one line of this is painted: it is all letters, and you can change every one of them.', box=TOP, tail=False); d.move((2000, 1150)); d.wait(2.4)
