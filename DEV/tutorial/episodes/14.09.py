"""EP14.09: a question in a window of its own (UX_run%), and the planet's values kept in a file."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import planet, uxfilm
from planet import bas, html, NAME
from uxfilm import ART, COLORS, Desk, win, top, full, part
TITLE = '14.09 - Ask, and keep the values'
LEARN = ['A question in a window', 'OK or Cancel', 'Save all values', 'Load them again']
NEXT = ['A look for your program', 'Look inside, then give it away', 'A theme of your own']
GRAB = True
AT = win(3, 640); S = (370, 1130)


def before(d): d.desk = Desk(d); d.desk.show(full('name.html', NAME.rstrip().split('\n'), 'html', k=3)); d.move((2200, 1270))


def film(d):
    k = d.desk; l, n = part(bas(9), 'SUB keep_planet', 'END SUB'); code = lambda *new: full('planet.bas', l, first=n, k=5, new=new); R = (930, 1070)
    d.say('I want to keep a planet, under a name. So the program must *ask*. That is a second page: name.html, with a text field, CANCEL and OK.', box=(370, 1000), tail=False); d.wait(4)
    k.show(code(2)); d.say('==UX_run%== shows it as a window, and waits for the answer.', box=R, tail=False); d.wait(3)
    k.show(code(3, 4, 5)); d.say('First read what was typed. Then ==UX_free== puts the question away, and ==UX_use== goes back to our form.', box=R, tail=False); d.wait(4)
    k.show(code(6)); d.say('Was it CANCEL, or nothing typed? Then we do nothing.', box=R, tail=False); d.wait(3)
    k.show(code(7, 8, 9)); d.say('And ==UX_preset_save%== writes *all* values of the form into a file. One line!', box=R, tail=False); d.wait(3.5)
    d.hush()
    with d.cut(): p = k.start('p09', AT); k.show(); d.click(p.at('ANOTHER')); d.click(p.at('ANOTHER'))
    d.say('A planet I like: MARS with a ring.', at=p.at('button', nth=1), box=S); d.click(p.at('button', nth=1)); d.wait(.5); d.click(p.at('RING')); d.wait(1)
    d.say('KEEP IT. The question comes. Everything behind it waits.', at=p.at('KEEP'), box=S); d.click(p.at('KEEP')); d.wait(2)
    d.say('A click into the field, a name, and OK.', at=p.raw(430, 245), box=S); d.click(p.raw(430, 245)); d.wait(.4); d.type('ROSTRA'); d.wait(1); d.click(p.raw(442, 281)); d.wait(2)
    assert os.path.exists(k.home + '/planet.txt'), 'no planet.txt'; v = open(k.home + '/planet.txt').read().rstrip().split('\n')
    d.hush()
    with d.cut(): k.quit(); k.show(full('planet.txt', v, 'text', k=6)); d.move((2200, 1270))
    d.say('This is the file. Plain text, a line for each value. Even the seed is there, in a *hidden* field of the page.', box=(1600, 730), tail=False); d.wait(4.5)
    d.hush()
    with d.cut(): p = k.start('p09', AT); a, m = part(bas(9), 'SUB bring_back', 'END SUB'); k.show(top('planet.bas', a, first=m, new=(1,)))
    d.say('I have closed the program and started it again. It knows nothing of ROSTRA.', box=S, tail=False); d.move(p.raw(400, 300)); d.wait(2.5)
    d.say('BRING IT BACK: ==UX_preset_load%==. The sliders, the colors, the ring, and the same planet.', at=p.at('BACK'), box=S); d.click(p.at('BACK')); d.wait(3.5)
    d.hush()
    with d.cut(): k.close()
