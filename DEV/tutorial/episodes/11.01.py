"""EP11.01: Settings: UI SCALE and APPLY, the canvas of a new picture, the help's delay, the selection outline, the pictures in the Layers panel, OK / CANCEL / RESET."""
import os
from PIL import Image, ImageDraw
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
TITLE = '11.01 - Settings that matter first'
TOP = (380, 84)
LEARN = ['Open the settings', 'Larger or smaller', 'Your usual canvas', 'How soon help comes', 'A bold outline', 'Undo a wrong value']
NEXT = ['Themes and sizes', 'Move and dock the panels', 'Workspaces']
COLORS = dict(k='#1e1e28', g='#8c8ca0', w='#e6e6f0', y='#ffd250', r='#e6503c')
ART = """
......kkkk......
..kk.kggggk.kk..
.kggkkgwwgkkggk.
.kggggwggwggggk.
..kggwggggwggk..
...kggggggggk...
.kkggggkkggggkk.
kggwggkyykggwggk
kggwggkyykggwggk
.kkggggkkggggkk.
...kggggggggk...
..kggwggggwggk..
.kggggwggwggggk.
.kggkkgwwgkkggk.
..kk.kggggk.kk..
......kkkk......""".split()


def farm(sky=True):
    """A small farm of 128 x 128, a layer each."""
    new = lambda: Image.new('RGBA', (128, 128)); out = []
    a = new(); D = ImageDraw.Draw(a)
    for i, c in enumerate(('#3c78dc', '#5096f0', '#6eb4fa', '#96d2ff', '#c8ebff')): D.rectangle((0, i * 18, 127, 127), fill=c)
    b = new(); D = ImageDraw.Draw(b)
    D.ellipse((-40, 66, 70, 190), fill='#3c8c46'); D.ellipse((40, 74, 190, 200), fill='#50aa50'); D.rectangle((0, 100, 127, 127), fill='#64be5a')
    for x in range(0, 128, 9): D.line((x, 127, x // 2 + 34, 100), fill='#50aa50')
    def put(f, *at):
        im = new(); g = Image.open(f'{ROOT}/SAMPLES/ANIMPROJECTS/farm/brushes/{f}.gif'); g.seek(0); g = g.convert('RGBA'); g = g.crop(g.getbbox())
        for x, y, k in at: h = g.resize((g.width * k, g.height * k), 0); im.paste(h, (x, y), h)
        return im
    out = [('HILLS', b), ('SUN', put('sun', (12, 10, 1))), ('SHEEP', put('sheep', (86, 76, 1), (106, 84, 1))), ('TRACTOR', put('tractor', (22, 78, 2)))]
    return ([('SKY', a)] if sky else []) + out


def before(d): d.layers('128', *farm()); d.fit(); d.move((2000, 1150)); d.wait(.4)


def film(d):
    p = d.px; s = d.setting; low = (1560, 1130); side = (1560, 200)
    def box(key, v): d.click(s(key, .3)); d.key('ctrl+a'); d.type(str(v)); d.key('Tab'); d.wait(.5)
    d.say('DRAW works as it is. But it can fit *you* better. EDIT > ==SETTINGS==, or `Ctrl+,`.', box=TOP, tail=False); d.key('ctrl+comma'); d.wait(1.6)
    d.say('14 tabs at the left. Most of them are for *one* tool. These are the settings to know.', at=s('tab:PANELS'), box=low); d.move(s('tab:GENERAL')); d.glide([s('tab:GENERAL'), s('tab:VECTOR')], 2.4); d.wait(.6)
    d.say('GENERAL, ==UI SCALE==. 0 is AUTO: DRAW picks a size for your screen. Rather small, with more room? 2, and ==APPLY==.', at=s('UI_SCALE'), box=low); d.click(s('tab:GENERAL')); d.wait(.5); box('UI_SCALE', 2); d.click(s('btn:APPLY')); d.wait(3)
    d.say('It changes at once, and the window stays open. Too small? A higher number. Back to 0.', box=TOP, tail=False); box('UI_SCALE', 0); d.click(s('btn:APPLY')); d.wait(3)
    d.say('==CANVAS==: the size a new picture starts with. For sprites 64 x 64, say.', at=s('DEFAULT_CANVAS_SIZE_W'), box=low); box('DEFAULT_CANVAS_SIZE_W', 64); box('DEFAULT_CANVAS_SIZE_H', 64); d.wait(1)
    d.say('The small help texts: how soon? The *wheel* over a value changes it, too.', at=s('TOOLTIP_HOVER_DELAY_MS'), box=low); d.move(s('TOOLTIP_HOVER_DELAY_MS', .3)); d.wheel(True, 5, .3); d.wait(1)
    d.say('Too much? A *middle click* on a value brings back DRAW\'s own.', at=s('TOOLTIP_HOVER_DELAY_MS'), box=low); d.click(s('TOOLTIP_HOVER_DELAY_MS', .3), 2); d.wait(1.6)
    d.say('GRID & GUIDES, ==SELECTION OUTLINE==: two colors and a width. Yellow, dark red, and 2: easy to see on every picture.', at=s('tab:GRID'), box=low); d.click(s('tab:GRID')); d.wait(.6); box('ANTS_COLOR_1', '#FFE632'); box('ANTS_COLOR_2', '#A0143C'); d.click(s('ANTS_WIDTH', .5)); d.wait(1)
    d.say('PANELS, ==THUMBNAILS==: SMALL. A larger picture of each layer in its row. And ==OK==.', at=s('tab:PANELS'), box=low); d.click(s('tab:PANELS')); d.wait(.6); d.click(s('LAYER_THUMBNAILS', .56)); d.wait(1); d.click(s('btn:OK')); d.wait(1.4)
    d.say('There they are. And a selection you cannot miss.', at=d.layer('TRACTOR', 'thumb'), box=(1100, 1000)); d.key('m'); d.stroke([p(16, 72), p(84, 120)], 1.6); d.wait(3)
    d.say('OK keeps it all, ==CANCEL== drops it. And ==RESET ALL TO DEFAULT== is the way back when nothing fits any more.', box=low, tail=False); d.key('ctrl+comma'); d.wait(1.4); d.move(s('btn:RESET')); d.wait(2); d.click(s('btn:CANCEL')); d.move((1500, 1350)); d.wait(1)
