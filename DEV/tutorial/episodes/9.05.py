"""EP9.05: a rocket of pixels becomes a DRAW string, plays itself, REVEAL: EVEN over 24 frames, a GIF, and the same string in a QB64-PE program that really runs (its own picture)."""
import os, subprocess
from PIL import Image, ImageDraw
TITLE = '9.05 - A picture that draws itself'
TOP = (380, 84)
OPTIONS = {'CODE_QB64PE': os.path.expanduser('~/git/qb64pe/qb64pe')}
LEARN = ['Sprite to DRAW string', 'Watch it draw', 'Reveal it over frames', 'A GIF of it', 'Into a program']
NEXT = ['Draw with letters, the DRAW string', 'Your art as a QB64 program', 'Save it as a GIF']
COLORS = dict(N='#14143c', W='#ffffff', R='#dc2828', C='#50c8ff', G='#a0a0b4', Y='#ffd23c', O='#ff8c28')
ART = """
NNNNNNNRRNNNNNNN
NNNNNNRRRRNNNNNN
NNNNNNRRRRNNNNNN
NNNNNWWWWWGNNNNN
NNNNNWWWWWGNNNNN
NNNNNWWCCWGNNNNN
NNNNNWCCCCGNNNNN
NNNNNWWCCWGNNNNN
NNNNNWWWWWGNNNNN
NNNNRWWWWWGRNNNN
NNNRRWWWWWGRRNNN
NNNRRWWWWWGRRNNN
NNNRRNNGGNNRRNNN
NNNNNNYYYONNNNNN
NNNNNNNYYNNNNNNN
NNNNNNNNONNNNNNN""".split()


def rocket():
    im = Image.new('RGBA', (48, 48)); g = ImageDraw.Draw(im); k = '#000000'
    g.polygon([(16, 24), (8, 34), (8, 41), (17, 37)], fill='#a80000', outline=k); g.polygon([(31, 24), (39, 34), (39, 41), (30, 37)], fill='#a80000', outline=k)
    g.ellipse([15, 3, 32, 50], fill='#ffffff', outline=k); g.rectangle([10, 40, 37, 47], fill=(0, 0, 0, 0)); g.polygon([(8, 41), (8, 34), (12, 30), (16, 37)], fill='#a80000', outline=k); g.polygon([(39, 41), (39, 34), (35, 30), (31, 37)], fill='#a80000', outline=k)
    g.line([17, 39, 30, 39], fill=k); g.polygon([(18, 12), (23, 3), (24, 3), (29, 12)], fill='#ff5454', outline=k); g.ellipse([19, 16, 28, 25], fill='#54ffff', outline=k); g.line([22, 18, 21, 20], fill='#ffffff')
    g.polygon([(20, 40), (27, 40), (24, 47), (23, 47)], fill='#ffff54', outline='#ff5454')
    return im


def program(d, lines):
    """The program of the film, really built and run: its picture, and its lines as the editor shows them."""
    at = os.path.join(d.home, 'bas'); os.makedirs(at, exist_ok=True); src = os.path.join(at, 'rocket.bas'); png = os.path.join(at, 'out.png'); qb = OPTIONS['CODE_QB64PE']
    open(src, 'w').write('\n'.join(['$CONSOLE:ONLY', 'DIM p AS LONG', 'p = _NEWIMAGE(160, 100, 32): _DEST p: CLS', *lines, f'_SAVEIMAGE "{png}", p', 'SYSTEM']))
    subprocess.run([qb, '-x', '-w', '-o', os.path.join(at, 'rocket.run'), src], cwd=at, check=True, stdout=subprocess.DEVNULL); subprocess.run([os.path.join(at, 'rocket.run')], cwd=at, check=True, env=d.env, timeout=30)
    rows = ['SCREEN _NEWIMAGE(160, 100, 32)']
    for l in lines:
        while len(l) > 73 and not l.startswith("'"): rows.append(l[:73]); l = l[73:]
        rows.append(l[:73])
    return Image.open(png).convert('RGB'), rows


