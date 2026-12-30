"""EP11.07: the Preview (F4) while a face is drawn at 1200 percent: its red box, wheel, menu, a color out of it, a model from a file, docked; then the picture full screen, and a slide show."""
import os
from PIL import Image
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '../../..'))
TITLE = '11.07 - Preview and full screen'
TOP = (380, 100)
LEARN = ['Close, and see it all', 'Steer by the red box', 'A magnifier', 'A color out of it', 'A picture as a model', 'Show it full screen']
NEXT = ['Zoom and move around', 'A tile that repeats without seams', 'Trace a photo']
COLORS = dict(k='#1e1e28', g='#6e6e78', s='#6eb4fa', h='#50aa50', y='#ffd250', r='#eb3c3c', w='#dcdce6')
ART = """
................
kkkkkkkkkkkkkkkk
kssssssssssssssk
kssyyssssssssssk
kssyyssrrrrrrssk
kssssssrsssyrssk
kssssssrsssyrssk
kshhhhsrsssshssk
khhhhhhrrrrrrhhk
khhhhhhhhhhhhhhk
khhhhhhhhhhhhhhk
kkkkkkkkkkkkkkkk
......kggk......
......kggk......
....kkkkkkkk....
................""".split()


def before(d):
    g = Image.open(f'{ROOT}/SAMPLES/ANIMPROJECTS/farm/brushes/rooster.gif').convert('RGBA'); g = g.crop(g.getbbox()); os.makedirs(d.home + '/model', exist_ok=True); d.model = d.home + '/model/rooster.png'
    im = Image.new('RGBA', (g.width + 6, g.height + 4), '#c8ebff'); im.paste(g, (3, 2), g); im.save(d.model)
    d.layers('128', *d.episode('11.01')['farm']()); d.fit(); d.move((1500, 1350)); d.wait(.4)


def film(d):
    p = d.px; low = (700, 960)
    def zoom(at, to):
        d.move(p(*at)); d.wait(.4)
        for _ in range(30):
            if int(d.state('VIEW')[0]) >= to: break
            d.wheel(True, 1, .22)
    sun = (21, 19)
    d.say('The sun wants a *face*. So we go close, with the wheel. But now we see nothing else.', at=p(*sun), box=(1000, 1000)); zoom(sun, 1200); d.wait(1)
    d.say('`F4`: the ==Preview==. At first it follows the pointer, as a *magnifier*.', box=low, tail=False); d.key('F4'); d.wait(1); d.glide([p(*sun), p(30, 30), p(15, 25), p(*sun)], 2.4); d.wait(.6)
    d.say('A *right-click* has its menu: ==FOLLOW POINTER== off, and ==FIT==. Now it shows the whole picture, always.', at=d.preview(), box=low); d.right_click(d.preview(.5, .6)); d.wait(1); d.click(d.preview('FOLLOW')); d.wait(.8); d.click(d.preview('FIT')); d.wait(.5); d.key('Escape'); d.wait(.8)
    d.click(d.layer('SUN')); d.click(d.chip(19)); d.key('b')
    d.say('A face for the sun: every stroke is in it at once.', at=d.preview(), box=low)
    for a in ((19, 17), (23, 17)): d.click(p(*a)); d.wait(.3)
    d.stroke([p(18, 20), p(19, 21), p(23, 21), p(24, 20)], 1); d.wait(1.4)
    d.say('The ==red box== is what the canvas shows. *Drag* it, and you go there: to the sheep.', at=d.redbox(), box=low); a = d.redbox(); b = d.preview(.72, .72); d.stroke([a, b], 1.4); d.wait(1.2)
    d.say('Its own *wheel* zooms the Preview alone.', at=d.preview(), box=low); d.move(d.preview(.5, .6)); d.wheel(True, 3, .4); d.wait(1); d.wheel(False, 3, .3); d.wait(.6)
    d.right_click(d.preview(.5, .6)); d.wait(.5); d.click(d.preview('FIT')); d.wait(.3); d.key('Escape'); d.wait(.4)
    c = d.preview(.37, .69)
    d.say('`Alt` + click takes a *color* out of it. The window of the tractor, for a scarf.', at=c, box=low); d.move(c); d.hold('alt'); d.click(c); d.let_go('alt'); d.wait(.6); d.click(d.layer('SHEEP')); d.stroke([p(114, 85), p(114, 89)], .6); d.stroke([p(113, 89), p(113, 91)], .5); d.wait(1)
    d.say('A *model* to draw after? VIEW > PREVIEW WINDOW > ==FLOATING IMAGE MODE==, then ==LOAD IMAGE==.', box=TOP, tail=False); d.menu('view', 'PREVIEW WINDOW', 'FLOATING IMAGE MODE'); d.wait(.6); d.key('Escape', 2, .3); d.menu('view', 'PREVIEW WINDOW', 'LOAD IMAGE'); d.wait(.6)
    with d.cut(): d.pick_file(d.model); d.wait(1)
    d.say('A rooster: it stays in view while you draw one of your own.', at=d.preview(), box=low); d.wait(1.4)
    d.say('==FOLLOW MODE== shows your picture again.', box=TOP, tail=False); d.menu('view', 'PREVIEW WINDOW', 'FOLLOW MODE'); d.wait(.6); d.key('Escape', 2, .3); d.right_click(d.preview(.5, .6)); d.wait(.5); d.click(d.preview('FIT')); d.wait(.3); d.key('Escape'); d.wait(1)
    a = d._panel('layers'); t = d.title('preview'); b = ((a[0] + a[2] * .5) * d.k, (a[1] + a[3] * .88) * d.k)
    d.say('In the way? Drag it by its *title* under the Layers. There it is larger, too.', at=t, box=(700, 1000)); d.move(t); d._button(1, True); d.wait(.4); d.glide([t, ((t[0] + b[0]) / 2, t[1] - 60), b], 1.6); d.wait(1.4); d._button(1, False); d.wait(1.6)
    with d.cut(): d.fit(); d.move((1500, 1350)); d.wait(.6)
    d.say('Done. And now without all the panels: VIEW > ==PICTURE FULL SCREEN==, or `Num .` on the number pad.', box=TOP, tail=False); d.menu('view', 'PICTURE FULL SCREEN'); d.wait(1.6)
    d.say('The *wheel* zooms here as well. `H` hides the bar below, `Esc` closes.', box=TOP, tail=False); d.move((900, 1000)); d.wheel(True, 2, .5); d.wait(1); d.wheel(False, 2, .5); d.wait(.6); d.hush(); d.key('h'); d.wait(3); d.key('Escape'); d.wait(1)
    with d.cut(): d.open_one('SAMPLES/ANIMBRUSH/scenes/waterfall-day.gif'); d.wait(.6); d.key('KP_Decimal'); d.wait(.8); d.key('Home'); d.wait(.2); d.key('space')
    d.say('A picture with *frames* plays there. `Space` stops it, `Right` and `Left` go from one to the next: your slide show.', box=TOP, tail=False); d.wait(1.4); d.key('space'); d.wait(.8); d.key('Right', 4, .7); d.wait(.6); d.key('space'); d.hush(); d.wait(3)
    with d.cut(): d.key('Escape'); d.wait(.4)
