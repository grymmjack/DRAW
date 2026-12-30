"""EP9.03: NEW CODE LAYER with a new name (DRAW's starter), a star in eight lines, POINTS and INK as inputs, a mistake (the red button), RANDOM. The editor is a card (cards.code) of the very file that is saved."""
import os
from PIL import Image, ImageDraw
import random
TITLE = '9.03 - Write your own code layer'
TOP = (380, 84)
LOW = (400, 1090)
OPTIONS = {'CODE_QB64PE': os.path.expanduser('~/git/qb64pe/qb64pe'), 'CODE_EDITOR': '/bin/true'}
LEARN = ['DRAW writes the start', 'Save, and see it', 'Add a slider', 'Add a color', 'Find a mistake']
NEXT = ['A code layer that moves', 'Fire, snow and other code effects', 'Shader layers, backgrounds that move']
COLORS = dict(N='#1c1c50', n='#30307a', W='#ffffff', Y='#ffd23c', O='#e6963c', h='#28285a')
ART = """
NNNNNNNNNNNNNNNN
NNWNNNNYNNNNNNNN
NNNNNNNYYNNNWNNN
NNNNNNYYYNNNNNNN
NNNNNNYYYYNNNNNN
NYYYYYYYYYYYYYNN
NNYYYYYYYYYYYNNN
NNNYYYYYYYYONNWN
NNNNYYYYYYOONNNN
NNNNYYYYYYYNNNNN
NNNYYYYYYYYONNNN
nnnYYYYnnYYYnnnn
nnYYYnnnnnYYYnnn
hhYYhhhhhhhYYhhh
hhhhhhhhhhhhhhhh
hhhhhhhhhhhhhhhh""".split()
STAR = """points = 5: c~& = _RGB32(255, 210, 60)
FOR i = 0 TO points * 2 ' a tip, a corner, a tip ...
    a = i * 3.1416 / points - 1.5708
    r = 80: IF i MOD 2 THEN r = 34
    x = 160 + COS(a) * r: y = 100 + SIN(a) * r
    IF i THEN LINE (x0, y0)-(x, y), c~&
    x0 = x: y0 = y
NEXT
PAINT (160, 100), c~&""".split('\n')


