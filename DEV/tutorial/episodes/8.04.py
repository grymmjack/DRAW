"""EP8.04: gradients on objects: a sunset poster: Alt+G, stops, the middle dot, radial with a focus, a pattern bin with F, words as an object with gold in them."""
from PIL import Image
TITLE = '8.04 - Colors that flow, gradients on shapes'
TOP = (380, 84)
LOW = (400, 1150)
LEARN = ['Lay a gradient', 'Change its colors', 'Round like a ball', 'Patterns as paint', 'Letters of gold']
NEXT = ['Fade things out', 'Combine and cut shapes', 'Gradients for painting']
COLORS = dict(a='#1e1450', b='#5a1e78', c='#aa2d82', d='#f0505a', e='#ff8c3c', f='#ffbe46', S='#fff0a0', s='#ffd25a', W='#143c78', w='#1e64a0', G='#ffd750')
ART = """
aaaaaaaaaaaaaaaa
aaaaaaaaaaaaaaaa
bbbbbbbbbbbbbbbb
bGGbGbGbGGbGbGbb
cGccGcGcGcGcGccc
cGGcGGGcGcGGGccc
ccccccSSSScccccc
dddddSSSSSSddddd
ddddSSSSSSSSdddd
eeeessssssssseee
eeeessssssssseee
wWwWwWwWwWwWwWwW
WwWwWwWwWwWwWwWw
wWwWwWwWwWwWwWwW
WWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWW""".split()


def before(d): d.picture(Image.new('RGBA', (160, 100), '#ffffff'), 'PAPER'); d.menu('layer', 'NEW LAYER OF KIND', 'NEW VECTOR LAYER'); d.wait(.6); d.click(d.clear_chip()); d.right_click(d.chip(27)); d.move((2000, 1150))


