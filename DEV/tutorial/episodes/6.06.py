"""EP6.06: gradients made of shade characters: linear, radial, a curve, dither, a fill inside an outline, a marked block, a pattern of bricks."""
TITLE = '6.06 - Shade like an ANSI artist'
TOP = (1000, 180)
LOW = (1400, 1205)
LEARN = ['Gradients in text', 'Shapes and curves', 'Dither the steps', 'Shade inside a shape', 'Only a marked block', 'Tile a pattern']
NEXT = ['C64 screens with PETSCII', 'Blocks, stamps, windows', 'Gradients for painting']
COLORS = dict(N='#000000', D='#000044', B='#000088', L='#0000aa', R='#ff5555', O='#d42a2a', M='#aa0000', W='#ffffff', G='#888888')
ART = """
NNNNDDDBBLLLBBDD
NWWGGDDBRRRRBBDD
NNNNDDBRRROOOBBD
NNNDDBRRRROOOMBD
NNNDDBRRROOOOMBD
NNNDDBRROOOOMMBD
NNNDDBROOOOMMMBD
NNNNDDBOOOMMMBBD
NNNNDDDBMMMMBBDD
NNNNDDDBBLLLBBDD
MMNMMNMMNMMNMMNM
NMMNMMNMMNMMNMMN
MMNMMNMMNMMNMMNM
NMMNMMNMMNMMNMMN
MMNMMNMMNMMNMMNM
NMMNMMNMMNMMNMMN""".split()


def before(d):
    d.ansi({}, 'SKY'); c = d.cell; t = d.txp
    d.click(t('NEWLAYER', tab='PAGE')); d.wait(1); d.key('Escape', 2)
    d.rename('', 'PLANET')
    d.click(t('PAL12')); d.key('c'); d.wait(.4); d.stroke([c(44, 4, 0), c(71, 17, 1)], .8); d.wait(.5)
    d.click(d.layer('SKY.bin')); d.key('t'); d.wait(.3); d.click(c(2, 2)); d.wait(.4); d.click(t('TAB:FILL'))


def film(d):
    c = d.cell; t = d.txp
    d.say('ANSI artists shade by hand, with five characters: empty, light, medium, dark, *solid*. DRAW can do it for you.', at=t('FKEY3'), box=TOP); d.wait(1.5)
    d.say('Two colors: blue, and black behind it. `Alt+G`, and the ==gradient== is on.', at=t('GRAD'), box=TOP); d.click(t('PAL1')); d.wait(.3); d.right_click(t('PAL0')); d.wait(.4); d.key('alt+g'); d.wait(1)
    d.say('Drag over the page, from where it is blue to where it is black. `Shift` keeps it *straight*.', at=c(20, 12), box=TOP); d.stroke([c(20, 23), c(60, 3)], 1.6); d.wait(1); d.hold('shift'); d.stroke([c(40, 24), c(44, 1)], 1.4); d.let_go('shift'); d.wait(1.2)
    d.say('SHAPE: RADIAL. From the middle of the planet outward, it is a **glow**.', at=t('GSHAPE1'), box=TOP); d.click(t('GSHAPE1')); d.wait(.4); d.stroke([c(57, 10), c(5, 24)], 1.6); d.wait(1)
    d.say('Another CURVE, and more of it stays bright.', at=t('GCURVE3'), box=TOP); d.click(t('GCURVE3')); d.wait(.4); d.stroke([c(57, 10), c(5, 24)], 1.3); d.wait(1)
    d.say('Hard steps? DITHER: STAGGER mixes two shades, and EDGE 2 only where they *meet*.', at=t('GRULE1'), box=TOP); d.click(t('GRULE1')); d.wait(.4); d.click(t('GEDGE2')); d.wait(.4); d.stroke([c(57, 10), c(5, 24)], 1.3); d.wait(1.2)
    d.say('The planet is an outline on a layer of its own. `Esc`, a click on that layer, `F` for Fill, STYLE: GRADIENT.', at=d.layer('PLANET'), box=TOP); d.key('Escape', 2); d.click(d.layer('PLANET')); d.wait(.4); d.key('f'); d.wait(.6); d.click(d.bar(196)); d.wait(.6)
    d.say('Bright red and red. Press inside and *drag*: only the planet takes it. Light from the left.', at=c(50, 8), box=LOW); d.click(t('PAL12')); d.right_click(t('PAL4')); d.click(t('GCURVE0')); d.wait(.3); d.stroke([c(50, 7), c(68, 15)], 1.5); d.wait(1.4)
    d.say('Back on the sky, `T`: a name.', at=c(4, 2), box=TOP); d.click(d.layer('SKY.bin')); d.key('t'); d.wait(.3); d.click(c(4, 2)); d.wait(.4); d.click(t('PAL15')); d.right_click(t('PAL0')); d.type('THE SILENT PLANET', 90); d.wait(.6)
    d.say('Mark a few cells under it and press `G`: now the gradient stays in the ==block==.', at=c(12, 4), box=TOP); d.stroke([c(4, 4), c(28, 4)], .8); d.wait(.4); d.key('g'); d.wait(.4); d.click(t('GSHAPE0', tab='FILL')); d.wait(.3); d.stroke([c(4, 4), c(28, 4)], 1); d.wait(.9); d.key('Escape', 2); d.wait(.4)
    d.say('Patterns too. Three cells are one brick: `F4`, `F4`, `F7`, dark red.', at=c(5, 20), box=TOP); d.click(c(4, 20)); d.wait(.3); d.click(t('PAL4')); d.right_click(t('PAL0'))
    for k in ('F4', 'F4', 'F7'): d.key(k, gap=.3)
    d.wait(.6)
    d.say('Mark them, + MARKED under PATTERN, and STAGGER: BRICK.', at=c(5, 20), box=TOP); d.stroke([c(4, 20), c(6, 20)], .6); d.wait(.4); d.click(t('PPICK', tab='FILL')); d.wait(.6); d.click(t('PSTAG1')); d.wait(.8)
    d.say('Mark the ground, TILE, and there is a **wall**.', at=c(40, 22), box=LOW); d.stroke([c(0, 20), c(79, 24)], 1); d.wait(.4); d.click(t('PTILE', tab='FILL')); d.wait(.8); d.key('Escape'); d.wait(.8)
    d.say('Nothing here but letters. *Somebody is up there, and very quiet.*', box=TOP, tail=False); d.move((2300, 1000)); d.wait(3)
