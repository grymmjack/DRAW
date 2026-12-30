"""EP9.07: a ship over shader layers: STARFIELD LIVE, PLASMA, TUNNEL (its CENTER on the canvas), FIRE in 6 bands, SYNTH GRID, SNAP TO PALETTE and CRT as filters above, a rasterized one."""
import os
from PIL import Image
TITLE = '9.07 - Shader layers, backgrounds that move'
TOP = (380, 84)
LOW = (380, 1180)
LEARN = ['A moving background', 'Change it: sliders', 'Your own palette', 'Filter all below', 'Turn it into pixels']
NEXT = ['Live effects, shadow and glow', 'Code layers, a first look', 'A code layer that moves']
COLORS = dict(N='#14062d', P='#e63cbe', C='#3cdcff', Y='#ffe650', O='#ff8228', V='#501464', W='#ffffff')
ART = """
NNNNNNNNNNNNNNNN
NWNNNNNNNNNNNWNN
NNNNNYYYYYYNNNNN
NNNNYYYYYYYYNNNN
NWNNOOOOOOOONNNN
NNNNNNNNNNNNNNWN
VVVVOOOOOOOOVVVV
PPPPPPPPPPPPPPPP
VVPVVPVVVPVVPVVV
VPVVVPVVVPVVVPVV
PPPPPPPPPPPPPPPP
PVVVPVVVVVPVVVPV
VVVPVVVVVVVPVVVP
VVPVVVVVVVVVPVVV
PPPPPPPPPPPPPPPP
PVVVVPVVVVVPVVVV""".split()


def ship(root):
    im = Image.open(os.path.join(root, 'SAMPLES/Ship.png')).convert('RGBA'); c = Image.new('RGBA', (240, 150)); c.paste(im, (70, 40)); return c


def before(d):
    import film
    d.layers(('SPACE', Image.new('RGBA', (240, 150), '#000000')), ('SHIP', ship(film.ROOT))); d.wait(.6); d.move((2000, 1150))


def film(d):
    o = d.props
    def pick(name, secs=2.2): d.spin('SHADER', name, 60); d.wait(secs)
    def new(over): d.click(d.layer(over)); d.wait(.4); d.menu('layer', 'NEW LAYER OF KIND', 'NEW SHADER LAYER'); d.wait(1.5)
    d.say('A ship, and behind it nothing yet. Click the lowest layer, then LAYER > NEW LAYER OF KIND > ==NEW SHADER LAYER==.', at=d.layer('SPACE'), box=TOP); new('SPACE')
    d.say('A *shader* is a very small program that runs on your graphics card. SHADER is which one: ==STARFIELD==.', at=o('SHADER'), box=TOP); pick('STARFIELD', .8)
    d.say('And ==LIVE==: it moves while you work.', at=o('LIVE'), box=TOP); d.click(o('LIVE')); d.wait(3.5)
    with d.cut(): d.click(d.layer('PLASMA')); d.move(o('SHADER'))
    d.say('The wheel over SHADER goes through them: ==PLASMA==, ==TUNNEL== ...', at=o('SHADER'), box=TOP); pick('PLASMA', .5); d.click(o('LIVE')); d.wait(2.5); pick('TUNNEL', .5); d.seek('LIVE'); d.click(o('LIVE')); d.wait(2)
    d.say('The small cross is its center. Drag it: `V` first, then you do not paint by mistake.', at=d.px(120, 75), box=TOP); d.key('v'); d.wait(.3); d.stroke([d.px(120, 75), d.px(60, 50), d.px(190, 95), d.px(125, 62)], 3.2); d.wait(1)
    d.say('==FIRE==: with BANDS at 6 the flames look *drawn*. HEIGHT makes them lower.', at=o('SHADER'), box=TOP); d.seek('SHADER'); pick('FIRE', .5); d.seek('LIVE'); d.click(o('LIVE')); d.wait(1); d.seek('HEIGHT'); d.pull('HEIGHT', 35, 0, 100, 1.2); d.wait(1.5)
    d.say('==SYNTH GRID== stays.', at=o('SHADER'), box=TOP); d.seek('SHADER'); pick('SYNTH GRID', .5); d.seek('LIVE'); d.click(o('LIVE')); d.wait(3)
    with d.cut(): d.rename('PLASMA', 'GRID')
    d.say('A shader can also change what is *below* it. A second one, above the grid: ==SNAP TO PALETTE== puts it in the colors of your *palette*.', at=d.layer(''), box=TOP); new(''); pick('SNAP TO PALETTE', 2.5)
    with d.cut(): d.rename('PLASMA', 'COLORS')
    d.say('And one on the very top, over the ship: ==CRT== bends everything like an old tube.', at=d.layer('SHIP'), box=TOP); new('SHIP'); pick('CRT', 3)
    with d.cut(): d.rename('PLASMA', 'TUBE')
    d.say('In an *animation* each frame has its own time: the background moves in your GIF too.', at=d.px(120, 120), box=TOP); d.wait(1)
    d.say('Enough? Click the grid, then LAYER > ==RASTERIZE CODE LAYER==. It stops, and is ordinary pixels.', at=d.layer('GRID'), box=TOP); d.click(d.layer('GRID')); d.wait(.4); d.menu('layer', 'RASTERIZE CODE LAYER'); d.wait(1.5)
    d.say('So you can paint on it: `B`, a large round brush, and a moon.', at=d.px(35, 32), box=LOW); d.key('b'); d.wait(.3); d.click(d.bar(26)); d.key('bracketright', 14, .06); d.click(d.chip(30)); d.wait(.3); d.stroke([d.px(34, 30), d.px(36, 31)], .6); d.wait(1.5)
    d.say('The colors and the tube above still work on it, moon and all.', at=d.px(35, 32), box=LOW); d.wait(1.5)
