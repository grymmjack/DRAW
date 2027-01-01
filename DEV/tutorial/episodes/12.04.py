"""EP12.04: HUE, SATURATION, BRIGHTNESS, CONTRAST, SHADE and INVERT over all colors, the middle-click, and the same for one panel."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from style import before, into, ok, pull, PIC, LOW, TOP, OFF
TITLE = '12.04 - Turn all colors at once'
LEARN = ['Round the color wheel', 'Pale or strong', 'Brighter, clearer', 'Dark becomes light', 'Back to zero']
NEXT = ['Buttons, lists, windows', 'Sliders and their ticks', 'The pictures on the buttons']
COLORS = dict(r='#e6503c', o='#f09632', y='#ffd250', g='#50b45a', c='#3cbec8', b='#3c78dc', v='#8c50c8', p='#dc50a0', k='#1e1e28', w='#e6e6f0')
ART = """
.....rrrooo.....
...ppprrroooo...
..pppprrroooyy..
.ppppprrrooyyyy.
.pppppkkkkyyyyy.
vvpppkwwwwkyyygg
vvvvkwwwwwwkgggg
vvvvkwwkkwwkgggg
vvvvkwwkkwwkgggg
vvvvkwwwwwwkgggg
vvbbbkwwwwkcccgg
.bbbbbkkkkccccc.
.bbbbbbbbcccccc.
..bbbbbbbccccc..
...bbbbbbcccc...
.....bbbbcc.....""".split()


def film(d):
    m = d.smap
    d.say('You do not have to pick colors one by one. Sliders turn *all* of them together. EDIT > ==STYLE MAP==, EVERYTHING.', box=TOP, tail=False); into(d, 1, 2)
    d.say('DRAW is gray, and gray has no hue. So first ==SATURATION==, up: a little color comes in.', at=m('slider:SATURATION'), box=PIC); pull(d, 'slider:SATURATION', .5, .66); d.wait(1.6)
    d.say('Now ==HUE==, round the color wheel. Green ... blue ... red. Stop where you like it.', at=m('slider:HUE'), box=PIC); d.stroke([m('slider:HUE', .5), m('slider:HUE', .95), m('slider:HUE', .1), m('slider:HUE', .8)], 7); d.wait(1.8)
    d.say('==BRIGHTNESS==: all a bit lighter. And ==CONTRAST==: dark and light further apart.', at=m('slider:BRIGHTNESS'), box=PIC); pull(d, 'slider:BRIGHTNESS', .5, .62); d.wait(1); pull(d, 'slider:CONTRAST', .5, .64); d.wait(1.6)
    d.say('The large tick is *0*, as it was. A *middle-click* on a slider goes there.', at=m('slider:CONTRAST'), box=PIC)
    with d.near(m('slider:CONTRAST'), 2.5): d.wait(1); d.click(m('slider:CONTRAST', .3), 2); d.wait(1.4)
    d.say('==SHADE== makes buttons lighter at the top: they look raised.', at=m('slider:SHADE'), box=PIC); d.click(m('VIEW_1')); d.wait(1); pull(d, 'slider:SHADE', .02, .8); d.wait(2)
    d.say('And ==INVERT==: dark becomes light, light becomes dark. A bright DRAW in one click.', at=m('slider:INVERT', .41), box=PIC); d.click(m('VIEW_0')); d.wait(.8); d.click(m('slider:INVERT', .41)); d.wait(3)
    d.say('The sliders are also there for *one* part. INVERT off, then ==LAYERS== alone: another hue.', at=m('list:LAYERS'), box=PIC); d.click(m('slider:INVERT', .14)); d.wait(1.2); d.click(m('list:LAYERS')); d.wait(1.2); pull(d, 'slider:HUE', .5, .8); d.wait(2)
    d.say('==OK==. Your own shade of DRAW.', at=m('OK'), box=PIC); ok(d); d.wait(1.6)
