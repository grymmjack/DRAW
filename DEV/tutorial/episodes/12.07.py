"""EP12.07: PICTURES: hue, saturation, brightness and contrast of the pictures on the buttons, TINTED and AS DRAWN, for the toolbox and for everything."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from style import before, into, ok, pull, PIC, LOW, TOP, OFF
TITLE = '12.07 - The pictures on the buttons'
LEARN = ['Pictures have sliders, too', 'A golden toolbox', 'Tinted', 'As they were drawn', 'Nothing is lost']
NEXT = ['Borrow a look, keep a look', 'A theme to give away', 'DRAW in your own colors']
COLORS = dict(k='#1e1e28', g='#8c8c96', y='#ffd250', o='#c88c28', b='#3c78dc', w='#e6e6f0')
ART = """
kkkkkkkkkkkkkkkk
kggggggkkyyyyyyk
kgggkkgkkyyykkyk
kggkwkgkkyykwkyk
kgkwkggkkykwkyyk
kkwkgggkkkwkyyyk
kkkggggkkkkyyyyk
kkkkkkkkkkkkkkkk
kkkkkkkkkkkkkkkk
kbbbbbbkkooooook
kbkkkkbkkokkkkok
kbkbbkbkkokookok
kbkbbkbkkokookok
kbkkkkbkkokkkkok
kbbbbbbkkooooook
kkkkkkkkkkkkkkkk""".split()


def film(d):
    m = d.smap
    d.say('Your new colors leave the *pictures* on the buttons alone. They have a page of their own.', box=TOP, tail=False); into(d)
    d.say('Click the ==TOOLBOX==, then the tab ==PICTURES==.', at=m('part:TOOLBOX'), box=PIC); d.click(m('part:TOOLBOX')); d.wait(1.2); d.click(m('TAB_3')); d.wait(1.6)
    d.say('The pictures are gray, so first ==SATURATION==, far up. They take on the hue.', at=m('S_Q2'), box=PIC); pull(d, 'S_Q2', .5, .85); d.wait(1)
    d.say('==HUE==: turn it until they are as you like them. Gold, say.', at=m('S_Q1'), box=PIC); d.stroke([m('S_Q1', .5), m('S_Q1', .9), m('S_Q1', .62)], 4); d.wait(1)
    with d.near(m('part:TOOLBOX', .5, .3), 2.5): d.wait(2.2)
    d.say('A bit brighter: ==BRIGHTNESS==. It is only on the screen, the picture files stay as they are.', at=m('S_Q3'), box=PIC); pull(d, 'S_Q3', .5, .62); d.wait(1.8)
    d.say('The other way: ==TINTED==. The pictures take the colors of BUTTON and TEXT. Here for EVERYTHING.', at=m('ICO_1'), box=PIC); d.click(m('UNDO')); d.click(m('UNDO')); d.click(m('UNDO')); d.wait(.8); d.click(m('LEV_2')); d.wait(1); d.click(m('ICO_1')); d.wait(1.4)
    d.say('And then a new BUTTON color, on the page COLORS: 2C5A50. All the pictures go along.', at=m('TAB_1'), box=PIC); d.click(m('TAB_1')); d.wait(1); d.paint('BUTTON', '2C5A50'); d.wait(2)
    with d.near(m('part:TOOLBOX', .5, .3), 2.5): d.wait(2)
    d.say('==OK==. A toolbox in one color, easy on the eyes.', at=m('OK'), box=PIC); ok(d)
    with d.near(d.tool('brush'), 2): d.wait(2.2)