def night():
    im = Image.new('RGBA', (320, 200)); g = ImageDraw.Draw(im); r = random.Random(5)
    for y in range(200): g.line([0, y, 320, y], fill=(20 + y // 8, 20 + y // 8, 64 + y // 3))
    for _ in range(90): g.point([r.randint(0, 319), r.randint(0, 150)], fill=r.choice(('#ffffff', '#a0a0dc', '#6464aa')))
    for x, h in ((30, 40), (110, 26), (200, 46), (290, 30)): g.ellipse([x - 90, 200 - h, x + 90, 200 + h], fill='#14143c')
    return im


def before(d):
    m = os.path.join(d.home, 'mine'); os.makedirs(m, exist_ok=True); f = os.path.join(m, 'FIRST')  # (so its window opens in this folder, not in the computer's own)
    if not os.path.exists(f + '.draw.bas'): d.menu('layer', 'NEW LAYER OF KIND', 'NEW CODE LAYER'); d.wait(.8); d.fresh(f); d.wait(3)
    d.layers(('NIGHT', night())); d.wait(.6); d.move((2000, 1150))


def film(d):
    import cards
    o = d.props; home = os.path.join(d.home, 'mine'); os.makedirs(home, exist_ok=True); bas = os.path.join(home, 'STAR.draw.bas'); doc = os.path.join(d.home, 'scene', 'scene.draw'); os.makedirs(os.path.dirname(doc), exist_ok=True); n = [0]
    if os.path.exists(bas): os.remove(bas)  # (tried twice in one session)
    src = lambda: open(bas).read().split('\n')
    def at(t, L=None): return next(i for i, l in enumerate(L or src()) if (l.startswith(t) if t[0] == "'" else t in l))
    def write(L): open(bas, 'w').write('\n'.join(L))
    def editor(L, a, b, new, text, bad=(), secs=2.5):
        """The editor, full screen, with rows a to b of L; then back in the document, before the file is saved."""
        n[0] += 1; f = os.path.join(d.home, f'code{n[0]}', 'code.png')
        t = cards.code(f, 'STAR.draw.bas', [(l.split(" ' an error")[0])[:73] for l in L[a:b]], [i - a for i in new], a + 1, bad=[i - a for i in bad])
        d.hush()
        with d.cut(): d.key('Escape'); (d.menu('file', 'SAVE AS'), d.wait(1), d.save_as(doc)) if n[0] == 1 else d.key('ctrl+s'); d.wait(1.2)
        d.show(f, .3); d.say(text, box=(1500, 1130), tail=False); d.wait(max(.5, min(t, 9) - 3)); d.wait(secs); d.hush()
        with d.cut(): d.key('Escape'); d.wait(.5); d.open(doc); d.wait(1.5); d.drawn()
    d.say('This one is for you if you know a little *BASIC*. LAYER > NEW LAYER OF KIND > ==NEW CODE LAYER==.', box=TOP, tail=False); d.menu('layer', 'NEW LAYER OF KIND', 'NEW CODE LAYER'); d.wait(.8)
    d.say('Not a file that is there, but a *new* name: `STAR`.', box=LOW, tail=False); d.fresh(os.path.join(home, 'STAR')); d.wait(.5); d.drawn()
    d.say('DRAW has written a program for you, and it works: it draws a white frame.', at=d.px(319, 100), box=TOP); d.wait(1.6)
    L = src(); editor(L, at("'$DRAW:LAYER"), at('SYSTEM 0') + 1, [], 'And it opened it in your editor. A line that says what it is, an empty picture, *your part*, and the picture saved.')
    i = at('LINE (0, 0)'); L = L[:i] + STAR + L[i + 1:]; editor(L, at('_NEWIMAGE', L), at('SYSTEM 0', L) + 1, range(i, i + len(STAR)), 'The line with the white frame goes. Nine lines instead: a star of *points* tips, filled.')
    d.say('Save it in the editor. DRAW sees that, and draws the layer again *by itself*.', at=d.layer('STAR'), box=TOP); d.wait(.6); write(L); d.wait(1.5); d.drawn(); d.wait(1.8)
    j = at("'$DRAW:LAYER", L) + 1; L = L[:j] + ['\'$UX:INPUT POINTS RANGE 3 24 5 1 "POINTS"'] + L[j:]; k = at('points = 5', L); L[k] = 'points = VAL(ENVIRON$("DRAW_POINTS")): c~& = _RGB32(255, 210, 60)'
    editor(L, j - 1, at('PAINT (', L) + 1, (j, k), 'A ==slider== is one line: its name, from 3 to 24, starting at 5. And the program asks for the value.')
    d.say('Save, and there it is. Pull it: the program is not built again, it only *runs* again.', at=d.layer('STAR'), box=TOP); write(L); d.wait(1.5); d.drawn(); d.wait(.6)
    for v in (8, 24, 6): d.pull('POINTS', v, 3, 24); d.wait(1.3)
    L = L[:j + 1] + ['\'$UX:INPUT INK COLOR #FFD23C "COLOR"'] + L[j + 1:]; k = at('points = VAL', L); L[k] = 'points = VAL(ENVIRON$("DRAW_POINTS"))'; L.insert(k + 1, 'c~& = VAL("&HFF" + MID$(ENVIRON$("DRAW_INK"), 2))')
    editor(L, j - 1, at('PAINT (', L) + 1, (j + 1, k, k + 1), 'A ==color== goes the same way. It comes as `#FFD23C`, and BASIC wants `&HFFFFD23C`.')
    write(L); d.wait(1.5); d.drawn(); d.wait(.6)
    d.say('One field more, and one color fits every sky.', at=o('INK'), box=TOP); d.wait(1.5)
    k = at('PAINT (', L); good = L[k]; L[k] = 'PAINTT (160, 100), c~&' ; editor(L, j - 1, k + 1, (), 'Everybody mistypes. PAINT with one T too many, and saved.', bad=(k,), secs=1.5)
    write(L); d.wait(2.5)
    red = (2482, d.layer('STAR')[1])
    d.say('The star stays, but its button is *red*. Rest the pointer on it: the line, and what is wrong.', at=red, box=TOP); d.move(red); d.wait(3)
    L[k] = good; d.say('Mend it, save, and it is white again.', at=red, box=TOP); d.move((2000, 1150)); write(L); d.wait(2); d.drawn(); d.wait(1)
    d.say('And everything of DRAW works on your own layer: ==RANDOM==, GO.', at=d.head('GO'), box=TOP)
    for _ in range(4): d.click(d.head('GO')); d.wait(1.5)
    d.say('SAVE keeps the one you like, for the next picture.', at=d.head('SAVE'), box=TOP); d.wait(2)
