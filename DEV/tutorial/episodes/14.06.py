"""EP14.06: events: the two buttons, and the difference between INPUT and CHANGE."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import planet, uxfilm
from planet import bas, html, NAME
from uxfilm import ART, COLORS, Desk, win, top, full, part
TITLE = '14.06 - Buttons do something'
LEARN = ['What happened?', 'Ask for the button', 'While it moves', 'When it is let go', 'Save the picture']
NEXT = ['Rows that line up', 'No code for that', 'Ask, and keep the values']
GRAB = True
AT = win(3, 640)
SAYS, FROM = part(planet.lib('SAMPLES/CONTROLS/SLIDER.BAS'), 'DO WHILE UX_poll', 'LOOP')


def before(d): d.desk = Desk(d); h = html(6).rstrip().split('\n'); d.desk.show(full('planet.html', h, 'html', new=(len(h) - 2,))); d.move((2200, 1270))


def film(d):
    k = d.desk; l, n = part(bas(6), '    DO WHILE UX_poll%', '    LOOP'); code = lambda *new: full('planet.bas', l, first=n, k=6, new=new); S = (930, 1040)
    d.say('Two buttons, at the bottom of the page. Their names are ANOTHER and SAVE.', box=(370, 1160), tail=False); d.wait(3)
    k.show(code(0, 7)); d.say('In the loop, after UX_frame, we ask: *what happened?* ==UX_poll%== takes one event after the other, until there is none left.', box=S, tail=False); d.wait(4)
    k.show(code(1)); d.say('==UX_EVENT.kind== says what it was. We want a click.', box=S, tail=False); d.wait(3)
    k.show(code(2, 3, 4)); d.say('==UX_EVENT.target== says which button: its name. ANOTHER counts the seed up, and that is a new planet.', box=S, tail=False); d.wait(4)
    d.hush()
    with d.cut(): p = k.start('p06', AT); k.show(top('planet.bas', [l[3]], first=n + 3, new=(0,)))
    d.say('Click, a new planet. Click, another one. Always the same sea and the same size: those belong to the sliders.', at=p.at('ANOTHER'), box=(600, 1130))
    for _ in range(5): d.click(p.at('ANOTHER')); d.wait(.55)
    d.wait(1)
    with d.cut(): k.show(top('planet.bas', [l[4]], first=n + 4, new=(0,)))
    d.say('SAVE PICTURE writes planet.png, 160 by 120 pixels, without the form. Open it in DRAW, if you like.', at=p.at('SAVE'), box=(600, 1130)); d.click(p.at('SAVE')); d.wait(3)
    assert os.path.exists(k.home + '/planet.png'), 'no planet.png'
    d.hush()
    with d.cut(): k.quit(); q = k.start('slider', win(3, 640, 480, 420), 'UX - SLIDER'); q.size = (480, 420); q.place = {}; k.show(top('SLIDER.BAS', SAYS, first=FROM, new=(2, 3), k=4, x=40, w=2480))
    d.say('A slider has events, too. This is a sample of the library: SLIDER. Look at its last line while I drag.', at=q.at('SPEED'), box=(240, 730)); d.wait(1); d.move(q.at('SPEED', .41)); d.wait(.6)
    d.say('*INPUT* comes with every step, while it moves. Use it for what should follow at once.', at=q.at('SPEED'), box=(240, 730)); d._button(1, True); d.wait(.2); d.glide([q.at('SPEED', .41), q.at('SPEED', .8), q.at('SPEED', .3)], 4)
    d.say('Now I let go: *CHANGE*. It comes only once. Use it for slow work, such as saving.', at=q.at('SPEED', .3), box=(240, 730)); d.wait(.6); d._button(1, False); d.wait(3)
    d.say('PLANET MAKER needs neither: it draws everything anew in every round, and just reads the values.', box=(240, 730), tail=False); d.wait(3)
    d.hush()
    with d.cut(): k.close()
