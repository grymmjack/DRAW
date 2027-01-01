"""EP14.08: what the page does alone: show-if, enable-if, sums in curly brackets, on-click, RESET."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import planet, uxfilm
from planet import bas, html, NAME
from uxfilm import ART, COLORS, Desk, win, top, full, part
TITLE = '14.08 - No code for that'
LEARN = ['Show it when needed', 'A sum in the page', 'A click sets a value', 'Back to the start', 'Gray it out']
NEXT = ['Ask, and keep the values', 'A look for your program', 'Look inside, then give it away']
GRAB = True
AT = win(3, 640); S = (600, 1130)
H = html(8, '').rstrip().split('\n')
row = lambda t: next((i, l.strip()) for i, l in enumerate(H) if t in l)


def before(d): d.desk = Desk(d); d.p = d.desk.start('p08', AT); d.pane = lambda *ts, **kw: d.desk.show(top('planet.html', [row(t)[1].split(' min=')[0] + (' ... </div>' if ' min=' in row(t)[1] else '') for t in ts], 'html', first=row(ts[0])[0] + 1, k=3, x=80, w=2400, **kw)); d.pane('name="RING"', 'show-if'); d.move((2200, 1420))


def film(d):
    k = d.desk; p = d.p
    d.say('A planet may have a ring: a check box, with the name RING. I check it ...', at=p.at('RING', .1), box=S); d.wait(1.5); d.click(p.at('RING')); d.wait(1.5)
    d.say('... and there is a new row: WIDTH. It is only there when it is needed. That is ==show-if="RING"== in the page.', at=p.at('RINGW', .1), box=S); p.slide('RINGW', .45, 1, 1.5); p.slide('RINGW', 1, .3); d.wait(1)
    d.click(p.at('RING')); d.wait(.8); d.click(p.at('RING')); d.wait(1)
    with d.cut(): d.pane('EARTH', 'MARS', 'ICE')
    d.say('Three worlds on three buttons. ==on-click== sets values, in BASIC: SEA, GROUND and LAND. MARS!', at=p.at('button', nth=1), box=S); d.click(p.at('button', nth=1)); d.wait(2)
    d.say('ICE. And EARTH again. The program knows nothing of these buttons. It only reads the values.', at=p.at('button', nth=2), box=S); d.click(p.at('button', nth=2)); d.wait(1.8); d.click(p.at('button', nth=0)); d.wait(1.8)
    with d.cut(): d.pane('action="reset"')
    d.say('==action="reset"==: everything as it was at the beginning. Also without code.', at=p.at('button', nth=3), box=S); p.slide('SIZE', .6, .1); d.click(p.at('button', nth=1)); d.wait(.8); d.click(p.at('button', nth=3)); d.wait(2)
    d.hush()
    with d.cut(): k.quit(); q = k.start('sandbox', uxfilm.SANDBOX, 'UX SANDBOX', ['logic'], dict(UX_SCALE='2', UX_SANDBOX_SIDE='HTML')); uxfilm.sandbox(q); k.show()
    d.say('There is more. This is the page LOGIC in the sandbox. The area is a *sum* in the page: change the width, and it is right.', at=q.on('SHAPEW'), box=(200, 930)); d.double_click(q.on('SHAPEW', .3)); d.key('ctrl+a'); d.type('35'); d.key('Return'); d.wait(2.5)
    d.say('A bar as long as the slider says, and "1 SPRITE", but "2 SPRITES". Curly brackets can calculate.', at=q.on('MANY'), box=(200, 1040)); f = lambda t: q.on('MANY', .04 + .92 * t); d.stroke([f(.4), f(.1)], 1.5); d.wait(.8); d.stroke([f(.1), f(.2)], .8); d.wait(.8); d.stroke([f(.2), f(1)], 1.5); d.wait(1.5)
    d.hush(); d.wait(.2)
    with d.cut(): k.quit(); k.show(full('planet.html', ['<div class="row" show-if="RING"> ... </div>', '', '<div class="row" enable-if="RING"> ... </div>'], 'html', k=6, new=(2,))); d.move((2200, 1270))
    d.say('And if a row shouldn\'t disappear, write ==enable-if==. Then it stays, and is gray as long as RING is off.', box=(930, 1000), tail=False); d.wait(4)
    d.hush()
    with d.cut(): k.close()