def before(d): d.sheet((48, 48), 24, 12, ('ROCKET', [rocket()] + [None] * 23)); d.wait(.6); d.move((2000, 1150))


def film(d):
    o = d.props
    but = lambda n: d.mid('DSPB', n)
    d.say('A small rocket, painted with pixels, on the first of 24 frames.', at=d.px(24, 24), box=TOP); d.wait(1)
    d.say('LAYER > DRAW STRING > ==CONVERT TO DRAW STRING==.', box=TOP, tail=False); d.menu('layer', 'DRAW STRING', 'CONVERT TO DRAW STRING'); d.wait(1.6)
    with d.cut(): d.move(d.px(6, 8)); d.wheel(True, 3, .3); d.wait(.5); d.move((2000, 1150))
    d.say('Now there are two: the pixels, and above them the same rocket as *one long string of letters*.', at=d.mid('DSPE'), box=TOP); d.wait(1.6)
    d.say('Hide the old one with its eye. Nothing is missing.', at=d.layer('ROCKET', 'eye'), box=TOP); d.click(d.layer('ROCKET', 'eye')); d.wait(1.6)
    d.say('==+== makes it faster, and ==PLAY== draws it, stroke by stroke.', at=but(7), box=TOP); [(d.click(but(10)), d.wait(.12)) for _ in range(9)]; d.click(but(7)); d.wait(9); d.click(but(8)); d.wait(.5)
    with d.cut(): d.key('ctrl+0'); d.wait(.5)
    d.say('LAYER PROPERTIES, REVEAL: ==EVEN==. Now every frame shows a little more of it.', at=d.head('PRESET'), box=TOP); d.seek('REVEAL'); d.wait(.5); d.spin('REVEAL', 'EVEN'); d.wait(3)
    d.say('Enter on the number pad: the rocket *draws itself*.', box=TOP, tail=False); d.key('KP_Insert'); d.wait(.8); d.key('KP_End'); d.key('KP_Enter'); d.wait(5); d.key('KP_Enter'); d.wait(.3)
    d.say('LAYER > DRAW STRING > ==COPY DRAW STRING AS QB64==.', box=TOP, tail=False); d.menu('layer', 'DRAW STRING', 'COPY DRAW STRING AS QB64'); d.wait(1.5)
    lines = next(l[5:] for l in open(d.dump, encoding='latin-1') if l.startswith('DSQB ')).rstrip('\n').replace('\\n', '\n').replace('\\\\', '\\').strip().split('\n')
    im, rows = program(d, lines)
    with d.cut(): d.key('KP_Insert'); d.wait(.6); d.key('KP_End'); d.wait(.3)
    d.say('And as a file for everybody. ANIM > EXPORT > ==ANIMATED GIF==.', box=TOP, tail=False); f = os.path.join(d.home, 'rocket'); os.makedirs(f, exist_ok=True); g = os.path.join(f, 'rocket.gif'); d.menu('anim', 'EXPORT', 'ANIMATED GIF'); d.wait(1); d.save_as(g, 40); d.wait(1.5); d.hush(); d.show(g, 4.2)
    import cards
    a = os.path.join(d.home, 'code', 'code.png'); cards.code(a, 'ROCKET.bas', rows, range(1, len(rows)), each=.12, last=9)
    d.show(a, .4); d.say('And in QB64-PE: `SCREEN _NEWIMAGE(160, 100, 32)`, then paste. That is the *whole* program.', box=(1200, 1000), tail=False); d.wait(5.5); d.hush()
    b = os.path.join(d.home, 'run', 'run.png'); cards.window(b, 'ROCKET', im, 3); d.show(b, .4); d.say('Run it: the same rocket, and no picture file goes with it.', box=(1200, 1080), tail=False); d.wait(3)
