"""EP13.07: a pointer and where it points, the picture of the start, and DRAW started with it."""
import os, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp, campart, cards
from camp import ART, COLORS, ARGS, MID, LOW, OFF
TITLE = '13.07 - Pointers and the first picture'
LEARN = ['A pointer of your own', 'Where it points', 'The first picture', 'See it start']
NEXT = ['Windows, too', 'Save, and go back in time', 'Give your theme away']
SECOND = True
GRAB = True
PALETTE = camp.palette
AT = (252, 140, 2304, 1296)  # (the smallest it goes at this scale; the toolbox stays in view)
BOX = (900, 250)


def first(home): camp.theme(colors=True, icons=campart.ICONS)


def before(d): camp.scene(d); camp.on(d); d.click(d.px(40, 60)); d.wait(1); camp.row(d, 'cursor-brush.png'); d.move(OFF)


def film(d):
    d.say('The pointers are pictures, too. Pick the canvas, and there they are under IMAGES: *cursor-brush.png*.', at=camp.row(d, 'cursor-brush.png'), box=(760, 560)); d.wait(3)
    d.click(camp.val(d, 'cursor-brush.png', 'edit')); d.wait(.6); d.hush()
    with d.cut(): s = camp.Second(d, *AT); s.fit(); d.key('ctrl+a'); d.wait(.3); d.key('Delete'); d.wait(.3); d.key('ctrl+d')
    d.say('9 by 13 pixels, and empty now: a pointer has no wood behind it. What you leave out, you see through.', at=s.px(6, 2), box=BOX); d.wait(3)
    d.say('A burning stick again, but it burns at the *upper left*. That is where this pointer points.', at=s.px(0, 0), box=BOX)
    with d.fast(2): s.draw(campart.POINTER)
    d.wait(1); d.key('ctrl+s'); d.wait(3); d.hush()
    with d.cut(): s.close(); camp.row(d, 'CURSOR_BRUSH_HOTSPOT_X')
    d.say('The place that clicks is called *hotspot*: two values in the theme, here left and top. They also take numbers.', at=camp.row(d, 'CURSOR_BRUSH_HOTSPOT_X'), box=(760, 560)); d.wait(3.5)
    with d.cut(): camp.on(d, False); d.key('b'); d.click(d.chip(23))
    d.say('Now you draw with fire.', box=MID, tail=False); d.stroke([d.px(20, 100), d.px(44, 92), d.px(60, 104), d.px(90, 112)], 2); d.move(d.px(70, 40), 1.4); d.wait(1.5); d.key('ctrl+z'); d.hush()
    with d.cut(): camp.theme(colors=True, icons=campart.ICONS, pointer=True, splash=True); f = d.home + '/c1/splash.png'; cards.window(f, 'splash.png  91 x 146', campart.night(91, 146, .7, (.72, .13)), 2)
    d.say('The *first picture*: splash.png, 91 by 146 pixels. Draw it as any picture. Leave room for the version at the top left: its place and its color are values, too.', box=(1560, 900), tail=False); d.show(f, 7); d.hush()
    with d.cut():
        d.key('Escape'); d.wait(.5); camp.scene(d); env = {k: v for k, v in d.env.items() if k != 'DRAW_NO_SPLASH'}
        p = subprocess.Popen([os.path.join(camp.ROOT, 'DEV/tutorial/second.sh'), '--option', 'THEME=CAMPFIRE', '--option', 'SPLASH_ENABLED=-1'], cwd=camp.ROOT, env=env, stdout=-3, stderr=-3); d.wait(1)
    try:
        d.say('Start DRAW again with your theme. Good evening!', box=(300, 200), tail=False); d.wait(6); d.hush()
    finally:
        with d.cut(): p.terminate(); p.wait(8)
