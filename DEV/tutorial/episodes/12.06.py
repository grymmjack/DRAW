"""EP12.06: the sliders: ticks, the large default tick and the middle-click; a color and an amount for each piece, ticks gone, seen in BRIGHTNESS / CONTRAST."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from style import before, into, ok, pull, PIC, LOW, TOP, OFF
TITLE = '12.06 - Sliders and their ticks'
LEARN = ['What the ticks say', 'A knob in your color', 'Fewer ticks', 'No ticks at all', 'A bold default']
NEXT = ['The pictures on the buttons', 'Borrow a look', 'A theme to give away']
COLORS = dict(k='#1e1e28', g='#6e6e78', d='#2c2c36', w='#e6e6f0', o='#ffa028', y='#ffd250', b='#3c78dc')
ART = """
................
kkkkkkkkkkkkkkkk
kggggggoodddddwk
kgwggggoodddddwk
kgwggggoodddddwk
kkkkkkkookkkkkkk
.......oo.......
................
................
.......oo.......
kkkkkkkookkkkkkk
kbbbbbbooddddddk
kbybbbboodddwddk
kbybybboodwdwddk
kkkkkkkkkkkkkkkk
................""".split()


def film(d):
    m = d.smap
    d.say('The sliders of DRAW show more than a value. EDIT > ==STYLE MAP==, EVERYTHING, SAMPLE.', box=TOP, tail=False); into(d, 1, 2, sample=True)
    d.say('The *large* tick is the default: a middle-click goes there. The *small* ones are the steps, one each.', at=m('piece:SLIDER TICKS'), box=LOW)
    with d.near(m('piece:SLIDER KNOB'), 2.5): d.wait(3)
    d.say('A click on the knob: the page ==CONTROLS== has a color for each piece of it.', at=m('piece:SLIDER KNOB', .6), box=LOW); d.click(m('piece:SLIDER KNOB', .6)); d.wait(2)
    d.say('==SLIDER KNOB==: FFA028, orange. And the ==SLIDER FILL==: 2A5C8C.', at=m('color:SLIDER KNOB'), box=LOW); d.paint('SLIDER KNOB', 'FFA028'); d.wait(1); d.paint('SLIDER FILL', '2A5C8C'); d.wait(1.8)
    d.say('Below: ==HOW MUCH OF IT SHOWS==. The ticks are too much for you? ==TICKS==, slowly down to 0.', at=m('shows:TICKS'), box=LOW); pull(d, 'shows:TICKS', .97, .0, 2.4); d.wait(1)
    with d.near(m('piece:SLIDER TICKS'), 2.5): d.wait(2)
    d.say('Only the large one is left. ==DEFAULT TICK== to 0, and that is gone, too. A middle-click still works.', at=m('shows:DEFAULT TICK'), box=LOW); pull(d, 'shows:DEFAULT TICK', .97, .0, 1.8); d.wait(2)
    d.say('I like it, in fact. A middle-click on each of the two: 100 % again.', at=m('shows:DEFAULT TICK'), box=LOW); d.click(m('shows:DEFAULT TICK', .5), 2); d.wait(1); d.click(m('shows:TICKS', .5), 2); d.wait(1.6)
    d.say('And the default in yellow: FFE632. So you always find the way back.', at=m('color:DEFAULT TICK'), box=LOW); d.paint('DEFAULT TICK', 'FFE632'); d.wait(2)
    d.say('==OK==. Now a real one: IMAGE > BRIGHTNESS/CONTRAST.', box=LOW, tail=False); ok(d); d.menu('image', 'BRIGHTNESS'); d.wait(2)
    d.say('Orange knob, blue fill, and the yellow default, where it all began.', box=(1350, 820), tail=False)
    with d.near(d.win('CONTRAST', .5), 2): d.slide('BRIGHTNESS', .5, .7, 1.8); d.slide('CONTRAST', .5, .3, 1.8); d.wait(1.5)
    d.key('Escape'); d.wait(1)