def film(d):
    p, o, mid = d.px, d.props, lambda b: ((b[0] + b[2]) / 2, (b[1] + b[3]) / 2)
    def box(key, a, b, s=.8): d.key(key); d.wait(.3); d.stroke([p(*a), p(*b)], s); d.wait(.5)
    def stop(k, key='VGRS'):
        l = next(l for l in d._lines(key) if l[1] == str(k)); return round(float(l[2]) * d.k), round(float(l[3]) * d.k)
    d.say('A vector layer, and a box for the sky. Flat and dull.', at=p(80, 40), box=LOW); box('r', (0, 0), (159, 99))
    d.say('Click it with `V`, then `Alt+G`, the ==Gradient tool==. A drag from the top down: navy to pink, FG and BG.', at=p(80, 10), box=LOW); d.key('v'); d.wait(.3); d.click(p(80, 40)); d.wait(.4); d.key('alt+g'); d.wait(.5); d.right_click(d.chip(27)); d.click(d.chip(1)); d.wait(.3); d.stroke([p(80, 3), p(80, 70)], 1.1); d.wait(.8)
    d.say('A double-click on the line: one more ==stop==. A color of the palette, and it has it. A sunset needs orange.', at=p(80, 50), box=LOW); d.double_click(p(80, 52)); d.wait(.7); d.click(d.chip(21)); d.wait(.8)
    d.say('Or pull a color right onto a stop. The last one, pale yellow.', at=stop(2), box=LOW); d.stroke([d.chip(30), stop(2)], 1.1); d.wait(.8)
    d.say('The ==dot== between two stops is where the blend is half way. Pull it, and the night is longer.', at=stop(0, 'VGRM'), box=LOW); a = stop(0, 'VGRM'); d.stroke([a, (a[0], a[1] + 70)], .9); d.wait(.9)
    free = lambda: (d.key('Escape'), d.key('v'), d.wait(.3), d.click(p(-9, 50)), d.wait(.4))
    def shift(a, b): d.move(a); d._key('keydown', 'shift'); d.wait(.2); d.stroke([a, b], .9); d._key('keyup', 'shift'); d.wait(.8)
    d.say('The sun: `C`, a circle. In Tool Options ==RADIAL==: a drag from its middle to its edge.', at=p(80, 50), box=LOW); free(); d.click(d.clear_chip()); d.right_click(d.chip(30)); d.wait(.3); box('c', (60, 32), (100, 72)); d.key('v'); d.wait(.3); d.click(p(72, 46)); d.wait(.4); d.key('alt+g'); d.wait(.4); d.menu('vect', 'GRADIENT', 'RADIAL'); d.wait(.4); d.click(d.chip(30)); d.right_click(d.chip(22)); d.stroke([p(80, 52), p(100, 52)], .9); d.wait(.7)
    d.say('`Shift` on its middle moves only the ==bright spot==. The disc is a *ball* now.', at=p(72, 44), box=LOW); shift(p(80, 52), p(72, 43)); d.wait(.6)
    d.say('The sea: a box, and `F`, the *Fill tool*. `F3` shows the ==patterns== of the Drawer. A click on one, a click on the sea.', at=p(80, 86), box=LOW); free(); d.click(d.clear_chip()); d.right_click(d.chip(2)); box('r', (0, 70), (159, 99)); free(); d.click(d.chip(4)); d.right_click(d.chip(2)); d.key('f'); d.wait(.3); d.key('F3'); d.wait(.6); d.click(d.bin(3)); d.wait(.5); d.click(p(30, 90)); d.wait(1)
    h = lambda k: next((round(float(l[2]) * d.k), round(float(l[3]) * d.k)) for l in d._lines('VFLH') if l[1] == str(k))
    d.say('One tile has a frame with ==handles==: pull the corner, and the waves are bigger. The round one turns them.', at=h(4), box=LOW); a = h(4); d.stroke([a, (a[0] + 40, a[1] + 40)], .9); d.wait(.7); a = h(5); d.stroke([a, (a[0] + 60, a[1] + 40)], .9); d.wait(.9)
    def first(): l = next(l for l in open(d.dump + '.artw', encoding='latin-1') if l.startswith('ARTWC LIST ')).split(); return (int(l[2]) + 60) * d.k, (int(l[3]) + 9) * d.k
    d.say('A word: `T`, a click. On a vector layer it is a *text object*. A font, a size, OK.', at=p(30, 14), box=LOW); free(); d.click(d.chip(31)); d.key('t'); d.wait(.4); d.click(p(22, 6)); d.wait(1); d.type('SUNSET', 90); d.wait(.4)
    d.click(d.win('FIND')); d.type('chunky', 60); d.wait(.6); d.click(first()); d.wait(.5); d.double_click(d.win('N_SIZE')); d.key('ctrl+a'); d.type('18', 60); d.key('Tab'); d.wait(.8); d.click(d.win('OK')); d.wait(1)
    b = d.objects()[-1][2]; c = (b[0] + b[2]) / 2
    d.say('Letters are shapes. `Alt+G`, from their top to their feet: ==gold==.', at=p(c, b[3] + 2), box=LOW); d.key('v'); d.wait(.3); d.key('alt+g'); d.wait(.4); d.menu('vect', 'GRADIENT', 'LINEAR'); d.wait(.3); d.click(d.chip(30)); d.right_click(d.chip(20)); d.stroke([p(b[0] + 7, b[1] + 1), p(b[0] + 7, b[3] - 1)], .9); d.wait(1)
    d.say('And it is still *text*: `V`, a double-click on a letter, other words. The gold stays.', at=p(c, b[3] + 2), box=LOW); d.key('Escape'); d.key('v'); d.wait(.3); d.double_click(p(b[0] + 7, b[1] + 1)); d.wait(1.1); d.key('ctrl+a'); d.type('SUNRISE', 90); d.wait(.6); d.click(d.win('OK')); d.wait(1.2)
    d.say('Every one of these colors can still be changed.', box=TOP, tail=False); free(); d.key('b'); d.move((2000, 1150)); d.wait(2)
